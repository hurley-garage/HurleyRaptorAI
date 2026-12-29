using System.IO;
using System.Collections.Concurrent;
using Dashboard.Engines;
using Dashboard.Models.Backchannel;

void Check(bool condition, string name)
{
    if (!condition)
        throw new Exception("FAIL: " + name);

    Console.WriteLine("PASS: " + name);
}

async Task WaitUntil(Func<bool> condition)
{
    var deadline = DateTime.UtcNow.AddSeconds(5);

    while (!condition())
    {
        if (DateTime.UtcNow >= deadline)
            throw new TimeoutException("Test condition not reached.");

        await Task.Delay(10);
    }
}

var root = args[0];

if (!Path.IsPathFullyQualified(root) ||
    !Path.GetFullPath(root).StartsWith(
        Path.GetFullPath(Path.GetTempPath()),
        StringComparison.OrdinalIgnoreCase))
    throw new InvalidOperationException("Unsafe test storage.");

Console.WriteLine("Verified temporary storage: " + root);
var directory = Path.Combine(root, "AgentA");
var calls = new ConcurrentQueue<string>();

var started = new TaskCompletionSource(
    TaskCreationOptions.RunContinuationsAsynchronously);

var release = new TaskCompletionSource(
    TaskCreationOptions.RunContinuationsAsynchronously);

BackchannelCommand Command(string id) => new()
{
    Command = "chat_request",
    MessageId = id
};

using (var consumer = new DurableBackchannelConsumer(
    directory, async command =>
    {
        calls.Enqueue(command.MessageId);
        started.TrySetResult();
        await release.Task;
    }))
{
    consumer.Enqueue(Command("first"));

    await started.Task.WaitAsync(TimeSpan.FromSeconds(5));

    Check(calls.SequenceEqual(new[] { "first" }),
          "First operation reached handler");

    consumer.Suspend();
    consumer.Enqueue(Command("second"));
    consumer.Enqueue(Command("third"));

    Check(consumer.IsSuspended &&
          consumer.PendingSequences().SequenceEqual(new long[] { 2, 3 }),
          "Suspended consumer accepts new commands");

    release.TrySetResult();

    await WaitUntil(() => consumer.InFlightSequences().Count == 0);

    Check(calls.Count == 1 && consumer.IsSuspended,
          "Current operation finishes but subsequent work stays held");

    consumer.Dispose();
    await consumer.Completion.WaitAsync(TimeSpan.FromSeconds(5));
}

using (var restarted = new DurableBackchannelConsumer(
    directory, command =>
    {
        calls.Enqueue(command.MessageId);
        return Task.CompletedTask;
    }))
{
    Check(restarted.IsSuspended &&
          restarted.PendingSequences().SequenceEqual(new long[] { 2, 3 }),
          "Restart preserves suspended commands");

    restarted.Enqueue(Command("fourth"));

    restarted.Resume();

    await WaitUntil(() =>
        restarted.PendingSequences().Count == 0 &&
        restarted.InFlightSequences().Count == 0 &&
        calls.Count == 4);

    Check(calls.SequenceEqual(new[]
          { "first", "second", "third", "fourth" }),
          "Explicit resume drains FIFO without duplicate execution");

    restarted.Dispose();
    await restarted.Completion.WaitAsync(TimeSpan.FromSeconds(5));
}

var failedDirectory = Path.Combine(root, "AgentB");

var faultReported = new TaskCompletionSource(
    TaskCreationOptions.RunContinuationsAsynchronously);

var failedCalls = 0;

using (var failed = new DurableBackchannelConsumer(
    failedDirectory,
    command =>
    {
        Interlocked.Increment(ref failedCalls);
        throw new InvalidOperationException("Simulated operation failure");
    },
    message => faultReported.TrySetResult()))
{
    failed.Enqueue(Command("uncertain"));

    await faultReported.Task.WaitAsync(TimeSpan.FromSeconds(5));

    failed.Enqueue(Command("preserve"));

    Check(failed.IsSuspended && failed.LastError != null,
          "Handler failure latches suspension");

    Check(failed.InFlightSequences().SequenceEqual(new long[] { 1 }),
          "Failed operation remains unresolved");

    Check(failed.PendingSequences().SequenceEqual(new long[] { 2 }) &&
          failedCalls == 1,
          "Failure preserves later work without automatic retry");

    failed.Dispose();
    await failed.Completion.WaitAsync(TimeSpan.FromSeconds(5));
}

using (var restarted = new DurableBackchannelConsumer(
    failedDirectory,
    command => throw new Exception("Unexpected execution")))
{
    Check(restarted.IsSuspended &&
          restarted.InFlightSequences().SequenceEqual(new long[] { 1 }) &&
          restarted.PendingSequences().SequenceEqual(new long[] { 2 }),
          "Failure and pending work survive reopening");

    var rejected = false;
    try
    {
        restarted.Resume();
    }
    catch (InvalidOperationException)
    {
        rejected = true;
    }

    Check(rejected && restarted.IsSuspended,
          "Cannot resume before resolving uncertain operation");

    restarted.Dispose();
    await restarted.Completion.WaitAsync(TimeSpan.FromSeconds(5));
}

Console.WriteLine("All ten consumer checks passed.");
var stopDirectory = Path.Combine(root, "HardStopAgent");

var stopStarted = new TaskCompletionSource(
    TaskCreationOptions.RunContinuationsAsynchronously);

var stopRelease = new TaskCompletionSource(
    TaskCreationOptions.RunContinuationsAsynchronously);

var stopCalls = new ConcurrentQueue<string>();

using (var consumer = new DurableBackchannelConsumer(
    stopDirectory, async command =>
    {
        stopCalls.Enqueue(command.MessageId);
        stopStarted.TrySetResult();

        // Simulate a handler that returns normally after cancellation.
        await stopRelease.Task;
    }))
{
    consumer.Enqueue(Command("interrupted"));

    await stopStarted.Task.WaitAsync(TimeSpan.FromSeconds(5));

    consumer.RequestHardStop();

    Check(consumer.IsSuspended && consumer.LastError != null,
          "Hard stop latches active consumer");

    consumer.Enqueue(Command("pending"));

    Check(consumer.PendingSequences().SequenceEqual(new long[] { 2 }),
          "Incoming work preserved during hard stop");

    var rejected = false;

    try
    {
        consumer.ResolveInFlight(1);
    }
    catch (InvalidOperationException)
    {
        rejected = true;
    }

    Check(rejected,
          "Cannot resolve while interrupted handler remains active");

    // Simulated provider returns normally after the stop request.
    stopRelease.TrySetResult();

    consumer.Dispose();

    await consumer.Completion.WaitAsync(TimeSpan.FromSeconds(5));

    Check(stopCalls.Count == 1,
          "No subsequent handler executed");
}

using (var restarted = new DurableBackchannelConsumer(
    stopDirectory, command =>
    {
        stopCalls.Enqueue(command.MessageId);
        return Task.CompletedTask;
    }))
{
    Check(restarted.IsSuspended &&
          restarted.InFlightSequences().SequenceEqual(new long[] { 1 }),
          "Normal handler return after hard stop remains unresolved");

    Check(!Directory.EnumerateFiles(
          stopDirectory, "*.completed.json").Any(),
          "Interrupted operation not classified as completed");

    // Simulate the human inspecting and repairing the interrupted work.
    restarted.ResolveInFlight(1);

    Check(restarted.IsSuspended &&
          restarted.InFlightSequences().Count == 0,
          "Resolution does not automatically resume");

    Check(Directory.EnumerateFiles(
          stopDirectory, "*.resolved.json").Count() == 1,
          "Original interrupted record preserved");

    restarted.Resume();

    await WaitUntil(() =>
        restarted.PendingSequences().Count == 0 &&
        restarted.InFlightSequences().Count == 0 &&
        stopCalls.Count == 2);

    Check(stopCalls.SequenceEqual(new[] { "interrupted", "pending" }),
          "Explicit recovery continues without replaying interrupted work");

    restarted.RequestHardStop();
    restarted.Enqueue(Command("held-while-idle"));

    Check(restarted.IsSuspended &&
          restarted.PendingSequences().SequenceEqual(new long[] { 3 }) &&
          restarted.InFlightSequences().Count == 0,
          "Idle hard stop prevents new execution");

    restarted.Dispose();
    await restarted.Completion.WaitAsync(TimeSpan.FromSeconds(5));
}

Console.WriteLine("All ten hard-stop checks passed.");
Console.WriteLine("No external AI calls.");


