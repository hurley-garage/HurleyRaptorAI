using System.IO;
using System.Reflection;
using System.Text.Json;
using System.Windows;
using Dashboard.Engines;
using Dashboard.Models;
using Dashboard.Models.Backchannel;
using Dashboard.Models.Settings;
using Dashboard.Services;
using Dashboard.Services.AIServices;
using Dashboard.ViewModels;

static class Program
{
    [STAThread]
    static int Main()
    {
        var app = new Application
        {
            ShutdownMode = ShutdownMode.OnExplicitShutdown
        };

        app.Startup += async (_, _) =>
        {
            try
            {
                await RunTests();
                app.Shutdown(0);
            }
            catch (Exception ex)
            {
                Console.WriteLine(ex);
                app.Shutdown(1);
            }
        };

        return app.Run();
    }

    static void Check(bool condition, string name)
    {
        if (!condition)
            throw new Exception("FAIL: " + name);

        Console.WriteLine("PASS: " + name);
    }

    static async Task WaitUntil(Func<bool> condition)
    {
        var deadline = DateTime.UtcNow.AddSeconds(10);

        while (!condition())
        {
            if (DateTime.UtcNow >= deadline)
                throw new TimeoutException("Test condition not reached.");

            await Task.Delay(10);
        }
    }

    static BackchannelCommand Chat(string message) => new()
    {
        Command = "chat_request",
        Payload = JsonSerializer.SerializeToElement(new { message })
    };

    static (AgentViewModel Vm, FakeService Fake) CreateAgent(string name)
    {
        var settings = new AgentSettings
        {
            ActiveAIServiceProvider = "ChatGPT",
            IsPaused = true
        };

        settings.ChatGPT.ApiKey = "";

        var engine = new AgentEngine(name, settings);
        var fake = new FakeService();

        engine.Service?.Dispose();

        typeof(AgentEngine).GetField("_service",
            BindingFlags.Instance | BindingFlags.NonPublic)!
            .SetValue(engine, fake);

        return (new AgentViewModel(engine), fake);
    }

    static bool Drained(AgentViewModel vm) =>
        vm.RaptorInterventionPending().Count == 0 &&
        vm.RaptorInterventionInFlight().Count == 0 &&
        !vm.IsBusy;

    static async Task DisposeAgent(AgentViewModel vm)
    {
        var queue = (AgentBackchannelQueue)
            typeof(AgentViewModel).GetField("_backchannelQueue",
                BindingFlags.Instance | BindingFlags.NonPublic)!
                .GetValue(vm)!;

        var completion = queue.Completion;

        vm.Dispose();

        await completion.WaitAsync(TimeSpan.FromSeconds(10));
    }

    static async Task RunTests()
    {
        var root = Path.Combine(AppContext.BaseDirectory, "DisposableRoot");

        Directory.CreateDirectory(root);

        File.WriteAllText(
            Path.Combine(AppContext.BaseDirectory, "appsettings.json"),
            JsonSerializer.Serialize(new { RootPath = root }));

        Check(Path.GetFullPath(AgentEngine.GetRootDirectory())
            .Equals(Path.GetFullPath(root),
                StringComparison.OrdinalIgnoreCase),
            "Disposable application root established");

        var runtime = Path.Combine(root, "RuntimeState");
        Directory.CreateDirectory(runtime);

        var protectedFile = Path.Combine(runtime, "probe.txt");
        File.WriteAllText(protectedFile, "Preserve this record");

        var denied = false;

        try
        {
            LibrarianService.AppendArtifact(
                root, "RuntimeState/probe.txt", "Unexpected mutation");
        }
        catch (InvalidOperationException)
        {
            denied = true;
        }

        Check(denied &&
            File.ReadAllText(protectedFile) == "Preserve this record",
            "RuntimeState mutation rejected");

        var (vm, fake) = CreateAgent("IntegrationAgent");

        try
        {
            vm.PauseRaptorIntervention();

            vm.EnqueueExternalCommand(Chat("first"));
            vm.EnqueueExternalCommand(Chat("second"));

            Check(vm.IsRaptorInterventionSuspended &&
                vm.RaptorInterventionPending().Count == 2 &&
                fake.Calls.Count == 0,
                "Application inbox accepts work during suspension");

            Check(vm.RaptorInterventionButtonLabel == "Held - Recover",
                "Recovery button reflects suspension");

            await vm.SendMessageAsync("Human inspection");

            Check(fake.Calls.SequenceEqual(new[] { "Human inspection" }) &&
                vm.IsRaptorInterventionSuspended &&
                vm.RaptorInterventionPending().Count == 2,
                "Human conversation does not resume machine execution");

            vm.ResumeRaptorIntervention();

            await WaitUntil(() => Drained(vm) && fake.Calls.Count == 3);

            Check(fake.Calls.SequenceEqual(new[]
                { "Human inspection", "first", "second" }),
                "Explicit application recovery drains FIFO");

            vm.EnqueueExternalCommand(new BackchannelCommand
            {
                Command = "load_artifact",
                Payload = JsonSerializer.SerializeToElement(new
                {
                    paths = new[] { "RuntimeState/probe.txt" }
                })
            });

            await WaitUntil(() => Drained(vm) && fake.Calls.Count == 4);

            Check(fake.Calls.Last().Contains("path_denied") &&
                fake.LastAttachmentCount == 0,
                "RuntimeState retrieval rejected without delivering file");

            fake.Next = new TaskCompletionSource<string>(
                TaskCreationOptions.RunContinuationsAsynchronously);

            vm.EnqueueExternalCommand(Chat("interrupt me"));

            await WaitUntil(() =>
                vm.IsBusy && fake.Calls.Contains("interrupt me"));

            vm.Stop();

            vm.EnqueueExternalCommand(Chat("preserved after stop"));

            await WaitUntil(() => !vm.IsBusy && fake.Cancelled);

            Check(vm.IsRaptorInterventionSuspended &&
                fake.Cancelled &&
                vm.RaptorInterventionPending().Count == 1,
                "Human hard stop cancels provider and preserves pending work");

            Check(vm.RaptorInterventionInFlight().Count == 1,
                "Interrupted operation remains unresolved");

            denied = false;

            try
            {
                vm.ResumeRaptorIntervention();
            }
            catch (InvalidOperationException)
            {
                denied = true;
            }

            Check(denied && vm.IsRaptorInterventionSuspended,
                "Unresolved operation prevents resume");

            var sequence = vm.RaptorInterventionInFlight().Single();

            await WaitUntil(() =>
            {
                try
                {
                    vm.ResolveRaptorInterventionCommand(sequence);
                    return true;
                }
                catch (InvalidOperationException)
                {
                    return false;
                }
            });

            Check(vm.IsRaptorInterventionSuspended &&
                vm.RaptorInterventionInFlight().Count == 0,
                "Human resolution does not automatically resume");

            vm.ResumeRaptorIntervention();

            await WaitUntil(() => Drained(vm) &&
                fake.Calls.Contains("preserved after stop"));

            Check(fake.Calls.Count(c => c == "interrupt me") == 1 &&
                fake.Calls.Last() == "preserved after stop",
                "Recovery continues without replaying interrupted command");
        }
        finally
        {
            await DisposeAgent(vm);
        }

        var (automatic, automaticFake) = CreateAgent("AutomaticAgent");

        try
        {
            for (var n = 1; n <= 13; n++)
                automatic.EnqueueExternalCommand(Chat($"turn-{n}"));

            await WaitUntil(() => automatic.IsRaptorInterventionSuspended &&
                !automatic.IsBusy);

            Check(automaticFake.Calls.Count == 11 &&
                automatic.IsRaptorInterventionSuspended,
                "Automatic intervention blocks twelfth machine request");

            Check(automatic.RaptorInterventionInFlight().Count == 1 &&
                automatic.RaptorInterventionPending().Count == 1,
                "Automatic intervention preserves blocked and pending commands");

            await automatic.SendMessageAsync("Human recovery inquiry");

            Check(automaticFake.Calls.Count == 12 &&
                automatic.IsRaptorInterventionSuspended,
                "Automatic intervention preserves human access");
        }
        finally
        {
            await DisposeAgent(automatic);
        }

        var (faulted, faultFake) = CreateAgent("FaultAgent");

        try
        {
            faultFake.FailNext = true;

            faulted.EnqueueExternalCommand(Chat("provider failure"));

            await WaitUntil(() =>
                faultFake.Calls.Count == 1 &&
                !faulted.IsBusy &&
                (faulted.IsRaptorInterventionSuspended || Drained(faulted)));

            Check(faulted.IsRaptorInterventionSuspended &&
                faulted.RaptorInterventionInFlight().Count == 1,
                "Provider failure remains unresolved instead of completed");
        }
        finally
        {
            await DisposeAgent(faulted);
        }

        Console.WriteLine("All sixteen integrated checks passed.");

        var (busy, busyFake) = CreateAgent("BusyAgent");

        try
        {
            var release = new TaskCompletionSource<string>(
                TaskCreationOptions.RunContinuationsAsynchronously);

            busyFake.Next = release;

            var humanTurn = busy.SendMessageAsync("Human conversation");

            await WaitUntil(() => busy.IsBusy && busyFake.Calls.Count == 1);

            var humanFile = Path.Combine(root, "human.txt");

            File.WriteAllText(humanFile, "Human attachment");

            busy.AddAttachment(AttachmentItem.FromFile(humanFile));

            busy.EnqueueExternalCommand(Chat("waiting handoff"));

            await WaitUntil(() => busy.RaptorInterventionInFlight().Count == 1);

            await Task.Delay(200);

            Check(!busy.IsRaptorInterventionSuspended &&
                busyFake.Calls.Count == 1 &&
                busy.RaptorInterventionInFlight().Count == 1,
                "Busy agent waits without failing or calling provider");

            release.TrySetResult("Acknowledged.");

            await humanTurn;

            await WaitUntil(() => Drained(busy) &&
                busyFake.Calls.Count == 2);

            Check(busyFake.Calls.SequenceEqual(new[]
                { "Human conversation", "waiting handoff" }),
                "Waiting machine command delivered exactly once");

            Check(busy.PendingAttachments.Count == 1 &&
                busy.PendingAttachments[0].FilePath == humanFile &&
                busyFake.LastAttachmentCount == 0,
                "Waiting machine turn preserves human attachment");

            await busy.SendMessageAsync("");

            Check(busy.PendingAttachments.Count == 0 &&
                busyFake.LastAttachmentCount == 1,
                "Subsequent human send consumes its own attachment");

            busyFake.Next = new TaskCompletionSource<string>(
                TaskCreationOptions.RunContinuationsAsynchronously);

            var active = busy.SendMessageAsync("Interrupt human conversation");

            await WaitUntil(() => busy.IsBusy);

            busy.EnqueueExternalCommand(Chat("interrupted waiting handoff"));

            await WaitUntil(() => busy.RaptorInterventionInFlight().Count == 1);

            busy.Stop();

            await active;

            Check(busy.IsRaptorInterventionSuspended &&
                busyFake.Cancelled &&
                !busyFake.Calls.Contains("interrupted waiting handoff"),
                "Hard stop prevents waiting machine provider delivery");

            Check(busy.RaptorInterventionInFlight().Count == 1,
                "Interrupted waiting command remains accounted for");
        }
        finally
        {
            await DisposeAgent(busy);
        }

        var (ack, ackFake) = CreateAgent("AcknowledgmentAgent");

        var brain = Path.Combine(root, "Brain");

        Directory.CreateDirectory(brain);

        var target = Path.Combine(brain, "replacement.txt");

        File.WriteAllText(target, "BEFORE");

        try
        {
            ackFake.FailNext = true;

            ack.EnqueueExternalCommand(new BackchannelCommand
            {
                Command = "replace_file",
                Payload = JsonSerializer.SerializeToElement(new
                {
                    path = "Brain/replacement.txt",
                    content = "AFTER"
                })
            });

            await WaitUntil(() =>
                ackFake.Calls.Count == 1 &&
                !ack.IsBusy &&
                (ack.IsRaptorInterventionSuspended || Drained(ack)));

            Check(File.ReadAllText(target) == "AFTER",
                "Successful replacement survives acknowledgment failure");

            Check(ack.IsRaptorInterventionSuspended &&
                ack.RaptorInterventionInFlight().Count == 1,
                "Swallowed acknowledgment exception still latches recovery");

            ack.EnqueueExternalCommand(Chat("held after acknowledgment failure"));

            Check(ack.RaptorInterventionPending().Count == 1,
                "Acknowledgment failure preserves subsequent work");
        }
        finally
        {
            await DisposeAgent(ack);
        }

        var ackDirectory = Path.Combine(
            root, "RuntimeState", "Backchannel", "AcknowledgmentAgent");

        Check(Directory.GetFiles(ackDirectory, "*.inflight.json").Length == 1 &&
            Directory.GetFiles(ackDirectory, "*.completed.json").Length == 0,
            "Acknowledgment failure remains unresolved after consumer disposal");

        Console.WriteLine("All ten additional review correction checks passed.");

        var startupFile = Path.Combine(root, "startup.md");
        File.WriteAllText(startupFile, "Disposable startup knowledge.");

        var (boot, bootFake) = CreateAgent("BootAgentA");
        var (parallel, parallelFake) = CreateAgent("BootAgentB");

        try
        {
            // Change disposable settings without triggering the UI setter.
            boot.Settings.IsPaused = false;
            parallel.Settings.IsPaused = false;

            boot.Settings.Agent.CurrentArtifact = "startup.md";
            parallel.Settings.Agent.CurrentArtifact = "startup.md";

            var release = new TaskCompletionSource<string>(
                TaskCreationOptions.RunContinuationsAsynchronously);

            bootFake.Next = release;

            var bootTask = boot.BootAgent();

            await WaitUntil(() =>
                bootFake.Calls.Count == 1 &&
                boot.RaptorInterventionInFlight().Count == 1);

            Check(boot.RaptorInterventionPending().Count == 1,
                "Startup identity and artifact admitted through durable inbox");

            Check(!bootTask.IsCompleted,
                "Awaited startup waits for actual execution");

            await parallel.BootAgent().WaitAsync(TimeSpan.FromSeconds(10));

            Check(parallelFake.Calls.Count == 2 &&
                !bootTask.IsCompleted,
                "Independent agent completes startup in parallel");

            release.TrySetResult("Acknowledged.");

            await bootTask.WaitAsync(TimeSpan.FromSeconds(10));

            Check(Drained(boot) &&
                bootFake.Calls.Count == 2 &&
                bootFake.LastAttachmentCount == 1,
                "Startup completes identity then delivers current artifact");
        }
        finally
        {
            await DisposeAgent(boot);
            await DisposeAgent(parallel);
        }

        var (failedBoot, failedBootFake) = CreateAgent("RecoverBoot");

        try
        {
            failedBoot.Settings.IsPaused = false;
            failedBoot.Settings.Agent.CurrentArtifact = "startup.md";

            failedBootFake.FailNext = true;

            await failedBoot.BootAgent().WaitAsync(
                TimeSpan.FromSeconds(10));

            Check(failedBoot.IsRaptorInterventionSuspended &&
                failedBoot.RaptorInterventionInFlight().Count == 1 &&
                failedBoot.RaptorInterventionPending().Count == 1,
                "Failed startup identity holds remaining startup work");

            failedBoot.EnqueueExternalCommand(Chat("preserved work"));

            Check(failedBoot.RaptorInterventionPending().Count == 2,
                "Failed startup accepts subsequent pending work");
        }
        finally
        {
            await DisposeAgent(failedBoot);
        }

        var (reopened, reopenedFake) = CreateAgent("RecoverBoot");

        try
        {
            reopened.Settings.IsPaused = false;
            reopened.Settings.Agent.CurrentArtifact = "startup.md";

            await reopened.BootAgent();

            Check(reopened.IsRaptorInterventionSuspended &&
                reopened.RequiresRaptorInterventionSessionRecovery &&
                reopenedFake.Calls.Count == 0,
                "Reopened agent preserves hold without automatic startup");

            reopened.ResolveRaptorInterventionCommand(
                reopened.RaptorInterventionInFlight().Single());

            var refused = false;

            try
            {
                reopened.ResumeRaptorIntervention();
            }
            catch (InvalidOperationException)
            {
                refused = true;
            }

            Check(refused &&
                reopened.IsRaptorInterventionSuspended &&
                reopened.RaptorInterventionPending().Count == 2,
                "Resolved records do not bypass new session confirmation");

            reopened.AddAttachment(
                AttachmentItem.FromFile(startupFile));

            await reopened.SendMessageAsync(
                "Human-directed context restoration");

            Check(reopenedFake.Calls.Count == 1 &&
                reopenedFake.LastAttachmentCount == 1 &&
                reopened.IsRaptorInterventionSuspended,
                "Human restores knowledge while autonomous execution stays held");

            reopened.ResumeRaptorIntervention(
                sessionContextConfirmed: true);

            await WaitUntil(() =>
                Drained(reopened) &&
                reopenedFake.Calls.Count == 3);

            Check(!reopened.RequiresRaptorInterventionSessionRecovery &&
                reopenedFake.Calls[1] == "" &&
                reopenedFake.Calls[2] == "preserved work",
                "Explicit session confirmation releases preserved FIFO work");
        }
        finally
        {
            await DisposeAgent(reopened);
        }

        Console.WriteLine("All ten startup and recovery checks passed.");
        Console.WriteLine("No external AI calls.");
    }
}

sealed class FakeService : IAIService
{
    public string ProviderName => "RaptorInterventionFake";
    public List<string> Calls { get; } = new();
    public int LastAttachmentCount { get; private set; }
    public bool Cancelled { get; private set; }
    public bool FailNext { get; set; }
    public TaskCompletionSource<string>? Next { get; set; }

    public async Task<string> SendMessageAsync(
        string userMessage,
        IEnumerable<AttachmentItem>? attachments = null,
        CancellationToken cancellationToken = default,
        IProgress<string>? status = null)
    {
        Calls.Add(userMessage);
        LastAttachmentCount = attachments?.Count() ?? 0;

        if (FailNext)
        {
            FailNext = false;
            throw new InvalidOperationException("Simulated provider failure");
        }

        var pending = Next;
        Next = null;

        if (pending == null)
            return "Acknowledged.";

        try
        {
            return await pending.Task.WaitAsync(cancellationToken);
        }
        catch (OperationCanceledException)
        {
            Cancelled = true;
            throw;
        }
    }

    public Task<List<string>> GetAvailableModelsAsync()
        => Task.FromResult(new List<string>());

    public void ClearHistory() { }
    public void Dispose() { }
}



