using System.Threading.Channels;
using Dashboard.Models.Backchannel;

namespace Dashboard.Engines;

public sealed class DurableBackchannelConsumer : IDisposable
{
    private readonly object _sync = new();
    private readonly DurableBackchannelInbox _inbox;
    private readonly Func<BackchannelCommand, Task> _execute;
    private readonly Action<string>? _reportFault;

    private readonly CancellationTokenSource _shutdown = new();

    private readonly Channel<bool> _wake =
        Channel.CreateBounded<bool>(new BoundedChannelOptions(1)
        {
            SingleReader = true,
            SingleWriter = false,
            FullMode = BoundedChannelFullMode.DropWrite
        });

    private bool _stopping;
    private string? _lastError;
    private long? _activeSequence;
    private bool _interrupted;

    public Task Completion { get; }

    public DurableBackchannelConsumer(
        string directory,
        Func<BackchannelCommand, Task> execute,
        Action<string>? reportFault = null)
    {
        _execute = execute ??
            throw new ArgumentNullException(nameof(execute));

        _reportFault = reportFault;
        _inbox = new DurableBackchannelInbox(directory);

        try
        {
            // Outstanding work from a previous process requires
            // deliberate human recovery, not automatic replay.
            if (_inbox.PendingSequences().Count > 0 ||
                _inbox.InFlightSequences().Count > 0)
            {
                _inbox.Suspend();
            }

            Completion = Task.Run(ProcessAsync);
        }
        catch
        {
            _inbox.Dispose();
            _shutdown.Dispose();
            throw;
        }
    }

    public string? LastError
    {
        get
        {
            lock (_sync)
                return _lastError;
        }
    }

    public bool IsSuspended
    {
        get
        {
            lock (_sync)
            {
                ObjectDisposedException.ThrowIf(_stopping, this);
                return _lastError != null || _inbox.IsSuspended;
            }
        }
    }

    public IReadOnlyList<long> PendingSequences()
    {
        lock (_sync)
        {
            ObjectDisposedException.ThrowIf(_stopping, this);
            return _inbox.PendingSequences();
        }
    }

    public IReadOnlyList<long> InFlightSequences()
    {
        lock (_sync)
        {
            ObjectDisposedException.ThrowIf(_stopping, this);
            return _inbox.InFlightSequences();
        }
    }

    public long Enqueue(BackchannelCommand command)
    {
        lock (_sync)
        {
            ObjectDisposedException.ThrowIf(_stopping, this);

            try
            {
                var sequence = _inbox.Enqueue(command);
                _wake.Writer.TryWrite(true);
                return sequence;
            }
            catch (Exception ex)
            {
                HoldOnFault(ex);
                throw;
            }
        }
    }

    public void Suspend()
    {
        lock (_sync)
        {
            ObjectDisposedException.ThrowIf(_stopping, this);

            try
            {
                _inbox.Suspend();
            }
            catch (Exception ex)
            {
                HoldOnFault(ex);
                throw;
            }
        }
    }

    public void RequestHardStop()
    {
        lock (_sync)
        {
            ObjectDisposedException.ThrowIf(_stopping, this);

            if (_activeSequence.HasValue)
            {
                _interrupted = true;
                _lastError =
                    $"Hard stop: command {_activeSequence.Value} requires reconciliation.";
            }

            // The application must separately cancel the active operation.
            Suspend();
        }
    }

    public void ResolveInFlight(long sequence)
    {
        lock (_sync)
        {
            ObjectDisposedException.ThrowIf(_stopping, this);

            if (_activeSequence.HasValue)
                throw new InvalidOperationException(
                    "The active handler has not stopped.");

            _inbox.ResolveInFlight(sequence);
        }
    }

    public void Resume()
    {
        lock (_sync)
        {
            ObjectDisposedException.ThrowIf(_stopping, this);

            _inbox.Resume();
            _lastError = null;
            _wake.Writer.TryWrite(true);
        }
    }

    private void HoldOnFault(Exception error)
    {
        lock (_sync)
        {
            _lastError = error.ToString();

            try
            {
                _inbox.Suspend();
            }
            catch (Exception persistenceError)
            {
                _lastError += Environment.NewLine +
                    "Suspension persistence failed: " +
                    persistenceError;
            }
        }
    }

    private async Task ProcessAsync()
    {
        try
        {
            while (await _wake.Reader.WaitToReadAsync(_shutdown.Token))
            {
                while (_wake.Reader.TryRead(out _))
                {
                    // Signals carry no command data.
                }

                while (true)
                {
                    try
                    {
                        DurableBackchannelItem? item;

                        lock (_sync)
                        {
                            if (_stopping ||
                                _lastError != null ||
                                _inbox.IsSuspended)
                                break;

                            item = _inbox.ClaimNext();
                            _activeSequence = item?.Sequence;
                            _interrupted = false;
                        }

                        if (item == null)
                            break;

                        await _execute(item.Command);

                        lock (_sync)
                        {
                            // Completion means the handler returned.
                            if (!_interrupted)
                                _inbox.Complete(item.Sequence);

                            _activeSequence = null;
                            _interrupted = false;
                        }
                    }
                    catch (Exception ex)
                    {
                        lock (_sync)
                        {
                            HoldOnFault(ex);
                            _activeSequence = null;
                            _interrupted = false;
                        }

                        try
                        {
                            _reportFault?.Invoke(LastError!);
                        }
                        catch
                        {
                            // Diagnostic failure must not clear the hold.
                        }

                        break;
                    }
                }
            }
        }
        catch (OperationCanceledException)
            when (_shutdown.IsCancellationRequested)
        {
            // Normal consumer shutdown.
        }
        finally
        {
            lock (_sync)
            {
                _stopping = true;
                _inbox.Dispose();
                _shutdown.Dispose();
            }
        }
    }

    public void Dispose()
    {
        lock (_sync)
        {
            if (_stopping)
                return;

            _stopping = true;
            _shutdown.Cancel();
            _wake.Writer.TryComplete();
        }
    }
}
