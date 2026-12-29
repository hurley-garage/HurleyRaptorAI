using System.Globalization;
using System.IO;
using System.Text.Json;
using Dashboard.Models;
using Dashboard.Models.Backchannel;

namespace Dashboard.Engines;

public sealed record DurableBackchannelItem(
    long Sequence,
    BackchannelCommand Command);

public sealed class DurableBackchannelInbox : IDisposable
{
    private readonly string _directory;
    private readonly FileStream _lease;
    private readonly object _sync = new();

    private long _lastSequence;
    private bool _disposed;

    private sealed record StoredAttachment(
        string DisplayName,
        string? FilePath,
        byte[]? RawBytes,
        string MimeType,
        bool IsImage);

    private sealed record StoredCommand(
        BackchannelCommand Command,
        StoredAttachment[] Attachments);

    public DurableBackchannelInbox(string directory)
    {
        _directory = Path.GetFullPath(directory);
        Directory.CreateDirectory(_directory);

        // One active owner per inbox.
        _lease = new FileStream(
            Path.Combine(_directory, ".writer.lock"),
            FileMode.OpenOrCreate,
            FileAccess.ReadWrite,
            FileShare.None);

        try
        {
            _lastSequence = Directory
                .EnumerateFiles(_directory, "*.json")
                .Select(ParseSequence)
                .DefaultIfEmpty(0)
                .Max();
        }
        catch
        {
            _lease.Dispose();
            throw;
        }
    }

    private static long ParseSequence(string path)
        => long.Parse(
            Path.GetFileName(path).Split('.')[0],
            CultureInfo.InvariantCulture);

    private string StatePath(long sequence, string state)
        => Path.Combine(_directory,
            sequence.ToString("D20", CultureInfo.InvariantCulture)
            + "." + state + ".json");

    private long[] Sequences(string state)
        => Directory.EnumerateFiles(_directory, $"*.{state}.json")
            .Select(ParseSequence)
            .OrderBy(sequence => sequence)
            .ToArray();

    public IReadOnlyList<long> PendingSequences()
    {
        lock (_sync)
        {
            ObjectDisposedException.ThrowIf(_disposed, this);
            return Sequences("pending");
        }
    }

    public IReadOnlyList<long> InFlightSequences()
    {
        lock (_sync)
        {
            ObjectDisposedException.ThrowIf(_disposed, this);
            return Sequences("inflight");
        }
    }

    private string SuspensionPath =>
        Path.Combine(_directory, ".paused");

    public bool IsSuspended
    {
        get
        {
            lock (_sync)
            {
                ObjectDisposedException.ThrowIf(_disposed, this);
                return File.Exists(SuspensionPath);
            }
        }
    }

    public void Suspend()
    {
        lock (_sync)
        {
            ObjectDisposedException.ThrowIf(_disposed, this);
            using var stream = new FileStream(
                SuspensionPath, FileMode.OpenOrCreate,
                FileAccess.Write, FileShare.None);
            stream.Flush(flushToDisk: true);
        }
    }

    public void Resume()
    {
        lock (_sync)
        {
            ObjectDisposedException.ThrowIf(_disposed, this);

            if (Sequences("inflight").Length > 0)
                throw new InvalidOperationException(
                    "Resolve the in-flight command before resuming.");

            File.Delete(SuspensionPath);
        }
    }

    public long Enqueue(BackchannelCommand command)
    {
        ArgumentNullException.ThrowIfNull(command);

        lock (_sync)
        {
            ObjectDisposedException.ThrowIf(_disposed, this);

            var sequence = checked(_lastSequence + 1);

            var stored = new StoredCommand(
                command,
                command.Attachments.Select(a =>
                    new StoredAttachment(
                        a.DisplayName,
                        a.FilePath,
                        a.RawBytes,
                        a.MimeType,
                        a.IsImage)).ToArray());

            var temporary = Path.Combine(
                _directory,
                Guid.NewGuid().ToString("N") + ".tmp");

            using (var stream = new FileStream(
                temporary, FileMode.CreateNew,
                FileAccess.Write, FileShare.None))
            {
                JsonSerializer.Serialize(stream, stored);
                stream.Flush(flushToDisk: true);
            }

            // Publish only after the complete record is written.
            File.Move(temporary, StatePath(sequence, "pending"));

            _lastSequence = sequence;
            return sequence;
        }
    }

    public DurableBackchannelItem? ClaimNext()
    {
        lock (_sync)
        {
            ObjectDisposedException.ThrowIf(_disposed, this);

            if (Sequences("inflight").Length > 0)
                throw new InvalidOperationException(
                    "An in-flight command requires resolution.");

            if (File.Exists(SuspensionPath))
                return null;

            var pending = Sequences("pending");

            if (pending.Length == 0)
                return null;

            var sequence = pending[0];
            var source = StatePath(sequence, "pending");

            StoredCommand stored;

            using (var stream = File.OpenRead(source))
            {
                stored = JsonSerializer
                    .Deserialize<StoredCommand>(stream)
                    ?? throw new InvalidDataException(
                        "Unreadable command record.");
            }

            stored.Command.Attachments = stored.Attachments
                .Select(a => new AttachmentItem
                {
                    DisplayName = a.DisplayName,
                    FilePath = a.FilePath,
                    RawBytes = a.RawBytes,
                    MimeType = a.MimeType,
                    IsImage = a.IsImage
                }).ToList();

            File.Move(source, StatePath(sequence, "inflight"));

            return new DurableBackchannelItem(
                sequence, stored.Command);
        }
    }

    public void Complete(long sequence)
    {
        lock (_sync)
        {
            ObjectDisposedException.ThrowIf(_disposed, this);

            File.Move(
                StatePath(sequence, "inflight"),
                StatePath(sequence, "completed"));
        }
    }

    public void ResolveInFlight(long sequence)
    {
        lock (_sync)
        {
            ObjectDisposedException.ThrowIf(_disposed, this);

            if (!File.Exists(SuspensionPath))
                throw new InvalidOperationException(
                    "Suspend the inbox before resolving interrupted work.");

            // Preserve the record; do not claim successful execution.
            File.Move(
                StatePath(sequence, "inflight"),
                StatePath(sequence, "resolved"));
        }
    }

    public void Dispose()
    {
        lock (_sync)
        {
            if (_disposed)
                return;

            _disposed = true;
            _lease.Dispose();
        }
    }
}
