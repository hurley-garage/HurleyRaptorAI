using System.IO;
using Dashboard.Models.Backchannel;
using Dashboard.Services;

namespace Dashboard.Engines;

public sealed class AgentBackchannelQueue : IDisposable
{
    private readonly AgentEngine _engine;
    private readonly DurableBackchannelConsumer _consumer;

    public AgentBackchannelQueue(
        AgentEngine engine,
        Func<BackchannelCommand, Task> commandHandler,
        Action? stateChanged = null)
    {
        _engine = engine ??
            throw new ArgumentNullException(nameof(engine));

        ArgumentNullException.ThrowIfNull(commandHandler);

        var root = AgentEngine.GetRootDirectory();

        var agent = LibrarianService.RequireBareFileName(
            engine.Name, "Agent config name");

        var directory = LibrarianService.ResolveAndRequireWithinRoot(
            root,
            Path.Combine("RuntimeState", "Backchannel", agent),
            "Durable backchannel directory",
            allowRuntimeState: true);

        _consumer = new DurableBackchannelConsumer(
            directory,
            async cmd =>
            {
                _engine.AppendBackchannelLog(
                    $"QUEUE_EXEC [{cmd.Command}]",
                    $"CorrelationId: {cmd.CorrelationId ?? "none"} | From: {cmd.From ?? "manual"}\nPayload: {cmd.Payload?.GetRawText()}");

                await commandHandler(cmd);

                _engine.AppendBackchannelLog(
                    $"QUEUE_HANDLER_RETURNED [{cmd.Command}]",
                    $"MessageId: {cmd.MessageId}");
            },
            error =>
            {
                try
                {
                    _engine.AppendBackchannelLog("QUEUE_ERROR", error);
                }
                finally
                {
                    stateChanged?.Invoke();
                }
            });
    }

    public bool IsSuspended => _consumer.IsSuspended;

    public string? LastError => _consumer.LastError;

    public Task Completion => _consumer.Completion;

    public IReadOnlyList<long> PendingSequences()
        => _consumer.PendingSequences();

    public IReadOnlyList<long> InFlightSequences()
        => _consumer.InFlightSequences();

    public void Enqueue(BackchannelCommand command)
        => EnqueueWithSequence(command);

    public long EnqueueWithSequence(BackchannelCommand command)
    {
        var sequence = _consumer.Enqueue(command);

        _engine.AppendBackchannelLog(
            $"QUEUE_ADMITTED [{command.Command}]",
            $"Sequence: {sequence} | MessageId: {command.MessageId}");

        return sequence;
    }

    public void Suspend() => _consumer.Suspend();

    public void RequestHardStop() => _consumer.RequestHardStop();

    public void ResolveInFlight(long sequence)
        => _consumer.ResolveInFlight(sequence);

    public void Resume() => _consumer.Resume();

    public void Dispose() => _consumer.Dispose();
}