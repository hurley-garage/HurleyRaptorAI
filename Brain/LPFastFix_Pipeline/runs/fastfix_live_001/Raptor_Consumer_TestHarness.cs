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
Console.WriteLine("No external AI calls.");
