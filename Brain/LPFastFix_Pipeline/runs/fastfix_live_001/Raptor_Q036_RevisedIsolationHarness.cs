using System.IO;
using System.Reflection;
using System.Text.Json;
using Dashboard.Engines;
using Dashboard.Models;
using Dashboard.Models.Backchannel;
using Dashboard.Models.Settings;
using Dashboard.Services.AIServices;
using Dashboard.ViewModels;

static void Check(bool condition, string test)
{
    if (!condition) throw new Exception("FAIL: " + test);
    Console.WriteLine("PASS: " + test);
}

var root = Path.Combine(AppContext.BaseDirectory, "DisposableRoot_PostReview");
Directory.CreateDirectory(root);
File.WriteAllText(
    Path.Combine(AppContext.BaseDirectory, "appsettings.json"),
    JsonSerializer.Serialize(new { RootPath = root }));

if (!Path.GetFullPath(AgentEngine.GetRootDirectory())
    .Equals(Path.GetFullPath(root), StringComparison.OrdinalIgnoreCase))
    throw new Exception("Disposable root not established.");

var human = Path.Combine(root, "human.md");
var machine = Path.Combine(root, "machine.md");

File.WriteAllText(human, "Human-only attachment.");
File.WriteAllText(machine, "Machine-only attachment.");

var settings = new AgentSettings
{
    ActiveAIServiceProvider = "ChatGPT",
    IsPaused = true
};

settings.ChatGPT.ApiKey = "";

using var engine = new AgentEngine("Q036_Disposable", settings);
var fake = new FakeService();

engine.Service?.Dispose();
typeof(AgentEngine).GetField("_service",
    BindingFlags.Instance | BindingFlags.NonPublic)!
    .SetValue(engine, fake);

using var vm = new AgentViewModel(engine);

var core = typeof(AgentViewModel).GetMethod("SendMessageCoreAsync",
    BindingFlags.Instance | BindingFlags.NonPublic)!;

Task ProtocolSend(string text, bool wait, IReadOnlyList<AttachmentItem> files)
    => (Task)core.Invoke(vm, new object[] { text, wait, files })!;

var handler = new AgentBackchannelCommandHandler(
    engine, () => "Q036_Disposable", () => root,
    null, (_, _) => Task.CompletedTask, ProtocolSend);

BackchannelCommand FileCommand(string path) => new()
{
    Command = "chat_request",
    Payload = JsonSerializer.SerializeToElement(new
    {
        attachments = new[] { new { path }, new { path } }
    })
};

vm.AddAttachment(AttachmentItem.FromFile(human));

await handler.ExecuteCommandAsync(FileCommand("machine.md"));

Console.WriteLine($"Expected file: {Path.GetFullPath(machine)}");
foreach (var call in fake.Calls)
    Console.WriteLine($"Actual text: '{call.Text}', files: {string.Join(", ", call.Files)}");
Check(fake.Calls.Count == 1 &&
      fake.Calls[0].Text == "" &&
      fake.Calls[0].Files.SequenceEqual(new[] { Path.GetFullPath(machine) }, StringComparer.OrdinalIgnoreCase),
      "Machine attachment-only delivery and deduplication");

Check(vm.PendingAttachments.Count == 1 &&
      vm.PendingAttachments[0].FilePath == human,
      "Machine send preserves human pending attachment");

await vm.SendMessageAsync("");

Check(fake.Calls.Count == 2 &&
      fake.Calls[1].Files.SequenceEqual(new[] { Path.GetFullPath(human) }, StringComparer.OrdinalIgnoreCase) &&
      vm.PendingAttachments.Count == 0,
      "Human attachment-only send consumes only human files");

await handler.ExecuteCommandAsync(FileCommand("missing.md"));

Check(fake.Calls.Count == 2,
      "Missing attachment does not trigger empty provider turn");

await handler.ExecuteCommandAsync(new BackchannelCommand
{
    Command = "load_artifact",
    Payload = JsonSerializer.SerializeToElement(new
    {
        paths = new[] { "machine.md" }
    })
});

Check(fake.Calls.Count == 3 &&
      fake.Calls[2].Files.SequenceEqual(new[] { Path.GetFullPath(machine) }, StringComparer.OrdinalIgnoreCase),
      "Repository artifact delivery preserved");

settings.Agent.CurrentArtifact = "machine.md";

await handler.ExecuteCommandAsync(new BackchannelCommand
{
    Command = "load_current_artifact"
});

Check(fake.Calls.Count == 4 &&
      fake.Calls[3].Files.SequenceEqual(new[] { Path.GetFullPath(machine) }, StringComparer.OrdinalIgnoreCase),
      "Startup artifact delivery preserved");

var pending = new TaskCompletionSource<string>();
fake.Next = pending;

var active = vm.SendMessageAsync("Human turn in progress");
vm.AddAttachment(AttachmentItem.FromFile(human));

var waitingMachine = handler.ExecuteCommandAsync(FileCommand("machine.md"));

await Task.Delay(100);

var waited = !waitingMachine.IsCompleted && fake.Calls.Count == 5;

pending.TrySetResult("Acknowledged.");

await active;
await waitingMachine.WaitAsync(TimeSpan.FromSeconds(10));

Check(waited && fake.Calls.Count == 6 &&
      fake.Calls[5].Files.SequenceEqual(
          new[] { Path.GetFullPath(machine) }, StringComparer.OrdinalIgnoreCase) &&
      vm.PendingAttachments.Count == 1 &&
      vm.PendingAttachments[0].FilePath == human,
      "Busy machine turn waits and preserves human attachments");

var legacy = BackchannelCommand.Parse("[BOARD]: \"" + machine + "\"");
Check(legacy.Count == 1 &&
      legacy[0].Attachments.Count > 0,
      "Legacy BOARD attachment recognized");

await handler.ExecuteCommandAsync(legacy[0]);

Check(fake.Calls.Count == 7 &&
      fake.Calls[6].Files.SequenceEqual(
          new[] { Path.GetFullPath(machine) }, StringComparer.OrdinalIgnoreCase),
      "Legacy attachment-only delivery without duplicates");

var rail = new Dashboard.Engines.Rails.NonEmptyPayloadRail();

Dashboard.Engines.Rails.RailContext Context(string command, string? payload, int count)
    => new("disposable", "Q036",
        Dashboard.Engines.Rails.RailHook.BeforeCommand,
        command, payload, new Dictionary<string, string>(), count);

Check(rail.Evaluate(Context("chat_request", null, 1)).Passed,
      "Rail accepts attachment-only chat request");

Check(!rail.Evaluate(Context("chat_request", null, 0)).Passed,
      "Rail still observes empty chat request");

Check(!rail.Evaluate(Context("replace_file", null, 1)).Passed,
      "Attachments do not bypass unrelated payload rail");

Check(rail.Evaluate(Context("boot_identity", null, 0)).Passed,
      "Optional boot payload behavior preserved");

var protocol = (AgentResponseProtocolHandler)
    typeof(AgentViewModel).GetField("_protocolHandler",
        BindingFlags.Instance | BindingFlags.NonPublic)!
        .GetValue(vm)!;

Check(vm.PendingAttachments.Count == 1 &&
      !vm.IsBusy,
      "Dormant callback test preconditions established");

var callsBefore = fake.Calls.Count;

await protocol.ProcessResponseAsync(
    "[COMMAND]" +
    JsonSerializer.Serialize(new
    {
        command = "chat_request",
        payload = new { message = "Disposable callback probe" }
    }) +
    "[/COMMAND]",
    waitForFollowUp: true);

Check(fake.Calls.Count == callsBefore &&
      vm.PendingAttachments.Count == 1 &&
      vm.PendingAttachments[0].FilePath == human,
      "Dormant machine callback cannot consume human attachments");

Console.WriteLine("All fifteen isolation and rail checks passed. No external AI calls.");

sealed class FakeService : IAIService
{
    public string ProviderName => "DisposableFake";
    public List<(string Text, string[] Files)> Calls { get; } = new();
    public TaskCompletionSource<string>? Next { get; set; }

    public Task<string> SendMessageAsync(
        string userMessage, IEnumerable<AttachmentItem>? attachments = null,
        CancellationToken cancellationToken = default,
        IProgress<string>? status = null)
    {
        Calls.Add((userMessage,
            attachments?.Select(a => Path.GetFullPath(a.FilePath!)).ToArray()
            ?? Array.Empty<string>()));

        var pending = Next;
        Next = null;
        return pending?.Task ?? Task.FromResult("Acknowledged.");
    }

    public Task<List<string>> GetAvailableModelsAsync()
        => Task.FromResult(new List<string>());

    public void ClearHistory() { }
    public void Dispose() { }
}




