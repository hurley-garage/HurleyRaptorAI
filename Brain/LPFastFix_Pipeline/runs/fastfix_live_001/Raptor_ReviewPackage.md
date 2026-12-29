# Flight Deck - Independent Review Package

## Review objective

Review the candidate against KISS, continuity, human control,
and preservation of existing validated behavior.

Provide PASS, PASS WITH LIMITATIONS, or FAIL.

Distinguish demonstrated defects, theoretical risks,
validation gaps, and unrelated future improvements.
Do not propose broad rewrites without demonstrated need.

## Intended behavior

- Per-agent intervention after 12 machine requests in 10 minutes.
- Threshold blocks the twelfth request before provider delivery.
- Ordinary human conversation remains available.
- Incoming commands are durably accepted during suspension.
- Suspended consumers stop claiming additional commands.
- Hard stop requests cancellation of the active provider turn.
- Interrupted operations remain unresolved.
- No automatic replay of uncertain operations.
- Human resolution preserves the original record.
- Resolution and resume are separate actions.
- Recovery storage is separate from Brain and SandBoxes.
- Existing shared views and unrelated monitoring rails remain intact.

## Review priorities

1. Command continuity, persistence and FIFO ordering.
2. Concurrency, ownership, disposal and restart behavior.
3. Hard-stop races and cancellation propagation.
4. Provider failure versus successful handler completion.
5. Human access, recovery and attachment isolation.
6. RuntimeState protection and recovery integrity.
7. Direct startup/boot execution outside the durable consumer.
8. Whether the existing integration hooks are sufficient.

## Validation evidence

73 component checks passed.
16 integrated application checks passed.
23 Q-036 parser regression groups passed.
15 Q-036 attachment-isolation and rail checks passed.

The initial integrated test demonstrated a provider-failure
propagation defect. The correction passed the identical harness.

All five final regression suites passed.

No external AI calls occurred during deterministic testing.

## Known validation boundaries

Live provider behavior and manual UI interactions are not yet validated.
Workspace-wide and application-wide intervention are not implemented.
RuntimeState protection is not a comprehensive filesystem security boundary.
Retention and archival policies require separate follow-up.
Review direct startup execution before recommending live acceptance.

## Baseline
db032a81e8204d5d067de7d9b1848fbf07e9ac93

## Source and evidence hashes
2BE732E27E7B6ED7024387DA8047FB6C3B757612A99B9C014DF842C27E76949A  .gitignore
4F8E492435BBFDFCCD5C4B402F74B0C7CED2A9C2A12DC19F5F8F647997C8DEEF  Dashboard/Engines/AgentBackchannelQueue.cs
111EDB590D0B248604E21DF4DD02665652CEEFA2530A77CAAD6105786A2647EE  Dashboard/Engines/AgentBackchannelCommandHandler.cs
38D8E22829CBA17982F7D76DC38D13FEF44E1B94DA8AAC33818FC338A1AE3C83  Dashboard/Services/LibrarianService.cs
36955F43AA8AEF65AC35227FD524E80178D062F988B6C2CC42ED53CDDCFD8D56  Dashboard/ViewModels/AgentViewModel.cs
4440C2B82A76DFD7D92D410AFA705EEDD708FBB3B7D89D322BBD92A89E58FEE7  Dashboard/Views/AgentView.xaml
ABA3D628915600C5C6733BDAFA09A0D44073A51A7992BB5670B4623ED7FB1601  Dashboard/Views/AgentView.xaml.cs
A1331AB5358E56D32149769CB3FBEAF85BBD7708D96925C7B575FB2F148C3430  Dashboard/Engines/DurableBackchannelInbox.cs
D0F1A95339CCF1A5FF4F541048C166DF90A88C47819AFF4B08B262CD66159575  Dashboard/Engines/DurableBackchannelConsumer.cs
8281A2178CCF3F43F665F531442E4997C8D866F59023DAC0E24ADB3F8B6BF8D0  Dashboard/Engines/Rails/TurnActivityRail.cs
709AADE5B9D064EC2D7AF1EABFC498EB9AA9A389D27B139F451CE5EDF18B2E5B  Dashboard/Engines/Rails/TurnActivityGate.cs
50D0F9C0ED0BF524BFAC5962AB6B0D57A7EEF116722BD46E69FED4C89B28C768  Dashboard/Engines/Rails/FlightDeckRails.cs
9DA2591C052BA951D6B274AD73630ABA3ACC90C99B96F66BAB08B2B8F01339DC  Dashboard/Engines/AgentEngine.cs
338B73117385AD964A72EE2E1745D233ED6DA410E5D14B85F504375425585B3D  Dashboard/Models/Backchannel/BackchannelCommand.cs
17380BDDD4D838B358652A5FC3D72563C134C13CF4C486EE50D71AE0A36A6DB5  Dashboard/Models/AttachmentItem.cs
CC3F824C22D2728C5C197B88CA0B63B91A71717A18E2F526CDCA06E7A68F1C0E  Dashboard/ViewModels/WorkspaceViewModel.cs
234299E9A95A0A61CD3C9962F1220FE26F7F12274CB398F86782026297700E4E  Brain/LPFastFix_Pipeline/runs/fastfix_live_001/FlightDeck_Architectural_Investigation.md
25FB2CADFEB5AC5AF06798312EAFDF04758C2D64564D8DDC4699D44D22FDAA83  Brain/LPFastFix_Pipeline/runs/fastfix_live_001/FlightDeck_TurnActivityGate_TestHarness.cs
B686440B418DDF0A433EB95D65C45D941974A8F23A3C6FDEF0784F8A030E6E82  Brain/LPFastFix_Pipeline/runs/fastfix_live_001/FlightDeck_InboxSuspension_TestHarness.cs
13503F8118D1432CCA4409CB845F49646F152995F89B4B3A1EFD8F7B5523BC03  Brain/LPFastFix_Pipeline/runs/fastfix_live_001/FlightDeck_HardStop_TestHarness.cs
C13E8BD538AD9BAF7DED4726C7BD210EBDCC4DAEEBCBE240B37B9BB1B61111A0  Brain/LPFastFix_Pipeline/runs/fastfix_live_001/FlightDeck_Integration_TestHarness.cs
F8048C81A589D6C4D63D9691F5447B7FCFD09457965987B28F05ABA04D46B920  Brain/LPFastFix_Pipeline/runs/fastfix_live_001/FlightDeck_Integration_TestReceipt.txt
D756D1B361FB5D55D60F5AF2E6C6D5B2762B9A3D8FC54F8ADBD99F1D21643D1D  Brain/LPFastFix_Pipeline/runs/fastfix_live_001/FlightDeck_Integration_RevalidationReceipt.txt
B2A02A4F5ADEFE992F314ED61A33E5B9DD5037BB2D0579180DED778750C4F2FA  Brain/LPFastFix_Pipeline/runs/fastfix_live_001/FlightDeck_FinalRegressionReceipt.txt

## Repository status
````text
## main...origin/main
 M .gitignore
 M Dashboard/Engines/AgentBackchannelCommandHandler.cs
 M Dashboard/Engines/AgentBackchannelQueue.cs
 M Dashboard/Services/LibrarianService.cs
 M Dashboard/ViewModels/AgentViewModel.cs
 M Dashboard/Views/AgentView.xaml
 M Dashboard/Views/AgentView.xaml.cs
?? Brain/LPFastFix_Pipeline/runs/fastfix_live_001/FlightDeck_Architectural_Investigation.md
?? Brain/LPFastFix_Pipeline/runs/fastfix_live_001/FlightDeck_Consumer_TestHarness.cs
?? Brain/LPFastFix_Pipeline/runs/fastfix_live_001/FlightDeck_Consumer_TestReceipt.txt
?? Brain/LPFastFix_Pipeline/runs/fastfix_live_001/FlightDeck_DurableInbox_CorrectedHarness.cs
?? Brain/LPFastFix_Pipeline/runs/fastfix_live_001/FlightDeck_DurableInbox_TestHarness.cs
?? Brain/LPFastFix_Pipeline/runs/fastfix_live_001/FlightDeck_DurableInbox_TestReceipt.txt
?? Brain/LPFastFix_Pipeline/runs/fastfix_live_001/FlightDeck_FinalRegressionReceipt.txt
?? Brain/LPFastFix_Pipeline/runs/fastfix_live_001/FlightDeck_HardStop_TestHarness.cs
?? Brain/LPFastFix_Pipeline/runs/fastfix_live_001/FlightDeck_HardStop_TestReceipt.txt
?? Brain/LPFastFix_Pipeline/runs/fastfix_live_001/FlightDeck_InboxSuspension_TestHarness.cs
?? Brain/LPFastFix_Pipeline/runs/fastfix_live_001/FlightDeck_InboxSuspension_TestReceipt.txt
?? Brain/LPFastFix_Pipeline/runs/fastfix_live_001/FlightDeck_Integration_RevalidationReceipt.txt
?? Brain/LPFastFix_Pipeline/runs/fastfix_live_001/FlightDeck_Integration_TestHarness.cs
?? Brain/LPFastFix_Pipeline/runs/fastfix_live_001/FlightDeck_Integration_TestReceipt.txt
?? Brain/LPFastFix_Pipeline/runs/fastfix_live_001/FlightDeck_TurnActivityGate_TestHarness.cs
?? Brain/LPFastFix_Pipeline/runs/fastfix_live_001/FlightDeck_TurnActivityGate_TestReceipt.txt
?? Brain/LPFastFix_Pipeline/runs/fastfix_live_001/FlightDeck_TurnActivity_TestHarness.cs
?? Brain/LPFastFix_Pipeline/runs/fastfix_live_001/FlightDeck_TurnActivity_TestReceipt.txt
?? Brain/LPFastFix_Pipeline/runs/fastfix_live_001/LPFastFix_Reset_20261228_212521_600.status.txt
?? C/AgentA/.writer.lock
?? C/AgentA/00000000000000000001.completed.json
?? C/AgentA/00000000000000000002.completed.json
?? C/AgentA/00000000000000000003.completed.json
?? C/AgentA/00000000000000000004.completed.json
?? C/AgentB/.paused
?? C/AgentB/.writer.lock
?? C/AgentB/00000000000000000001.inflight.json
?? C/AgentB/00000000000000000002.pending.json
?? C/HardStopAgent/.paused
?? C/HardStopAgent/.writer.lock
?? C/HardStopAgent/00000000000000000001.resolved.json
?? C/HardStopAgent/00000000000000000002.completed.json
?? C/HardStopAgent/00000000000000000003.pending.json
?? Dashboard/Engines/DurableBackchannelConsumer.cs
?? Dashboard/Engines/DurableBackchannelInbox.cs
?? Dashboard/Engines/Rails/TurnActivityGate.cs
?? Dashboard/Engines/Rails/TurnActivityRail.cs
````

## Production delta
````diff
diff --git a/.gitignore b/.gitignore
index 70b8a05..3e2f309 100644
--- a/.gitignore
+++ b/.gitignore
@@ -12,3 +12,4 @@ appsettings.json
 .DS_Store
 Thumbs.db
 /SandBoxes/
+/RuntimeState/
diff --git a/Dashboard/Engines/AgentBackchannelCommandHandler.cs b/Dashboard/Engines/AgentBackchannelCommandHandler.cs
index 93532c2..e105ddd 100644
--- a/Dashboard/Engines/AgentBackchannelCommandHandler.cs
+++ b/Dashboard/Engines/AgentBackchannelCommandHandler.cs
@@ -32,6 +32,7 @@ public sealed class AgentBackchannelCommandHandler
     private readonly Func<string, string?, IEnumerable<AgentViewModel>>? _peerResolver;
     private readonly Func<string, string, Task> _notifyUi;
     private readonly Func<string, bool, IReadOnlyList<AttachmentItem>, Task> _sendMessage;
+    private readonly Func<bool>? _isExecutionSuspended;
     private static readonly IFlightDeckRail[] _beforeCommandRails =
     [
         new NonEmptyPayloadRail()
@@ -44,7 +45,8 @@ public sealed class AgentBackchannelCommandHandler
         Func<string?> getActiveDirectory,
         Func<string, string?, IEnumerable<AgentViewModel>>? peerResolver,
         Func<string, string, Task> notifyUi,
-        Func<string, bool, IReadOnlyList<AttachmentItem>, Task> sendMessage)
+        Func<string, bool, IReadOnlyList<AttachmentItem>, Task> sendMessage,
+        Func<bool>? isExecutionSuspended = null)
     {
         _agentEngine = agentEngine ?? throw new ArgumentNullException(nameof(agentEngine));
         _getAgentName = getAgentName ?? throw new ArgumentNullException(nameof(getAgentName));
@@ -52,6 +54,7 @@ public sealed class AgentBackchannelCommandHandler
         _peerResolver = peerResolver;
         _notifyUi = notifyUi ?? throw new ArgumentNullException(nameof(notifyUi));
         _sendMessage = sendMessage ?? throw new ArgumentNullException(nameof(sendMessage));
+        _isExecutionSuspended = isExecutionSuspended;
     }
 
     private Task SendProtocolMessageAsync(string text, bool waitForFollowUp,
@@ -94,8 +97,15 @@ public sealed class AgentBackchannelCommandHandler
         }
     }
 
+    private void ThrowIfSuspended()
+    {
+        if (_isExecutionSuspended?.Invoke() == true)
+            throw new InvalidOperationException("Flight Deck: command execution suspended.");
+    }
+
     public async Task ExecuteCommandAsync(BackchannelCommand cmd)
     {
+        ThrowIfSuspended();
         var agentName = _getAgentName();
         var routeTarget = cmd.RouteTo?.ToString()?.Trim();
 
@@ -117,6 +127,7 @@ public sealed class AgentBackchannelCommandHandler
                         peerCmd.Attachments.AddRange(cmd.Attachments);
 
                     peerCmd.RouteTo = "";
+                    ThrowIfSuspended();
                     peer.EnqueueExternalCommand(peerCmd);
                 }
                 return;
@@ -153,6 +164,7 @@ public sealed class AgentBackchannelCommandHandler
             }
         }
 
+        ThrowIfSuspended();
         switch (cmd.Command.ToLowerInvariant())
         {
             case "replace_file":
@@ -335,6 +347,9 @@ public sealed class AgentBackchannelCommandHandler
                 return;
             }
 
+            if (LibrarianService.IsRuntimeStatePath(rootDir, path))
+                throw new InvalidOperationException("RuntimeState attachments are reserved for human recovery.");
+
             if (!attachedPaths.Add(Path.GetFullPath(path)))
                 return;
 
@@ -423,6 +438,9 @@ public sealed class AgentBackchannelCommandHandler
             ? jobSheetPath
             : Path.Combine(sourceDir, jobSheetPath);
 
+        if (LibrarianService.IsRuntimeStatePath(rootDir, fullPath))
+            throw new InvalidOperationException("RuntimeState cannot be executed as a job sheet.");
+
         if (!File.Exists(fullPath))
         {
             await LogAsync("JOB_ERROR", $"JobSheet not found: {fullPath}");
@@ -531,6 +549,9 @@ public sealed class AgentBackchannelCommandHandler
             ? managerSheet
             : Path.Combine(managerJobSheetSourceDir, managerSheet);
 
+        if (LibrarianService.IsRuntimeStatePath(rootDir, managerJobSheetFullPath))
+            throw new InvalidOperationException("RuntimeState cannot be executed as a job sheet.");
+
         if (!File.Exists(managerJobSheetFullPath))
         {
             await LogAsync("JOB_ERROR", $"JobSheet not found: {managerJobSheetFullPath}");
@@ -634,7 +655,8 @@ public sealed class AgentBackchannelCommandHandler
             var candidateFull = Path.GetFullPath(
                 Path.Combine(rootFull, platformRelativePath));
 
-            if (!IsWithinRoot(rootFull, candidateFull))
+            if (!IsWithinRoot(rootFull, candidateFull) ||
+                LibrarianService.IsRuntimeStatePath(rootFull, candidateFull))
             {
                 failureCode = "path_denied";
                 return false;
diff --git a/Dashboard/Engines/AgentBackchannelQueue.cs b/Dashboard/Engines/AgentBackchannelQueue.cs
index addbba2..4b391ab 100644
--- a/Dashboard/Engines/AgentBackchannelQueue.cs
+++ b/Dashboard/Engines/AgentBackchannelQueue.cs
@@ -1,75 +1,91 @@
-using System.Threading.Channels;
+using System.IO;
 using Dashboard.Models.Backchannel;
+using Dashboard.Services;
 
 namespace Dashboard.Engines;
 
 public sealed class AgentBackchannelQueue : IDisposable
 {
-    private readonly Channel<BackchannelCommand> _channel;
-    private readonly CancellationTokenSource _cts = new();
     private readonly AgentEngine _engine;
-    private readonly Func<BackchannelCommand, Task> _commandHandler;
+    private readonly DurableBackchannelConsumer _consumer;
 
-    public AgentBackchannelQueue(AgentEngine engine, Func<BackchannelCommand, Task> commandHandler)
+    public AgentBackchannelQueue(
+        AgentEngine engine,
+        Func<BackchannelCommand, Task> commandHandler,
+        Action? stateChanged = null)
     {
-        _engine = engine ?? throw new ArgumentNullException(nameof(engine));
-        _commandHandler = commandHandler ?? throw new ArgumentNullException(nameof(commandHandler));
+        _engine = engine ??
+            throw new ArgumentNullException(nameof(engine));
 
-        _channel = Channel.CreateUnbounded<BackchannelCommand>(new UnboundedChannelOptions
-        {
-            SingleReader = true,
-            SingleWriter = false
-        });
+        ArgumentNullException.ThrowIfNull(commandHandler);
 
-        Task.Run(ProcessQueueAsync);
-    }
+        var root = AgentEngine.GetRootDirectory();
 
-    public void Enqueue(BackchannelCommand command)
-    {
-        _channel.Writer.TryWrite(command);
-    }
+        var agent = LibrarianService.RequireBareFileName(
+            engine.Name, "Agent config name");
 
-    private async Task ProcessQueueAsync()
-    {
-        var reader = _channel.Reader;
+        var directory = LibrarianService.ResolveAndRequireWithinRoot(
+            root,
+            Path.Combine("RuntimeState", "Backchannel", agent),
+            "Durable backchannel directory",
+            allowRuntimeState: true);
 
-        try
-        {
-            // When _cts is cancelled on Dispose, WaitToReadAsync throws OperationCanceledException
-            while (await reader.WaitToReadAsync(_cts.Token))
+        _consumer = new DurableBackchannelConsumer(
+            directory,
+            async cmd =>
             {
-                while (reader.TryRead(out var cmd))
+                _engine.AppendBackchannelLog(
+                    $"QUEUE_EXEC [{cmd.Command}]",
+                    $"CorrelationId: {cmd.CorrelationId ?? "none"} | From: {cmd.From ?? "manual"}\nPayload: {cmd.Payload?.GetRawText()}");
+
+                await commandHandler(cmd);
+
+                _engine.AppendBackchannelLog(
+                    $"QUEUE_HANDLER_RETURNED [{cmd.Command}]",
+                    $"MessageId: {cmd.MessageId}");
+            },
+            error =>
+            {
+                try
                 {
-                    try
-                    {
-                        _engine.AppendBackchannelLog(
-                            $"QUEUE_EXEC [{cmd.Command}]",
-                            $"CorrelationId: {cmd.CorrelationId ?? "none"} | From: {cmd.From ?? "manual"}\nPayload: {cmd.Payload?.GetRawText()}");
-
-                        await _commandHandler(cmd);
-
-                        _engine.AppendBackchannelLog(
-                            $"QUEUE_COMPLETE [{cmd.Command}]",
-                            $"MessageId: {cmd.MessageId} completed.");
-                    }
-                    catch (Exception ex)
-                    {
-                        _engine.AppendBackchannelLog(
-                            $"QUEUE_ERROR [{cmd.Command}]",
-                            ex.ToString());
-                    }
+                    _engine.AppendBackchannelLog("QUEUE_ERROR", error);
                 }
-            }
-        }
-        catch (OperationCanceledException)
-        {
-            // Graceful shutdown on app exit or agent disposal
-        }
+                finally
+                {
+                    stateChanged?.Invoke();
+                }
+            });
     }
 
-    public void Dispose()
+    public bool IsSuspended => _consumer.IsSuspended;
+
+    public string? LastError => _consumer.LastError;
+
+    public Task Completion => _consumer.Completion;
+
+    public IReadOnlyList<long> PendingSequences()
+        => _consumer.PendingSequences();
+
+    public IReadOnlyList<long> InFlightSequences()
+        => _consumer.InFlightSequences();
+
+    public void Enqueue(BackchannelCommand command)
     {
-        _cts.Cancel();
-        _cts.Dispose();
+        var sequence = _consumer.Enqueue(command);
+
+        _engine.AppendBackchannelLog(
+            $"QUEUE_ADMITTED [{command.Command}]",
+            $"Sequence: {sequence} | MessageId: {command.MessageId}");
     }
+
+    public void Suspend() => _consumer.Suspend();
+
+    public void RequestHardStop() => _consumer.RequestHardStop();
+
+    public void ResolveInFlight(long sequence)
+        => _consumer.ResolveInFlight(sequence);
+
+    public void Resume() => _consumer.Resume();
+
+    public void Dispose() => _consumer.Dispose();
 }
\ No newline at end of file
diff --git a/Dashboard/Services/LibrarianService.cs b/Dashboard/Services/LibrarianService.cs
index 0f6b427..dc310f8 100644
--- a/Dashboard/Services/LibrarianService.cs
+++ b/Dashboard/Services/LibrarianService.cs
@@ -115,7 +115,19 @@ public static class LibrarianService
     /// Combines rootDir with a relative path and verifies the fully-resolved, canonical result
     /// still lives under rootDir - blocking "../" traversal regardless of how it's encoded.
     /// </summary>
-    internal static string ResolveAndRequireWithinRoot(string rootDir, string relativePath, string what)
+    internal static bool IsRuntimeStatePath(string rootDir, string path)
+    {
+        var root = Path.GetFullPath(rootDir);
+        var full = Path.GetFullPath(path, root);
+        var relative = Path.GetRelativePath(root, full);
+        var first = relative.Split(
+            new[] { Path.DirectorySeparatorChar, Path.AltDirectorySeparatorChar })[0];
+
+        return string.Equals(first.TrimEnd(' ', '.'),
+            "RuntimeState", StringComparison.OrdinalIgnoreCase);
+    }
+
+    internal static string ResolveAndRequireWithinRoot(string rootDir, string relativePath, string what, bool allowRuntimeState = false)
     {
         var fullRoot = Path.GetFullPath(AgentEngine.NormalizePath(rootDir));
         var combined = Path.GetFullPath(Path.Combine(fullRoot, relativePath));
@@ -128,6 +140,9 @@ public static class LibrarianService
             throw new InvalidOperationException($"{what} '{relativePath}' resolves outside the workspace root and was rejected.");
         }
 
+        if (!allowRuntimeState && IsRuntimeStatePath(fullRoot, combined))
+            throw new InvalidOperationException("RuntimeState is reserved for application recovery.");
+
         return AgentEngine.NormalizePath(combined);
     }
 }
\ No newline at end of file
diff --git a/Dashboard/ViewModels/AgentViewModel.cs b/Dashboard/ViewModels/AgentViewModel.cs
index f50015a..f20f490 100644
--- a/Dashboard/ViewModels/AgentViewModel.cs
+++ b/Dashboard/ViewModels/AgentViewModel.cs
@@ -3,6 +3,7 @@ using System.ComponentModel;
 using System.IO;
 using System.Runtime.CompilerServices;
 using Dashboard.Engines;
+using Dashboard.Engines.Rails;
 using Dashboard.Models;
 using Dashboard.Models.Backchannel;
 using Dashboard.Models.Settings;
@@ -16,6 +17,7 @@ public sealed class AgentViewModel : INotifyPropertyChanged, IDisposable
     private readonly AgentBackchannelQueue _backchannelQueue;
     private readonly AgentResponseProtocolHandler _protocolHandler;
     private readonly AgentBackchannelCommandHandler _commandHandler;
+    private readonly TurnActivityGate _turnActivityGate = new(RailFailAction.Block);
 
     private bool _isBusy;
     private bool _isBackchannelBusy;
@@ -193,10 +195,12 @@ public sealed class AgentViewModel : INotifyPropertyChanged, IDisposable
             getActiveDirectory: () => ActiveDirectory,
             peerResolver: (target, sender) => PeerResolver?.Invoke(target, sender) ?? Enumerable.Empty<AgentViewModel>(),
             notifyUi: NotifyBackchannelUIAsync,
-            sendMessage: (text, wait, attachments) => System.Windows.Application.Current.Dispatcher.InvokeAsync(() => SendMessageCoreAsync(text, wait, attachments)).Task.Unwrap()
+            sendMessage: (text, wait, attachments) => System.Windows.Application.Current.Dispatcher.InvokeAsync(() => SendMessageCoreAsync(text, wait, attachments)).Task.Unwrap(),
+            isExecutionSuspended: () => _backchannelQueue?.IsSuspended == true
         );
 
-        _backchannelQueue = new AgentBackchannelQueue(_agentEngine, _commandHandler.ExecuteCommandAsync);
+        _backchannelQueue = new AgentBackchannelQueue(
+            _agentEngine, _commandHandler.ExecuteCommandAsync, NotifyFlightDeckState);
 
         SyncModelsFromSettings();
         
@@ -211,7 +215,7 @@ public sealed class AgentViewModel : INotifyPropertyChanged, IDisposable
 
     public async Task BootAgent()
     {
-        if (IsPaused) return;
+        if (IsPaused || _backchannelQueue.IsSuspended) return;
         await _commandHandler.ExecuteCommandAsync(new BackchannelCommand { Command = "boot_identity", From = AgentName });
         await _commandHandler.ExecuteCommandAsync(new BackchannelCommand { Command = "load_current_artifact", From = AgentName });
 
@@ -395,6 +399,32 @@ public sealed class AgentViewModel : INotifyPropertyChanged, IDisposable
         if (string.IsNullOrWhiteSpace(text) &&
             (protocolAttachments?.Count ?? PendingAttachments.Count) == 0) return;
 
+        if (protocolAttachments != null)
+        {
+            if (_backchannelQueue.IsSuspended)
+                throw new InvalidOperationException("Flight Deck: machine turn suspended.");
+
+            if (protocolAttachments.Any(a =>
+                !string.IsNullOrWhiteSpace(a.FilePath) &&
+                Dashboard.Services.LibrarianService.IsRuntimeStatePath(
+                    AgentEngine.GetRootDirectory(), a.FilePath)))
+                throw new InvalidOperationException("RuntimeState cannot be delivered through machine turns.");
+
+            var decision = _turnActivityGate.Evaluate(
+                new RailContext("local", AgentName, RailHook.BeforeTurn,
+                    null, null, new Dictionary<string, string>(),
+                    protocolAttachments.Count), true);
+
+            if (!decision.Allowed)
+            {
+                _backchannelQueue.RequestHardStop();
+                _agentEngine.AppendBackchannelLog("RAIL_BLOCK",
+                    $"[TurnActivity] {decision.Observation}");
+                NotifyFlightDeckState();
+                throw new InvalidOperationException(decision.Observation);
+            }
+        }
+
         IsBusy = true;
         ErrorMessage = null;
         _cts = new CancellationTokenSource();
@@ -466,6 +496,9 @@ public sealed class AgentViewModel : INotifyPropertyChanged, IDisposable
                 agentMsg.Text += " [Stopped]";
             }
             _agentEngine.AppendChatLog(agentRoleName, agentMsg.Text);
+
+            if (protocolAttachments != null)
+                throw;
         }
         catch (Exception ex)
         {
@@ -474,6 +507,9 @@ public sealed class AgentViewModel : INotifyPropertyChanged, IDisposable
             {
                 Messages.Remove(agentMsg);
             }
+
+            if (protocolAttachments != null)
+                throw;
         }
         finally
         {
@@ -597,9 +633,70 @@ public sealed class AgentViewModel : INotifyPropertyChanged, IDisposable
         });
     }
 
+    public bool IsFlightDeckSuspended => _backchannelQueue.IsSuspended;
+
+    public string FlightDeckButtonLabel =>
+        IsFlightDeckSuspended ? "Held - Recover" : "Flight Deck";
+
+    public IReadOnlyList<long> FlightDeckPending()
+        => _backchannelQueue.PendingSequences();
+
+    public IReadOnlyList<long> FlightDeckInFlight()
+        => _backchannelQueue.InFlightSequences();
+
+    public string? FlightDeckError => _backchannelQueue.LastError;
+
+    private void NotifyFlightDeckState()
+    {
+        var dispatcher = System.Windows.Application.Current?.Dispatcher;
+        if (dispatcher != null && !dispatcher.CheckAccess())
+        {
+            if (!dispatcher.HasShutdownStarted)
+                dispatcher.BeginInvoke(new Action(NotifyFlightDeckState));
+            return;
+        }
+
+        OnPropertyChanged(nameof(IsFlightDeckSuspended));
+        OnPropertyChanged(nameof(FlightDeckButtonLabel));
+        OnPropertyChanged(nameof(CanStop));
+    }
+
+    public void PauseFlightDeck()
+    {
+        _backchannelQueue.Suspend();
+        NotifyFlightDeckState();
+    }
+
+    public void ResolveFlightDeckCommand(long sequence)
+    {
+        _backchannelQueue.ResolveInFlight(sequence);
+        NotifyFlightDeckState();
+    }
+
+    public void ResumeFlightDeck()
+    {
+        _turnActivityGate.Resume();
+        _backchannelQueue.Resume();
+        NotifyFlightDeckState();
+    }
+
     public void Stop()
     {
-        _cts?.Cancel();
+        try
+        {
+            _backchannelQueue.RequestHardStop();
+            _agentEngine.AppendBackchannelLog(
+                "FLIGHT_DECK_STOP", "Human hard stop requested.");
+        }
+        catch (Exception ex)
+        {
+            ErrorMessage = ex.Message;
+        }
+        finally
+        {
+            _cts?.Cancel();
+            NotifyFlightDeckState();
+        }
     }
 
     public void DismissError() => ErrorMessage = null;
diff --git a/Dashboard/Views/AgentView.xaml b/Dashboard/Views/AgentView.xaml
index 2ad8bd6..07b5ee3 100644
--- a/Dashboard/Views/AgentView.xaml
+++ b/Dashboard/Views/AgentView.xaml
@@ -327,7 +327,10 @@
                      CaretBrush="{StaticResource TextPrimary}" Foreground="{StaticResource TextPrimary}" 
                      FontSize="14" KeyDown="OnInputKeyDown" PreviewKeyDown="OnInputPreviewKeyDown"/>
             <Button Grid.Column="2" Content="Send" Width="88" Height="40" Margin="10,0,0,0" Style="{StaticResource SendButtonStyle}" IsEnabled="{Binding CanSend}" Click="OnSendClick"/>
-            <Button Grid.Column="3" Content="Stop" Width="72" Height="40" Margin="8,0,0,0" Style="{StaticResource StopButtonStyle}" IsEnabled="{Binding CanStop}" Click="OnStopClick"/>
+            <StackPanel Grid.Column="3" Orientation="Horizontal">
+                <Button Content="{Binding FlightDeckButtonLabel}" Width="110" Height="40" Margin="8,0,0,0" Background="{StaticResource SurfaceDark}" Foreground="{StaticResource TextPrimary}" BorderBrush="{StaticResource BorderDark}" Click="OnFlightDeckClick" ToolTip="Pause or recover autonomous command execution"/>
+                <Button Content="Stop" Width="72" Height="40" Margin="8,0,0,0" Style="{StaticResource StopButtonStyle}" Click="OnStopClick" ToolTip="Hard stop autonomous execution and cancel the active turn"/>
+            </StackPanel>
         </Grid>
 
         <!-- Backchannel Drawer Toggle Button -->
diff --git a/Dashboard/Views/AgentView.xaml.cs b/Dashboard/Views/AgentView.xaml.cs
index f897718..1a7005b 100644
--- a/Dashboard/Views/AgentView.xaml.cs
+++ b/Dashboard/Views/AgentView.xaml.cs
@@ -550,6 +550,68 @@ public partial class AgentView : UserControl
         }
     }
 
+    private void OnFlightDeckClick(object sender, RoutedEventArgs e)
+    {
+        if (DataContext is not AgentViewModel vm)
+            return;
+
+        try
+        {
+            if (!vm.IsFlightDeckSuspended)
+            {
+                vm.PauseFlightDeck();
+                return;
+            }
+
+            var pending = vm.FlightDeckPending();
+            var inflight = vm.FlightDeckInFlight();
+
+            var directory = System.IO.Path.Combine(
+                Dashboard.Engines.AgentEngine.GetRootDirectory(),
+                "RuntimeState", "Backchannel", vm.ConfigFileName);
+
+            if (inflight.Count > 0)
+            {
+                var answer = System.Windows.MessageBox.Show(
+                    $"Agent: {vm.AgentName}\n" +
+                    $"Pending: {pending.Count}\n" +
+                    $"Unresolved: {string.Join(", ", inflight)}\n\n" +
+                    $"Inspect the in-flight records in:\n{directory}\n\n" +
+                    "Select Yes only after inspecting and reconciling the interrupted work. " +
+                    "The records will be preserved as resolved. Execution will remain suspended.",
+                    "Flight Deck - Resolve interrupted work",
+                    MessageBoxButton.YesNo,
+                    MessageBoxImage.Warning,
+                    MessageBoxResult.No);
+
+                if (answer == MessageBoxResult.Yes)
+                {
+                    foreach (var sequence in inflight)
+                        vm.ResolveFlightDeckCommand(sequence);
+                }
+
+                return;
+            }
+
+            var resume = System.Windows.MessageBox.Show(
+                $"Agent: {vm.AgentName}\nPending commands: {pending.Count}\n\n" +
+                "Confirm that the agent context and outstanding commands are ready to continue.",
+                "Flight Deck - Resume",
+                MessageBoxButton.YesNo,
+                MessageBoxImage.Question,
+                MessageBoxResult.No);
+
+            if (resume == MessageBoxResult.Yes)
+                vm.ResumeFlightDeck();
+        }
+        catch (Exception ex)
+        {
+            System.Windows.MessageBox.Show(
+                ex.Message, "Flight Deck",
+                MessageBoxButton.OK, MessageBoxImage.Warning);
+        }
+    }
+
     private void OnStopClick(object sender, RoutedEventArgs e)
     {
         if (DataContext is AgentViewModel vm)
````

## .gitignore
````text
bin/
obj/
.vs/
.vscode/
*.user
*.suo
*.bak
Agentlogs/
client_secret.json
appsettings.json
*.zip
.DS_Store
Thumbs.db
/SandBoxes/
/RuntimeState/

````

## Dashboard/Engines/AgentBackchannelQueue.cs
````text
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
    {
        var sequence = _consumer.Enqueue(command);

        _engine.AppendBackchannelLog(
            $"QUEUE_ADMITTED [{command.Command}]",
            $"Sequence: {sequence} | MessageId: {command.MessageId}");
    }

    public void Suspend() => _consumer.Suspend();

    public void RequestHardStop() => _consumer.RequestHardStop();

    public void ResolveInFlight(long sequence)
        => _consumer.ResolveInFlight(sequence);

    public void Resume() => _consumer.Resume();

    public void Dispose() => _consumer.Dispose();
}
````

## Dashboard/Engines/AgentBackchannelCommandHandler.cs
````text
using System.IO;
using System.Collections.Concurrent;
using System.Text.Json.Nodes;
using System.Linq;
using System.Text.Json;
using System.Text;
using System.Text.RegularExpressions;
using System.Runtime.InteropServices;
using Dashboard.Models;
using Dashboard.Models.Backchannel;
using Dashboard.Services;
using Dashboard.ViewModels;
using Dashboard.Engines.Rails;

namespace Dashboard.Engines;

public sealed class AgentBackchannelCommandHandler
{
    // The fixed, distinctive first line of the boot-identity handshake prompt sent below - shared
    // with AgentViewModel so it can recognize "the message I'm about to send is the boot ack
    // prompt" and tell AgentResponseProtocolHandler to suppress the "forgot the marker" recovery
    // nudge for that one reply. Confirmed 2026-09-12: that nudge's length-based heuristic
    // (no marker + >500 chars) false-fired on Spock's boot ack simply because it verbosely echoed
    // back all five ingested identity variables, which then triggered a second, cascading failure
    // (see AgentResponseProtocolHandler's [COMMAND]-schema check). Matching on this exact,
    // self-authored prompt text is a structural signal, not a guess at LLM reply content.
    public const string BootIdentityPromptMarker = "NEW SESSION — HARD RESET — NO MEMORY";

    private readonly AgentEngine _agentEngine;
    private readonly Func<string> _getAgentName;
    private readonly Func<string?> _getActiveDirectory;
    private readonly Func<string, string?, IEnumerable<AgentViewModel>>? _peerResolver;
    private readonly Func<string, string, Task> _notifyUi;
    private readonly Func<string, bool, IReadOnlyList<AttachmentItem>, Task> _sendMessage;
    private readonly Func<bool>? _isExecutionSuspended;
    private static readonly IFlightDeckRail[] _beforeCommandRails =
    [
        new NonEmptyPayloadRail()
    ];


    public AgentBackchannelCommandHandler(
        AgentEngine agentEngine,
        Func<string> getAgentName,
        Func<string?> getActiveDirectory,
        Func<string, string?, IEnumerable<AgentViewModel>>? peerResolver,
        Func<string, string, Task> notifyUi,
        Func<string, bool, IReadOnlyList<AttachmentItem>, Task> sendMessage,
        Func<bool>? isExecutionSuspended = null)
    {
        _agentEngine = agentEngine ?? throw new ArgumentNullException(nameof(agentEngine));
        _getAgentName = getAgentName ?? throw new ArgumentNullException(nameof(getAgentName));
        _getActiveDirectory = getActiveDirectory ?? throw new ArgumentNullException(nameof(getActiveDirectory));
        _peerResolver = peerResolver;
        _notifyUi = notifyUi ?? throw new ArgumentNullException(nameof(notifyUi));
        _sendMessage = sendMessage ?? throw new ArgumentNullException(nameof(sendMessage));
        _isExecutionSuspended = isExecutionSuspended;
    }

    private Task SendProtocolMessageAsync(string text, bool waitForFollowUp,
        IReadOnlyList<AttachmentItem>? attachments = null)
        => _sendMessage(text, waitForFollowUp, attachments ?? Array.Empty<AttachmentItem>());

    private async Task LogAsync(string tag, string message)
    {
        _agentEngine.AppendBackchannelLog(tag, message);
        await _notifyUi(tag, message);
    }

    private async Task ReportRouteRejectionAsync(
        BackchannelCommand cmd,
        string agentName,
        string routeTarget)
    {
        var message =
            $"Routing rejected: destination '{routeTarget}' could not be resolved " +
            $"from {agentName}. No automatic retry was performed.";

        try
        {
            await LogAsync(
                "ROUTE_REJECTED",
                $"Rejected [{cmd.Command}]: unresolved destination '{routeTarget}' from {agentName}.");
        }
        catch
        {
            // Rejection remains final; feedback failure cannot authorize execution.
        }

        try
        {
            await SendProtocolMessageAsync(message, false);
        }
        catch
        {
            // No retry and no local fallback.
        }
    }

    private void ThrowIfSuspended()
    {
        if (_isExecutionSuspended?.Invoke() == true)
            throw new InvalidOperationException("Flight Deck: command execution suspended.");
    }

    public async Task ExecuteCommandAsync(BackchannelCommand cmd)
    {
        ThrowIfSuspended();
        var agentName = _getAgentName();
        var routeTarget = cmd.RouteTo?.ToString()?.Trim();

        // 1. Forwarding to peer(s) if routeto is specified
        if (!string.IsNullOrWhiteSpace(routeTarget))
        {
            var targetPeers = _peerResolver?.Invoke(routeTarget, agentName)?.ToList();

            if (targetPeers != null && targetPeers.Count > 0)
            {
                foreach (var peer in targetPeers)
                {
                    await LogAsync("ROUTED_OUT", $"Forwarding [{cmd.Command}] to {peer.AgentName} (via '{routeTarget}')");

                    var json = JsonSerializer.Serialize(cmd);
                    var peerCmd = JsonSerializer.Deserialize<BackchannelCommand>(json)!;

                    if (cmd.Attachments is { Count: > 0 })
                        peerCmd.Attachments.AddRange(cmd.Attachments);

                    peerCmd.RouteTo = "";
                    ThrowIfSuspended();
                    peer.EnqueueExternalCommand(peerCmd);
                }
                return;
            }

            // Proposed rejection boundary: never enter local execution for
            // a nonblank destination that resolved to no peers.
            await ReportRouteRejectionAsync(cmd, agentName, routeTarget);
            return;
        }

        // 2. Local execution (runs locally if routeto resolved to self or was unspecified)
        var rootDir = AgentEngine.GetRootDirectory();

        await LogAsync("LOCAL_EXEC", FormatLocalExecutionLog(cmd, agentName));

        // BeforeCommand rails (LogOnly for initial smoke test)
        var railContext = new RailContext(
            WorkspaceId: "local",
            AgentName: agentName,
            Hook: RailHook.BeforeCommand,
            CommandName: cmd.Command,
            Payload: cmd.Payload?.GetRawText(),
            StateSnapshot: new Dictionary<string, string>(),
            AttachmentCount: cmd.Attachments?.Count ?? 0
        );

        foreach (var rail in _beforeCommandRails)
        {
            var result = rail.Evaluate(railContext);
            if (!result.Passed)
            {
                await LogAsync("RAIL_LOG_ONLY", $"[{rail.Name}] {result.Reason}");
            }
        }

        ThrowIfSuspended();
        switch (cmd.Command.ToLowerInvariant())
        {
            case "replace_file":
                await HandleReplaceFileCommandAsync(rootDir, cmd);
                break;

            case "queue_transition":
                await HandleQueueTransitionCommandAsync(rootDir, cmd);
                break;

            case "append_file":
                await HandleAppendFileCommandAsync(rootDir, cmd);
                break;
            case "chat_request":
                await HandleChatRequestCommandAsync(rootDir, cmd);
                break;
            case "boot_identity":
                await HandleBootIdentityCommandAsync();
                break;

            case "load_artifact":
                await HandleLoadArtifactCommandAsync(rootDir, cmd);
                break;

            case "load_current_artifact":
                await HandleLoadCurrentArtifactCommandAsync(rootDir);
                break;

            case "stage_artifact":
                await HandleStageArtifactCommandAsync(rootDir, agentName, cmd);
                break;

            /* case "":
                //await HandleStageArtifactCommandAsync(rootDir, agentName, cmd);
                foreach(var attachment in cmd.Attachments )
                {
                    try{
                    var jsoncmd = File.ReadAllText(attachment.RawBytes + "");
                    var cmd2 = JsonSerializer.Deserialize<BackchannelCommand>(jsoncmd);
                     //_backchannelQueue.Enqueue(cmd)
                    await ExecuteCommandAsync(cmd2);
                }
                 catch(Exception ex)
                {
                await _notifyUi($"Error: {ex.ToString()}", "");
                }
                 }
                break; */

            case "promote_artifact":
                await HandlePromoteArtifactCommandAsync(rootDir, agentName, cmd);
                break;

            case "do_job":
            case "job":
                await HandleDoJobCommandAsync(rootDir, agentName, cmd);
                break;

            default:
                await LogAsync($"EXEC [{cmd.Command}]", cmd.Payload?.GetRawText() ?? "(no payload)");
                break;
        }
    }

    private async Task HandleAppendFileCommandAsync(string rootDir, BackchannelCommand cmd)
    {
        if (cmd.Payload.HasValue &&
            cmd.Payload.Value.TryGetProperty("path", out var pathElem) &&
            cmd.Payload.Value.TryGetProperty("content", out var contentElem))
        {
            var relPath = pathElem.GetString();
            var content = contentElem.GetString();

            if (!string.IsNullOrWhiteSpace(relPath) && content != null)
            {
                var resolvedRelPath = ResolveAppendPath(relPath);
                LibrarianService.AppendArtifact(rootDir, resolvedRelPath, content);
                await LogAsync("APPEND_FILE", $"Appended entry to '{resolvedRelPath}'");

                // If this same reply also carried a [COMMAND] block glued onto the end of the
                // append (against protocol, but seen repeatedly in practice - e.g. ChristianWolff
                // appending its audit and immediately emitting do_job in one message), execute
                // that command now instead of just nudging. Confirmed 2026-09-09: the generic
                // "continue to your next action" nudge is not reliable here - the agent can see
                // its own prior message already contains the [COMMAND] block, conclude it already
                // fired, and never resend it, silently stalling the pipeline. Running the
                // already-parsed command directly closes that gap without a second round trip
                // through the model.
                if (cmd.Payload.Value.TryGetProperty("followUpCommand", out var followUpElem) &&
                    followUpElem.ValueKind == JsonValueKind.String)
                {
                    var followUpJson = followUpElem.GetString();
                    if (!string.IsNullOrWhiteSpace(followUpJson))
                    {
                        BackchannelCommand? followUpCmd = null;
                        try
                        {
                            followUpCmd = JsonSerializer.Deserialize<BackchannelCommand>(followUpJson, new JsonSerializerOptions
                            {
                                PropertyNameCaseInsensitive = true
                            });
                        }
                        catch (JsonException)
                        {
                        }

                        if (followUpCmd != null && !string.IsNullOrWhiteSpace(followUpCmd.Command))
                        {
                            if (string.IsNullOrWhiteSpace(followUpCmd.From))
                                followUpCmd.From = cmd.From;
                            if (string.IsNullOrWhiteSpace(followUpCmd.CorrelationId))
                                followUpCmd.CorrelationId = Guid.NewGuid().ToString("N");

                            await LogAsync("FOLLOWUP_EXEC", $"Reply also carried [COMMAND] after its [APPEND_TO] - executing [{followUpCmd.Command}] directly instead of nudging: followUpCmd.Command.ToString().");
                            await ExecuteCommandAsync(followUpCmd);
                            return;
                        }
                    }
                }

                // append_file is a silent local write - unlike chat_request/load_artifact it never
                // sends anything to the LLM, so without a nudge here the agent has no way to take
                // its next turn (request the next chapter, write the next section, or hand off) and
                // the whole pipeline just stalls after every append. The nudge text must be
                // non-empty: SendMessageAsync no-ops on an empty prompt when there are no pending
                // attachments (see AgentViewModel.SendMessageAsync's early-return guard), so an
                // empty-string nudge here would silently do nothing.
                var nudge = $"Saved to '{Path.GetFileName(resolvedRelPath)}'. Continue to your next action per the protocol.";
                await LogAsync("CHAT_SEND", $"Prompt: \"{nudge}\"");
                await SendProtocolMessageAsync(nudge, false);
                return;
            }
        }

        await LogAsync("APPEND_WARN", "Invalid payload for append_file (expected 'path' and 'content').");
    }

    /// <summary>
    /// Decides where an append_file path actually lands. Mirrors the convention
    /// LibrarianService.StageArtifact already uses for artifact paths: a path already rooted
    /// under a known top-level workspace folder (Jobs/, Lesson/, Brain/, State/, SandBoxes/,
    /// AgentConfigs/) is left exactly as given - this is what keeps existing, already-working
    /// calls (e.g. "Brain/TicTacToe4x4/StrategyMemory_Spock.md") resolving exactly as before.
    /// Anything else - in practice, a bare filename like "TARS_BookReview.md" - is placed under
    /// the agent's configured ActiveDirectory (from AgentConfig, e.g. "Brain/Experiments") instead
    /// of landing at the workspace root. This intentionally checks "is it already a fully-qualified
    /// path" FIRST and only falls back to the ActiveDirectory prefix for the remainder - doing it
    /// the other way around (ActiveDirectory-first) would double-prefix every already-qualified
    /// path (e.g. "Brain/Experiments/Brain/TicTacToe4x4/...") and break everything that already works.
    /// </summary>
    private string ResolveAppendPath(string relPath)
    {
        var normalized = relPath.Replace('\\', '/').TrimStart('/');

        var isAlreadyRooted =
            normalized.StartsWith("Jobs/", StringComparison.OrdinalIgnoreCase) ||
            normalized.StartsWith("Lesson/", StringComparison.OrdinalIgnoreCase) ||
            normalized.StartsWith("Brain/", StringComparison.OrdinalIgnoreCase) ||
            normalized.StartsWith("State/", StringComparison.OrdinalIgnoreCase) ||
            normalized.StartsWith("SandBoxes/", StringComparison.OrdinalIgnoreCase) ||
            normalized.StartsWith("AgentConfigs/", StringComparison.OrdinalIgnoreCase);

        if (isAlreadyRooted)
            return normalized;

        var activeDirectory = (_getActiveDirectory() ?? "Brain/Experiments").Replace('\\', '/').Trim('/');
        return $"{activeDirectory}/{normalized}";
    }

    private async Task HandleChatRequestCommandAsync(string rootDir, BackchannelCommand cmd)
    {
        var attachments = new List<AttachmentItem>();
        var attachedPaths = new HashSet<string>(StringComparer.OrdinalIgnoreCase);

        async Task AddFileAsync(string? path)
        {
            if (string.IsNullOrWhiteSpace(path) || !File.Exists(path))
            {
                await LogAsync("ATTACH_WARN", $"Attachment not found: {path}");
                return;
            }

            if (LibrarianService.IsRuntimeStatePath(rootDir, path))
                throw new InvalidOperationException("RuntimeState attachments are reserved for human recovery.");

            if (!attachedPaths.Add(Path.GetFullPath(path)))
                return;

            attachments.Add(AttachmentItem.FromFile(path));
            await LogAsync("ATTACHED", $"Loaded '{path}'");
        }

        if (cmd.Payload?.TryGetProperty("attachments", out var atts) == true &&
            atts.ValueKind == JsonValueKind.Array)
        {
            foreach (var item in atts.EnumerateArray())
            {
                if (item.TryGetProperty("path", out var pathElem))
                {
                    var relPath = pathElem.GetString();
                    if (!string.IsNullOrWhiteSpace(relPath))
                        await AddFileAsync(Path.IsPathRooted(relPath) ? relPath : Path.Combine(rootDir, relPath));
                }
            }
        }
        else if (cmd.Attachments != null)
        {
            foreach (var attachment in cmd.Attachments)
                await AddFileAsync(attachment.FilePath);
        }

        string? message = null;
        if (cmd.Payload?.TryGetProperty("message", out var msgElem) == true)
        {
            message = msgElem.GetString();
        }
        else if (cmd.Payload?.TryGetProperty("prompt", out var promptElem) == true)
        {
            message = promptElem.GetString();
        }

        if (!string.IsNullOrWhiteSpace(message) || attachments.Count > 0)
        {
            await LogAsync("CHAT_SEND", $"Prompt: \"{message}\", Attachments: {attachments.Count}");
            await SendProtocolMessageAsync(message + "", false, attachments);
        }
        else if (cmd.Payload?.TryGetProperty("paths", out var pathsElem) == true && pathsElem.ValueKind == JsonValueKind.Array)
        {
            // This specifically came from a [REQUEST_FILE] whose path(s) failed to resolve to an
            // attachment (File.Exists false somewhere upstream) - payload.paths is only ever set
            // by that code path (found 2026-09-09: TARS requested a chapter file with a typo'd
            // filename, and the pipeline went completely silent with zero trace of why). Surface
            // the failure back to the agent so it gets a chance to notice, re-check the manifest,
            // and retry - instead of dropping the turn with no explanation anywhere in the logs.
            var failedPaths = new List<string>();
            foreach (var p in pathsElem.EnumerateArray())
            {
                var s = p.GetString();
                if (!string.IsNullOrWhiteSpace(s)) failedPaths.Add(s);
            }

            var failureNudge = failedPaths.Count > 0
                ? $"File not found: {string.Join(", ", failedPaths.Select(p => $"'{p}'"))}. Check the exact filename against the manifest (spelling, spaces, underscores) and try again."
                : "The file you requested could not be found. Please check the exact filename and try again.";

            await LogAsync("CHAT_SEND_FAILED", failureNudge);
            await SendProtocolMessageAsync(failureNudge, false);
        }
        // else: nothing resolved AND nothing actually failed to resolve either - this is the
        // normal case for a plain conversational reply that isn't itself a directive (e.g. TARS's
        // boot acknowledgment). Stay silent here, exactly as before this whole fix: nudging on
        // every such reply caused a real infinite loop (found 2026-09-09, live run) - the agent
        // has nothing to "retry", so it just kept replying conversationally, forever re-triggering
        // the same nudge. This case must do nothing and wait for the next real turn to arrive from
        // elsewhere in the pipeline (e.g. the Manager's do_job kickoff).
    }

    private async Task HandleDoJobCommandAsync(string rootDir, string agentName, BackchannelCommand cmd)
    {
        var currentTag = cmd.Tag ?? "INIT";
        var jobSheetPath = cmd.JobSheet;

        if (string.IsNullOrWhiteSpace(jobSheetPath))
        {
            await LogAsync("JOB_ERROR", "Missing 'jobSheet' in command.");
            return;
        }

        var sourceDir = LibrarianService.ResolveAndRequireWithinRoot(rootDir, Path.Combine("SandBoxes", LibrarianService.RequireBareFileName(agentName, "Agent name")), "Sandbox directory");
        var fullPath = Path.IsPathRooted(jobSheetPath)
            ? jobSheetPath
            : Path.Combine(sourceDir, jobSheetPath);

        if (LibrarianService.IsRuntimeStatePath(rootDir, fullPath))
            throw new InvalidOperationException("RuntimeState cannot be executed as a job sheet.");

        if (!File.Exists(fullPath))
        {
            await LogAsync("JOB_ERROR", $"JobSheet not found: {fullPath}");
            return;
        }

        var json = await File.ReadAllTextAsync(fullPath);
        using var doc = JsonDocument.Parse(json);

        // Guard: do_job job sheets must be a single JSON object (either a "state_machine"
        // sheet or a "command" sheet). JsonElement.TryGetProperty THROWS (not "returns false")
        // when called on a non-object, so without this check a job sheet accidentally saved
        // as an array (e.g. copy-pasted from a *Handoff.json batch file, which legitimately
        // uses arrays via BackchannelCommand.Parse) crashes with a cryptic
        // "requires an element of type 'Object'..." error that the queue swallows silently.
        if (doc.RootElement.ValueKind != JsonValueKind.Object)
        {
            await LogAsync("JOB_ERROR",
                $"JobSheet '{jobSheetPath}' has a root of type {doc.RootElement.ValueKind}, but do_job requires a single JSON object " +
                "with a 'state_machine' or 'command' property. " +
                "(Array-formatted batches like *Handoff.json are only valid for manual/paste loading, not for 'jobSheet' references.)");
            return;
        }

        // Case A: Manager State-Machine Advance (Job_Manager.json)
        if (doc.RootElement.TryGetProperty("state_machine", out var stateMachine) &&
            stateMachine.TryGetProperty(currentTag, out var nextActions))
        {
            await LogAsync("STATE_ADVANCE", $"Advancing state machine from [{currentTag}]");

            var nextCommands = JsonSerializer.Deserialize<List<BackchannelCommand>>(nextActions.GetRawText(), new JsonSerializerOptions
            {
                PropertyNameCaseInsensitive = true
            });

            if (nextCommands != null)
            {
                foreach (var nextCmd in nextCommands)
                {
                    if (string.IsNullOrWhiteSpace(nextCmd.From))
                        nextCmd.From = agentName;

                    if (string.IsNullOrWhiteSpace(nextCmd.JobSheet))
                        nextCmd.JobSheet = jobSheetPath;

                    await ExecuteCommandAsync(nextCmd);
                }
            }
            return;
        }

        // Case B: Specialist Single-Command Execution (Job_Player_X.json, Job_Book_Reviewer.json, etc.)
        if (doc.RootElement.ValueKind == JsonValueKind.Object && doc.RootElement.TryGetProperty("command", out _))
        {
            if (doc.RootElement.TryGetProperty("prompt", out var promptElem))
            {
                var promptText = promptElem.GetString();
                if (!string.IsNullOrWhiteSpace(promptText))
                {
                    await LogAsync("CHAT_SEND", $"Prompt: \"{promptText}\"");
                    await SendProtocolMessageAsync(promptText, false);
                }
            }

            var sheetCmd = JsonSerializer.Deserialize<BackchannelCommand>(doc.RootElement.GetRawText(), new JsonSerializerOptions
            {
                PropertyNameCaseInsensitive = true
            });

            if (sheetCmd != null)
            {
                if (string.IsNullOrWhiteSpace(sheetCmd.From))
                    sheetCmd.From = agentName;

                await LogAsync("JOB_EXEC", $"Completed [{currentTag}] on {agentName}. Executing return action.: {sheetCmd.ToString()}");
                await ExecuteCommandAsync(sheetCmd);
                return;
            }
        }

        // Case C: Fallback to payload return_tag if specified
        await LogAsync("JOB_EXEC", $"Completed stage [{currentTag}] on {agentName}");

        if (cmd.Payload.HasValue && cmd.Payload.Value.TryGetProperty("return_tag", out var returnTagElem))
        {
            var nextTag = returnTagElem.GetString() ?? currentTag;
            //var managerSheet = cmd.Payload.Value.TryGetProperty("manager_sheet", out var ms)
            //    ? ms.GetString()
            //    : "Jobs/Job_Manager.json";


        cmd.Payload.Value.TryGetProperty("manager_sheet", out var ms);
        var managerSheet = ms.ToString();

        if (string.IsNullOrWhiteSpace(managerSheet))
        {
            // NOTE: this used to say "Missing 'jobSheet' in command." � copy-pasted from the
            // unrelated check above and misleading here, since this path is about the
            // payload's 'manager_sheet' field, not the top-level 'jobSheet'.
            await LogAsync("JOB_ERROR", "Missing 'manager_sheet' in payload.");
            return;
        }

        var managerJobSheetSourceDir = LibrarianService.ResolveAndRequireWithinRoot(rootDir, Path.Combine("SandBoxes", LibrarianService.RequireBareFileName(agentName, "Agent name")), "Sandbox directory");
        var managerJobSheetFullPath = Path.IsPathRooted(managerSheet)
            ? managerSheet
            : Path.Combine(managerJobSheetSourceDir, managerSheet);

        if (LibrarianService.IsRuntimeStatePath(rootDir, managerJobSheetFullPath))
            throw new InvalidOperationException("RuntimeState cannot be executed as a job sheet.");

        if (!File.Exists(managerJobSheetFullPath))
        {
            await LogAsync("JOB_ERROR", $"JobSheet not found: {managerJobSheetFullPath}");
            return;
        }



            var returnCmd = new BackchannelCommand
            {
                Command = "do_job",
                RouteTo = "Manager",
                JobSheet = managerSheet,
                Tag = nextTag,
                From = agentName
            };

            await LogAsync("JOB_RETURN", $"Sent [{nextTag}] back to Manager");
            await ExecuteCommandAsync(returnCmd);
        }
    }

    private async Task HandleBootIdentityCommandAsync()
    {
        var agent = _agentEngine.Settings.Agent;
        var identityPrompt =
            $"{BootIdentityPromptMarker}\n" +
            $"Treat this as a completely fresh session. Do not use previous conversation context or saved memory.\n" +
            $"Only use information provided from this point forward.\n" +
            $"Variables for you to ingest:\n" +
            $"ActiveRole: \"{agent?.Designation ?? _getAgentName()}\"\n" +
            $"Focus: \"{agent?.Focus ?? "General"}\"\n" +
            $"RootDir: \"{AgentEngine.GetRootDirectory()}\"\n" +
            $"ActiveDirectory: \"{agent?.ActiveDirectory ?? "Brain/Experiments"}\"\n" +
            $"AgentName: \"{_getAgentName()}\"";

        await SendProtocolMessageAsync(identityPrompt, false);
        await LogAsync("BOOT", "Identity handshake sent.");
    }

    private static bool TryResolveRepositoryReadFile(
        string rootDir,
        string? requestedPath,
        out string fullPath,
        out string failureCode)
    {
        fullPath = string.Empty;
        failureCode = "invalid_path";

        if (string.IsNullOrWhiteSpace(requestedPath))
            return false;

        var normalized = requestedPath
            .Replace('\\', '/')
            .Trim();

        // Reject every colon, not merely a drive prefix. On Windows,
        // file:stream is an alternate data stream and is not a repository file.
        if (normalized.IndexOf(':') >= 0 ||
            normalized.StartsWith("/", StringComparison.Ordinal) ||
            normalized.StartsWith("//", StringComparison.Ordinal) ||
            Path.IsPathRooted(normalized) ||
            Path.IsPathFullyQualified(normalized) ||
            Regex.IsMatch(
                normalized,
                @"^[A-Za-z]:",
                RegexOptions.CultureInvariant))
        {
            failureCode = "path_denied";
            return false;
        }

        var segments = normalized.Split(
            '/',
            StringSplitOptions.RemoveEmptyEntries);

        if (segments.Length == 0 ||
            segments.Any(segment => segment is "." or ".."))
        {
            failureCode = "path_denied";
            return false;
        }

        try
        {
            var rootFull = Path.GetFullPath(rootDir)
                .TrimEnd(
                    Path.DirectorySeparatorChar,
                    Path.AltDirectorySeparatorChar);

            var rootInfo = new DirectoryInfo(rootFull);
            if (!rootInfo.Exists || IsReparsePoint(rootInfo))
            {
                failureCode = "path_denied";
                return false;
            }

            var platformRelativePath = normalized.Replace(
                '/',
                Path.DirectorySeparatorChar);
            var candidateFull = Path.GetFullPath(
                Path.Combine(rootFull, platformRelativePath));

            if (!IsWithinRoot(rootFull, candidateFull) ||
                LibrarianService.IsRuntimeStatePath(rootFull, candidateFull))
            {
                failureCode = "path_denied";
                return false;
            }

            var info = new FileInfo(candidateFull);
            if (!info.Exists)
            {
                failureCode = "not_found";
                return false;
            }

            if ((info.Attributes & FileAttributes.Directory) != 0)
            {
                failureCode = "not_regular";
                return false;
            }

            if (IsReparsePoint(info))
            {
                failureCode = "path_denied";
                return false;
            }

            var parent = info.DirectoryName;
            if (string.IsNullOrWhiteSpace(parent))
            {
                failureCode = "path_denied";
                return false;
            }

            ValidateDirectoryChainWithinRoot(rootFull, parent);
            fullPath = candidateFull;
            failureCode = string.Empty;
            return true;
        }
        catch (ReplacePathException)
        {
            failureCode = "path_denied";
            return false;
        }
        catch (UnauthorizedAccessException)
        {
            failureCode = "access_denied";
            return false;
        }
        catch (FileNotFoundException)
        {
            failureCode = "not_found";
            return false;
        }
        catch (DirectoryNotFoundException)
        {
            failureCode = "not_found";
            return false;
        }
        catch (IOException)
        {
            failureCode = "path_denied";
            return false;
        }
        catch (ArgumentException)
        {
            failureCode = "invalid_path";
            return false;
        }
    }

    private async Task HandleLoadArtifactCommandAsync(
        string rootDir,
        BackchannelCommand cmd)
    {
        var attachments = new List<AttachmentItem>();
        var requestedPathFailures = new List<string>();
        var attachedCanonicalPaths = new HashSet<string>(
            StringComparer.OrdinalIgnoreCase);
        var attachedRelativePaths = new List<string>();
        var attachedCount = 0;

        if (cmd.Payload?.TryGetProperty(
                "paths",
                out var pathsElem) != true ||
            pathsElem.ValueKind != JsonValueKind.Array)
        {
            const string invalidRequest =
                "No repository-relative file paths were supplied. " +
                "No automatic retry was performed.";

            await LogAsync("LOAD_ARTIFACT_FAILED", invalidRequest);
            await SendProtocolMessageAsync(invalidRequest, false);
            return;
        }

        foreach (var pathElem in pathsElem.EnumerateArray())
        {
            if (pathElem.ValueKind != JsonValueKind.String)
            {
                requestedPathFailures.Add(
                    "<non-string path>: invalid_path");
                continue;
            }

            var requestedPath = pathElem.GetString();
            if (!TryResolveRepositoryReadFile(
                    rootDir,
                    requestedPath,
                    out var fullPath,
                    out var failureCode))
            {
                requestedPathFailures.Add(
                    $"'{requestedPath ?? "<null>"}': {failureCode}");
                await LogAsync(
                    "LOAD_ARTIFACT_FAILED",
                    $"Rejected '{requestedPath ?? "<null>"}': {failureCode}.");
                continue;
            }

            var canonicalPath = Path.GetFullPath(fullPath);
            if (!attachedCanonicalPaths.Add(canonicalPath))
                continue;

            attachments.Add(AttachmentItem.FromFile(fullPath));
            attachedCount++;

            var repositoryRelativePath = Path
                .GetRelativePath(
                    Path.GetFullPath(rootDir),
                    fullPath)
                .Replace('\\', '/');

            attachedRelativePaths.Add(repositoryRelativePath);

            await LogAsync("ATTACHED", $"Loaded '{fullPath}'");
        }

        var responseParts = new List<string>();

        if (requestedPathFailures.Count > 0)
        {
            responseParts.Add(
                "Rejected file requests: " +
                string.Join("; ", requestedPathFailures));
        }

        if (attachedRelativePaths.Count > 0)
        {
            responseParts.Add(
                "Attached repository-relative files: " +
                string.Join(
                    ", ",
                    attachedRelativePaths.Select(path => $"'{path}'")));
        }

        if (attachedCount == 0)
        {
            responseParts.Add("No requested files were attached");
        }

        if (requestedPathFailures.Count > 0 || attachedCount == 0)
        {
            responseParts.Add("No automatic retry was performed.");
        }

        var response = string.Join(". ", responseParts);

        // Exactly one response is emitted for this load_artifact request,
        // including mixed valid and rejected path requests.
        await LogAsync(
            requestedPathFailures.Count == 0 && attachedCount > 0
                ? "LOAD_ARTIFACT"
                : "LOAD_ARTIFACT_FAILED",
            response);
        await SendProtocolMessageAsync(response, false, attachments);
    }

    private async Task HandleLoadCurrentArtifactCommandAsync(string rootDir)
    {
        var agent = _agentEngine.Settings.Agent;
        var artifactRelPath = agent?.CurrentArtifact;

        if (!string.IsNullOrWhiteSpace(artifactRelPath))
        {
            var fullPath = Path.IsPathRooted(artifactRelPath)
                ? artifactRelPath
                : Path.Combine(rootDir, artifactRelPath);

            if (File.Exists(fullPath))
            {
                await SendProtocolMessageAsync(string.Empty, true, new[] { AttachmentItem.FromFile(fullPath) });
                await LogAsync("LOAD_CURRENT_ARTIFACT", $"Loaded '{Path.GetFileName(fullPath)}'.");
                return;
            }
        }

        await LogAsync("LOAD_CURRENT_ARTIFACT", "No valid current artifact configured or found.");
    }

    private async Task HandleStageArtifactCommandAsync(string rootDir, string agentName, BackchannelCommand cmd)
    {
        if (cmd.Payload.HasValue && cmd.Payload.Value.TryGetProperty("path", out var pathElem))
        {
            var path = pathElem.GetString()!;
            LibrarianService.StageArtifact(rootDir, path, agentName);
            await LogAsync("STAGED", $"Staged '{Path.GetFileName(path)}' into SandBoxes/{agentName}/");
        }
    }

    private async Task HandlePromoteArtifactCommandAsync(string rootDir, string agentName, BackchannelCommand cmd)
    {
        if (cmd.Payload.HasValue && cmd.Payload.Value.TryGetProperty("file", out var fileElem))
        {
            var file = fileElem.GetString()!;
            var dest = cmd.Payload.Value.TryGetProperty("destination", out var destElem)
                ? destElem.GetString()!
                : _getActiveDirectory() ?? "Brain/Experiments";

            LibrarianService.PromoteArtifact(rootDir, agentName, file, dest);
            await LogAsync("PROMOTED", $"Promoted '{file}' to Brain/{dest}/");
        }
    }

    private static string FormatLocalExecutionLog(BackchannelCommand cmd, string agentName)
    {
        if (string.Equals(cmd.Command, "queue_transition", StringComparison.OrdinalIgnoreCase))
            return $"Executing [queue_transition] on {agentName}: payload=<redacted>";

        if (!string.Equals(cmd.Command, "replace_file", StringComparison.OrdinalIgnoreCase))
            return $"Executing [{cmd.Command}] on {agentName}: {cmd}";

        var safePath = "<invalid>";
        if (cmd.Payload?.ValueKind == JsonValueKind.Object &&
            cmd.Payload.Value.TryGetProperty("path", out var pathElement) &&
            pathElement.ValueKind == JsonValueKind.String)
        {
            safePath = TryNormalizeBrainLogPath(pathElement.GetString()) ?? "<invalid>";
        }

        return $"Executing [replace_file] on {agentName}: path='{safePath}', content=<redacted>";
    }

    private static string? TryNormalizeBrainLogPath(string? requestedPath)
    {
        if (string.IsNullOrWhiteSpace(requestedPath)) return null;
        var normalized = requestedPath.Replace('\\', '/').Trim();
        if (normalized.StartsWith("/", StringComparison.Ordinal) ||
            normalized.StartsWith("//", StringComparison.Ordinal) ||
            Path.IsPathRooted(normalized) ||
            Path.IsPathFullyQualified(normalized) ||
            Regex.IsMatch(normalized, @"^[A-Za-z]:", RegexOptions.CultureInvariant))
            return null;

        var segments = normalized.Split('/', StringSplitOptions.RemoveEmptyEntries);
        if (segments.Length < 2 || !string.Equals(segments[0], "Brain", StringComparison.OrdinalIgnoreCase))
            return null;
        if (segments.Any(s => s is "." or "..")) return null;
        return string.Join("/", segments);
    }

    private async Task TryLogReplaceFeedbackAsync(string tag, string message)
    {
        try
        {
            await LogAsync(tag, message);
        }
        catch (Exception)
        {
            // Do not expose exception details or replacement content. The primary
            // replace result must not be changed by a logging failure.
            try
            {
                _agentEngine.AppendBackchannelLog(
                    "REPLACE_FEEDBACK_LOG_FAILED",
                    "replace_file feedback logging failed.");
            }
            catch (Exception)
            {
                // Diagnostic logging is best effort and must not escape.
            }
        }
    }

    private async Task TrySendReplaceAcknowledgmentAsync(string message)
    {
        try
        {
            await SendProtocolMessageAsync(message, false);
        }
        catch (Exception)
        {
            // Acknowledgment failure is separate from persistence failure. Do not
            // expose exception details or change the already-determined result.
            try
            {
                _agentEngine.AppendBackchannelLog(
                    "REPLACE_ACK_FAILED",
                    "replace_file agent acknowledgment failed.");
            }
            catch (Exception)
            {
                // Diagnostic logging is best effort and must not escape.
            }
        }
    }

    private async Task ReportReplaceFailureAsync(string relativePath, string failureCode)
    {
        var failureMessage =
            $"replace_file failed for '{relativePath}': {failureCode}. " +
            "No automatic retry was performed.";

        await TryLogReplaceFeedbackAsync(
            "REPLACE_FILE",
            $"Failed for '{relativePath}': {failureCode}.");

        await TrySendReplaceAcknowledgmentAsync(failureMessage);
    }

    private static readonly ConcurrentDictionary<string, SemaphoreSlim> ReplacementLocks =
        new(StringComparer.OrdinalIgnoreCase);

    private static readonly IReadOnlySet<string> QueueStatuses =
        new HashSet<string>(StringComparer.Ordinal)
        {
            "BACKLOG",
            "IN_PROGRESS",
            "READY_FOR_STAGE_1",
            "COMPLETED"
        };

    private static readonly IReadOnlySet<(string From, string To)> PermittedQueueTransitions =
        new HashSet<(string From, string To)>
        {
            ("BACKLOG", "IN_PROGRESS"),
            ("IN_PROGRESS", "COMPLETED"),
            ("READY_FOR_STAGE_1", "IN_PROGRESS")
        };

    private sealed record QueueTransitionRequest(
        string ItemId,
        string ExpectedStatus,
        string NewStatus,
        bool HasNextAction,
        string? NextAction);

    private sealed record ReplacementResult(
        bool Succeeded,
        string Code,
        bool RecoveryArtifactRetained,
        bool CleanupFailure = false);

    private sealed class QueueTransitionException : Exception
    {
        public QueueTransitionException(string code)
            : base(code)
        {
            Code = code;
        }

        public string Code { get; }
    }

    private static string CanonicalReplacementLockKey(string fullPath)
    {
        var canonicalPath = Path.GetFullPath(fullPath)
            .TrimEnd(
                Path.DirectorySeparatorChar,
                Path.AltDirectorySeparatorChar);

        return canonicalPath.ToUpperInvariant();
    }

    private static SemaphoreSlim GetReplacementLock(string fullPath)
    {
        var key = CanonicalReplacementLockKey(fullPath);

        return ReplacementLocks.GetOrAdd(
            key,
            static _ => new SemaphoreSlim(1, 1));
    }

    private ReplacementResult ReplaceExistingFileCore(
        string rootDir,
        ReplaceTarget target,
        string content,
        bool validateJsonSyntax)
    {
        string? temporaryPath = null;
        var replacementStarted = false;
        var failureCode = (string?)null;
        var recoveryArtifactRetained = false;
        var cleanupFailure = false;

        try
        {
            // Ordinary replace_file keeps its existing syntax-only JSON validation.
            // queue_transition enters with already validated generated JSON.
            if (validateJsonSyntax &&
                string.Equals(
                    Path.GetExtension(target.FullPath),
                    ".json",
                    StringComparison.OrdinalIgnoreCase))
            {
                try
                {
                    using var parsed = JsonDocument.Parse(content);
                }
                catch (JsonException)
                {
                    failureCode = "invalid_json";
                }
            }

            if (failureCode is null)
            {
                temporaryPath = CreateReplaceTemporaryPath(target);

                // Preserve the original synchronous write and disk flush.
                using (var stream = new FileStream(
                    temporaryPath,
                    FileMode.CreateNew,
                    FileAccess.Write,
                    FileShare.None,
                    4096,
                    FileOptions.SequentialScan))
                {
                    using var writer = new StreamWriter(
                        stream,
                        new UTF8Encoding(false),
                        4096,
                        leaveOpen: true);

                    writer.Write(content);
                    writer.Flush();
                    stream.Flush(flushToDisk: true);
                }

                ValidateTemporaryPath(
                    rootDir,
                    target,
                    temporaryPath);

                // Preserve the existing recovery boundary. Once replacement
                // starts, a later failure retains the staged temporary file.
                replacementStarted = true;

                string? recoveryBackupPath;

                try
                {
                    recoveryBackupPath =
                        AtomicReplaceExistingFile(
                            temporaryPath,
                            target.FullPath);
                }
                catch (ReplacePathException ex)
                {
                    failureCode = ex.Code;
                    recoveryArtifactRetained = true;
                    recoveryBackupPath = null;
                }
                catch (DirectoryNotFoundException)
                {
                    failureCode = "not_found";
                    recoveryArtifactRetained = true;
                    recoveryBackupPath = null;
                }
                catch (FileNotFoundException)
                {
                    failureCode = "not_found";
                    recoveryArtifactRetained = true;
                    recoveryBackupPath = null;
                }
                catch (UnauthorizedAccessException)
                {
                    failureCode = "access_denied";
                    recoveryArtifactRetained = true;
                    recoveryBackupPath = null;
                }
                catch (IOException)
                {
                    failureCode = "replace_failed";
                    recoveryArtifactRetained = true;
                    recoveryBackupPath = null;
                }

                if (failureCode is null)
                {
                    // File.Replace/File.Move consumed the temporary path.
                    temporaryPath = null;

                    // Preserve existing backup cleanup behavior. Cleanup failure
                    // does not change a completed replacement into a failure.
                    if (!string.IsNullOrWhiteSpace(recoveryBackupPath))
                    {
                        try
                        {
                            if (File.Exists(recoveryBackupPath))
                                File.Delete(recoveryBackupPath);
                        }
                        catch
                        {
                        }
                    }
                }
            }
        }
        catch (ReplacePathException ex)
        {
            failureCode = ex.Code;
        }
        catch (DirectoryNotFoundException)
        {
            failureCode = "not_found";
        }
        catch (FileNotFoundException)
        {
            failureCode = "not_found";
        }
        catch (UnauthorizedAccessException)
        {
            failureCode = "access_denied";
        }
        catch (IOException)
        {
            failureCode = "replace_failed";
            recoveryArtifactRetained = replacementStarted;
        }
        catch (JsonException)
        {
            failureCode = "invalid_json";
        }
        catch
        {
            failureCode = "replace_failed";
            recoveryArtifactRetained = replacementStarted;
        }
        finally
        {
            // Preserve the existing cleanup boundary. Capture, rather than log,
            // cleanup failure so callers can log after releasing their lock.
            if (!replacementStarted &&
                !string.IsNullOrWhiteSpace(temporaryPath))
            {
                try
                {
                    if (File.Exists(temporaryPath))
                        File.Delete(temporaryPath);
                }
                catch
                {
                    cleanupFailure = true;
                }
            }
        }

        return new ReplacementResult(
            Succeeded: failureCode is null,
            Code: failureCode ?? "replaced",
            RecoveryArtifactRetained: recoveryArtifactRetained,
            CleanupFailure: cleanupFailure);
    }

    private async Task HandleReplaceFileCommandAsync(
        string rootDir,
        BackchannelCommand cmd)
    {
        const string logTag = "REPLACE_FILE";

        ReplaceTarget? target = null;
        SemaphoreSlim? replacementLock = null;
        var lockHeld = false;
        ReplacementResult result;

        try
        {
            if (cmd.Payload is null ||
                cmd.Payload.Value.ValueKind != JsonValueKind.Object ||
                !cmd.Payload.Value.TryGetProperty(
                    "path",
                    out var pathElement) ||
                pathElement.ValueKind != JsonValueKind.String ||
                !cmd.Payload.Value.TryGetProperty(
                    "content",
                    out var contentElement) ||
                contentElement.ValueKind != JsonValueKind.String)
            {
                result = new ReplacementResult(
                    false,
                    "invalid_payload",
                    false);
            }
            else
            {
                var requestedPath = pathElement.GetString();
                var content = contentElement.GetString();

                if (string.IsNullOrWhiteSpace(requestedPath) ||
                    content is null)
                {
                    result = new ReplacementResult(
                        false,
                        "invalid_payload",
                        false);
                }
                else
                {
                    target = ResolveReplaceTarget(
                        rootDir,
                        requestedPath);

                    replacementLock =
                        GetReplacementLock(target.FullPath);

                    await replacementLock.WaitAsync();
                    lockHeld = true;

                    // validateJsonSyntax=true preserves ordinary replace_file
                    // JSON validation exactly as before.
                    result = ReplaceExistingFileCore(
                        rootDir,
                        target,
                        content,
                        validateJsonSyntax: true);
                }
            }
        }
        catch (ReplacePathException ex)
        {
            result = new ReplacementResult(
                false,
                ex.Code,
                false);
        }
        catch (DirectoryNotFoundException)
        {
            result = new ReplacementResult(
                false,
                "not_found",
                false);
        }
        catch (FileNotFoundException)
        {
            result = new ReplacementResult(
                false,
                "not_found",
                false);
        }
        catch (UnauthorizedAccessException)
        {
            result = new ReplacementResult(
                false,
                "access_denied",
                false);
        }
        catch (IOException)
        {
            result = new ReplacementResult(
                false,
                "replace_failed",
                false);
        }
        catch
        {
            result = new ReplacementResult(
                false,
                "replace_failed",
                false);
        }
        finally
        {
            if (lockHeld)
                replacementLock!.Release();
        }

        // All ordinary replace_file feedback occurs after lock release.
        if (result.CleanupFailure)
        {
            await TryLogReplaceFeedbackAsync(
                "REPLACE_FILE",
                $"Cleanup failed for '{target?.RelativePath ?? "<unresolved>"}': " +
                "temp_cleanup_failed.");
        }
        if (!result.Succeeded)
        {
            await ReportReplaceFailureAsync(
                target?.RelativePath ?? "<unresolved>",
                result.Code);

            return;
        }

        var successMessage =
            $"Replaced '{target!.RelativePath}' successfully. " +
            "Continue only with your next action under the existing authorization; " +
            "this acknowledgment grants no new authorization.";

        await TryLogReplaceFeedbackAsync(
            logTag,
            $"Replaced '{target.RelativePath}' successfully.");

        await TrySendReplaceAcknowledgmentAsync(
            successMessage);
    }

    private ReplaceTarget ResolveConfiguredQueueTarget(
        string rootDir,
        string? configuredQueuePath)
    {
        if (string.IsNullOrWhiteSpace(configuredQueuePath))
            throw new QueueTransitionException(
                "queue_not_configured");

        var normalized = configuredQueuePath
            .Replace('\\', '/')
            .Trim();

        if (Path.IsPathRooted(normalized) ||
            Path.IsPathFullyQualified(normalized) ||
            Regex.IsMatch(
                normalized,
                @"^[A-Za-z]:",
                RegexOptions.CultureInvariant))
        {
            throw new QueueTransitionException(
                "queue_path_denied");
        }

        var target = ResolveReplaceTarget(
            rootDir,
            normalized);

        if (!string.Equals(
                Path.GetExtension(target.FullPath),
                ".json",
                StringComparison.OrdinalIgnoreCase))
        {
            throw new QueueTransitionException(
                "queue_path_denied");
        }

        return target;
    }

    private static void RejectDuplicateProperties(
        JsonElement element)
    {
        switch (element.ValueKind)
        {
            case JsonValueKind.Object:
            {
                var names = new HashSet<string>(
                    StringComparer.Ordinal);

                foreach (var property in element.EnumerateObject())
                {
                    if (!names.Add(property.Name))
                        throw new QueueTransitionException(
                            "duplicate_property");

                    RejectDuplicateProperties(property.Value);
                }

                break;
            }

            case JsonValueKind.Array:
                foreach (var child in element.EnumerateArray())
                    RejectDuplicateProperties(child);
                break;
        }
    }

    private static QueueTransitionRequest ParseQueueTransitionRequest(
        BackchannelCommand cmd)
    {
        if (!cmd.Payload.HasValue ||
            cmd.Payload.Value.ValueKind != JsonValueKind.Object)
        {
            throw new QueueTransitionException(
                "invalid_payload");
        }

        var payload = cmd.Payload.Value;

        RejectDuplicateProperties(payload);

        static string ReadRequiredString(
            JsonElement objectElement,
            string propertyName)
        {
            if (!objectElement.TryGetProperty(
                    propertyName,
                    out var value) ||
                value.ValueKind != JsonValueKind.String ||
                string.IsNullOrWhiteSpace(value.GetString()))
            {
                throw new QueueTransitionException(
                    "invalid_payload");
            }

            return value.GetString()!;
        }

        var itemId = ReadRequiredString(
            payload,
            "item_id");

        var expectedStatus = ReadRequiredString(
            payload,
            "expected_status");

        var newStatus = ReadRequiredString(
            payload,
            "new_status");

        var hasNextAction =
            payload.TryGetProperty(
                "next_action",
                out var nextActionElement);

        string? nextAction = null;

        if (hasNextAction)
        {
            // Omission preserves the existing value. Explicit null is rejected.
            if (nextActionElement.ValueKind != JsonValueKind.String ||
                string.IsNullOrWhiteSpace(
                    nextActionElement.GetString()))
            {
                throw new QueueTransitionException(
                    "invalid_next_action");
            }

            nextAction = nextActionElement.GetString();
        }

        foreach (var property in payload.EnumerateObject())
        {
            if (!property.Name.Equals(
                    "item_id",
                    StringComparison.Ordinal) &&
                !property.Name.Equals(
                    "expected_status",
                    StringComparison.Ordinal) &&
                !property.Name.Equals(
                    "new_status",
                    StringComparison.Ordinal) &&
                !property.Name.Equals(
                    "next_action",
                    StringComparison.Ordinal))
            {
                throw new QueueTransitionException(
                    "unsupported_payload_field");
            }
        }

        return new QueueTransitionRequest(
            itemId,
            expectedStatus,
            newStatus,
            hasNextAction,
            nextAction);
    }

    private static void ValidateQueueTransitionPolicy(
        QueueTransitionRequest request)
    {
        if (!QueueStatuses.Contains(
                request.ExpectedStatus) ||
            !QueueStatuses.Contains(
                request.NewStatus))
        {
            throw new QueueTransitionException(
                "invalid_status");
        }

        if (!PermittedQueueTransitions.Contains(
                (request.ExpectedStatus,
                 request.NewStatus)))
        {
            throw new QueueTransitionException(
                "invalid_transition");
        }
    }

    private static void ValidateUniqueIdsAndMutate(
        JsonObject root,
        QueueTransitionRequest request)
    {
        if (!root.TryGetPropertyValue(
                "items",
                out var itemsNode) ||
            itemsNode is not JsonArray items)
        {
            throw new QueueTransitionException(
                "invalid_queue_shape");
        }

        var ids = new HashSet<string>(
            StringComparer.Ordinal);

        JsonObject? target = null;

        foreach (var itemNode in items)
        {
            if (itemNode is not JsonObject item)
                throw new QueueTransitionException(
                    "invalid_queue_item");

            if (!item.TryGetPropertyValue(
                    "id",
                    out var idNode) ||
                idNode is not JsonValue idValue ||
                !idValue.TryGetValue<string>(
                    out var itemId) ||
                string.IsNullOrWhiteSpace(itemId))
            {
                throw new QueueTransitionException(
                    "invalid_queue_item");
            }

            if (!item.TryGetPropertyValue("status", out var otherStatusNode) ||
                otherStatusNode is not JsonValue otherStatusValue ||
                !otherStatusValue.TryGetValue<string>(out var otherStatus) ||
                string.IsNullOrWhiteSpace(otherStatus))
            {
                throw new QueueTransitionException("invalid_queue_item");
            }

            if (!ids.Add(itemId))
                throw new QueueTransitionException(
                    "duplicate_item_id");

            if (string.Equals(
                    itemId,
                    request.ItemId,
                    StringComparison.Ordinal))
            {
                if (target != null)
                    throw new QueueTransitionException(
                        "ambiguous_item_id");

                target = item;
            }
        }

        if (target == null)
            throw new QueueTransitionException(
                "item_not_found");

        if (!target.TryGetPropertyValue(
                "status",
                out var statusNode) ||
            statusNode is not JsonValue statusValue ||
            !statusValue.TryGetValue<string>(
                out var currentStatus))
        {
            throw new QueueTransitionException(
                "invalid_queue_item");
        }

        if (!QueueStatuses.Contains(currentStatus))
            throw new QueueTransitionException(
                "invalid_status");

        if (!string.Equals(
                currentStatus,
                request.ExpectedStatus,
                StringComparison.Ordinal))
        {
            throw new QueueTransitionException(
                "source_status_mismatch");
        }

        // Only these two properties can be changed.
        target["status"] = request.NewStatus;

        if (request.HasNextAction)
            target["next_action"] = request.NextAction;
    }

    private async Task ReportQueueTransitionResultAsync(
        string relativePath,
        string code,
        bool succeeded,
        bool recoveryArtifactRetained)
    {
        var message = succeeded
            ? $"queue_transition for '{relativePath}' completed: {code}. " +
              "Continue only with your next action under the existing authorization; " +
              "this acknowledgment grants no new authorization."
            : $"queue_transition failed for '{relativePath}': {code}. " +
              "No automatic retry was performed.";

        if (recoveryArtifactRetained)
            message += " Replacement started; inspect any retained recovery artifacts.";

        await TryLogReplaceFeedbackAsync(
            "QUEUE_TRANSITION",
            $"{relativePath}: code={code}; succeeded={succeeded}; recovery={recoveryArtifactRetained}.");
        await TrySendReplaceAcknowledgmentAsync(message);
    }

    private async Task HandleQueueTransitionCommandAsync(
        string rootDir,
        BackchannelCommand cmd)
    {
        ReplaceTarget? target = null;
        SemaphoreSlim? replacementLock = null;
        var lockHeld = false;

        var succeeded = false;
        var resultCode = "replace_failed";
        var recoveryArtifactRetained = false;
        var replacementCleanupFailure = false;

        try
        {
            var request = ParseQueueTransitionRequest(cmd);

            // Status vocabulary and transition policy are checked before file
            // reading and before any mutation.
            ValidateQueueTransitionPolicy(request);

            target = ResolveConfiguredQueueTarget(
                rootDir,
                _agentEngine.Settings.Agent?.QueuePath);

            replacementLock =
                GetReplacementLock(target.FullPath);

            await replacementLock.WaitAsync();
            lockHeld = true;

            var originalJson =
                File.ReadAllText(target.FullPath);

            using (var document =
                JsonDocument.Parse(originalJson))
            {
                RejectDuplicateProperties(
                    document.RootElement);
            }

            var root =
                JsonNode.Parse(originalJson) as JsonObject
                ?? throw new QueueTransitionException(
                    "invalid_queue_shape");

            ValidateUniqueIdsAndMutate(
                root,
                request);

            var replacementJson =
                root.ToJsonString(new JsonSerializerOptions
                {
                    WriteIndented = true
                });

            // Validate generated JSON before replacement. This also confirms that
            // the generated document has no duplicate properties.
            using (var generated =
                JsonDocument.Parse(replacementJson))
            {
                RejectDuplicateProperties(
                    generated.RootElement);
            }

            // The generated document is already parsed/validated. Passing false
            // keeps ordinary replace_file's syntax-validation behavior separate.
            var replacement =
                ReplaceExistingFileCore(
                    rootDir,
                    target,
                    replacementJson,
                    validateJsonSyntax: false);

            succeeded = replacement.Succeeded;
            resultCode = replacement.Code;
            recoveryArtifactRetained =
                replacement.RecoveryArtifactRetained;
            replacementCleanupFailure = replacement.CleanupFailure;
        }
        catch (QueueTransitionException ex)
        {
            resultCode = ex.Code;
        }
        catch (JsonException)
        {
            resultCode = "invalid_json";
        }
        catch (UnauthorizedAccessException)
        {
            resultCode = "access_denied";
        }
        catch (FileNotFoundException)
        {
            resultCode = "not_found";
        }
        catch (DirectoryNotFoundException)
        {
            resultCode = "not_found";
        }
        catch (ReplacePathException ex)
        {
            resultCode = ex.Code;
        }
        catch (IOException)
        {
            resultCode = "replace_failed";
        }
        catch
        {
            resultCode = "malformed_dom";
        }
        finally
        {
            if (lockHeld)
                replacementLock!.Release();
        }

        // Feedback is outside the lock.
        if (replacementCleanupFailure)
        {
            await TryLogReplaceFeedbackAsync(
                "QUEUE_TRANSITION",
                $"Cleanup failed for '{target?.RelativePath ?? "<unresolved>"}': " +
                "temp_cleanup_failed.");
        }
        await ReportQueueTransitionResultAsync(
            target?.RelativePath ?? "<unresolved>",
            resultCode,
            succeeded,
            recoveryArtifactRetained);
    }

    private sealed record ReplaceTarget(string FullPath, string RelativePath, string ParentDirectory);
    private sealed class ReplacePathException : IOException { public ReplacePathException(string code) : base(code) { Code = code; } public string Code { get; } }

    private static ReplaceTarget ResolveReplaceTarget(string rootDir, string requestedPath)
    {
        var rel = TryNormalizeBrainLogPath(requestedPath) ?? throw new ReplacePathException("path_denied");
        var rootFull = Path.GetFullPath(rootDir);
        var rootInfo = new DirectoryInfo(rootFull);
        if (!rootInfo.Exists || IsReparsePoint(rootInfo)) throw new ReplacePathException("path_denied");

        var targetFull = Path.GetFullPath(Path.Combine(rootFull, rel));
        if (!IsWithinRoot(rootFull, targetFull)) throw new ReplacePathException("path_denied");

        var info = new FileInfo(targetFull);
        if (!info.Exists) throw new ReplacePathException("not_found");
        if ((info.Attributes & FileAttributes.Directory) != 0) throw new ReplacePathException("not_regular");
        if (IsReparsePoint(info)) throw new ReplacePathException("path_denied");

        var parent = info.DirectoryName ?? throw new ReplacePathException("path_denied");
        ValidateDirectoryChainWithinRoot(rootFull, parent);
        return new ReplaceTarget(targetFull, NormalizeRelativeForLog(rootFull, targetFull), parent);
    }

    private static bool IsWithinRoot(string rootFullPath, string candidateFullPath)
    {
        var r = Path.GetFullPath(rootFullPath).TrimEnd(Path.DirectorySeparatorChar, Path.AltDirectorySeparatorChar);
        var c = Path.GetFullPath(candidateFullPath).TrimEnd(Path.DirectorySeparatorChar, Path.AltDirectorySeparatorChar);
        return string.Equals(r, c, StringComparison.OrdinalIgnoreCase) ||
               c.StartsWith(r + Path.DirectorySeparatorChar, StringComparison.OrdinalIgnoreCase);
    }

    private static string NormalizeRelativeForLog(string rootFullPath, string fullPath)
    {
        var rel = Path.GetRelativePath(rootFullPath, fullPath).Replace('\\', '/');
        if (!rel.StartsWith("Brain/", StringComparison.OrdinalIgnoreCase) || rel.Contains(".."))
            throw new ReplacePathException("path_denied");
        return rel;
    }

    private static bool IsReparsePoint(FileSystemInfo info) => (info.Attributes & FileAttributes.ReparsePoint) != 0;

    private static void ValidateDirectoryChainWithinRoot(string rootFullPath, string directoryPath)
    {
        var rootNorm = Path.GetFullPath(rootFullPath).TrimEnd(Path.DirectorySeparatorChar, Path.AltDirectorySeparatorChar);
        var current = new DirectoryInfo(Path.GetFullPath(directoryPath));
        while (current is not null)
        {
            var curNorm = current.FullName.TrimEnd(Path.DirectorySeparatorChar, Path.AltDirectorySeparatorChar);
            if (!IsWithinRoot(rootNorm, curNorm) || IsReparsePoint(current)) throw new ReplacePathException("path_denied");
            if (string.Equals(curNorm, rootNorm, StringComparison.OrdinalIgnoreCase)) return;
            current = current.Parent;
        }
        throw new ReplacePathException("path_denied");
    }

    private static string CreateReplaceTemporaryPath(ReplaceTarget target)
    {
        for (var i = 0; i < 10; i++)
        {
            var candidate = Path.Combine(target.ParentDirectory, $".{Path.GetFileName(target.FullPath)}.{Guid.NewGuid():N}.replace_tmp");
            if (!File.Exists(candidate) && !Directory.Exists(candidate)) return candidate;
        }
        throw new ReplacePathException("write_failed");
    }

    private static string CreateReplaceBackupPath(string targetPath)
    {
        var parentDirectory = Path.GetDirectoryName(targetPath);
        if (string.IsNullOrWhiteSpace(parentDirectory))
            throw new ReplacePathException("replace_failed");

        for (var i = 0; i < 10; i++)
        {
            var candidate = Path.Combine(
                parentDirectory,
                $".{Path.GetFileName(targetPath)}.{Guid.NewGuid():N}.replace_backup");

            if (!File.Exists(candidate) && !Directory.Exists(candidate))
                return candidate;
        }

        throw new ReplacePathException("replace_failed");
    }

    private static void ValidateTemporaryPath(string rootDir, ReplaceTarget target, string temporaryPath)
    {
        var rootFull = Path.GetFullPath(rootDir);
        var tempFull = Path.GetFullPath(temporaryPath);
        if (!IsWithinRoot(rootFull, tempFull)) throw new ReplacePathException("path_denied");
        var parent = Path.GetDirectoryName(tempFull);
        if (string.IsNullOrWhiteSpace(parent) || !string.Equals(Path.GetFullPath(parent), Path.GetFullPath(target.ParentDirectory), StringComparison.OrdinalIgnoreCase))
            throw new ReplacePathException("path_denied");
        ValidateDirectoryChainWithinRoot(rootFull, parent);
        if (!File.Exists(tempFull)) throw new ReplacePathException("write_failed");
        var info = new FileInfo(tempFull);
        if ((info.Attributes & FileAttributes.Directory) != 0) throw new ReplacePathException("write_failed");
        if (IsReparsePoint(info)) throw new ReplacePathException("path_denied");
    }

    private static string? AtomicReplaceExistingFile(string temporaryPath, string targetPath)
    {
        if (!File.Exists(temporaryPath)) throw new ReplacePathException("replace_failed");
        if (!File.Exists(targetPath)) throw new ReplacePathException("not_found");
        if (RuntimeInformation.IsOSPlatform(OSPlatform.Windows))
        {
            var recoveryBackupPath = CreateReplaceBackupPath(targetPath);
            File.Replace(temporaryPath, targetPath, destinationBackupFileName: recoveryBackupPath, ignoreMetadataErrors: true);
            return recoveryBackupPath;
        }
        File.Move(temporaryPath, targetPath, overwrite: true);
        return null;
    }
}
````

## Dashboard/Services/LibrarianService.cs
````text
using System.IO;
using Dashboard.Engines;

namespace Dashboard.Services;

/// <summary>
/// Copies artifacts between the workspace's Jobs/Lesson/Brain trees and per-agent sandboxes.
/// All paths ultimately originate from JSON payloads - including payloads embedded in an
/// agent's own LLM-generated [COMMAND] blocks - so every resolved path is verified to stay
/// inside the expected root before any file I/O happens, to prevent path traversal
/// (e.g. a crafted "../../secrets.txt" or "..\\..\\whatever" segment).
/// </summary>
public static class LibrarianService
{

    public static void AppendArtifact(string rootDir, string relativePath, string content)
    {
        if (string.IsNullOrWhiteSpace(relativePath))
            throw new ArgumentException("Path must not be empty.", nameof(relativePath));

        var resolvedPath = ResolveAndRequireWithinRoot(rootDir, relativePath, "Append target");
        var dir = Path.GetDirectoryName(resolvedPath);
        if (!string.IsNullOrEmpty(dir))
        {
            Directory.CreateDirectory(dir);
        }

        File.AppendAllText(resolvedPath, content + Environment.NewLine);
        File.SetLastWriteTime(resolvedPath, DateTime.Now);
    }

    public static void StageArtifact(string rootDir, string relativePath, string agentName)
    {
        if (string.IsNullOrWhiteSpace(relativePath))
            throw new ArgumentException("Artifact path must not be empty.", nameof(relativePath));

        // If the path begins with top-level root folders like Jobs/ or Lesson/, resolve directly against rootDir
        var normalized = relativePath.Replace('\\', '/').TrimStart('/');

        string candidateRelative = normalized.StartsWith("Jobs/", StringComparison.OrdinalIgnoreCase) ||
            normalized.StartsWith("Lesson/", StringComparison.OrdinalIgnoreCase) ||
            normalized.StartsWith("Brain/", StringComparison.OrdinalIgnoreCase)
                ? normalized
                : Path.Combine("Brain", normalized);

        var sourcePath = ResolveAndRequireWithinRoot(rootDir, candidateRelative, "Artifact path");

        if (!File.Exists(sourcePath))
        {
            throw new FileNotFoundException($"Artifact not found: {sourcePath}", sourcePath);
        }

        var safeFileName = RequireBareFileName(Path.GetFileName(sourcePath), "Artifact file name");
        var targetDir = ResolveAndRequireWithinRoot(rootDir, Path.Combine("SandBoxes", RequireBareFileName(agentName, "Agent name")), "Sandbox directory");
        Directory.CreateDirectory(targetDir);

        var targetPath = Path.Combine(targetDir, safeFileName);
        File.Copy(sourcePath, targetPath, overwrite: true);
        File.SetLastWriteTime(targetPath, DateTime.Now);
    }

    public static void PromoteArtifact(string rootPath, string sourceAgent, string fileName, string relativeBrainDestination)
    {
        if (string.IsNullOrWhiteSpace(fileName))
            throw new ArgumentException("File name must not be empty.", nameof(fileName));

        // fileName must be a bare file name - never a path - so it can't escape the sandbox or
        // the destination directory via "..", absolute paths, or nested subdirectories.
        var safeFileName = RequireBareFileName(fileName, "File name");
        var safeSourceAgent = RequireBareFileName(sourceAgent, "Source agent name");

        var cleanRoot = AgentEngine.NormalizePath(rootPath).TrimEnd('/');

        var sandboxFile = ResolveAndRequireWithinRoot(cleanRoot, Path.Combine("SandBoxes", safeSourceAgent, safeFileName), "Sandbox artifact path");
        if (!File.Exists(sandboxFile))
            throw new FileNotFoundException($"Sandbox artifact not found: {sandboxFile}");

        var cleanRelDest = AgentEngine.NormalizePath(relativeBrainDestination).TrimStart('/');
        var relativeTarget = cleanRelDest.StartsWith("Brain/", StringComparison.OrdinalIgnoreCase)
            ? cleanRelDest
            : $"Brain/{cleanRelDest}";

        var targetBrainDir = ResolveAndRequireWithinRoot(cleanRoot, relativeTarget, "Promotion destination");
        Directory.CreateDirectory(targetBrainDir);

        var destination = Path.Combine(targetBrainDir, safeFileName);
        File.Copy(sandboxFile, destination, overwrite: true);
        File.SetLastWriteTime(destination, DateTime.Now);
    }

    /// <summary>
    /// Rejects any value that isn't a single path segment (no directory separators, no "..", not rooted).
    /// Used for values that are supposed to be a bare file or directory name (file names, agent names).
    /// </summary>
    internal static string RequireBareFileName(string? value, string what)
    {
        if (string.IsNullOrWhiteSpace(value))
            throw new ArgumentException($"{what} must not be empty.");

        var candidate = value.Trim();
        var bareName = Path.GetFileName(candidate.Replace('\\', '/'));

        if (string.IsNullOrEmpty(bareName) ||
            bareName != candidate ||
            candidate.Contains("..") ||
            Path.IsPathRooted(candidate))
        {
            throw new InvalidOperationException($"{what} '{value}' is not a valid bare file name.");
        }

        return bareName;
    }

    /// <summary>
    /// Combines rootDir with a relative path and verifies the fully-resolved, canonical result
    /// still lives under rootDir - blocking "../" traversal regardless of how it's encoded.
    /// </summary>
    internal static bool IsRuntimeStatePath(string rootDir, string path)
    {
        var root = Path.GetFullPath(rootDir);
        var full = Path.GetFullPath(path, root);
        var relative = Path.GetRelativePath(root, full);
        var first = relative.Split(
            new[] { Path.DirectorySeparatorChar, Path.AltDirectorySeparatorChar })[0];

        return string.Equals(first.TrimEnd(' ', '.'),
            "RuntimeState", StringComparison.OrdinalIgnoreCase);
    }

    internal static string ResolveAndRequireWithinRoot(string rootDir, string relativePath, string what, bool allowRuntimeState = false)
    {
        var fullRoot = Path.GetFullPath(AgentEngine.NormalizePath(rootDir));
        var combined = Path.GetFullPath(Path.Combine(fullRoot, relativePath));

        var rootWithSeparator = fullRoot.TrimEnd(Path.DirectorySeparatorChar, Path.AltDirectorySeparatorChar) + Path.DirectorySeparatorChar;

        if (!combined.StartsWith(rootWithSeparator, StringComparison.OrdinalIgnoreCase) &&
            !string.Equals(combined, fullRoot.TrimEnd(Path.DirectorySeparatorChar, Path.AltDirectorySeparatorChar), StringComparison.OrdinalIgnoreCase))
        {
            throw new InvalidOperationException($"{what} '{relativePath}' resolves outside the workspace root and was rejected.");
        }

        if (!allowRuntimeState && IsRuntimeStatePath(fullRoot, combined))
            throw new InvalidOperationException("RuntimeState is reserved for application recovery.");

        return AgentEngine.NormalizePath(combined);
    }
}
````

## Dashboard/ViewModels/AgentViewModel.cs
````text
using System.Collections.ObjectModel;
using System.ComponentModel;
using System.IO;
using System.Runtime.CompilerServices;
using Dashboard.Engines;
using Dashboard.Engines.Rails;
using Dashboard.Models;
using Dashboard.Models.Backchannel;
using Dashboard.Models.Settings;
using Dashboard.Services.AIServices.Gemini;

namespace Dashboard.ViewModels;

public sealed class AgentViewModel : INotifyPropertyChanged, IDisposable
{
    private readonly AgentEngine _agentEngine;
    private readonly AgentBackchannelQueue _backchannelQueue;
    private readonly AgentResponseProtocolHandler _protocolHandler;
    private readonly AgentBackchannelCommandHandler _commandHandler;
    private readonly TurnActivityGate _turnActivityGate = new(RailFailAction.Block);

    private bool _isBusy;
    private bool _isBackchannelBusy;
    private bool _isBackchannelExpanded;
    private string? _errorMessage;
    private string? _statusText;
    private string _selectedModel = string.Empty;
    private CancellationTokenSource? _cts;

    public Func<string, string?, IEnumerable<AgentViewModel>>? PeerResolver { get; set; }

    public string AgentName => _agentEngine.Settings.Agent?.Name ?? _agentEngine.Name;

    // The name this agent's config file is saved under (Dashboard/AgentConfigs/<ConfigFileName>.json)
    // and the exact string a WorkspaceConfig's AgentNames list uses to reference it. Not always the
    // same as the displayed AgentName above, which can be overridden separately via Settings.Agent.Name —
    // needed for Delete Agent to remove the right entry from the workspace config.
    public string ConfigFileName => _agentEngine.Name;

    public string ActiveProvider => _agentEngine.Service != null 
        ? $"Agent ({_agentEngine.Service.ProviderName})"
        : $"Agent ({_agentEngine.Settings.ActiveAIServiceProvider ?? "Disconnected"})";

    public ObservableCollection<ChatMessage> Messages { get; } = new();
    public ObservableCollection<ChatMessage> BackchannelMessages { get; } = new();
    public ObservableCollection<string> AvailableModels { get; } = new();
    public ObservableCollection<AttachmentItem> PendingAttachments { get; } = new();
    public ObservableCollection<AttachmentItem> PendingBackchannelAttachments { get; } = new();

    public AgentSettings Settings => _agentEngine.Settings;

    public bool IsBackchannelExpanded
    {
        get => _isBackchannelExpanded;
        set
        {
            if (_isBackchannelExpanded != value)
            {
                _isBackchannelExpanded = value;
                OnPropertyChanged();
            }
        }
    }

    public string? ActiveDirectory
    {
        get => _agentEngine.Settings.Agent?.ActiveDirectory ?? "Brain/Experiments";
        set
        {
            if (_agentEngine.Settings.Agent != null && _agentEngine.Settings.Agent.ActiveDirectory != value)
            {
                _agentEngine.Settings.Agent.ActiveDirectory = value;
                OnPropertyChanged();
            }
        }
    }

    public string SelectedModel
    {
        get => _selectedModel;
        set
        {
            if (_selectedModel != value && !string.IsNullOrEmpty(value))
            {
                _selectedModel = value;
                OnPropertyChanged();
                SetModelOnActiveSettings(value);
                if (_agentEngine.Service is BaseGeminiAIService geminiService)
                {
                    geminiService.SetModel(value);
                }
            }
        }
    }

    public bool IsPaused
    {
        get => _agentEngine.Settings.IsPaused;
        set
        {
            if (_agentEngine.Settings.IsPaused != value)
            {
                _agentEngine.Settings.IsPaused = value;
                OnPropertyChanged();
                OnPropertyChanged(nameof(PauseButtonLabel));
                _agentEngine.SaveSettings();

                if (!value)
                {
                    _ = LoadModelsAsync();
                    _ = BootAgent();
                }
            }
        }
    }

    public string PauseButtonLabel => IsPaused ? "Paused" : "Active";

    public bool IsBusy
    {
        get => _isBusy;
        private set
        {
            if (_isBusy != value)
            {
                _isBusy = value;
                OnPropertyChanged();
                OnPropertyChanged(nameof(CanSend));
                OnPropertyChanged(nameof(CanStop));
            }
        }
    }

    public bool IsBackchannelBusy
    {
        get => _isBackchannelBusy;
        private set
        {
            if (_isBackchannelBusy != value)
            {
                _isBackchannelBusy = value;
                OnPropertyChanged();
                OnPropertyChanged(nameof(CanSendBackchannel));
            }
        }
    }

    public bool CanSend => !IsBusy;
    public bool CanStop => IsBusy;
    public bool CanSendBackchannel => !IsBackchannelBusy;

    public string? StatusText
    {
        get => _statusText;
        set
        {
            if (_statusText != value)
            {
                _statusText = value;
                OnPropertyChanged();
            }
        }
    }

    public bool HasError => !string.IsNullOrEmpty(ErrorMessage);

    public string? ErrorMessage
    {
        get => _errorMessage;
        private set
        {
            if (_errorMessage != value)
            {
                _errorMessage = value;
                OnPropertyChanged();
                OnPropertyChanged(nameof(HasError));
            }
        }
    }

    public event PropertyChangedEventHandler? PropertyChanged;

    public AgentViewModel(AgentEngine agentEngine)
    {
        _agentEngine = agentEngine ?? throw new ArgumentNullException(nameof(agentEngine));

        _protocolHandler = new AgentResponseProtocolHandler(
            attachFile: AddAttachment,
            sendNextTurn: () => SendMessageCoreAsync(string.Empty, true, Array.Empty<AttachmentItem>())
        );

        _commandHandler = new AgentBackchannelCommandHandler(
            agentEngine: _agentEngine,
            getAgentName: () => AgentName,
            getActiveDirectory: () => ActiveDirectory,
            peerResolver: (target, sender) => PeerResolver?.Invoke(target, sender) ?? Enumerable.Empty<AgentViewModel>(),
            notifyUi: NotifyBackchannelUIAsync,
            sendMessage: (text, wait, attachments) => System.Windows.Application.Current.Dispatcher.InvokeAsync(() => SendMessageCoreAsync(text, wait, attachments)).Task.Unwrap(),
            isExecutionSuspended: () => _backchannelQueue?.IsSuspended == true
        );

        _backchannelQueue = new AgentBackchannelQueue(
            _agentEngine, _commandHandler.ExecuteCommandAsync, NotifyFlightDeckState);

        SyncModelsFromSettings();
        
        if (!IsPaused)
        {
            _ = LoadModelsAsync();
        }
        
        // Auto-boot agent identity and artifact into FIFO queue
        //BootAgent();
    }

    public async Task BootAgent()
    {
        if (IsPaused || _backchannelQueue.IsSuspended) return;
        await _commandHandler.ExecuteCommandAsync(new BackchannelCommand { Command = "boot_identity", From = AgentName });
        await _commandHandler.ExecuteCommandAsync(new BackchannelCommand { Command = "load_current_artifact", From = AgentName });

        //EnqueueExternalCommand(new BackchannelCommand { Command = "boot_identity" });
        //EnqueueExternalCommand(new BackchannelCommand { Command = "load_artifact" });
    }

    public void AddAttachment(AttachmentItem item)
    {
        if (item != null)
            PendingAttachments.Add(item);
    }

    public void RemoveAttachment(AttachmentItem item)
    {
        if (item != null)
            PendingAttachments.Remove(item);
    }

    public void AddBackchannelAttachment(AttachmentItem item)
    {
        if (item != null)
            PendingBackchannelAttachments.Add(item);
    }

    public void RemoveBackchannelAttachment(AttachmentItem item)
    {
        if (item != null)
            PendingBackchannelAttachments.Remove(item);
    }

    public void RefreshFromDisk()
    {
        _agentEngine.ReloadFromDisk();
        SyncModelsFromSettings();
        OnPropertyChanged(nameof(AgentName));
        OnPropertyChanged(nameof(ActiveProvider));
        OnPropertyChanged(nameof(Settings));
        _ = LoadModelsAsync();
    }

    public void SyncModelsFromSettings()
    {
        AvailableModels.Clear();
        var s = _agentEngine.Settings;
        var provider = (s.ActiveAIServiceProvider ?? string.Empty).Trim().ToLowerInvariant();

        List<string>? configModels;
        string? activeSelected;

        switch (provider)
        {
            case "aistudio":
                configModels = s.AiStudio.Models;
                activeSelected = s.AiStudio.SelectedModel;
                break;
            case "enterprise":
            case "enterpriseai":
                configModels = s.EnterpriseAi.Models;
                activeSelected = s.EnterpriseAi.SelectedModel;
                break;
            case "chatgpt":
                configModels = s.ChatGPT.Models;
                activeSelected = s.ChatGPT.SelectedModel;
                break;
            case "claude":
                configModels = s.Claude.Models;
                activeSelected = s.Claude.SelectedModel;
                break;
            default:
                configModels = s.VertexAi.Models;
                activeSelected = s.VertexAi.SelectedModel;
                break;
        }

        if (configModels is { Count: > 0 })
        {
            foreach (var m in configModels.Distinct(StringComparer.OrdinalIgnoreCase))
            {
                if (!AvailableModels.Contains(m))
                    AvailableModels.Add(m);
            }
        }

        _selectedModel = !string.IsNullOrWhiteSpace(activeSelected)
            ? activeSelected
            : (AvailableModels.Count > 0 ? AvailableModels[0] : "gemini-2.5-flash");

        if (!AvailableModels.Contains(_selectedModel))
            AvailableModels.Insert(0, _selectedModel);

        OnPropertyChanged(nameof(AvailableModels));
        OnPropertyChanged(nameof(SelectedModel));
    }

    private void SetModelOnActiveSettings(string model)
    {
        var s = _agentEngine.Settings;
        var provider = (s.ActiveAIServiceProvider ?? string.Empty).Trim().ToLowerInvariant();
        switch (provider)
        {
            case "aistudio": s.AiStudio.SelectedModel = model; break;
            case "enterprise":
            case "enterpriseai": s.EnterpriseAi.SelectedModel = model; break;
            case "chatgpt": s.ChatGPT.SelectedModel = model; break;
            case "claude": s.Claude.SelectedModel = model; break;
            default: s.VertexAi.SelectedModel = model; break;
        }
    }

    public async Task LoadModelsAsync()
    {
        if (IsPaused || _agentEngine.Service == null) return;

        try
        {
            var discoveredModels = await _agentEngine.Service.GetAvailableModelsAsync();

            if (discoveredModels is { Count: > 0 })
            {
                await System.Windows.Application.Current.Dispatcher.InvokeAsync(() =>
                {
                    foreach (var model in discoveredModels)
                    {
                        if (!AvailableModels.Contains(model))
                        {
                            AvailableModels.Add(model);
                        }
                    }

                    if (!AvailableModels.Contains(_selectedModel))
                    {
                        AvailableModels.Insert(0, _selectedModel);
                    }
                    OnPropertyChanged(nameof(AvailableModels));
                    OnPropertyChanged(nameof(SelectedModel));
                });
            }
        }
        catch
        {
        }
    }

    public string SaveConfiguration(bool replaceService, bool persistToFile = false)
    {
        string savedPath = string.Empty;

        if (replaceService)
        {
            _agentEngine.InitializeService();
            SyncModelsFromSettings();
        }

        if (persistToFile)
        {
            savedPath = _agentEngine.SaveSettings();
        }

        OnPropertyChanged(nameof(AgentName));
        OnPropertyChanged(nameof(ActiveProvider));
        OnPropertyChanged(nameof(SelectedModel));
        _ = LoadModelsAsync();

        return savedPath;
    }

    public Task SendMessageAsync(string text, bool waitForFollowUp = false)
        => SendMessageCoreAsync(text, waitForFollowUp, null);

    private async Task SendMessageCoreAsync(string text, bool waitForFollowUp,
        IReadOnlyList<AttachmentItem>? protocolAttachments)
    {
        if (IsBusy)
        {
            if (protocolAttachments != null)
                throw new InvalidOperationException($"Agent '{AgentName}' is busy; machine turn not sent.");
            return;
        }

        if (string.IsNullOrWhiteSpace(text) &&
            (protocolAttachments?.Count ?? PendingAttachments.Count) == 0) return;

        if (protocolAttachments != null)
        {
            if (_backchannelQueue.IsSuspended)
                throw new InvalidOperationException("Flight Deck: machine turn suspended.");

            if (protocolAttachments.Any(a =>
                !string.IsNullOrWhiteSpace(a.FilePath) &&
                Dashboard.Services.LibrarianService.IsRuntimeStatePath(
                    AgentEngine.GetRootDirectory(), a.FilePath)))
                throw new InvalidOperationException("RuntimeState cannot be delivered through machine turns.");

            var decision = _turnActivityGate.Evaluate(
                new RailContext("local", AgentName, RailHook.BeforeTurn,
                    null, null, new Dictionary<string, string>(),
                    protocolAttachments.Count), true);

            if (!decision.Allowed)
            {
                _backchannelQueue.RequestHardStop();
                _agentEngine.AppendBackchannelLog("RAIL_BLOCK",
                    $"[TurnActivity] {decision.Observation}");
                NotifyFlightDeckState();
                throw new InvalidOperationException(decision.Observation);
            }
        }

        IsBusy = true;
        ErrorMessage = null;
        _cts = new CancellationTokenSource();

        var attachmentsList = protocolAttachments?.ToList() ?? PendingAttachments.ToList();
        if (protocolAttachments == null)
            PendingAttachments.Clear();

        var agentRoleName = _agentEngine.Service != null
            ? $"Agent ({_agentEngine.Service.ProviderName})"
            : $"Agent ({_agentEngine.Settings.ActiveAIServiceProvider ?? "Disconnected"})";

        var userMsg = new ChatMessage 
        { 
            Role = "USER", 
            Text = text,
            Attachments = attachmentsList
        };

        var agentMsg = new ChatMessage 
        { 
            Role = agentRoleName, 
            Text = "", 
            IsThinking = true, 
            ThinkingStatus = "Thinking..." 
        };

        Messages.Add(userMsg);
        Messages.Add(agentMsg);

        _agentEngine.AppendChatLog("USER", text);

        var progress = new Progress<string>(update =>
        {
            System.Windows.Application.Current?.Dispatcher.Invoke(() =>
            {
                agentMsg.ThinkingStatus = update;
                StatusText = update;
            });
        });

        string? responseText = null;

        try
        {
            if (_agentEngine.Service is BaseGeminiAIService geminiService && (attachmentsList == null || attachmentsList.Count == 0))
            {
                await foreach (var chunk in geminiService.StreamMessageAsync(text, progress: progress, cancellationToken: _cts.Token))
                {
                    agentMsg.Text += chunk;
                }
            }
            else
            {
                agentMsg.Text = await _agentEngine.SendMessageAsync(text, attachmentsList, cancellationToken: _cts.Token, status: progress);
            }

            responseText = agentMsg.Text;
            _agentEngine.AppendChatLog(agentRoleName, agentMsg.Text);
        }
        catch (OperationCanceledException)
        {
            if (string.IsNullOrWhiteSpace(agentMsg.Text))
            {
                agentMsg.Text = "[Generation stopped by user]";
            }
            else
            {
                agentMsg.Text += " [Stopped]";
            }
            _agentEngine.AppendChatLog(agentRoleName, agentMsg.Text);

            if (protocolAttachments != null)
                throw;
        }
        catch (Exception ex)
        {
            ErrorMessage = ex.ToString();
            if (string.IsNullOrWhiteSpace(agentMsg.Text))
            {
                Messages.Remove(agentMsg);
            }

            if (protocolAttachments != null)
                throw;
        }
        finally
        {
            _cts?.Dispose();
            _cts = null;
            IsBusy = false;
            StatusText = null;
            agentMsg.IsThinking = false;
        }

        // Process response outside finally so IsBusy is completely reset first
        if (!string.IsNullOrWhiteSpace(responseText))
        {
            // The reply to the boot-identity handshake prompt legitimately has no action to take,
            // but can run long enough (echoing back the injected identity variables) to false-fire
            // AgentResponseProtocolHandler's "forgot the marker" recovery nudge - confirmed
            // 2026-09-12 with Spock. Recognizing it here, from the outbound prompt we ourselves
            // just sent, is a structural signal rather than a guess at the LLM's reply content.
            var isBootAckTurn = text.StartsWith(AgentBackchannelCommandHandler.BootIdentityPromptMarker, StringComparison.Ordinal);

            // Parse any embedded [COMMAND] or [PASS:] blocks generated by the agent and enqueue them
            var embeddedCmd = AgentResponseProtocolHandler.ParseEmbeddedCommand(responseText, AgentName, isBootAckTurn);

           // if (embeddedCmd != null && (embeddedCmd.Attachments.Count > 0 || embeddedCmd.Payload != null))
            //{
                if (embeddedCmd != null)
                {
                    _backchannelQueue.Enqueue(embeddedCmd);
                }

                //await _protocolHandler.ProcessResponseAsync(responseText, waitForFollowUp);
            //}
        }
    }

    public async Task QueryActiveDirectoryAsync()
    {
        await SendMessageAsync("ActiveDirectory?");
        var lastReply = Messages.LastOrDefault(m => m.Role.StartsWith("Agent"))?.Text?.Trim();
        if (!string.IsNullOrWhiteSpace(lastReply))
        {
            ActiveDirectory = lastReply.Trim('`', '"', ' ');
        }
    }

    public async Task SendBackchannelMessageAsync(string text)
    {
        if (string.IsNullOrWhiteSpace(text) && PendingBackchannelAttachments.Count == 0) return;

        IsBackchannelBusy = true;
        var attachmentsList = PendingBackchannelAttachments.ToList();
        PendingBackchannelAttachments.Clear();

        BackchannelMessages.Add(new ChatMessage
        {
            Role = "BACKCHANNEL_IN",
            Text = text,
            Attachments = attachmentsList
        });

        _agentEngine.AppendBackchannelLog("BACKCHANNEL_IN", text);

        try
        {
            var commands = BackchannelCommand.Parse(text, null); // attachmentsList);
            foreach (var cmd in commands)
            {
                if (!string.IsNullOrWhiteSpace(cmd.Command))
                {
                    if (string.IsNullOrWhiteSpace(cmd.From))
                        cmd.From = AgentName;

                    _backchannelQueue.Enqueue(cmd);
                }
            }

            foreach(var attachment in attachmentsList)
            {
                var rootDir = AgentEngine.GetRootDirectory();
                var qualifiedPath = Path.Combine(rootDir, attachment.FilePath + "");
                var json = File.ReadAllText(qualifiedPath);
                var commands2 = BackchannelCommand.Parse(json, null);
                foreach (var cmd in commands2)
                {
                    if (string.IsNullOrWhiteSpace(cmd.From))
                        cmd.From = AgentName;

                    _backchannelQueue.Enqueue(cmd);
                    
                }
            }
        }
        catch (Exception ex)
        {
            _agentEngine.AppendBackchannelLog("BACKCHANNEL_PARSE_ERROR", ex.ToString());
            BackchannelMessages.Add(new ChatMessage
            {
                Role = "BACKCHANNEL_ERROR",
                Text = $"Parse error: {ex.ToString()}"
            });
        }

        await Task.CompletedTask;
        IsBackchannelBusy = false;
    }

    public void EnqueueExternalCommand(BackchannelCommand cmd)
    {
        _backchannelQueue.Enqueue(cmd);
    }

    private async Task NotifyBackchannelUIAsync(string role, string text)
    {
        await System.Windows.Application.Current.Dispatcher.InvokeAsync(() =>
        {
            BackchannelMessages.Add(new ChatMessage
            {
                Role = role,
                Text = text
            });
        });
    }

    public bool IsFlightDeckSuspended => _backchannelQueue.IsSuspended;

    public string FlightDeckButtonLabel =>
        IsFlightDeckSuspended ? "Held - Recover" : "Flight Deck";

    public IReadOnlyList<long> FlightDeckPending()
        => _backchannelQueue.PendingSequences();

    public IReadOnlyList<long> FlightDeckInFlight()
        => _backchannelQueue.InFlightSequences();

    public string? FlightDeckError => _backchannelQueue.LastError;

    private void NotifyFlightDeckState()
    {
        var dispatcher = System.Windows.Application.Current?.Dispatcher;
        if (dispatcher != null && !dispatcher.CheckAccess())
        {
            if (!dispatcher.HasShutdownStarted)
                dispatcher.BeginInvoke(new Action(NotifyFlightDeckState));
            return;
        }

        OnPropertyChanged(nameof(IsFlightDeckSuspended));
        OnPropertyChanged(nameof(FlightDeckButtonLabel));
        OnPropertyChanged(nameof(CanStop));
    }

    public void PauseFlightDeck()
    {
        _backchannelQueue.Suspend();
        NotifyFlightDeckState();
    }

    public void ResolveFlightDeckCommand(long sequence)
    {
        _backchannelQueue.ResolveInFlight(sequence);
        NotifyFlightDeckState();
    }

    public void ResumeFlightDeck()
    {
        _turnActivityGate.Resume();
        _backchannelQueue.Resume();
        NotifyFlightDeckState();
    }

    public void Stop()
    {
        try
        {
            _backchannelQueue.RequestHardStop();
            _agentEngine.AppendBackchannelLog(
                "FLIGHT_DECK_STOP", "Human hard stop requested.");
        }
        catch (Exception ex)
        {
            ErrorMessage = ex.Message;
        }
        finally
        {
            _cts?.Cancel();
            NotifyFlightDeckState();
        }
    }

    public void DismissError() => ErrorMessage = null;

    public void ClearTranscript()
    {
        Messages.Clear();
        ErrorMessage = null;
        //_agentEngine.ClearHistory();
        //_agentEngine.InitializeService();
    }

    private void OnPropertyChanged([CallerMemberName] string? propertyName = null)
        => PropertyChanged?.Invoke(this, new PropertyChangedEventArgs(propertyName));

    public void Dispose()
    {
        _cts?.Cancel();
        _cts?.Dispose();
        _cts = null;
        _backchannelQueue.Dispose();
        _agentEngine.Dispose();
    }
}
````

## Dashboard/Views/AgentView.xaml
````text
<UserControl x:Class="Dashboard.Views.AgentView"
             xmlns="http://schemas.microsoft.com/winfx/2006/xaml/presentation"
             xmlns:x="http://schemas.microsoft.com/winfx/2006/xaml"
             xmlns:mc="http://schemas.openxmlformats.org/markup-compatibility/2006" 
             xmlns:d="http://schemas.microsoft.com/expression/blend/2008"
             xmlns:views="clr-namespace:Dashboard.Views"
             mc:Ignorable="d" 
             d:DesignHeight="700" d:DesignWidth="850"
             HorizontalAlignment="Stretch"
             VerticalAlignment="Stretch">

    <UserControl.Resources>
        <BooleanToVisibilityConverter x:Key="BoolToVis"/>

        <Style x:Key="PauseToggleStyle" TargetType="ToggleButton">
            <Setter Property="Height" Value="28"/>
            <Setter Property="Padding" Value="10,0"/>
            <Setter Property="Cursor" Value="Hand"/>
            <Setter Property="FontSize" Value="12"/>
            <Setter Property="FontWeight" Value="SemiBold"/>
            <Setter Property="Foreground" Value="#34D399"/>
            <Setter Property="Background" Value="#064E3B"/>
            <Setter Property="BorderBrush" Value="#10B981"/>
            <Setter Property="BorderThickness" Value="1"/>
            <Setter Property="Template">
                <Setter.Value>
                    <ControlTemplate TargetType="ToggleButton">
                        <Border x:Name="Bd"
                                Background="{TemplateBinding Background}"
                                BorderBrush="{TemplateBinding BorderBrush}"
                                BorderThickness="{TemplateBinding BorderThickness}"
                                CornerRadius="4"
                                Padding="{TemplateBinding Padding}">
                            <ContentPresenter HorizontalAlignment="Center" VerticalAlignment="Center"/>
                        </Border>
                        <ControlTemplate.Triggers>
                            <Trigger Property="IsChecked" Value="True">
                                <Setter TargetName="Bd" Property="Background" Value="#451A03"/>
                                <Setter TargetName="Bd" Property="BorderBrush" Value="#F59E0B"/>
                                <Setter Property="Foreground" Value="#FCD34D"/>
                            </Trigger>
                            <Trigger Property="IsMouseOver" Value="True">
                                <Setter TargetName="Bd" Property="Opacity" Value="0.88"/>
                            </Trigger>
                        </ControlTemplate.Triggers>
                    </ControlTemplate>
                </Setter.Value>
            </Setter>
        </Style>

        <Style x:Key="BubbleContainerStyle" TargetType="Border">
            <Setter Property="CornerRadius" Value="10"/>
            <Setter Property="Padding" Value="14,10"/>
            <Setter Property="Margin" Value="4,4"/>
            <Setter Property="MaxWidth" Value="680"/>
            <Setter Property="HorizontalAlignment" Value="Left"/>
            <Setter Property="Background" Value="{StaticResource SurfaceDark}"/>
            <Setter Property="BorderBrush" Value="{StaticResource BorderDark}"/>
            <Setter Property="BorderThickness" Value="1"/>
            <Style.Triggers>
                <DataTrigger Binding="{Binding Role}" Value="USER">
                    <Setter Property="HorizontalAlignment" Value="Right"/>
                    <Setter Property="Background" Value="#1E3A8A"/>
                    <Setter Property="BorderBrush" Value="#3B82F6"/>
                    <Setter Property="BorderThickness" Value="1"/>
                </DataTrigger>
                <DataTrigger Binding="{Binding Role}" Value="BACKCHANNEL_IN">
                    <Setter Property="HorizontalAlignment" Value="Right"/>
                    <Setter Property="Background" Value="#064E3B"/>
                    <Setter Property="BorderBrush" Value="#10B981"/>
                    <Setter Property="BorderThickness" Value="1"/>
                </DataTrigger>
            </Style.Triggers>
        </Style>

        <Style x:Key="HeaderIconButton" TargetType="Button">
            <Setter Property="Width" Value="32"/>
            <Setter Property="Height" Value="28"/>
            <Setter Property="Background" Value="{StaticResource SurfaceDark}"/>
            <Setter Property="Foreground" Value="#D1D5DB"/>
            <Setter Property="BorderBrush" Value="{StaticResource BorderDark}"/>
            <Setter Property="BorderThickness" Value="1"/>
            <Setter Property="Cursor" Value="Hand"/>
            <Setter Property="FontSize" Value="13"/>
            <Setter Property="Template">
                <Setter.Value>
                    <ControlTemplate TargetType="Button">
                        <Border Background="{TemplateBinding Background}" BorderBrush="{TemplateBinding BorderBrush}" BorderThickness="{TemplateBinding BorderThickness}" CornerRadius="4">
                            <ContentPresenter HorizontalAlignment="Center" VerticalAlignment="Center"/>
                        </Border>
                    </ControlTemplate>
                </Setter.Value>
            </Setter>
        </Style>

        <ControlTemplate x:Key="DarkComboBoxToggleButton" TargetType="ToggleButton">
            <Border x:Name="TemplateRoot" Background="#2D2D30" BorderBrush="#3F3F46" BorderThickness="1" CornerRadius="4">
                <Grid>
                    <Grid.ColumnDefinitions><ColumnDefinition Width="*"/><ColumnDefinition Width="30"/></Grid.ColumnDefinitions>
                    <Path x:Name="Arrow" Grid.Column="1" HorizontalAlignment="Center" VerticalAlignment="Center" Data="M 0 0 L 4 4 L 8 0 Z" Fill="#A0A0A0"/>
                </Grid>
            </Border>
            <ControlTemplate.Triggers>
                <Trigger Property="IsMouseOver" Value="True"><Setter TargetName="TemplateRoot" Property="BorderBrush" Value="#007ACC"/><Setter TargetName="Arrow" Property="Fill" Value="#FFFFFF"/></Trigger>
                <Trigger Property="IsChecked" Value="True"><Setter TargetName="TemplateRoot" Property="BorderBrush" Value="#007ACC"/><Setter TargetName="Arrow" Property="Fill" Value="#FFFFFF"/></Trigger>
            </ControlTemplate.Triggers>
        </ControlTemplate>

        <Style x:Key="DarkComboBoxStyle" TargetType="ComboBox">
            <Setter Property="Foreground" Value="#FFFFFF"/>
            <Setter Property="FontSize" Value="12"/>
            <Setter Property="Height" Value="28"/>
            <Setter Property="Template">
                <Setter.Value>
                    <ControlTemplate TargetType="ComboBox">
                        <Grid>
                            <ToggleButton Name="ToggleButton" Template="{StaticResource DarkComboBoxToggleButton}" Focusable="False"
                                          IsChecked="{Binding Path=IsDropDownOpen, Mode=TwoWay, RelativeSource={RelativeSource TemplatedParent}}" ClickMode="Press"/>
                            <ContentPresenter Name="ContentSite" IsHitTestVisible="False" Content="{TemplateBinding SelectionBoxItem}"
                                              ContentTemplate="{TemplateBinding SelectionBoxItemTemplate}" ContentTemplateSelector="{TemplateBinding ItemTemplateSelector}"
                                              Margin="10,0,30,0" VerticalAlignment="Center" HorizontalAlignment="Left"/>
                            <Popup Name="Popup" Placement="Bottom" IsOpen="{TemplateBinding IsDropDownOpen}" AllowsTransparency="True" Focusable="False" PopupAnimation="Slide">
                                <Grid Name="DropDown" MinWidth="{TemplateBinding ActualWidth}" MaxHeight="{TemplateBinding MaxDropDownHeight}" SnapsToDevicePixels="True">
                                    <Border Name="DropDownBorder" Background="#252526" BorderBrush="#3F3F46" BorderThickness="1" CornerRadius="4" Margin="0,2,0,0"/>
                                    <ScrollViewer Margin="4,6" SnapsToDevicePixels="True"><StackPanel IsItemsHost="True" KeyboardNavigation.DirectionalNavigation="Contained"/></ScrollViewer>
                                </Grid>
                            </Popup>
                        </Grid>
                    </ControlTemplate>
                </Setter.Value>
            </Setter>
        </Style>

        <Style x:Key="DarkComboBoxItemStyle" TargetType="ComboBoxItem">
            <Setter Property="HorizontalContentAlignment" Value="Left"/>
            <Setter Property="VerticalContentAlignment" Value="Center"/>
            <Setter Property="Padding" Value="8,5"/>
            <Setter Property="Foreground" Value="#FFFFFF"/>
            <Setter Property="Background" Value="Transparent"/>
            <Setter Property="Template">
                <Setter.Value>
                    <ControlTemplate TargetType="ComboBoxItem">
                        <Border x:Name="ItemBorder" Background="{TemplateBinding Background}" CornerRadius="4" Padding="{TemplateBinding Padding}">
                            <ContentPresenter HorizontalAlignment="{TemplateBinding HorizontalContentAlignment}" VerticalAlignment="{TemplateBinding VerticalContentAlignment}"/>
                        </Border>
                        <ControlTemplate.Triggers>
                            <Trigger Property="IsHighlighted" Value="True"><Setter TargetName="ItemBorder" Property="Background" Value="{StaticResource SurfaceDark}"/></Trigger>
                            <Trigger Property="IsSelected" Value="True"><Setter TargetName="ItemBorder" Property="Background" Value="#1E3A8A"/></Trigger>
                        </ControlTemplate.Triggers>
                    </ControlTemplate>
                </Setter.Value>
            </Setter>
        </Style>

        <Style x:Key="SendButtonStyle" TargetType="Button">
            <Setter Property="Foreground" Value="#FFFFFF"/>
            <Setter Property="FontWeight" Value="SemiBold"/>
            <Setter Property="Cursor" Value="Hand"/>
            <Setter Property="Template">
                <Setter.Value>
                    <ControlTemplate TargetType="Button">
                        <Border x:Name="BtnBorder" Background="{StaticResource AccentBlue}" CornerRadius="5" BorderThickness="0">
                            <ContentPresenter HorizontalAlignment="Center" VerticalAlignment="Center"/>
                        </Border>
                        <ControlTemplate.Triggers>
                            <Trigger Property="IsEnabled" Value="False"><Setter TargetName="BtnBorder" Property="Background" Value="#3F3F46"/><Setter Property="Foreground" Value="#9CA3AF"/><Setter Property="Opacity" Value="0.4"/></Trigger>
                            <Trigger Property="IsMouseOver" Value="True"><Setter TargetName="BtnBorder" Property="Opacity" Value="0.9"/></Trigger>
                        </ControlTemplate.Triggers>
                    </ControlTemplate>
                </Setter.Value>
            </Setter>
        </Style>

        <Style x:Key="StopButtonStyle" TargetType="Button">
            <Setter Property="Foreground" Value="#E5E7EB"/>
            <Setter Property="FontWeight" Value="SemiBold"/>
            <Setter Property="Cursor" Value="Hand"/>
            <Setter Property="Template">
                <Setter.Value>
                    <ControlTemplate TargetType="Button">
                        <Border x:Name="BtnBorder" Background="#3F3F46" CornerRadius="5" BorderThickness="0">
                            <ContentPresenter HorizontalAlignment="Center" VerticalAlignment="Center"/>
                        </Border>
                        <ControlTemplate.Triggers>
                            <Trigger Property="IsEnabled" Value="True"><Setter TargetName="BtnBorder" Property="Background" Value="#7F1D1D"/><Setter Property="Foreground" Value="#FCA5A5"/></Trigger>
                            <Trigger Property="IsEnabled" Value="False"><Setter Property="Foreground" Value="#9CA3AF"/><Setter Property="Opacity" Value="0.4"/></Trigger>
                        </ControlTemplate.Triggers>
                    </ControlTemplate>
                </Setter.Value>
            </Setter>
        </Style>

        <Style x:Key="MenuItemButtonStyle" TargetType="Button">
            <Setter Property="Background" Value="Transparent"/>
            <Setter Property="Foreground" Value="#FFFFFF"/>
            <Setter Property="HorizontalContentAlignment" Value="Left"/>
            <Setter Property="Padding" Value="10,8"/>
            <Setter Property="FontSize" Value="12"/>
            <Setter Property="BorderThickness" Value="0"/>
            <Setter Property="Cursor" Value="Hand"/>
            <Setter Property="Template">
                <Setter.Value>
                    <ControlTemplate TargetType="Button">
                        <Border x:Name="Border" Background="{TemplateBinding Background}" Padding="{TemplateBinding Padding}" CornerRadius="4">
                            <ContentPresenter/>
                        </Border>
                        <ControlTemplate.Triggers>
                            <Trigger Property="IsMouseOver" Value="True"><Setter TargetName="Border" Property="Background" Value="#007ACC"/></Trigger>
                        </ControlTemplate.Triggers>
                    </ControlTemplate>
                </Setter.Value>
            </Setter>
        </Style>
    </UserControl.Resources>

    <Grid Margin="16">
        <Grid.RowDefinitions>
            <RowDefinition Height="Auto"/>
            <RowDefinition Height="Auto"/>
            <RowDefinition Height="Auto"/>
            <RowDefinition Height="*"/>
            <RowDefinition Height="Auto"/>
            <RowDefinition Height="Auto"/>
            <RowDefinition Height="Auto"/>
            <RowDefinition Height="Auto"/>
        </Grid.RowDefinitions>

        <!-- Top Header & Controls -->
        <Border Grid.Row="0" Background="{StaticResource BgDark}" BorderBrush="{StaticResource BorderDark}" BorderThickness="1" CornerRadius="8" Padding="12,8" Margin="0,0,0,8">
            <DockPanel LastChildFill="False">
                <StackPanel Orientation="Horizontal" DockPanel.Dock="Left" VerticalAlignment="Center">
                    <TextBlock Text="{Binding AgentName}" FontWeight="Bold" FontSize="15" Foreground="{StaticResource TextPrimary}" Margin="0,0,8,0"/>
                    <TextBlock Text="{Binding ActiveProvider}" Foreground="{StaticResource TextMuted}" FontSize="12" VerticalAlignment="Center"/>
                </StackPanel>

                <StackPanel Orientation="Horizontal" DockPanel.Dock="Right" VerticalAlignment="Center">
                    <TextBlock Text="Model:" Foreground="{StaticResource TextMuted}" VerticalAlignment="Center" Margin="0,0,6,0" FontSize="12"/>
                    <ComboBox ItemsSource="{Binding AvailableModels}" SelectedItem="{Binding SelectedModel, Mode=TwoWay}"
                              Width="180" Height="28" Style="{StaticResource DarkComboBoxStyle}" ItemContainerStyle="{StaticResource DarkComboBoxItemStyle}"/>

                    <ToggleButton Content="{Binding PauseButtonLabel}"
                                  IsChecked="{Binding IsPaused, Mode=TwoWay}"
                                  Style="{StaticResource PauseToggleStyle}"
                                  Margin="6,0,0,0"
                                  ToolTip="Pause or resume this agent (saved to agent config)"/>
                    
                    <Button Content="Clear" Width="54" Height="28" Margin="6,0,0,0" Background="{StaticResource SurfaceDark}" Foreground="{StaticResource TextMuted}" BorderBrush="{StaticResource BorderDark}" Cursor="Hand" Click="OnClearClick"/>
                    
                    <Button Content="🪪" ToolTip="Agent Identity" Style="{StaticResource HeaderIconButton}" Margin="6,0,0,0" Click="OnIdentityClick"/>
                    <Button Content="⚙" ToolTip="AI Provider Settings" Style="{StaticResource HeaderIconButton}" Margin="4,0,0,0" Click="OnSettingsClick"/>
                </StackPanel>
            </DockPanel>
        </Border>

        <!-- Slide-Down Drawer for Configuration / Identity -->
        <Border x:Name="DrawerHost" Grid.Row="1" Visibility="Collapsed" Margin="0,0,0,8">
            <views:AgentConfigurationView x:Name="ConfigEditor"/>
        </Border>

        <!-- Error Banner -->
        <Border Grid.Row="2" Background="#5C1D1D" BorderBrush="#EF4444" BorderThickness="1" CornerRadius="6" Padding="12,8" Margin="0,0,0,8" Visibility="{Binding HasError, Converter={StaticResource BoolToVis}, FallbackValue=Collapsed}">
            <DockPanel>
                <Button Content="✕" DockPanel.Dock="Right" Width="24" Height="24" Background="Transparent" Foreground="#FFFFFF" BorderThickness="0" FontWeight="Bold" Cursor="Hand" Click="OnErrorDismissClick"/>
                <TextBlock Text="{Binding ErrorMessage}" Foreground="#FFFFFF" FontWeight="SemiBold" FontSize="13" TextWrapping="Wrap" VerticalAlignment="Center"/>
            </DockPanel>
        </Border>

        <!-- Main Chat Transcript -->
        <RichTextBox x:Name="MessagesList" Grid.Row="3"
                     IsReadOnly="True" IsReadOnlyCaretVisible="False"
                     VerticalScrollBarVisibility="Auto" HorizontalScrollBarVisibility="Disabled"
                     Background="{StaticResource InputBg}" BorderBrush="{StaticResource BorderDark}" BorderThickness="1"
                     Padding="8" Margin="0,0,0,8">
            <FlowDocument PagePadding="0"/>
        </RichTextBox>

        <!-- Main Attachment Shelf -->
        <ItemsControl Grid.Row="4" ItemsSource="{Binding PendingAttachments}" Margin="0,0,0,6">
            <ItemsControl.ItemsPanel>
                <ItemsPanelTemplate><WrapPanel/></ItemsPanelTemplate>
            </ItemsControl.ItemsPanel>
            <ItemsControl.ItemTemplate>
                <DataTemplate>
                    <Border Background="#252526" BorderBrush="#3F3F46" BorderThickness="1" CornerRadius="6" Padding="6,4" Margin="0,0,8,6">
                        <StackPanel Orientation="Horizontal" VerticalAlignment="Center">
                            <Image Source="{Binding PreviewThumbnail}" Width="22" Height="22" Margin="0,0,6,0" Visibility="{Binding IsImage, Converter={StaticResource BoolToVis}}"/>
                            <TextBlock Text="{Binding DisplayName}" Foreground="#E5E7EB" FontSize="12" VerticalAlignment="Center" MaxWidth="160" TextTrimming="CharacterEllipsis"/>
                            <Button Content="✕" Margin="6,0,0,0" Width="18" Height="18" Background="Transparent" Foreground="#9CA3AF" BorderThickness="0" Cursor="Hand" FontWeight="Bold" FontSize="10" Click="OnRemoveAttachmentClick"/>
                        </StackPanel>
                    </Border>
                </DataTemplate>
            </ItemsControl.ItemTemplate>
        </ItemsControl>

        <!-- Main Input Bar -->
        <Grid Grid.Row="5">
            <Grid.ColumnDefinitions>
                <ColumnDefinition Width="Auto"/>
                <ColumnDefinition Width="*"/>
                <ColumnDefinition Width="Auto"/>
                <ColumnDefinition Width="Auto"/>
            </Grid.ColumnDefinitions>

            <Grid Grid.Column="0" Margin="0,0,8,0">
                <Button x:Name="BtnAttach" Content="+" Width="40" Height="40"
                        Background="#2D2D30" Foreground="#E5E7EB" FontSize="18" FontWeight="Bold"
                        BorderBrush="#3F3F46" BorderThickness="1" Cursor="Hand"
                        Click="OnAttachButtonClick"/>

                <Popup x:Name="AttachPopup" PlacementTarget="{Binding ElementName=BtnAttach}" Placement="Top" StaysOpen="False" AllowsTransparency="True">
                    <Border Background="#252526" BorderBrush="#3F3F46" BorderThickness="1" CornerRadius="6" Padding="4" Margin="0,0,0,4">
                        <StackPanel Width="160">
                            <Button Content="📁 Local File" Style="{StaticResource MenuItemButtonStyle}" Click="OnSelectLocalFileClick"/>
                            <Button Content="☁ Google Drive" Style="{StaticResource MenuItemButtonStyle}" Click="OnSelectGoogleDriveClick"/>
                            <Button Content="🤖 ChatGPT Library" Style="{StaticResource MenuItemButtonStyle}" Click="OnSelectChatGPTLibraryClick"/>
                        </StackPanel>
                    </Border>
                </Popup>
            </Grid>

            <TextBox x:Name="MessageInput" Grid.Column="1" 
                     MinHeight="40" MaxHeight="140"
                     Padding="12,8" VerticalContentAlignment="Top"
                     AcceptsReturn="True" TextWrapping="Wrap"
                     VerticalScrollBarVisibility="Auto"
                     Background="{StaticResource InputBg}" BorderBrush="{StaticResource BorderDark}" 
                     CaretBrush="{StaticResource TextPrimary}" Foreground="{StaticResource TextPrimary}" 
                     FontSize="14" KeyDown="OnInputKeyDown" PreviewKeyDown="OnInputPreviewKeyDown"/>
            <Button Grid.Column="2" Content="Send" Width="88" Height="40" Margin="10,0,0,0" Style="{StaticResource SendButtonStyle}" IsEnabled="{Binding CanSend}" Click="OnSendClick"/>
            <StackPanel Grid.Column="3" Orientation="Horizontal">
                <Button Content="{Binding FlightDeckButtonLabel}" Width="110" Height="40" Margin="8,0,0,0" Background="{StaticResource SurfaceDark}" Foreground="{StaticResource TextPrimary}" BorderBrush="{StaticResource BorderDark}" Click="OnFlightDeckClick" ToolTip="Pause or recover autonomous command execution"/>
                <Button Content="Stop" Width="72" Height="40" Margin="8,0,0,0" Style="{StaticResource StopButtonStyle}" Click="OnStopClick" ToolTip="Hard stop autonomous execution and cancel the active turn"/>
            </StackPanel>
        </Grid>

        <!-- Backchannel Drawer Toggle Button -->
        <Border Grid.Row="6" Margin="0,8,0,0">
            <Button x:Name="BtnToggleBackchannel" Height="26"
                    Background="#1E1E1E" Foreground="#9CA3AF" BorderBrush="#3F3F46" BorderThickness="1"
                    FontSize="11" FontWeight="SemiBold" Cursor="Hand" Click="OnToggleBackchannelClick">
                <Button.Style>
                    <Style TargetType="Button">
                        <Setter Property="Content" Value="▲ Backchannel Monitor"/>
                        <Style.Triggers>
                            <DataTrigger Binding="{Binding IsBackchannelExpanded}" Value="True">
                                <Setter Property="Content" Value="▼ Collapse Backchannel"/>
                            </DataTrigger>
                        </Style.Triggers>
                    </Style>
                </Button.Style>
            </Button>
        </Border>

        <!-- Slide-Up Backchannel Drawer Panel -->
        <Border x:Name="BackchannelDrawer" Grid.Row="7"
                Visibility="{Binding IsBackchannelExpanded, Converter={StaticResource BoolToVis}}"
                Background="#181818" BorderBrush="#3F3F46" BorderThickness="1" CornerRadius="6"
                Padding="10" Margin="0,6,0,0" Height="260">
            <Grid>
                <Grid.RowDefinitions>
                    <RowDefinition Height="Auto"/>
                    <RowDefinition Height="*"/>
                    <RowDefinition Height="Auto"/>
                    <RowDefinition Height="Auto"/>
                </Grid.RowDefinitions>

                <DockPanel Grid.Row="0" Margin="0,0,0,6">
                    <TextBlock Text="⚡ BACKCHANNEL RAW IO" FontWeight="Bold" FontSize="11" Foreground="#10B981" VerticalAlignment="Center"/>
                    <TextBlock Text="{Binding AgentName, StringFormat='{}Target: {0}'}" Foreground="#6B7280" FontSize="11" DockPanel.Dock="Right" VerticalAlignment="Center"/>
                </DockPanel>

                <!-- Backchannel Transcript -->
                <RichTextBox x:Name="BackchannelList" Grid.Row="1"
                             IsReadOnly="True" IsReadOnlyCaretVisible="False"
                             VerticalScrollBarVisibility="Auto" HorizontalScrollBarVisibility="Disabled"
                             Background="#111827" BorderBrush="#374151" BorderThickness="1"
                             Padding="6" Margin="0,0,0,6">
                    <FlowDocument PagePadding="0"/>
                </RichTextBox>

                <!-- Backchannel Pending Attachments -->
                <ItemsControl Grid.Row="2" ItemsSource="{Binding PendingBackchannelAttachments}" Margin="0,0,0,4">
                    <ItemsControl.ItemsPanel>
                        <ItemsPanelTemplate><WrapPanel/></ItemsPanelTemplate>
                    </ItemsControl.ItemsPanel>
                    <ItemsControl.ItemTemplate>
                        <DataTemplate>
                            <Border Background="#252526" BorderBrush="#3F3F46" BorderThickness="1" CornerRadius="4" Padding="4,2" Margin="0,0,6,4">
                                <StackPanel Orientation="Horizontal" VerticalAlignment="Center">
                                    <TextBlock Text="{Binding DisplayName}" Foreground="#E5E7EB" FontSize="11" VerticalAlignment="Center" MaxWidth="140" TextTrimming="CharacterEllipsis"/>
                                    <Button Content="✕" Margin="4,0,0,0" Width="16" Height="16" Background="Transparent" Foreground="#9CA3AF" BorderThickness="0" Cursor="Hand" FontWeight="Bold" FontSize="9" Click="OnRemoveBackchannelAttachmentClick"/>
                                </StackPanel>
                            </Border>
                        </DataTemplate>
                    </ItemsControl.ItemTemplate>
                </ItemsControl>

                <!-- Backchannel Input Bar -->
                <Grid Grid.Row="3">
                    <Grid.ColumnDefinitions>
                        <ColumnDefinition Width="Auto"/>
                        <ColumnDefinition Width="*"/>
                        <ColumnDefinition Width="Auto"/>
                    </Grid.ColumnDefinitions>

                    <Grid Grid.Column="0" Margin="0,0,6,0">
                        <Button x:Name="BtnBackchannelAttach" Content="+" Width="32" Height="32"
                                Background="#2D2D30" Foreground="#E5E7EB" FontSize="16" FontWeight="Bold"
                                BorderBrush="#3F3F46" BorderThickness="1" Cursor="Hand"
                                Click="OnBackchannelAttachButtonClick"/>

                        <Popup x:Name="BackchannelAttachPopup" PlacementTarget="{Binding ElementName=BtnBackchannelAttach}" Placement="Top" StaysOpen="False" AllowsTransparency="True">
                            <Border Background="#252526" BorderBrush="#3F3F46" BorderThickness="1" CornerRadius="6" Padding="4" Margin="0,0,0,4">
                                <StackPanel Width="160">
                                    <Button Content="📁 Local File" Style="{StaticResource MenuItemButtonStyle}" Click="OnSelectBackchannelLocalFileClick"/>
                                    <Button Content="☁ Google Drive" Style="{StaticResource MenuItemButtonStyle}" Click="OnSelectBackchannelGoogleDriveClick"/>
                                    <Button Content="🤖 ChatGPT Library" Style="{StaticResource MenuItemButtonStyle}" Click="OnSelectBackchannelChatGPTLibraryClick"/>
                                </StackPanel>
                            </Border>
                        </Popup>
                    </Grid>

                    <TextBox x:Name="BackchannelInput" Grid.Column="1" 
                             MinHeight="36" MaxHeight="120"
                             Padding="8,6" VerticalContentAlignment="Top"
                             AcceptsReturn="True" TextWrapping="Wrap"
                             VerticalScrollBarVisibility="Auto"
                             Background="#111827" BorderBrush="#374151" 
                             CaretBrush="{StaticResource TextPrimary}" Foreground="#E5E7EB"
                             FontFamily="Consolas" FontSize="12" 
                             KeyDown="OnBackchannelInputKeyDown"/>

                    <Button Grid.Column="2" Content="Send" Width="68" Height="32" Margin="6,0,0,0"
                            Style="{StaticResource SendButtonStyle}" IsEnabled="{Binding CanSendBackchannel}"
                            Click="OnSendBackchannelClick"/>
                </Grid>
            </Grid>
        </Border>
    </Grid>
</UserControl>

````

## Dashboard/Views/AgentView.xaml.cs
````text
using System.Windows;
using System.Windows.Controls;
using System.Windows.Documents;
using System.Windows.Input;
using System.Windows.Media;
using System.Windows.Threading;
using Dashboard.Models;
using Dashboard.Services.Storage;
using Dashboard.ViewModels;

namespace Dashboard.Views;

public partial class AgentView : UserControl
{
    private bool _isIdentityOpen;
    private bool _isSettingsOpen;
    private bool _isBackchannelOpen;

    // MessagesList (RichTextBox) live-render state: one Paragraph per ChatMessage, kept in sync
    // via that message's PropertyChanged rather than data-binding (RichTextBox/FlowDocument can't
    // bind an ItemTemplate the way ListBox could).
    private readonly Dictionary<ChatMessage, Paragraph> _messageParagraphs = new();
    private const int MaxVisibleMessages = 300;
    private const int TrimBatchSize = 50;
    private Brush? _roleBrush;
    private Brush? _thinkingBrush;
    private Brush? _textBrush;

    // BackchannelList (RichTextBox) live-render state - same pattern as MessagesList above, kept
    // as a separate dictionary/constants since the two transcripts are independent controls.
    private readonly Dictionary<ChatMessage, Paragraph> _backchannelParagraphs = new();
    private static readonly Brush BackchannelTextBrush = CreateFrozenBrush(0xE5, 0xE7, 0xEB);

    private static Brush CreateFrozenBrush(byte r, byte g, byte b)
    {
        var brush = new SolidColorBrush(Color.FromRgb(r, g, b));
        brush.Freeze();
        return brush;
    }

    // Calling RichTextBox.ScrollToEnd() right after adding/mutating a Paragraph can run before
    // WPF's own layout pass has caught up with the new content (Dispatcher's default "Normal"
    // priority is actually higher than the Render/layout priority), so it scrolls against a
    // stale extent and lands short of the true bottom - looks like it "scrolled to the top of
    // the last message" instead of past it. Queuing at ContextIdle (below Render/Loaded/Input)
    // makes it run only once layout has settled, which fixes that without touching anything else.
    private void ScrollTranscriptToEnd(RichTextBox box)
    {
        Dispatcher.InvokeAsync(() => box.ScrollToEnd(), DispatcherPriority.ContextIdle);
    }

    public AgentView()
    {
        InitializeComponent();
        DataContextChanged += OnDataContextChanged;
    }

    private void OnDataContextChanged(object sender, DependencyPropertyChangedEventArgs e)
    {
        if (e.OldValue is AgentViewModel oldVm)
        {
            oldVm.Messages.CollectionChanged -= OnMessagesCollectionChanged;
            oldVm.BackchannelMessages.CollectionChanged -= OnBackchannelMessagesCollectionChanged;
        }

        if (e.NewValue is AgentViewModel newVm)
        {
            newVm.Messages.CollectionChanged += OnMessagesCollectionChanged;
            newVm.BackchannelMessages.CollectionChanged += OnBackchannelMessagesCollectionChanged;
        }

        RebuildMessagesDocument(e.NewValue as AgentViewModel);
        RebuildBackchannelDocument(e.NewValue as AgentViewModel);

        BindCurrentAgent();
    }

    private void OnMessagesCollectionChanged(object? sender, System.Collections.Specialized.NotifyCollectionChangedEventArgs e)
    {
        switch (e.Action)
        {
            case System.Collections.Specialized.NotifyCollectionChangedAction.Add:
                if (e.NewItems != null)
                {
                    foreach (ChatMessage msg in e.NewItems)
                    {
                        AppendMessageParagraph(msg);
                    }
                    ScrollTranscriptToEnd(MessagesList);
                }
                break;

            case System.Collections.Specialized.NotifyCollectionChangedAction.Remove:
                if (e.OldItems != null)
                {
                    foreach (ChatMessage msg in e.OldItems)
                    {
                        RemoveMessageParagraph(msg);
                    }
                }
                break;

            case System.Collections.Specialized.NotifyCollectionChangedAction.Reset:
                RebuildMessagesDocument(DataContext as AgentViewModel);
                break;
        }
    }

    private void RebuildMessagesDocument(AgentViewModel? vm)
    {
        foreach (var msg in _messageParagraphs.Keys.ToList())
        {
            msg.PropertyChanged -= OnChatMessagePropertyChanged;
        }
        _messageParagraphs.Clear();
        MessagesList.Document.Blocks.Clear();

        if (vm == null) return;

        foreach (var msg in vm.Messages)
        {
            AppendMessageParagraph(msg);
        }

        ScrollTranscriptToEnd(MessagesList);
    }

    private void AppendMessageParagraph(ChatMessage msg)
    {
        _roleBrush ??= (Brush)FindResource("TextMuted");
        _thinkingBrush ??= (Brush)FindResource("AccentBlue");
        _textBrush ??= (Brush)FindResource("TextPrimary");

        var paragraph = new Paragraph { Margin = new Thickness(0, 0, 0, 14), Tag = msg };
        MessagesList.Document.Blocks.Add(paragraph);
        _messageParagraphs[msg] = paragraph;

        msg.PropertyChanged += OnChatMessagePropertyChanged;

        RefreshMessageParagraph(msg);
        TrimMessagesIfNeeded();
    }

    private void RemoveMessageParagraph(ChatMessage msg)
    {
        if (_messageParagraphs.TryGetValue(msg, out var paragraph))
        {
            msg.PropertyChanged -= OnChatMessagePropertyChanged;
            MessagesList.Document.Blocks.Remove(paragraph);
            _messageParagraphs.Remove(msg);
        }
    }

    private void OnChatMessagePropertyChanged(object? sender, System.ComponentModel.PropertyChangedEventArgs e)
    {
        if (sender is ChatMessage msg)
        {
            Dispatcher.Invoke(() => RefreshMessageParagraph(msg));
        }
    }

    // Rebuilds one message's paragraph content from its current state. Cheap enough to redo in
    // full on every change (role/thinking-status/text) rather than tracking individual Run refs.
    private void RefreshMessageParagraph(ChatMessage msg)
    {
        if (!_messageParagraphs.TryGetValue(msg, out var paragraph)) return;

        paragraph.Inlines.Clear();

        paragraph.Inlines.Add(new Run(msg.Role) { FontWeight = FontWeights.Bold, FontSize = 11, Foreground = _roleBrush });
        paragraph.Inlines.Add(new LineBreak());

        if (msg.IsThinking)
        {
            paragraph.Inlines.Add(new Run($"● {msg.ThinkingStatus}") { FontWeight = FontWeights.SemiBold, FontSize = 11, Foreground = _thinkingBrush });
            paragraph.Inlines.Add(new LineBreak());
        }

        if (msg.Attachments is { Count: > 0 })
        {
            var names = string.Join("   ", msg.Attachments.Select(a => $"📎 {a.DisplayName}"));
            paragraph.Inlines.Add(new Run(names) { FontSize = 11, Foreground = _roleBrush });
            paragraph.Inlines.Add(new LineBreak());
        }

        paragraph.Inlines.Add(new Run(msg.Text) { FontSize = 13, Foreground = _textBrush });

        // Follow the growing tail during streaming (many Text updates per reply), not just the
        // one scroll fired when the message was first (still empty) added - otherwise the view
        // stays pinned at the top of the newest message while its content grows past the bottom
        // of the viewport. Only when it's actually the last message, so an update to an older
        // one (unlikely today, but the dictionary makes it possible) never yanks the view down.
        if (MessagesList.Document.Blocks.LastBlock == paragraph)
        {
            ScrollTranscriptToEnd(MessagesList);
        }
    }

    private void TrimMessagesIfNeeded()
    {
        var blocks = MessagesList.Document.Blocks;
        if (blocks.Count <= MaxVisibleMessages) return;

        foreach (var block in blocks.Take(TrimBatchSize).ToList())
        {
            if (block is Paragraph { Tag: ChatMessage msg })
            {
                msg.PropertyChanged -= OnChatMessagePropertyChanged;
                _messageParagraphs.Remove(msg);
            }
            blocks.Remove(block);
        }
    }

    private void OnBackchannelMessagesCollectionChanged(object? sender, System.Collections.Specialized.NotifyCollectionChangedEventArgs e)
    {
        switch (e.Action)
        {
            case System.Collections.Specialized.NotifyCollectionChangedAction.Add:
                if (e.NewItems != null)
                {
                    foreach (ChatMessage msg in e.NewItems)
                    {
                        AppendBackchannelParagraph(msg);
                    }
                    ScrollTranscriptToEnd(BackchannelList);
                }
                break;

            case System.Collections.Specialized.NotifyCollectionChangedAction.Remove:
                if (e.OldItems != null)
                {
                    foreach (ChatMessage msg in e.OldItems)
                    {
                        RemoveBackchannelParagraph(msg);
                    }
                }
                break;

            case System.Collections.Specialized.NotifyCollectionChangedAction.Reset:
                RebuildBackchannelDocument(DataContext as AgentViewModel);
                break;
        }
    }

    private void RebuildBackchannelDocument(AgentViewModel? vm)
    {
        foreach (var msg in _backchannelParagraphs.Keys.ToList())
        {
            msg.PropertyChanged -= OnBackchannelChatMessagePropertyChanged;
        }
        _backchannelParagraphs.Clear();
        BackchannelList.Document.Blocks.Clear();

        if (vm == null) return;

        foreach (var msg in vm.BackchannelMessages)
        {
            AppendBackchannelParagraph(msg);
        }

        ScrollTranscriptToEnd(BackchannelList);
    }

    private void AppendBackchannelParagraph(ChatMessage msg)
    {
        _roleBrush ??= (Brush)FindResource("TextMuted");
        _thinkingBrush ??= (Brush)FindResource("AccentBlue");

        var paragraph = new Paragraph { Margin = new Thickness(0, 0, 0, 10), Tag = msg };
        BackchannelList.Document.Blocks.Add(paragraph);
        _backchannelParagraphs[msg] = paragraph;

        msg.PropertyChanged += OnBackchannelChatMessagePropertyChanged;

        RefreshBackchannelParagraph(msg);
        TrimBackchannelMessagesIfNeeded();
    }

    private void RemoveBackchannelParagraph(ChatMessage msg)
    {
        if (_backchannelParagraphs.TryGetValue(msg, out var paragraph))
        {
            msg.PropertyChanged -= OnBackchannelChatMessagePropertyChanged;
            BackchannelList.Document.Blocks.Remove(paragraph);
            _backchannelParagraphs.Remove(msg);
        }
    }

    private void OnBackchannelChatMessagePropertyChanged(object? sender, System.ComponentModel.PropertyChangedEventArgs e)
    {
        if (sender is ChatMessage msg)
        {
            Dispatcher.Invoke(() => RefreshBackchannelParagraph(msg));
        }
    }

    // Same "cheap full rebuild per change" approach as RefreshMessageParagraph. Font/size match
    // the old bubble's TextBlocks (10pt bold role, 12pt Consolas body) rather than the main
    // chat's, since this is the raw-IO monitor, not the chat transcript.
    private void RefreshBackchannelParagraph(ChatMessage msg)
    {
        if (!_backchannelParagraphs.TryGetValue(msg, out var paragraph)) return;

        paragraph.Inlines.Clear();

        paragraph.Inlines.Add(new Run(msg.Role) { FontWeight = FontWeights.Bold, FontSize = 10, Foreground = _roleBrush });
        paragraph.Inlines.Add(new LineBreak());

        if (msg.IsThinking)
        {
            paragraph.Inlines.Add(new Run($"● {msg.ThinkingStatus}") { FontWeight = FontWeights.SemiBold, FontSize = 10, Foreground = _thinkingBrush });
            paragraph.Inlines.Add(new LineBreak());
        }

        paragraph.Inlines.Add(new Run(msg.Text) { FontSize = 12, FontFamily = new FontFamily("Consolas"), Foreground = BackchannelTextBrush });

        // Same follow-the-tail fix as RefreshMessageParagraph.
        if (BackchannelList.Document.Blocks.LastBlock == paragraph)
        {
            ScrollTranscriptToEnd(BackchannelList);
        }
    }

    private void TrimBackchannelMessagesIfNeeded()
    {
        var blocks = BackchannelList.Document.Blocks;
        if (blocks.Count <= MaxVisibleMessages) return;

        foreach (var block in blocks.Take(TrimBatchSize).ToList())
        {
            if (block is Paragraph { Tag: ChatMessage msg })
            {
                msg.PropertyChanged -= OnBackchannelChatMessagePropertyChanged;
                _backchannelParagraphs.Remove(msg);
            }
            blocks.Remove(block);
        }
    }

    private void BindCurrentAgent()
    {
        if (DataContext is AgentViewModel vm && vm.Settings != null)
        {
            ConfigEditor.Bind(
                vm.Settings,
                vm.AgentName,
                (settings, replaceService) =>
                {
                    vm.SaveConfiguration(replaceService, persistToFile: false);
                },
                onSaveRequested: () =>
                {
                    return vm.SaveConfiguration(replaceService: true, persistToFile: true);
                });
        }
    }

    private void OnToggleBackchannelClick(object sender, RoutedEventArgs e)
    {
        if (DataContext is AgentViewModel vm)
        {
            vm.IsBackchannelExpanded = !vm.IsBackchannelExpanded;

            if (vm.IsBackchannelExpanded)
            {
                ScrollTranscriptToEnd(BackchannelList);
            }
        }
    }

    private void OnAttachButtonClick(object sender, RoutedEventArgs e)
    {
        AttachPopup.IsOpen = !AttachPopup.IsOpen;
    }

    private async void OnSelectLocalFileClick(object sender, RoutedEventArgs e)
    {
        AttachPopup.IsOpen = false;
        await ImportAttachmentsAsync("Local", isBackchannel: false);
    }

    private async void OnSelectGoogleDriveClick(object sender, RoutedEventArgs e)
    {
        AttachPopup.IsOpen = false;
        await ImportAttachmentsAsync("GoogleDrive", isBackchannel: false);
    }

    private async void OnSelectChatGPTLibraryClick(object sender, RoutedEventArgs e)
    {
        AttachPopup.IsOpen = false;
        await ImportAttachmentsAsync("ChatGPTLibrary", isBackchannel: false);
    }

    private void OnBackchannelAttachButtonClick(object sender, RoutedEventArgs e)
    {
        BackchannelAttachPopup.IsOpen = !BackchannelAttachPopup.IsOpen;
    }

    private async void OnSelectBackchannelLocalFileClick(object sender, RoutedEventArgs e)
    {
        BackchannelAttachPopup.IsOpen = false;
        await ImportAttachmentsAsync("Local", isBackchannel: true);
    }

    private async void OnSelectBackchannelGoogleDriveClick(object sender, RoutedEventArgs e)
    {
        BackchannelAttachPopup.IsOpen = false;
        await ImportAttachmentsAsync("GoogleDrive", isBackchannel: true);
    }

    private async void OnSelectBackchannelChatGPTLibraryClick(object sender, RoutedEventArgs e)
    {
        BackchannelAttachPopup.IsOpen = false;
        await ImportAttachmentsAsync("ChatGPTLibrary", isBackchannel: true);
    }

    private async Task ImportAttachmentsAsync(string providerName, bool isBackchannel)
    {
        if (DataContext is not AgentViewModel vm) return;

        try
        {
            var provider = StorageProviderFactory.Create(providerName);
            var files = await provider.SelectFilesAsync();
            if (files != null)
            {
                foreach (var f in files)
                {
                    if (isBackchannel)
                        vm.AddBackchannelAttachment(f);
                    else
                        vm.AddAttachment(f);
                }
            }
        }
        catch (Exception ex)
        {
            MessageBox.Show(ex.ToString(), $"{providerName} Storage Error", MessageBoxButton.OK, MessageBoxImage.Warning);
        }
    }

    private void OnRemoveAttachmentClick(object sender, RoutedEventArgs e)
    {
        if (sender is Button btn && btn.DataContext is AttachmentItem item && DataContext is AgentViewModel vm)
        {
            vm.RemoveAttachment(item);
        }
    }

    private void OnRemoveBackchannelAttachmentClick(object sender, RoutedEventArgs e)
    {
        if (sender is Button btn && btn.DataContext is AttachmentItem item && DataContext is AgentViewModel vm)
        {
            vm.RemoveBackchannelAttachment(item);
        }
    }

    private async void OnInputPreviewKeyDown(object sender, KeyEventArgs e)
    {
        // 1. Paste image from clipboard
        if (e.Key == Key.V && (Keyboard.Modifiers & ModifierKeys.Control) == ModifierKeys.Control)
        {
            if (Clipboard.ContainsImage())
            {
                var bitmap = Clipboard.GetImage();
                if (bitmap != null && DataContext is AgentViewModel vm)
                {
                    e.Handled = true;
                    var item = AttachmentItem.FromClipboardBitmap(bitmap);
                    vm.AddAttachment(item);
                }
            }
            return;
        }

        // 2. Regular Enter sends; Shift+Enter creates a new line
        if (e.Key == Key.Enter)
        {
            if ((Keyboard.Modifiers & ModifierKeys.Shift) == 0)
            {
                e.Handled = true;
                if (DataContext is AgentViewModel vm && (!string.IsNullOrWhiteSpace(MessageInput.Text) || vm.PendingAttachments.Count > 0) && vm.CanSend)
                {
                    var text = MessageInput.Text;
                    MessageInput.Clear();
                    await vm.SendMessageAsync(text);
                }
            }
        }
    }

    private void OnIdentityClick(object sender, RoutedEventArgs e)
    {
        if (_isIdentityOpen)
        {
            DrawerHost.Visibility = Visibility.Collapsed;
            _isIdentityOpen = false;
        }
        else
        {
            if (DataContext is AgentViewModel vm)
                vm.RefreshFromDisk();

            BindCurrentAgent();
            ConfigEditor.ShowIdentityMode(true);
            DrawerHost.Visibility = Visibility.Visible;
            _isIdentityOpen = true;
            _isSettingsOpen = false;
        }
    }

    private void OnSettingsClick(object sender, RoutedEventArgs e)
    {
        if (_isSettingsOpen)
        {
            DrawerHost.Visibility = Visibility.Collapsed;
            _isSettingsOpen = false;
        }
        else
        {
            if (DataContext is AgentViewModel vm)
                vm.RefreshFromDisk();

            BindCurrentAgent();
            ConfigEditor.ShowIdentityMode(false);
            DrawerHost.Visibility = Visibility.Visible;
            _isSettingsOpen = true;
            _isIdentityOpen = false;
        }
    }

    private async void OnSendClick(object sender, RoutedEventArgs e)
    {
        if (DataContext is AgentViewModel vm && (!string.IsNullOrWhiteSpace(MessageInput.Text) || vm.PendingAttachments.Count > 0))
        {
            var text = MessageInput.Text;
            MessageInput.Clear();
            await vm.SendMessageAsync(text);
        }
    }

    private async void OnSendBackchannelClick(object sender, RoutedEventArgs e)
    {
        if (DataContext is AgentViewModel vm && (!string.IsNullOrWhiteSpace(BackchannelInput.Text) || vm.PendingBackchannelAttachments.Count > 0))
        {
            var text = BackchannelInput.Text;
            BackchannelInput.Clear();
            await vm.SendBackchannelMessageAsync(text);
        }
    }

    private void OnFlightDeckClick(object sender, RoutedEventArgs e)
    {
        if (DataContext is not AgentViewModel vm)
            return;

        try
        {
            if (!vm.IsFlightDeckSuspended)
            {
                vm.PauseFlightDeck();
                return;
            }

            var pending = vm.FlightDeckPending();
            var inflight = vm.FlightDeckInFlight();

            var directory = System.IO.Path.Combine(
                Dashboard.Engines.AgentEngine.GetRootDirectory(),
                "RuntimeState", "Backchannel", vm.ConfigFileName);

            if (inflight.Count > 0)
            {
                var answer = System.Windows.MessageBox.Show(
                    $"Agent: {vm.AgentName}\n" +
                    $"Pending: {pending.Count}\n" +
                    $"Unresolved: {string.Join(", ", inflight)}\n\n" +
                    $"Inspect the in-flight records in:\n{directory}\n\n" +
                    "Select Yes only after inspecting and reconciling the interrupted work. " +
                    "The records will be preserved as resolved. Execution will remain suspended.",
                    "Flight Deck - Resolve interrupted work",
                    MessageBoxButton.YesNo,
                    MessageBoxImage.Warning,
                    MessageBoxResult.No);

                if (answer == MessageBoxResult.Yes)
                {
                    foreach (var sequence in inflight)
                        vm.ResolveFlightDeckCommand(sequence);
                }

                return;
            }

            var resume = System.Windows.MessageBox.Show(
                $"Agent: {vm.AgentName}\nPending commands: {pending.Count}\n\n" +
                "Confirm that the agent context and outstanding commands are ready to continue.",
                "Flight Deck - Resume",
                MessageBoxButton.YesNo,
                MessageBoxImage.Question,
                MessageBoxResult.No);

            if (resume == MessageBoxResult.Yes)
                vm.ResumeFlightDeck();
        }
        catch (Exception ex)
        {
            System.Windows.MessageBox.Show(
                ex.Message, "Flight Deck",
                MessageBoxButton.OK, MessageBoxImage.Warning);
        }
    }

    private void OnStopClick(object sender, RoutedEventArgs e)
    {
        if (DataContext is AgentViewModel vm)
            vm.Stop();
    }

    private void OnInputKeyDown(object sender, KeyEventArgs e)
    {
        // Handled via PreviewKeyDown above
    }

/*     private async void OnInputKeyDown(object sender, KeyEventArgs e)
    {
        if (e.Key == Key.Enter && (Keyboard.Modifiers & ModifierKeys.Shift) == 0)
        {
            e.Handled = true;
            if (DataContext is AgentViewModel vm && (!string.IsNullOrWhiteSpace(MessageInput.Text) || vm.PendingAttachments.Count > 0) && vm.CanSend)
            {
                var text = MessageInput.Text;
                MessageInput.Clear();
                await vm.SendMessageAsync(text);
            }
        }
    }
 */
    private async void OnBackchannelInputKeyDown(object sender, KeyEventArgs e)
    {
        if (e.Key == Key.Enter && (Keyboard.Modifiers & ModifierKeys.Shift) == 0)
        {
            e.Handled = true;
            if (DataContext is AgentViewModel vm && (!string.IsNullOrWhiteSpace(BackchannelInput.Text) || vm.PendingBackchannelAttachments.Count > 0) && vm.CanSendBackchannel)
            {
                var text = BackchannelInput.Text;
                BackchannelInput.Clear();
                await vm.SendBackchannelMessageAsync(text);
            }
        }
    }

    private void OnClearClick(object sender, RoutedEventArgs e)
    {
        if (DataContext is AgentViewModel vm)
            vm.ClearTranscript();
    }

    private void OnErrorDismissClick(object sender, RoutedEventArgs e)
    {
        if (DataContext is AgentViewModel vm)
            vm.DismissError();
    }
}
````

## Dashboard/Engines/DurableBackchannelInbox.cs
````text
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

````

## Dashboard/Engines/DurableBackchannelConsumer.cs
````text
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

````

## Dashboard/Engines/Rails/TurnActivityRail.cs
````text
namespace Dashboard.Engines.Rails;

public sealed class TurnActivityRail : IFlightDeckRail
{
    private readonly TimeProvider _clock;
    private readonly int _threshold;
    private readonly TimeSpan _window;
    private readonly Queue<long> _turns = new();
    private readonly object _sync = new();
    private long? _lastObservation;

    public string Name => "TurnActivity";

    public IReadOnlyList<RailHook> Hooks { get; } =
        [RailHook.BeforeTurn];

    public TurnActivityRail(
        int threshold = 12,
        TimeSpan? window = null,
        TimeProvider? clock = null)
    {
        _threshold = threshold;
        _window = window ?? TimeSpan.FromMinutes(10);
        _clock = clock ?? TimeProvider.System;

        if (_threshold < 1)
            throw new ArgumentOutOfRangeException(nameof(threshold));

        if (_window <= TimeSpan.Zero)
            throw new ArgumentOutOfRangeException(nameof(window));
    }

    public RailResult Evaluate(RailContext context)
    {
        if (context.Hook != RailHook.BeforeTurn)
            return RailResult.Pass();

        lock (_sync)
        {
            var now = _clock.GetTimestamp();

            while (_turns.Count > 0 &&
                   _clock.GetElapsedTime(_turns.Peek(), now) > _window)
            {
                _turns.Dequeue();
            }

            _turns.Enqueue(now);

            while (_turns.Count > _threshold)
                _turns.Dequeue();

            if (_turns.Count < _threshold)
                return RailResult.Pass();

            if (_lastObservation.HasValue &&
                _clock.GetElapsedTime(_lastObservation.Value, now) < _window)
            {
                return RailResult.Pass();
            }

            _lastObservation = now;

            return RailResult.Fail(
                $"At least {_threshold} turns within " +
                $"{_window.TotalMinutes:g} minutes. " +
                "Sustained activity observed; no intervention.");
        }
    }
}

````

## Dashboard/Engines/Rails/TurnActivityGate.cs
````text
namespace Dashboard.Engines.Rails;

public sealed record TurnGateDecision(
    bool Allowed,
    bool NewlyBlocked = false,
    string? Observation = null);

public sealed class TurnActivityGate
{
    private readonly object _sync = new();
    private readonly int _threshold;
    private readonly TimeSpan _window;
    private readonly TimeProvider _clock;
    private readonly RailFailAction _mode;

    private TurnActivityRail _rail;
    private bool _blocked;
    private string? _reason;

    public TurnActivityGate(
        RailFailAction mode = RailFailAction.LogOnly,
        int threshold = 12,
        TimeSpan? window = null,
        TimeProvider? clock = null)
    {
        if (mode != RailFailAction.LogOnly &&
            mode != RailFailAction.Block)
            throw new ArgumentOutOfRangeException(nameof(mode));

        _mode = mode;
        _threshold = threshold;
        _window = window ?? TimeSpan.FromMinutes(10);
        _clock = clock ?? TimeProvider.System;

        _rail = new TurnActivityRail(
            _threshold, _window, _clock);
    }

    public bool IsBlocked
    {
        get
        {
            lock (_sync)
                return _blocked;
        }
    }

    public TurnGateDecision Evaluate(
        RailContext context, bool isMachineTurn)
    {
        if (!isMachineTurn || context.Hook != RailHook.BeforeTurn)
            return new(true);

        lock (_sync)
        {
            if (_blocked)
                return new(false, false, _reason);

            var result = _rail.Evaluate(context);

            if (result.Passed)
                return new(true);

            if (_mode == RailFailAction.LogOnly)
                return new(true, false, result.Reason);

            _blocked = true;

            _reason =
                $"Machine activity threshold reached: " +
                $"{_threshold} requests within " +
                $"{_window.TotalMinutes:g} minutes. " +
                "Explicit human recovery required.";

            return new(false, true, _reason);
        }
    }

    public void Resume()
    {
        lock (_sync)
        {
            _rail = new TurnActivityRail(
                _threshold, _window, _clock);

            _blocked = false;
            _reason = null;
        }
    }
}

````

## Dashboard/Engines/Rails/FlightDeckRails.cs
````text
namespace Dashboard.Engines.Rails;

public enum RailHook
{
    BeforeTurn,
    BeforeCommand,
    AfterCommand,
    AfterTurn
}

public enum RailFailAction
{
    Block,
    PauseWorkspace,
    LogOnly,
    RejectAndReturn,
    Custom
}

public sealed record RailContext(
    string WorkspaceId,
    string AgentName,
    RailHook Hook,
    string? CommandName,
    string? Payload,
    IReadOnlyDictionary<string, string> StateSnapshot,
    int AttachmentCount = 0
);

public sealed record RailResult(
    bool Passed,
    string? Reason = null,
    IReadOnlyDictionary<string, string>? Details = null
)
{
    public static RailResult Pass() => new(true);

    public static RailResult Fail(string reason, IReadOnlyDictionary<string, string>? details = null)
        => new(false, reason, details);
}

public interface IFlightDeckRail
{
    string Name { get; }
    IReadOnlyList<RailHook> Hooks { get; }
    RailResult Evaluate(RailContext context);
}

public sealed class NonEmptyPayloadRail : IFlightDeckRail
{
    private static readonly HashSet<string> _payloadOptionalCommands = new(StringComparer.OrdinalIgnoreCase)
    {
        "boot_identity",
        "load_current_artifact",
        "do_job",
        "job"
    };

    public string Name => "NonEmptyPayload";
    public IReadOnlyList<RailHook> Hooks { get; } = [RailHook.BeforeCommand];

    public RailResult Evaluate(RailContext context)
    {
        if (!string.IsNullOrWhiteSpace(context.CommandName) &&
            _payloadOptionalCommands.Contains(context.CommandName))
        {
            return RailResult.Pass();
        }

        if (string.Equals(context.CommandName, "chat_request", StringComparison.OrdinalIgnoreCase) &&
            context.AttachmentCount > 0)
        {
            return RailResult.Pass();
        }

        return string.IsNullOrWhiteSpace(context.Payload)
            ? RailResult.Fail($"Empty payload for command '{context.CommandName ?? "unknown"}'.")
            : RailResult.Pass();
    }
}

````

## Dashboard/Engines/AgentEngine.cs
````text
using System.IO;
using System.Text.Json;
using Dashboard.Models;
using Dashboard.Models.Settings;
using Dashboard.Services.AIServices;

namespace Dashboard.Engines;

public sealed class AgentEngine : IDisposable
{
    private IAIService? _service;
    private string? _sourceFilePath;
    private readonly object _logLock = new();

    public string Name { get; private set; }
    public AgentSettings Settings { get; private set; }
    public IAIService? Service => _service;
    public string? SourceFilePath => _sourceFilePath;

    public AgentEngine(string name, AgentSettings settings, string? sourceFilePath = null)
    {
        Name = string.IsNullOrWhiteSpace(name) ? "Agent Engine" : name.Trim();
        Settings = settings ?? throw new ArgumentNullException(nameof(settings));
        _sourceFilePath = NormalizePath(sourceFilePath);
        InitializeService();
    }

    public static AgentEngine FromConfigFile(string agentName, string configFilePath)
    {
        var resolvedPath = ResolvePath(configFilePath, agentName);
        if (!File.Exists(resolvedPath))
            throw new FileNotFoundException($"Agent configuration file not found: {resolvedPath}");

        var json = File.ReadAllText(resolvedPath);
        var settings = JsonSerializer.Deserialize<AgentSettings>(json, new JsonSerializerOptions
        {
            PropertyNameCaseInsensitive = true
        }) ?? new AgentSettings();

        return new AgentEngine(agentName, settings, resolvedPath);
    }

    public void ReloadFromDisk()
    {
        var targetPath = !string.IsNullOrWhiteSpace(_sourceFilePath) && File.Exists(_sourceFilePath)
            ? _sourceFilePath
            : ResolvePath($"{Name}.json", Name);

        if (!File.Exists(targetPath)) return;

        var json = File.ReadAllText(targetPath);
        var settings = JsonSerializer.Deserialize<AgentSettings>(json, new JsonSerializerOptions
        {
            PropertyNameCaseInsensitive = true
        });

        if (settings != null)
        {
            Settings = settings;
            _sourceFilePath = NormalizePath(targetPath);
            InitializeService();
        }
    }

    public void InitializeService()
    {
        _service?.Dispose();
        _service = null;
        _service = AIServiceFactory.Create(Settings.SelectedProvider, Settings);
    }

    public async Task<string> SendMessageAsync(
        string userMessage,
        IEnumerable<AttachmentItem>? attachments = null,
        CancellationToken cancellationToken = default,
        IProgress<string>? status = null)
    {
        if (_service == null)
            throw new InvalidOperationException("Agent does not have an active AI service. Check API keys and provider configuration.");

        var requestAttachments = attachments?.ToList() ?? new List<AttachmentItem>();

        const int timeoutSeconds = 120;
        using var timeoutCts = new CancellationTokenSource(TimeSpan.FromSeconds(timeoutSeconds));
        using var linkedCts = CancellationTokenSource.CreateLinkedTokenSource(cancellationToken, timeoutCts.Token);

        try
        {
            return await _service.SendMessageAsync(userMessage, requestAttachments, linkedCts.Token, status);
        }
        catch (OperationCanceledException) when (timeoutCts.IsCancellationRequested)
        {
            throw new TimeoutException($"The request to {_service.ProviderName} timed out after {timeoutSeconds} seconds. Check network and credentials.");
        }
    }

    public void AppendChatLog(string role, string text)
    {
        try
        {
            var logsDir = GetAgentLogsDirectory();
            Directory.CreateDirectory(logsDir);
            var logFilePath = NormalizePath(Path.Combine(logsDir, $"{Name}_chat.log"));

            var timestamp = DateTime.Now.ToString("yyyy-MM-dd HH:mm:ss");
            var entry = $"[{timestamp}] [{role}]{Environment.NewLine}{text}{Environment.NewLine}{new string('-', 60)}{Environment.NewLine}";

            lock (_logLock)
            {
                File.AppendAllText(logFilePath, entry);
            }
        }
        catch
        {
            // Ignore logging errors
        }
    }

    public void AppendBackchannelLog(string role, string text)
    {
        try
        {
            var logsDir = GetAgentLogsDirectory();
            Directory.CreateDirectory(logsDir);
            var logFilePath = NormalizePath(Path.Combine(logsDir, $"{Name}_backchannel.log"));

            var timestamp = DateTime.Now.ToString("yyyy-MM-dd HH:mm:ss");
            var entry = $"[{timestamp}] [{role}]{Environment.NewLine}{text}{Environment.NewLine}{new string('-', 60)}{Environment.NewLine}";

            lock (_logLock)
            {
                File.AppendAllText(logFilePath, entry);
            }
        }
        catch
        {
            // Ignore logging errors
        }
    }

    public void ClearHistory() => _service?.ClearHistory();

    public void Dispose()
    {
        _service?.Dispose();
        _service = null;
    }

    public string SaveSettings(string? directoryPath = null)
    {
        string targetPath;

        if (!string.IsNullOrWhiteSpace(directoryPath))
        {
            targetPath = NormalizePath(Path.Combine(directoryPath, $"{Name}.json"));
        }
        else if (!string.IsNullOrWhiteSpace(_sourceFilePath))
        {
            targetPath = _sourceFilePath;
        }
        else
        {
            var configsDir = GetAgentConfigsDirectory();
            Directory.CreateDirectory(configsDir);
            targetPath = NormalizePath(Path.Combine(configsDir, $"{Name}.json"));
        }

        var dir = Path.GetDirectoryName(targetPath);
        if (!string.IsNullOrWhiteSpace(dir))
            Directory.CreateDirectory(dir);

        var json = JsonSerializer.Serialize(Settings, new JsonSerializerOptions
        {
            WriteIndented = true
        });

        File.WriteAllText(targetPath, json);
        _sourceFilePath = targetPath;
        return _sourceFilePath;
    }

    public static string GetAgentConfigsDirectory()
    {
        var root = GetRootDirectory();
        var target = Path.Combine(root, "Dashboard", "AgentConfigs");
        return NormalizePath(target);
    }

    public static string GetAgentLogsDirectory()
    {
        var root = GetRootDirectory();
        var target = Path.Combine(root, "Dashboard", "Agentlogs");
        return NormalizePath(target);
    }

    public static string ResolvePath(string path, string? fallbackAgentName = null)
    {
        var fileName = Path.GetFileName(path);
        if (string.IsNullOrWhiteSpace(fileName) && !string.IsNullOrWhiteSpace(fallbackAgentName))
        {
            fileName = fallbackAgentName.EndsWith(".json", StringComparison.OrdinalIgnoreCase)
                ? fallbackAgentName
                : $"{fallbackAgentName}.json";
        }

        var configsDir = GetAgentConfigsDirectory();

        if (!string.IsNullOrWhiteSpace(fileName))
        {
            var primaryCandidate = NormalizePath(Path.Combine(configsDir, fileName));
            if (File.Exists(primaryCandidate))
                return primaryCandidate;
        }

        if (Path.IsPathRooted(path) && File.Exists(path))
            return NormalizePath(path);

        var root = GetRootDirectory();
        var checks = new[]
        {
            Path.Combine(configsDir, path),
            Path.Combine(root, "AgentConfigs", path),
            Path.Combine(AppDomain.CurrentDomain.BaseDirectory, "AgentConfigs", path),
            Path.Combine(AppDomain.CurrentDomain.BaseDirectory, path)
        };

        foreach (var c in checks)
        {
            var norm = NormalizePath(c);
            if (File.Exists(norm)) return norm;

            var jsonNamed = norm.EndsWith(".json", StringComparison.OrdinalIgnoreCase) ? norm : $"{norm}.json";
            if (File.Exists(jsonNamed)) return jsonNamed;
        }

        return NormalizePath(Path.Combine(configsDir, fileName ?? path));
    }

    public static string GetRootDirectory()
    {
        try
        {
            var checks = new[]
            {
                Path.Combine(AppDomain.CurrentDomain.BaseDirectory, "appsettings.json"),
                Path.Combine(Directory.GetCurrentDirectory(), "appsettings.json"),
                Path.Combine(Directory.GetCurrentDirectory(), "Dashboard", "appsettings.json")
            };

            foreach (var cfg in checks)
            {
                if (File.Exists(cfg))
                {
                    var doc = JsonDocument.Parse(File.ReadAllText(cfg));
                    if (doc.RootElement.TryGetProperty("RootPath", out var elem))
                    {
                        var root = elem.GetString();
                        if (!string.IsNullOrWhiteSpace(root) && Directory.Exists(root))
                            return NormalizePath(root);
                    }
                }
            }
        }
        catch { }

        var current = new DirectoryInfo(AppDomain.CurrentDomain.BaseDirectory);
        while (current != null)
        {
            if (Directory.Exists(Path.Combine(current.FullName, "Dashboard", "AgentConfigs")))
                return NormalizePath(current.FullName);

            if (Directory.Exists(Path.Combine(current.FullName, "AgentConfigs")))
                return NormalizePath(current.FullName);

            current = current.Parent;
        }

        return NormalizePath(AppDomain.CurrentDomain.BaseDirectory);
    }

    public static string NormalizePath(string? path)
    {
        return string.IsNullOrWhiteSpace(path) ? string.Empty : path.Replace('\\', '/');
    }
}
````

## Dashboard/Models/Backchannel/BackchannelCommand.cs
````text
using System.IO;
using System.Text.Json;
using System.Text.Json.Serialization;
using System.Text.RegularExpressions;
using Dashboard.Engines;
using Dashboard.Models;

namespace Dashboard.Models.Backchannel;

public sealed class BackchannelCommand
{
    private static readonly JsonSerializerOptions JsonOptions = new()
    {
        PropertyNameCaseInsensitive = true
    };

    [JsonPropertyName("messageId")]
    public string MessageId { get; set; } = Guid.NewGuid().ToString("N");

    [JsonPropertyName("correlationId")]
    public string? CorrelationId { get; set; }

    [JsonPropertyName("command")]
    public string Command { get; set; } = string.Empty;

    [JsonPropertyName("from")]
    public string? From { get; set; }

    /// <summary>
    /// Target selector: agent name, designation, focus, or "all".
    /// If null, runs locally on the receiving agent.
    /// </summary>
    [JsonPropertyName("routeto")]
    public object? RouteTo { get; set; }

    [JsonPropertyName("tag")]
    public string? Tag { get; set; }

    [JsonPropertyName("jobSheet")]
    public string? JobSheet { get; set; }

    [JsonPropertyName("payload")]
    public JsonElement? Payload { get; set; }

    [JsonIgnore]
    public List<AttachmentItem> Attachments { get; set; } = new();

    /// <summary>
    /// Parses either a single JSON command object or a root array batch.
    /// </summary>
    public static List<BackchannelCommand> Parse(string json, IEnumerable<AttachmentItem>? attachments = null)
    {
        var list = new List<BackchannelCommand>();
        if (string.IsNullOrWhiteSpace(json)) return list;

        JsonDocument doc;

        try
        {
            doc = JsonDocument.Parse(json);
        }
        catch
        {
            var extractedAttachments = AgentResponseProtocolHandler.ParseFileAttachments(json);
            var combinedAttachments = (attachments?.ToList() ?? new List<AttachmentItem>()).Concat(extractedAttachments).ToList();
            
            var embeddedCmd = AgentResponseProtocolHandler.ParseEmbeddedCommand(json, "Agent");
            if (embeddedCmd != null)
            {
                embeddedCmd.Attachments.AddRange(combinedAttachments);
                list.Add(embeddedCmd);
            }
            return list;
        }

        var attachList = attachments?.ToList() ?? new List<AttachmentItem>();
        var fileAttachments = AgentResponseProtocolHandler.ParseFileAttachments(json);
        attachList.AddRange(fileAttachments);

        if (doc.RootElement.ValueKind == JsonValueKind.Array)
        {
            foreach (var elem in doc.RootElement.EnumerateArray())
            {
                var cmd = JsonSerializer.Deserialize<BackchannelCommand>(elem.GetRawText(), JsonOptions);
                if (cmd != null)
                {
                    cmd.Attachments.AddRange(attachList);
                    list.Add(cmd);
                }
            }
        }
        else if (doc.RootElement.ValueKind == JsonValueKind.Object)
        {
            var cmd = JsonSerializer.Deserialize<BackchannelCommand>(doc.RootElement.GetRawText(), JsonOptions);
            if (cmd != null)
            {
                cmd.Attachments.AddRange(attachList);
                list.Add(cmd);
            }
        }

        return list;
    }
}
````

## Dashboard/Models/AttachmentItem.cs
````text
using System.IO;
using System.Windows.Media.Imaging;

namespace Dashboard.Models;

public class AttachmentItem
{
    public string DisplayName { get; set; } = string.Empty;
    public string? FilePath { get; set; }
    public byte[]? RawBytes { get; set; }
    public string MimeType { get; set; } = "application/octet-stream";
    public bool IsImage { get; set; }
    public BitmapSource? PreviewThumbnail { get; set; }

    public static AttachmentItem FromFile(string filePath)
    {
        var ext = Path.GetExtension(filePath).ToLowerInvariant();
        var isImg = ext is ".png" or ".jpg" or ".jpeg" or ".webp" or ".bmp";
        var mime = ext switch
        {
            ".png" => "image/png",
            ".jpg" or ".jpeg" => "image/jpeg",
            ".webp" => "image/webp",
            ".bmp" => "image/bmp",
            ".pdf" => "application/pdf",
            ".json" => "application/json",
            ".txt" => "text/plain",
            ".md" => "text/markdown",
            ".cs" => "text/plain",
            ".csv" => "text/csv",
            _ => "application/octet-stream"
        };

        BitmapImage? thumb = null;
        if (isImg)
        {
            thumb = new BitmapImage();
            thumb.BeginInit();
            thumb.UriSource = new Uri(filePath, UriKind.Absolute);
            thumb.DecodePixelWidth = 48;
            thumb.CacheOption = BitmapCacheOption.OnLoad;
            thumb.EndInit();
            thumb.Freeze();
        }

        return new AttachmentItem
        {
            DisplayName = Path.GetFileName(filePath),
            FilePath = filePath,
            IsImage = isImg,
            MimeType = mime,
            PreviewThumbnail = thumb
        };
    }

    public static AttachmentItem FromClipboardBitmap(BitmapSource bitmap)
    {
        var encoder = new PngBitmapEncoder();
        encoder.Frames.Add(BitmapFrame.Create(bitmap));
        using var ms = new MemoryStream();
        encoder.Save(ms);
        var bytes = ms.ToArray();

        return new AttachmentItem
        {
            DisplayName = $"Screenshot_{DateTime.Now:HHmmss}.png",
            RawBytes = bytes,
            IsImage = true,
            MimeType = "image/png",
            PreviewThumbnail = bitmap
        };
    }
}
````

## Dashboard/ViewModels/WorkspaceViewModel.cs
````text
using System.Collections.ObjectModel;
using System.ComponentModel;
using System.IO;
using System.Runtime.CompilerServices;
using System.Text.Json;
using Dashboard.Engines;
using Dashboard.Models.Settings;

namespace Dashboard.ViewModels;

public sealed class WorkspaceViewModel : INotifyPropertyChanged, IDisposable
{
    private AgentViewModel? _selectedAgent;
    private readonly WorkspaceConfig _config;

    public string WorkspaceTitle { get; }
    public ObservableCollection<AgentViewModel> Agents { get; } = new();

    public AgentViewModel? SelectedAgent
    {
        get => _selectedAgent;
        set
        {
            if (_selectedAgent != value)
            {
                _selectedAgent = value;
                OnPropertyChanged();
            }
        }
    }

    public bool IsPaused
    {
        get => _config.IsPaused;
        set
        {
            if (_config.IsPaused != value)
            {
                _config.IsPaused = value;
                OnPropertyChanged();
                OnPropertyChanged(nameof(PauseButtonLabel));
                PersistWorkspacePausedState();

                if (!value)
                {
                    foreach (var agent in Agents)
                    {
                        if (!agent.IsPaused)
                        {
                            _ = agent.BootAgent();
                        }
                    }
                }
            }
        }
    }

    public string PauseButtonLabel => IsPaused ? "Paused" : "Active";
   
    public event PropertyChangedEventHandler? PropertyChanged;

    public WorkspaceViewModel(WorkspaceConfig config)
    {
        _config = config;
        WorkspaceTitle = config.Name;
        LoadAgents(config.AgentNames);
        WireBackchannelPeers();
    }

    private void LoadAgents(List<string> agentNames)
    {
        // An empty AgentNames list means the workspace genuinely has no agents yet —
        // e.g. a freshly created workspace from "+ New Workspace", where agents are
        // deliberately cleared. This used to fall back to auto-loading every *.json in
        // AgentConfigs, which made a brand-new empty workspace show every agent in the
        // system instead of none. That fallback is removed; empty now just means empty.
        if (agentNames == null || agentNames.Count == 0)
        {
            return;
        }

        var agentConfigsDir = AgentEngine.GetAgentConfigsDirectory();

        foreach (var agentName in agentNames)
        {
            var targetPath = Path.Combine(agentConfigsDir, $"{agentName}.json").Replace('\\', '/');
            if (File.Exists(targetPath))
            {
                TryAddAgent(agentName, targetPath);
            }
        }

        SelectedAgent = Agents.FirstOrDefault();
    }

    private void TryAddAgent(string agentName, string configPath)
    {
        try
        {
            var engine = AgentEngine.FromConfigFile(agentName, configPath);
            var vm = new AgentViewModel(engine);
            Agents.Add(vm);
        }
        catch
        {
            // Skip unreadable agent configs
        }
    }

    // --- Role mapping (temporary team assignment) ---
    // Lets a job/lesson/handoff workflow (e.g. TicTacToe) use permanent, content-level
    // role labels like "Game Host", "Player X", "Player O" as routeto targets, instead
    // of literal agent names baked into every job/lesson/handoff file. The ONLY thing
    // that ever needs to change to hand the workflow to a different team is this one
    // small mapping file (Jobs/TicTacToe_Roles.json) — nothing in AgentConfigs, and
    // nothing in the job/lesson/handoff content itself, ever needs editing again.
    // Checked first (case-insensitively) in WireBackchannelPeers below; if the file is
    // missing, unreadable, or has no entry for the selector, resolution falls straight
    // through to the existing AgentName/Designation/Focus match unchanged — so this is
    // a no-op for every other workflow that doesn't use this file.
    private const string RoleMappingRelativePath = "Jobs/RoleMapping.json";

    private Dictionary<string, string>? TryLoadRoleMapping()
    {
        try
        {
            var rootDir = AgentEngine.GetRootDirectory();
            var mappingPath = Path.Combine(rootDir, RoleMappingRelativePath).Replace('\\', '/');
            if (!File.Exists(mappingPath)) return null;

            var json = File.ReadAllText(mappingPath);
            var raw = JsonSerializer.Deserialize<Dictionary<string, string>>(json);
            return raw != null ? new Dictionary<string, string>(raw, StringComparer.OrdinalIgnoreCase) : null;
        }
        catch
        {
            // Best-effort: a missing or malformed mapping file just falls through to
            // the normal AgentName/Designation/Focus resolution below.
            return null;
        }
    }

    private void WireBackchannelPeers()
    {
        foreach (var agent in Agents)
        {
            agent.PeerResolver = (selector, sender) =>
            {
                if (string.IsNullOrWhiteSpace(selector))
                    return Enumerable.Empty<AgentViewModel>();

                var t = selector.Trim();

                if (t.Equals("all", StringComparison.OrdinalIgnoreCase) ||
                    t.Equals("broadcast", StringComparison.OrdinalIgnoreCase))
                {
                    return Agents;
                }

                // Role mapping (e.g. "Game Host" -> "Scotty2"), checked first. See the
                // comment on TryLoadRoleMapping above.
                var roleMap = TryLoadRoleMapping();
                if (roleMap != null && roleMap.TryGetValue(t, out var mappedAgentName))
                {
                    var roleMatch = Agents.FirstOrDefault(a =>
                        a.AgentName.Equals(mappedAgentName, StringComparison.OrdinalIgnoreCase));
                    if (roleMatch != null)
                        return new[] { roleMatch };
                }

                // Match by exact AgentName, Role/Designation, or Focus within this Workspace
                var match = Agents.FirstOrDefault(a =>
                    a.AgentName.Equals(t, StringComparison.OrdinalIgnoreCase) ||
                    (!string.IsNullOrWhiteSpace(a.Settings.Agent?.Designation) &&
                     a.Settings.Agent.Designation.Equals(t, StringComparison.OrdinalIgnoreCase)) ||
                    (!string.IsNullOrWhiteSpace(a.Settings.Agent?.Focus) &&
                     a.Settings.Agent.Focus.Equals(t, StringComparison.OrdinalIgnoreCase)));

                return match != null ? new[] { match } : Enumerable.Empty<AgentViewModel>();
            };
        }
    }

    public void AddAgent(AgentViewModel agentVm)
    {
        if (agentVm == null || Agents.Contains(agentVm)) return;

        Agents.Add(agentVm);
        WireBackchannelPeers();
        SelectedAgent ??= agentVm;
    }

    // --- Add Agent ---
    // Replacement for the old AgentTemplatePath/AgentTemplate.json idea (see
    // AppSettings.AgentTemplatePath — that wiring is legacy/unused now, tracked as
    // tech debt to deprecate in Fix_Backlog.md). Mirrors "+ New Workspace" exactly:
    // a required unique name, plus a "copy from" pick defaulted to DefaultAgent (our
    // system template) but able to copy any other existing agent's config instead.
    // Only Agent.Name is overridden on the copy; everything else (provider settings,
    // model lists, etc.) comes straight from whichever config was picked to copy from.
    // Agent names are global (all agent config files share one AgentConfigs folder),
    // so uniqueness is checked against every *.json in that folder, not just this
    // workspace's agents — see GetExistingAgentConfigNames().

    private const string DefaultAgentTemplateName = "DefaultAgent";

    public static List<string> GetExistingAgentConfigNames()
    {
        var dir = AgentEngine.GetAgentConfigsDirectory();
        var names = new List<string>();

        if (Directory.Exists(dir))
        {
            foreach (var file in Directory.GetFiles(dir, "*.json"))
            {
                var name = Path.GetFileNameWithoutExtension(file);
                if (!string.IsNullOrWhiteSpace(name))
                    names.Add(name);
            }
        }

        return names.OrderBy(n => n, StringComparer.OrdinalIgnoreCase).ToList();
    }

    public AgentViewModel AddNewAgent(string newAgentName, string? copyFromName = null)
    {
        if (string.IsNullOrWhiteSpace(newAgentName))
            throw new ArgumentException("Agent name is required.", nameof(newAgentName));

        newAgentName = newAgentName.Trim();
        copyFromName = string.IsNullOrWhiteSpace(copyFromName) ? DefaultAgentTemplateName : copyFromName.Trim();

        var agentConfigsDir = AgentEngine.GetAgentConfigsDirectory();
        Directory.CreateDirectory(agentConfigsDir);

        var templatePath = Path.Combine(agentConfigsDir, $"{copyFromName}.json").Replace('\\', '/');
        var newFilePath = Path.Combine(agentConfigsDir, $"{newAgentName}.json").Replace('\\', '/');

        AgentSettings? settings = null;
        if (File.Exists(templatePath))
        {
            try
            {
                var templateJson = File.ReadAllText(templatePath);
                settings = JsonSerializer.Deserialize<AgentSettings>(templateJson, new JsonSerializerOptions
                {
                    PropertyNameCaseInsensitive = true
                });
            }
            catch
            {
                // Fall back to a blank settings object if the template is corrupted
            }
        }
        settings ??= new AgentSettings();

        settings.Agent ??= new AgentIdentityConfig();
        settings.Agent.Name = newAgentName;

        var json = JsonSerializer.Serialize(settings, new JsonSerializerOptions { WriteIndented = true });
        File.WriteAllText(newFilePath, json);

        var engine = AgentEngine.FromConfigFile(newAgentName, newFilePath);
        var vm = new AgentViewModel(engine);

        AddAgent(vm);
        // AddAgent only selects if nothing was already selected — Charlie asked that
        // adding an agent always picks it, so select it explicitly here too.
        SelectedAgent = vm;

        PersistAgentNameToWorkspaceConfig(newAgentName);

        // Boot it immediately, same as every other agent gets booted on startup.
        if (!IsPaused && !vm.IsPaused)
        {
            _ = vm.BootAgent();
        }

        return vm;
    }

    private void PersistWorkspacePausedState()
    {
        try
        {
            var rootDir = AgentEngine.GetRootDirectory();
            var workspaceConfigsDir = Path.Combine(rootDir, "Dashboard", "WorkspaceConfigs").Replace('\\', '/');
            Directory.CreateDirectory(workspaceConfigsDir);
            var wsFilePath = Path.Combine(workspaceConfigsDir, $"{WorkspaceTitle}.json").Replace('\\', '/');
            var outJson = JsonSerializer.Serialize(_config, new JsonSerializerOptions { WriteIndented = true });
            File.WriteAllText(wsFilePath, outJson);
        }
        catch
        {
            // Best-effort: toggle still applies for this session
        }
    }

    private void PersistAgentNameToWorkspaceConfig(string agentName)
    {
        try
        {
            var rootDir = AgentEngine.GetRootDirectory();
            var workspaceConfigsDir = Path.Combine(rootDir, "Dashboard", "WorkspaceConfigs").Replace('\\', '/');
            Directory.CreateDirectory(workspaceConfigsDir);

            var wsFilePath = Path.Combine(workspaceConfigsDir, $"{WorkspaceTitle}.json").Replace('\\', '/');

            WorkspaceConfig? config = null;
            if (File.Exists(wsFilePath))
            {
                try
                {
                    var wsJson = File.ReadAllText(wsFilePath);
                    config = JsonSerializer.Deserialize<WorkspaceConfig>(wsJson, new JsonSerializerOptions
                    {
                        PropertyNameCaseInsensitive = true
                    });
                }
                catch
                {
                    // Fall back to a fresh config below if the file is corrupted
                }
            }
            config ??= new WorkspaceConfig { Name = WorkspaceTitle };
            config.AgentNames ??= new List<string>();

            if (!config.AgentNames.Any(n => n.Equals(agentName, StringComparison.OrdinalIgnoreCase)))
            {
                config.AgentNames.Add(agentName);
            }

            var outJson = JsonSerializer.Serialize(config, new JsonSerializerOptions { WriteIndented = true });
            File.WriteAllText(wsFilePath, outJson);
        }
        catch
        {
            // Best-effort: the agent still works for this session even if the
            // workspace config file couldn't be updated — it just won't reload on
            // next launch.
        }
    }

    // --- Delete Agent ---
    // Same pattern as Delete Workspace: only removes the agent from this workspace's
    // WorkspaceConfigs/<Title>.json AgentNames list (so it stops loading into this
    // workspace on future launches) and from the live tab strip right now. The
    // AgentConfigs/<Name>.json file itself is deliberately left on disk — Charlie may
    // want it back later, or referenced from another workspace.

    public void RemoveAgent(AgentViewModel agentVm)
    {
        if (agentVm == null || !Agents.Contains(agentVm)) return;

        var index = Agents.IndexOf(agentVm);
        Agents.Remove(agentVm);

        if (SelectedAgent == agentVm)
        {
            SelectedAgent = Agents.Count > 0
                ? Agents[Math.Min(index, Agents.Count - 1)]
                : null;
        }

        WireBackchannelPeers();

        RemoveAgentFromWorkspaceConfig(agentVm.ConfigFileName);

        agentVm.Dispose();
    }

    private void RemoveAgentFromWorkspaceConfig(string agentConfigName)
    {
        try
        {
            var rootDir = AgentEngine.GetRootDirectory();
            var workspaceConfigsDir = Path.Combine(rootDir, "Dashboard", "WorkspaceConfigs").Replace('\\', '/');
            var wsFilePath = Path.Combine(workspaceConfigsDir, $"{WorkspaceTitle}.json").Replace('\\', '/');

            if (!File.Exists(wsFilePath)) return;

            var wsJson = File.ReadAllText(wsFilePath);
            var config = JsonSerializer.Deserialize<WorkspaceConfig>(wsJson, new JsonSerializerOptions
            {
                PropertyNameCaseInsensitive = true
            });
            if (config?.AgentNames == null) return;

            config.AgentNames.RemoveAll(n => n.Equals(agentConfigName, StringComparison.OrdinalIgnoreCase));

            var outJson = JsonSerializer.Serialize(config, new JsonSerializerOptions { WriteIndented = true });
            File.WriteAllText(wsFilePath, outJson);
        }
        catch
        {
            // Best-effort: the tab still disappears for this session even if the
            // workspace config file couldn't be updated — worst case it reappears
            // on next launch.
        }
    }

    private void OnPropertyChanged([CallerMemberName] string? prop = null)
        => PropertyChanged?.Invoke(this, new PropertyChangedEventArgs(prop));

    public void Dispose()
    {
        foreach (var agent in Agents)
        {
            agent.Dispose();
        }
        Agents.Clear();
    }
}

````

## Brain/LPFastFix_Pipeline/runs/fastfix_live_001/FlightDeck_Architectural_Investigation.md
````text
# Flight Deck Architectural Investigation — KISS Intervention Recommendation

## Objective and scope

Design a minimal, safe intervention when autonomous machine activity becomes excessive, while preserving completed work and keeping human operation available. Scope covers the supplied Flight Deck rails/gate, backchannel admission and execution, protocol parsing, file/queue mutations, partial operations, restart/recovery, and human/machine boundaries. No production code or queue item was modified.

## Observations

- `AgentBackchannelQueue` is an unbounded in-memory channel with one reader. `Enqueue` has no durable acceptance result; disposal cancels waiting/processing, so not-yet-read commands are not restart-safe.
- The queue logs `QUEUE_EXEC` immediately before handler invocation and `QUEUE_COMPLETE` only after it returns. There is no durable command state machine, idempotency check, admission record, or explicit held/rejected state.
- `AgentViewModel` prevents overlapping model turns with `IsBusy`, but commands can continue to be admitted while work is active. `IsPaused` is persisted and blocks boot/model loading, yet it is not a complete backchannel admission barrier.
- Protocol parsing can produce commands from agent responses, including an append followed by a terminal follow-up command. The handler currently executes that follow-up immediately after the append, which is a consequential continuation edge.
- Routing rejection is a useful boundary: an unresolved nonblank destination is rejected without local execution and without automatic retry.
- File replacement has a strong existing local boundary: validate, write/flush a temporary file, then atomically replace; failures after replacement starts retain recovery evidence. Queue transitions use validation, expected-status checks, and the same replacement mechanism.
- `TurnActivityRail` and `TurnActivityGate` demonstrate deterministic observation, a latch, independent-agent scope, human access preservation, and explicit recovery. Their receipts report nine rail checks and ten gate checks passing, but they are research evidence, not an architectural constraint.
- The current gate's `LogOnly` mode does not intervene, and its in-memory latch/history do not survive restart. Threshold detection at `BeforeTurn` cannot by itself govern already queued commands or a command mid-operation.

## Proposed intervention state model and boundaries

Use one small, durable per-workspace/agent controller with these states:

`RUNNING -> HOLDING -> DRAINING -> PAUSED -> RECOVERING -> RUNNING`, with `ABORTED` as a terminal human-selected outcome for held work.

- **RUNNING:** admit commands subject to normal validation and execute one operation at a time.
- **HOLDING:** atomically stop admission of new machine-originated work, preserve accepted commands durably as `HELD`, and allow the current safe operation to reach a defined boundary. Human commands remain available.
- **DRAINING:** optional explicit state used only to finish the current atomic operation and record its outcome; do not start the next machine turn.
- **PAUSED:** stable human-visible latch. No machine-generated model turn, follow-up, or backchannel command may execute. Human inspection, logs, artifact retrieval, cancellation, and recovery actions remain available.
- **RECOVERING:** human has selected a recovery plan; reconcile durable command and operation records, inspect retained temporary/backup artifacts, and decide per held/in-flight item.
- **ABORTED:** held commands are retained as rejected/aborted evidence, not silently deleted or retried.

Persist state transitions and reason/correlation/time. The controller must be consulted both before queue insertion (admission) and immediately before command execution (execution fence), because commands may already be queued when intervention begins. A single controller is preferable to distributing policy across 19 deterministic checks.

Trigger policy should be configurable: activity threshold is one signal, supplemented by queue age/depth, repeated follow-ups, provider timeouts/errors, or explicit human pause. Triggering must latch; elapsed time alone must not resume work.

## Pending and incoming commands

Assign every command a correlation/message ID and durable lifecycle:

`RECEIVED -> ADMITTED -> EXECUTING -> COMMITTED`  
or `RECEIVED -> HELD`, `REJECTED`, `FAILED_RECOVERABLE`, `FAILED_FINAL`, `ABORTED`.

- On `HOLDING`/`PAUSED`, machine-originated commands are recorded as `HELD` without execution. Do not silently drop them. Manual human commands should be explicitly classified and may be admitted only for control/recovery/read-only actions; ordinary mutation commands require the same human gate.
- Commands already in the in-memory channel must encounter the execution fence and become `HELD`, not execute after the latch.
- A command arriving during `RECOVERING` remains held unless it is an explicitly authorized recovery/control command.
- Use bounded durable storage/backpressure rather than an unbounded channel. If storage is unavailable, reject with a durable/logged reason; never claim admission.
- Follow-up commands embedded in an append response must pass admission again; they must not bypass the controller merely because parsing occurred in an already executing handler.
- Preserve the existing unresolved-route rejection behavior. Do not route held work locally as a fallback.

## Partial-operation handling

Define the operation boundary as the smallest safe unit:

1. **Before side effect:** cancellation/hold may prevent execution; mark `HELD` or `REJECTED`.
2. **Side effect prepared:** retain the temporary/recovery artifact and mark `EXECUTING`/`FAILED_RECOVERABLE`.
3. **Atomic commit completed:** mark `COMMITTED` before any continuation or next-turn trigger.
4. **Outcome uncertain:** mark `UNKNOWN_REQUIRES_RECONCILIATION`; never blindly retry.

For `replace_file` and `queue_transition`, retain and index the existing `.replace_tmp`/`.replace_backup` evidence and correlate it to the command. A successful file commit must not be undone merely because acknowledgment or follow-up failed. A failed replacement must remain visible. Queue status mutation and next-action dispatch should be separate records so a restart cannot mistake a committed status for a dispatched continuation.

## Restart and recovery

Use an append-only durable command/operation journal plus the existing logs/artifacts. On startup:

1. Load the persisted intervention state; default to `PAUSED`/recovery-required if the prior state or journal is incomplete.
2. Reconcile `RECEIVED`, `ADMITTED`, `EXECUTING`, and `UNKNOWN_REQUIRES_RECONCILIATION` entries against target files, queue state, temporary files, backups, and completion records.
3. Mark each item `COMMITTED`, `FAILED_RECOVERABLE`, `HELD`, or `ABORTED` with evidence. Do not infer completion from a log line alone.
4. Leave machine activity latched until a human reviews the reconciliation and explicitly chooses resume, hold, or abort.
5. Resume only newly authorized work; require idempotency/correlation checks to prevent duplicate mutation.

The current in-memory channel and `Dispose` behavior are insufficient to preserve pending commands across restart; this is a primary architectural gap.

## Human gates and interaction boundaries

- The human pause/hold control is an immediate safety gate and must remain usable while machine work is blocked.
- Resume requires explicit human action after seeing reason, current operation, held count, partial-operation outcomes, and restart reconciliation. No timer, model response, or successful later attempt clears the latch.
- Human conversation/read-only inspection must not count as machine activity or be blocked by the machine latch.
- Human mutation/recovery commands need explicit action labeling and confirmation; they must not be confused with autonomous follow-ups.
- Preserve route and authorization boundaries: no agent role, configuration membership, delivery, or receipt implies authority to resume, accept, transition, or complete work.

## Evidence and limitations

**Outcome: PASS for architectural investigation; NOT RUN for implementation/runtime validation.**

Evidence reviewed: `FlightDeckRails.cs`, `TurnActivityRail.cs`, `TurnActivityGate.cs`, `AgentBackchannelQueue.cs`, `AgentBackchannelCommandHandler.cs`, `AgentResponseProtocolHandler.cs`, `AgentViewModel.cs`, `AgentEngine.cs`, `FlightDeck_TurnActivity_TestReceipt.txt`, `FlightDeck_TurnActivityGate_TestReceipt.txt`, `Lesson_LivingProcess_Foundation.md`, and `Lesson_LPFastFix_Workflow.md` as supplied attachments.

The receipts report passing deterministic checks and no external AI calls; they do not prove production behavior under restart, concurrent arrival, process termination, crash during replacement, provider timeout, storage failure, or UI dispatch failure. The exact repository paths of the supplied source attachments were not included in the attachment display, so evidence-path precision is limited. No code, runtime, or queue mutation was performed.

## Risks and follow-up

Risks include journal corruption, storage exhaustion, ambiguous external side effects, stale held commands, human misclassification of control versus mutation, and recovery logic accidentally duplicating a committed operation. Follow-up should be a separately authorized design/test item:

1. Specify the durable journal schema, fsync/atomicity guarantees, retention, and bounded inbox policy.
2. Add concurrency tests for hold racing with enqueue, dequeue, follow-up emission, provider completion, and process termination.
3. Test crash points before/after temporary write, atomic replacement, queue mutation, acknowledgment, and restart.
4. Define command classes and human confirmation UX.
5. Add idempotency/reconciliation tests and independent review before any production implementation.

## Return

Exact destination: Manager `Scotty2`. Artifact is intended for human review; persistence and delivery remain separate confirmations.

````

## Brain/LPFastFix_Pipeline/runs/fastfix_live_001/FlightDeck_TurnActivityGate_TestHarness.cs
````text
using Dashboard.Engines.Rails;

void Check(bool passed, string name)
{
    if (!passed)
        throw new Exception("FAIL: " + name);

    Console.WriteLine("PASS: " + name);
}

var context = new RailContext(
    "test", "AgentA", RailHook.BeforeTurn,
    null, null, new Dictionary<string, string>());

var clock = new TestClock();
var rail = new TurnActivityRail(clock: clock);

Check(Enumerable.Range(1, 11)
    .All(_ => rail.Evaluate(context).Passed),
    "First eleven turns pass");

Check(!rail.Evaluate(context).Passed,
    "Twelfth turn produces observation");

Check(rail.Evaluate(context).Passed,
    "Repeated observation suppressed");

clock.Advance(TimeSpan.FromMinutes(11));

Check(rail.Evaluate(context).Passed,
    "Expired activity removed");

Check(Enumerable.Range(1, 10)
    .All(_ => rail.Evaluate(context).Passed),
    "New activity window starts normally");

Check(!rail.Evaluate(context).Passed,
    "Observation rearmed after window");

var secondAgent = new TurnActivityRail(clock: clock);

Check(secondAgent.Evaluate(context with
    { AgentName = "AgentB" }).Passed,
    "Independent agent monitor");

var otherHook = new TurnActivityRail(1, clock: clock);

Check(otherHook.Evaluate(context with
    { Hook = RailHook.BeforeCommand }).Passed,
    "Unrelated hook ignored");

Check(!otherHook.Evaluate(context).Passed,
    "BeforeTurn hook observes activity");

Console.WriteLine("All nine checks passed. No external AI calls.");

var gateClock = new TestClock();

var gate = new TurnActivityGate(
    RailFailAction.Block, 3, clock: gateClock);

Check(Enumerable.Range(1, 20).All(_ =>
    gate.Evaluate(context, false).Allowed),
    "Human conversation does not trigger machine rail");

var calls = 0;

TurnGateDecision MachineRequest()
{
    var decision = gate.Evaluate(context, true);
    if (decision.Allowed)
        calls++;
    return decision;
}

Check(MachineRequest().Allowed && MachineRequest().Allowed,
    "First two machine requests admitted");

var blocked = MachineRequest();

Check(!blocked.Allowed && blocked.NewlyBlocked &&
    gate.IsBlocked && calls == 2,
    "Threshold blocks before simulated provider call");

Check(!MachineRequest().Allowed && calls == 2,
    "Further machine requests blocked");

gateClock.Advance(TimeSpan.FromHours(1));

Check(!MachineRequest().Allowed && calls == 2,
    "Elapsed time cannot automatically resume activity");

Check(gate.Evaluate(context, false).Allowed && gate.IsBlocked,
    "Human access preserved without clearing latch");

var independent = new TurnActivityGate(
    RailFailAction.Block, 3, clock: gateClock);

Check(independent.Evaluate(context, true).Allowed,
    "Other agent remains independent");

gate.Resume();

Check(!gate.IsBlocked && MachineRequest().Allowed &&
    calls == 3,
    "Explicit recovery clears latch and history");

var monitorOnly = new TurnActivityGate(
    RailFailAction.LogOnly, 1, clock: gateClock);

var observed = monitorOnly.Evaluate(context, true);

Check(observed.Allowed && observed.Observation != null &&
    !monitorOnly.IsBlocked,
    "LogOnly reports without blocking");

Check(monitorOnly.Evaluate(context, true).Allowed,
    "LogOnly cooldown does not block");

Console.WriteLine("All ten intervention checks passed.");

sealed class TestClock : TimeProvider
{
    private long _ticks;

    public override long TimestampFrequency =>
        TimeSpan.TicksPerSecond;

    public override long GetTimestamp() => _ticks;

    public void Advance(TimeSpan elapsed) =>
        _ticks += elapsed.Ticks;
}


````

## Brain/LPFastFix_Pipeline/runs/fastfix_live_001/FlightDeck_InboxSuspension_TestHarness.cs
````text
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



````

## Brain/LPFastFix_Pipeline/runs/fastfix_live_001/FlightDeck_HardStop_TestHarness.cs
````text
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


````

## Brain/LPFastFix_Pipeline/runs/fastfix_live_001/FlightDeck_Integration_TestHarness.cs
````text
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
        vm.FlightDeckPending().Count == 0 &&
        vm.FlightDeckInFlight().Count == 0 &&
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
            vm.PauseFlightDeck();

            vm.EnqueueExternalCommand(Chat("first"));
            vm.EnqueueExternalCommand(Chat("second"));

            Check(vm.IsFlightDeckSuspended &&
                vm.FlightDeckPending().Count == 2 &&
                fake.Calls.Count == 0,
                "Application inbox accepts work during suspension");

            Check(vm.FlightDeckButtonLabel == "Held - Recover",
                "Recovery button reflects suspension");

            await vm.SendMessageAsync("Human inspection");

            Check(fake.Calls.SequenceEqual(new[] { "Human inspection" }) &&
                vm.IsFlightDeckSuspended &&
                vm.FlightDeckPending().Count == 2,
                "Human conversation does not resume machine execution");

            vm.ResumeFlightDeck();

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

            Check(vm.IsFlightDeckSuspended &&
                fake.Cancelled &&
                vm.FlightDeckPending().Count == 1,
                "Human hard stop cancels provider and preserves pending work");

            Check(vm.FlightDeckInFlight().Count == 1,
                "Interrupted operation remains unresolved");

            denied = false;

            try
            {
                vm.ResumeFlightDeck();
            }
            catch (InvalidOperationException)
            {
                denied = true;
            }

            Check(denied && vm.IsFlightDeckSuspended,
                "Unresolved operation prevents resume");

            var sequence = vm.FlightDeckInFlight().Single();

            await WaitUntil(() =>
            {
                try
                {
                    vm.ResolveFlightDeckCommand(sequence);
                    return true;
                }
                catch (InvalidOperationException)
                {
                    return false;
                }
            });

            Check(vm.IsFlightDeckSuspended &&
                vm.FlightDeckInFlight().Count == 0,
                "Human resolution does not automatically resume");

            vm.ResumeFlightDeck();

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

            await WaitUntil(() => automatic.IsFlightDeckSuspended &&
                !automatic.IsBusy);

            Check(automaticFake.Calls.Count == 11 &&
                automatic.IsFlightDeckSuspended,
                "Automatic intervention blocks twelfth machine request");

            Check(automatic.FlightDeckInFlight().Count == 1 &&
                automatic.FlightDeckPending().Count == 1,
                "Automatic intervention preserves blocked and pending commands");

            await automatic.SendMessageAsync("Human recovery inquiry");

            Check(automaticFake.Calls.Count == 12 &&
                automatic.IsFlightDeckSuspended,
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
                (faulted.IsFlightDeckSuspended || Drained(faulted)));

            Check(faulted.IsFlightDeckSuspended &&
                faulted.FlightDeckInFlight().Count == 1,
                "Provider failure remains unresolved instead of completed");
        }
        finally
        {
            await DisposeAgent(faulted);
        }

        Console.WriteLine("All sixteen integrated checks passed.");
        Console.WriteLine("No external AI calls.");
    }
}

sealed class FakeService : IAIService
{
    public string ProviderName => "FlightDeckFake";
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

````

## Brain/LPFastFix_Pipeline/runs/fastfix_live_001/FlightDeck_Integration_TestReceipt.txt
````text
PASS: Disposable application root established
PASS: RuntimeState mutation rejected
PASS: Application inbox accepts work during suspension
PASS: Recovery button reflects suspension
PASS: Human conversation does not resume machine execution
PASS: Explicit application recovery drains FIFO
PASS: RuntimeState retrieval rejected without delivering file
PASS: Human hard stop cancels provider and preserves pending work
PASS: Interrupted operation remains unresolved
PASS: Unresolved operation prevents resume
PASS: Human resolution does not automatically resume
PASS: Recovery continues without replaying interrupted command
PASS: Automatic intervention blocks twelfth machine request
PASS: Automatic intervention preserves blocked and pending commands
PASS: Automatic intervention preserves human access
System.Exception: FAIL: Provider failure remains unresolved instead of completed
   at Program.Check(Boolean condition, String name) in C:\Users\Charlie Hurley\AppData\Local\Temp\FlightDeckIntegrated_1e0a38b8d69b4ce3b535d91b0bc5b69f\Program.cs:line 43
   at Program.RunTests() in C:\Users\Charlie Hurley\AppData\Local\Temp\FlightDeckIntegrated_1e0a38b8d69b4ce3b535d91b0bc5b69f\Program.cs:line 303
   at Program.RunTests() in C:\Users\Charlie Hurley\AppData\Local\Temp\FlightDeckIntegrated_1e0a38b8d69b4ce3b535d91b0bc5b69f\Program.cs:line 310
   at Program.<>c__DisplayClass0_0.<<Main>b__0>d.MoveNext() in C:\Users\Charlie Hurley\AppData\Local\Temp\FlightDeckIntegrated_1e0a38b8d69b4ce3b535d91b0bc5b69f\Program.cs:line 27
Exit code: 1

````

## Brain/LPFastFix_Pipeline/runs/fastfix_live_001/FlightDeck_Integration_RevalidationReceipt.txt
````text
PASS: Disposable application root established
PASS: RuntimeState mutation rejected
PASS: Application inbox accepts work during suspension
PASS: Recovery button reflects suspension
PASS: Human conversation does not resume machine execution
PASS: Explicit application recovery drains FIFO
PASS: RuntimeState retrieval rejected without delivering file
PASS: Human hard stop cancels provider and preserves pending work
PASS: Interrupted operation remains unresolved
PASS: Unresolved operation prevents resume
PASS: Human resolution does not automatically resume
PASS: Recovery continues without replaying interrupted command
PASS: Automatic intervention blocks twelfth machine request
PASS: Automatic intervention preserves blocked and pending commands
PASS: Automatic intervention preserves human access
PASS: Provider failure remains unresolved instead of completed
All sixteen integrated checks passed.
No external AI calls.
Exit code: 0

````

## Brain/LPFastFix_Pipeline/runs/fastfix_live_001/FlightDeck_FinalRegressionReceipt.txt
````text

=== Rails ===
  Determining projects to restore...
C:\hurley-garage\HurleyRaptorAI-net10\Dashboard\Dashboard.csproj : warning NU1510: PackageReference System.Text.Json will not be pruned. This package is automatically available and does not need to be referenced explicitly. Remove the PackageReference item. [C:\Users\Charlie Hurley\AppData\Local\Temp\FlightDeckRegression_9bea332af09243edb83e2056272813b9\Rails\Regression.csproj]
  Restored C:\Users\Charlie Hurley\AppData\Local\Temp\FlightDeckRegression_9bea332af09243edb83e2056272813b9\Rails\Regression.csproj (in 324 ms).
  1 of 2 projects are up-to-date for restore.
C:\hurley-garage\HurleyRaptorAI-net10\Dashboard\Dashboard.csproj : warning NU1510: PackageReference System.Text.Json will not be pruned. This package is automatically available and does not need to be referenced explicitly. Remove the PackageReference item.
  Dashboard -> C:\hurley-garage\HurleyRaptorAI-net10\Dashboard\bin\Debug\net10.0-windows\Dashboard.dll
  Regression -> C:\Users\Charlie Hurley\AppData\Local\Temp\FlightDeckRegression_9bea332af09243edb83e2056272813b9\Rails\bin\Debug\net10.0-windows\Regression.dll

Build succeeded.

C:\hurley-garage\HurleyRaptorAI-net10\Dashboard\Dashboard.csproj : warning NU1510: PackageReference System.Text.Json will not be pruned. This package is automatically available and does not need to be referenced explicitly. Remove the PackageReference item. [C:\Users\Charlie Hurley\AppData\Local\Temp\FlightDeckRegression_9bea332af09243edb83e2056272813b9\Rails\Regression.csproj]
C:\hurley-garage\HurleyRaptorAI-net10\Dashboard\Dashboard.csproj : warning NU1510: PackageReference System.Text.Json will not be pruned. This package is automatically available and does not need to be referenced explicitly. Remove the PackageReference item.
    2 Warning(s)
    0 Error(s)

Time Elapsed 00:00:02.21
Phase: all
PASS: First eleven turns pass
PASS: Twelfth turn produces observation
PASS: Repeated observation suppressed
PASS: Expired activity removed
PASS: New activity window starts normally
PASS: Observation rearmed after window
PASS: Independent agent monitor
PASS: Unrelated hook ignored
PASS: BeforeTurn hook observes activity
All nine checks passed. No external AI calls.
PASS: Human conversation does not trigger machine rail
PASS: First two machine requests admitted
PASS: Threshold blocks before simulated provider call
PASS: Further machine requests blocked
PASS: Elapsed time cannot automatically resume activity
PASS: Human access preserved without clearing latch
PASS: Other agent remains independent
PASS: Explicit recovery clears latch and history
PASS: LogOnly reports without blocking
PASS: LogOnly cooldown does not block
All ten intervention checks passed.
Exit code: 0

=== Inbox ===
  Determining projects to restore...
C:\hurley-garage\HurleyRaptorAI-net10\Dashboard\Dashboard.csproj : warning NU1510: PackageReference System.Text.Json will not be pruned. This package is automatically available and does not need to be referenced explicitly. Remove the PackageReference item. [C:\Users\Charlie Hurley\AppData\Local\Temp\FlightDeckRegression_9bea332af09243edb83e2056272813b9\Inbox\Regression.csproj]
  Restored C:\Users\Charlie Hurley\AppData\Local\Temp\FlightDeckRegression_9bea332af09243edb83e2056272813b9\Inbox\Regression.csproj (in 324 ms).
  1 of 2 projects are up-to-date for restore.
C:\hurley-garage\HurleyRaptorAI-net10\Dashboard\Dashboard.csproj : warning NU1510: PackageReference System.Text.Json will not be pruned. This package is automatically available and does not need to be referenced explicitly. Remove the PackageReference item.
  Dashboard -> C:\hurley-garage\HurleyRaptorAI-net10\Dashboard\bin\Debug\net10.0-windows\Dashboard.dll
  Regression -> C:\Users\Charlie Hurley\AppData\Local\Temp\FlightDeckRegression_9bea332af09243edb83e2056272813b9\Inbox\bin\Debug\net10.0-windows\Regression.dll

Build succeeded.

C:\hurley-garage\HurleyRaptorAI-net10\Dashboard\Dashboard.csproj : warning NU1510: PackageReference System.Text.Json will not be pruned. This package is automatically available and does not need to be referenced explicitly. Remove the PackageReference item. [C:\Users\Charlie Hurley\AppData\Local\Temp\FlightDeckRegression_9bea332af09243edb83e2056272813b9\Inbox\Regression.csproj]
C:\hurley-garage\HurleyRaptorAI-net10\Dashboard\Dashboard.csproj : warning NU1510: PackageReference System.Text.Json will not be pruned. This package is automatically available and does not need to be referenced explicitly. Remove the PackageReference item.
    2 Warning(s)
    0 Error(s)

Time Elapsed 00:00:02.11
Phase: seed
PASS: Persistent sequence assignment
PASS: FIFO and repeated message IDs preserved
PASS: Exclusive inbox ownership
PASS: New commands remain pending
Exit code: 0
Phase: claim
PASS: Pending commands survive process restart
PASS: Oldest command claimed first
PASS: Command identity and routing preserved
PASS: File attachment reference preserved
PASS: Clipboard attachment bytes preserved
PASS: Completion preserves remaining work
PASS: Second command moved to in-flight
Leaving command 2 unresolved.
Exit code: 0
Phase: recover
PASS: Unresolved in-flight command survives restart
PASS: Untouched pending work preserved
PASS: Unresolved operation prevents further execution
PASS: Incoming commands accepted during recovery hold
PASS: Original pending order preserved after resolution
PASS: Newly received work follows existing work
PASS: Inbox drained cleanly
PASS: Concurrent producers preserve all sixteen commands
All nineteen inbox checks passed.
No external AI calls.
Exit code: 0
Phase: suspend
PASS: Current operation started
PASS: Time-out latched
PASS: Cannot resume unresolved in-flight operation
PASS: Current operation completed without clearing suspension
PASS: Incoming command accepted while suspended
PASS: Repeated suspension preserves pending work
Exit code: 0
Phase: resume
PASS: Suspension survives process restart
PASS: Restart does not resume execution
PASS: Pending FIFO survives suspension and restart
PASS: Incoming work remains accepted after restart
PASS: Explicit recovery clears suspension
PASS: Recovered command 2 in correct order
PASS: Recovered command 3 in correct order
PASS: Recovered command 4 in correct order
PASS: All held work accounted for
All fifteen suspension checks passed.
Exit code: 0

=== Consumer ===
  Determining projects to restore...
C:\hurley-garage\HurleyRaptorAI-net10\Dashboard\Dashboard.csproj : warning NU1510: PackageReference System.Text.Json will not be pruned. This package is automatically available and does not need to be referenced explicitly. Remove the PackageReference item. [C:\Users\Charlie Hurley\AppData\Local\Temp\FlightDeckRegression_9bea332af09243edb83e2056272813b9\Consumer\Regression.csproj]
  Restored C:\Users\Charlie Hurley\AppData\Local\Temp\FlightDeckRegression_9bea332af09243edb83e2056272813b9\Consumer\Regression.csproj (in 320 ms).
  1 of 2 projects are up-to-date for restore.
C:\hurley-garage\HurleyRaptorAI-net10\Dashboard\Dashboard.csproj : warning NU1510: PackageReference System.Text.Json will not be pruned. This package is automatically available and does not need to be referenced explicitly. Remove the PackageReference item.
  Dashboard -> C:\hurley-garage\HurleyRaptorAI-net10\Dashboard\bin\Debug\net10.0-windows\Dashboard.dll
  Regression -> C:\Users\Charlie Hurley\AppData\Local\Temp\FlightDeckRegression_9bea332af09243edb83e2056272813b9\Consumer\bin\Debug\net10.0-windows\Regression.dll

Build succeeded.

C:\hurley-garage\HurleyRaptorAI-net10\Dashboard\Dashboard.csproj : warning NU1510: PackageReference System.Text.Json will not be pruned. This package is automatically available and does not need to be referenced explicitly. Remove the PackageReference item. [C:\Users\Charlie Hurley\AppData\Local\Temp\FlightDeckRegression_9bea332af09243edb83e2056272813b9\Consumer\Regression.csproj]
C:\hurley-garage\HurleyRaptorAI-net10\Dashboard\Dashboard.csproj : warning NU1510: PackageReference System.Text.Json will not be pruned. This package is automatically available and does not need to be referenced explicitly. Remove the PackageReference item.
    2 Warning(s)
    0 Error(s)

Time Elapsed 00:00:02.18
Phase: all
PASS: First operation reached handler
PASS: Suspended consumer accepts new commands
PASS: Current operation finishes but subsequent work stays held
PASS: Restart preserves suspended commands
PASS: Explicit resume drains FIFO without duplicate execution
PASS: Handler failure latches suspension
PASS: Failed operation remains unresolved
PASS: Failure preserves later work without automatic retry
PASS: Failure and pending work survive reopening
PASS: Cannot resume before resolving uncertain operation
All ten consumer checks passed.
PASS: Hard stop latches active consumer
PASS: Incoming work preserved during hard stop
PASS: Cannot resolve while interrupted handler remains active
PASS: No subsequent handler executed
PASS: Normal handler return after hard stop remains unresolved
PASS: Interrupted operation not classified as completed
PASS: Resolution does not automatically resume
PASS: Original interrupted record preserved
PASS: Explicit recovery continues without replaying interrupted work
PASS: Idle hard stop prevents new execution
All ten hard-stop checks passed.
No external AI calls.
Exit code: 0

=== Q036Parser ===
  Determining projects to restore...
C:\hurley-garage\HurleyRaptorAI-net10\Dashboard\Dashboard.csproj : warning NU1510: PackageReference System.Text.Json will not be pruned. This package is automatically available and does not need to be referenced explicitly. Remove the PackageReference item. [C:\Users\Charlie Hurley\AppData\Local\Temp\FlightDeckRegression_9bea332af09243edb83e2056272813b9\Q036Parser\Regression.csproj]
  Restored C:\Users\Charlie Hurley\AppData\Local\Temp\FlightDeckRegression_9bea332af09243edb83e2056272813b9\Q036Parser\Regression.csproj (in 315 ms).
  1 of 2 projects are up-to-date for restore.
C:\hurley-garage\HurleyRaptorAI-net10\Dashboard\Dashboard.csproj : warning NU1510: PackageReference System.Text.Json will not be pruned. This package is automatically available and does not need to be referenced explicitly. Remove the PackageReference item.
  Dashboard -> C:\hurley-garage\HurleyRaptorAI-net10\Dashboard\bin\Debug\net10.0-windows\Dashboard.dll
  Regression -> C:\Users\Charlie Hurley\AppData\Local\Temp\FlightDeckRegression_9bea332af09243edb83e2056272813b9\Q036Parser\bin\Debug\net10.0-windows\Regression.dll

Build succeeded.

C:\hurley-garage\HurleyRaptorAI-net10\Dashboard\Dashboard.csproj : warning NU1510: PackageReference System.Text.Json will not be pruned. This package is automatically available and does not need to be referenced explicitly. Remove the PackageReference item. [C:\Users\Charlie Hurley\AppData\Local\Temp\FlightDeckRegression_9bea332af09243edb83e2056272813b9\Q036Parser\Regression.csproj]
C:\hurley-garage\HurleyRaptorAI-net10\Dashboard\Dashboard.csproj : warning NU1510: PackageReference System.Text.Json will not be pruned. This package is automatically available and does not need to be referenced explicitly. Remove the PackageReference item.
    2 Warning(s)
    0 Error(s)

Time Elapsed 00:00:02.29
Phase: all
PASS Q036 ordinary report mentioning existing file
PASS Q036 ordinary report mentioning command marker
PASS Q036 ordinary report mentioning pass marker
PASS Q036 short acknowledgment
PASS Q036 long conversational report
PASS Q036 boot acknowledgment
PASS Q036 invalid explicit empty command
PASS Q036 file request preserved
PASS Q036 structured attachment-only recognition
PASS baseline
PASS newest first
PASS closed recovery and repeated markers
PASS raw lexical escape parity
PASS incomplete recovery
PASS unmatched and missing close nonactionable
PASS malformed then valid
PASS unrecognized
PASS append pre-close isolation
PASS empty append content
PASS append one terminal
PASS terminal rejection matrix
PASS invalid path variants
PASS fenced close
Exit code: 0

=== Q036Isolation ===
  Determining projects to restore...
C:\hurley-garage\HurleyRaptorAI-net10\Dashboard\Dashboard.csproj : warning NU1510: PackageReference System.Text.Json will not be pruned. This package is automatically available and does not need to be referenced explicitly. Remove the PackageReference item. [C:\Users\Charlie Hurley\AppData\Local\Temp\FlightDeckRegression_9bea332af09243edb83e2056272813b9\Q036Isolation\Regression.csproj]
  Restored C:\Users\Charlie Hurley\AppData\Local\Temp\FlightDeckRegression_9bea332af09243edb83e2056272813b9\Q036Isolation\Regression.csproj (in 316 ms).
  1 of 2 projects are up-to-date for restore.
C:\hurley-garage\HurleyRaptorAI-net10\Dashboard\Dashboard.csproj : warning NU1510: PackageReference System.Text.Json will not be pruned. This package is automatically available and does not need to be referenced explicitly. Remove the PackageReference item.
  Dashboard -> C:\hurley-garage\HurleyRaptorAI-net10\Dashboard\bin\Debug\net10.0-windows\Dashboard.dll
  Regression -> C:\Users\Charlie Hurley\AppData\Local\Temp\FlightDeckRegression_9bea332af09243edb83e2056272813b9\Q036Isolation\bin\Debug\net10.0-windows\Regression.dll

Build succeeded.

C:\hurley-garage\HurleyRaptorAI-net10\Dashboard\Dashboard.csproj : warning NU1510: PackageReference System.Text.Json will not be pruned. This package is automatically available and does not need to be referenced explicitly. Remove the PackageReference item. [C:\Users\Charlie Hurley\AppData\Local\Temp\FlightDeckRegression_9bea332af09243edb83e2056272813b9\Q036Isolation\Regression.csproj]
C:\hurley-garage\HurleyRaptorAI-net10\Dashboard\Dashboard.csproj : warning NU1510: PackageReference System.Text.Json will not be pruned. This package is automatically available and does not need to be referenced explicitly. Remove the PackageReference item.
    2 Warning(s)
    0 Error(s)

Time Elapsed 00:00:02.23
Phase: all
Expected file: C:\Users\Charlie Hurley\AppData\Local\Temp\FlightDeckRegression_9bea332af09243edb83e2056272813b9\Q036Isolation\bin\Debug\net10.0-windows\DisposableRoot_PostReview\machine.md
Actual text: '', files: C:\Users\Charlie Hurley\AppData\Local\Temp\FlightDeckRegression_9bea332af09243edb83e2056272813b9\Q036Isolation\bin\Debug\net10.0-windows\DisposableRoot_PostReview\machine.md
PASS: Machine attachment-only delivery and deduplication
PASS: Machine send preserves human pending attachment
PASS: Human attachment-only send consumes only human files
PASS: Missing attachment does not trigger empty provider turn
PASS: Repository artifact delivery preserved
PASS: Startup artifact delivery preserved
PASS: Busy machine turn rejected without contaminating human attachments
PASS: Legacy BOARD attachment recognized
PASS: Legacy attachment-only delivery without duplicates
PASS: Rail accepts attachment-only chat request
PASS: Rail still observes empty chat request
PASS: Attachments do not bypass unrelated payload rail
PASS: Optional boot payload behavior preserved
PASS: Dormant callback test preconditions established
PASS: Dormant machine callback cannot consume human attachments
All fifteen isolation and rail checks passed. No external AI calls.
Exit code: 0

PASS: All five regression suites passed. No external AI calls.

````
