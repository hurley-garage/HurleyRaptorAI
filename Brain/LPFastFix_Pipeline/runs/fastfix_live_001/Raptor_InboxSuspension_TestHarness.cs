using System.IO;
using System.Text.Json;
using Dashboard.Engines;
using Dashboard.Models;
using Dashboard.Models.Backchannel;

void Check(bool passed, string name)
{
    if (!passed)
        throw new Exception("FAIL: " + name);

    Console.WriteLine("PASS: " + name);
}

void Expect<T>(Action action, string name) where T : Exception
{
    try
    {
        action();
    }
    catch (T)
    {
        Check(true, name);
        return;
    }

    Check(false, name);
}

var phase = args[0];
var root = args[1];
var directory = Path.Combine(root, "AgentA");

BackchannelCommand Command(string message) => new()
{
    MessageId = "shared-message-id",
    CorrelationId = "test-correlation",
    Command = "chat_request",
    From = "TestAgent",
    RouteTo = "TestDestination",
    Payload = JsonSerializer.SerializeToElement(new { message }),
    Attachments = new()
    {
        new AttachmentItem
        {
            DisplayName = "document.md",
            FilePath = Path.Combine(root, "document.md"),
            MimeType = "text/markdown"
        },
        new AttachmentItem
        {
            DisplayName = "clipboard.png",
            IsImage = true,
            MimeType = "image/png",
            RawBytes = new byte[] { 1, 2, 3, 4 }
        }
    }
};

using var inbox = new DurableBackchannelInbox(directory);

if (phase == "seed")
{
    File.WriteAllText(
        Path.Combine(root, "document.md"), "Disposable attachment");

    Check(inbox.Enqueue(Command("first")) == 1 &&
          inbox.Enqueue(Command("second")) == 2 &&
          inbox.Enqueue(Command("third")) == 3,
          "Persistent sequence assignment");

    Check(inbox.PendingSequences().SequenceEqual(
          new long[] { 1, 2, 3 }),
          "FIFO and repeated message IDs preserved");

    Expect<IOException>(() =>
    {
        using var other = new DurableBackchannelInbox(directory);
    }, "Exclusive inbox ownership");

    Check(inbox.InFlightSequences().Count == 0,
          "New commands remain pending");

    return;
}

if (phase == "claim")
{
    Check(inbox.PendingSequences().SequenceEqual(
          new long[] { 1, 2, 3 }),
          "Pending commands survive process restart");

    var first = inbox.ClaimNext()!;

    Check(first.Sequence == 1 &&
          first.Command.Payload!.Value
              .GetProperty("message").GetString() == "first",
          "Oldest command claimed first");

    Check(first.Command.MessageId == "shared-message-id" &&
          first.Command.CorrelationId == "test-correlation" &&
          first.Command.From == "TestAgent" &&
          first.Command.RouteTo?.ToString() == "TestDestination",
          "Command identity and routing preserved");

    Check(first.Command.Attachments.Count == 2 &&
          first.Command.Attachments[0].FilePath ==
              Path.Combine(root, "document.md"),
          "File attachment reference preserved");

    var image = first.Command.Attachments[1];

    Check(image.IsImage &&
          image.MimeType == "image/png" &&
          image.RawBytes!.SequenceEqual(new byte[] { 1, 2, 3, 4 }),
          "Clipboard attachment bytes preserved");

    inbox.Complete(first.Sequence);

    Check(inbox.InFlightSequences().Count == 0 &&
          inbox.PendingSequences().SequenceEqual(new long[] { 2, 3 }),
          "Completion preserves remaining work");

    Check(inbox.ClaimNext()!.Sequence == 2,
          "Second command moved to in-flight");

    Console.WriteLine("Leaving command 2 unresolved.");
    return;
}

if (phase == "recover")
{
    Check(inbox.InFlightSequences().SequenceEqual(new long[] { 2 }),
          "Unresolved in-flight command survives restart");

    Check(inbox.PendingSequences().SequenceEqual(new long[] { 3 }),
          "Untouched pending work preserved");

    Expect<InvalidOperationException>(() => inbox.ClaimNext(),
          "Unresolved operation prevents further execution");

    Check(inbox.Enqueue(Command("fourth")) == 4,
          "Incoming commands accepted during recovery hold");

    // Simulated human-confirmed completion, not automatic replay.
    inbox.Complete(2);

    Check(inbox.ClaimNext()!.Sequence == 3,
          "Original pending order preserved after resolution");

    inbox.Complete(3);

    Check(inbox.ClaimNext()!.Sequence == 4,
          "Newly received work follows existing work");

    inbox.Complete(4);

    Check(inbox.ClaimNext() == null &&
          inbox.InFlightSequences().Count == 0,
          "Inbox drained cleanly");

    using var parallel = new DurableBackchannelInbox(
        Path.Combine(root, "AgentB"));

    Parallel.For(0, 16, n => parallel.Enqueue(Command(n.ToString())));

    Check(parallel.PendingSequences().SequenceEqual(
          Enumerable.Range(1, 16).Select(n => (long)n)),
          "Concurrent producers preserve all sixteen commands");

    Console.WriteLine("All nineteen inbox checks passed.");
    Console.WriteLine("No external AI calls.");
    return;
}

if (phase == "suspend")
{
    inbox.Enqueue(Command("first"));
    inbox.Enqueue(Command("second"));

    Check(inbox.ClaimNext()!.Sequence == 1,
          "Current operation started");

    inbox.Suspend();

    Check(inbox.IsSuspended,
          "Time-out latched");

    Expect<InvalidOperationException>(() => inbox.Resume(),
          "Cannot resume unresolved in-flight operation");

    inbox.Complete(1);

    Check(inbox.IsSuspended && inbox.ClaimNext() == null,
          "Current operation completed without clearing suspension");

    Check(inbox.Enqueue(Command("third")) == 3,
          "Incoming command accepted while suspended");

    inbox.Suspend();

    Check(inbox.PendingSequences().SequenceEqual(new long[] { 2, 3 }),
          "Repeated suspension preserves pending work");

    return;
}

if (phase == "resume")
{
    Check(inbox.IsSuspended,
          "Suspension survives process restart");

    Check(inbox.ClaimNext() == null,
          "Restart does not resume execution");

    Check(inbox.PendingSequences().SequenceEqual(new long[] { 2, 3 }),
          "Pending FIFO survives suspension and restart");

    Check(inbox.Enqueue(Command("fourth")) == 4,
          "Incoming work remains accepted after restart");

    inbox.Resume();

    Check(!inbox.IsSuspended,
          "Explicit recovery clears suspension");

    foreach (var sequence in new long[] { 2, 3, 4 })
    {
        Check(inbox.ClaimNext()!.Sequence == sequence,
              $"Recovered command {sequence} in correct order");

        inbox.Complete(sequence);
    }

    Check(inbox.ClaimNext() == null,
          "All held work accounted for");

    Console.WriteLine("All fifteen suspension checks passed.");
    return;
}

throw new ArgumentException("Unknown test phase.");


