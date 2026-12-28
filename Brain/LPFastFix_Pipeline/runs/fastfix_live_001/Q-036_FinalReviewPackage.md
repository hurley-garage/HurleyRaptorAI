# Q-036 - Final implementation review

Date: December 28, 2026
Baseline: 84f03de510f97b741c4dc37fcb64d4f2f2e29f61

## Objective
Eliminate false conversation warnings, preserve explicit command validation,
isolate machine attachments from human pending attachments,
preserve peer attachments and correct monitoring-only rail observations.

## Evidence boundaries
Production compiled successfully with no new warnings.
The first isolation assertion failed because of Windows path representation.
The corrected harness normalized both paths. All thirteen final isolation checks passed.
No external AI calls occurred during deterministic tests.
Live peer forwarding and concurrent UI switching remain unproven.
No production changes have been committed.

## Actual changed-source hashes

```text

Algorithm Hash                                                             Path                                                                                     
--------- ----                                                             ----                                                                                     
SHA256    7C6D41EA2A82728BC0CCC4042F2DA428AAA0AE440B979983A6EEDDD21BA9DF8F C:\hurley-garage\HurleyRaptorAI-net10\Dashboard\Engines\AgentResponseProtocolHandler.cs  
SHA256    D3B0AE9DB48B15602DEA0974DC4D07AA0DBB2DFAEDD5CD81F104FC17148FD85A C:\hurley-garage\HurleyRaptorAI-net10\Dashboard\Engines\AgentBackchannelCommandHandler.cs
SHA256    50D0F9C0ED0BF524BFAC5962AB6B0D57A7EEF116722BD46E69FED4C89B28C768 C:\hurley-garage\HurleyRaptorAI-net10\Dashboard\Engines\Rails\FlightDeckRails.cs         
SHA256    2DDF85A1765039EA406D185275265AB8DD5F96EEE6BA52F9567D9BD80E390CED C:\hurley-garage\HurleyRaptorAI-net10\Dashboard\ViewModels\AgentViewModel.cs             



```

## Compiled Dashboard hash
```text

Algorithm       Hash                                                                   Path                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                     
---------       ----                                                                   ----                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                     
SHA256          A32629A74468C596BB8AFC8E13C8D22F138E70CDE55FDE8AC76A6E7C414A40E2       C:\hurley-garage\HurleyRaptorAI-net10\Dashboard\bin\Debug\net10.0-windows\Dashboard.dll                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                  



```

## Actual source diff
```diff
diff --git a/Dashboard/Engines/AgentBackchannelCommandHandler.cs b/Dashboard/Engines/AgentBackchannelCommandHandler.cs
index 6c5a12f..93532c2 100644
--- a/Dashboard/Engines/AgentBackchannelCommandHandler.cs
+++ b/Dashboard/Engines/AgentBackchannelCommandHandler.cs
@@ -22,50 +22,51 @@ public sealed class AgentBackchannelCommandHandler
     // nudge for that one reply. Confirmed 2026-09-12: that nudge's length-based heuristic
     // (no marker + >500 chars) false-fired on Spock's boot ack simply because it verbosely echoed
     // back all five ingested identity variables, which then triggered a second, cascading failure
     // (see AgentResponseProtocolHandler's [COMMAND]-schema check). Matching on this exact,
     // self-authored prompt text is a structural signal, not a guess at LLM reply content.
     public const string BootIdentityPromptMarker = "NEW SESSION ΓÇö HARD RESET ΓÇö NO MEMORY";
 
     private readonly AgentEngine _agentEngine;
     private readonly Func<string> _getAgentName;
     private readonly Func<string?> _getActiveDirectory;
     private readonly Func<string, string?, IEnumerable<AgentViewModel>>? _peerResolver;
     private readonly Func<string, string, Task> _notifyUi;
-    private readonly Action<AttachmentItem> _attachFile;
-    private readonly Func<string, bool, Task> _sendMessage;
+    private readonly Func<string, bool, IReadOnlyList<AttachmentItem>, Task> _sendMessage;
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
-        Action<AttachmentItem> attachFile,
-        Func<string, bool, Task> sendMessage)
+        Func<string, bool, IReadOnlyList<AttachmentItem>, Task> sendMessage)
     {
         _agentEngine = agentEngine ?? throw new ArgumentNullException(nameof(agentEngine));
         _getAgentName = getAgentName ?? throw new ArgumentNullException(nameof(getAgentName));
         _getActiveDirectory = getActiveDirectory ?? throw new ArgumentNullException(nameof(getActiveDirectory));
         _peerResolver = peerResolver;
         _notifyUi = notifyUi ?? throw new ArgumentNullException(nameof(notifyUi));
-        _attachFile = attachFile ?? throw new ArgumentNullException(nameof(attachFile));
         _sendMessage = sendMessage ?? throw new ArgumentNullException(nameof(sendMessage));
     }
 
+    private Task SendProtocolMessageAsync(string text, bool waitForFollowUp,
+        IReadOnlyList<AttachmentItem>? attachments = null)
+        => _sendMessage(text, waitForFollowUp, attachments ?? Array.Empty<AttachmentItem>());
+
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
@@ -76,25 +77,25 @@ public sealed class AgentBackchannelCommandHandler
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
-            await _sendMessage(message, false);
+            await SendProtocolMessageAsync(message, false);
         }
         catch
         {
             // No retry and no local fallback.
         }
     }
 
     public async Task ExecuteCommandAsync(BackchannelCommand cmd)
     {
         var agentName = _getAgentName();
         var routeTarget = cmd.RouteTo?.ToString()?.Trim();
 
@@ -103,49 +104,53 @@ public sealed class AgentBackchannelCommandHandler
         {
             var targetPeers = _peerResolver?.Invoke(routeTarget, agentName)?.ToList();
 
             if (targetPeers != null && targetPeers.Count > 0)
             {
                 foreach (var peer in targetPeers)
                 {
                     await LogAsync("ROUTED_OUT", $"Forwarding [{cmd.Command}] to {peer.AgentName} (via '{routeTarget}')");
 
                     var json = JsonSerializer.Serialize(cmd);
                     var peerCmd = JsonSerializer.Deserialize<BackchannelCommand>(json)!;
 
+                    if (cmd.Attachments is { Count: > 0 })
+                        peerCmd.Attachments.AddRange(cmd.Attachments);
+
                     peerCmd.RouteTo = "";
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
-            StateSnapshot: new Dictionary<string, string>()
+            StateSnapshot: new Dictionary<string, string>(),
+            AttachmentCount: cmd.Attachments?.Count ?? 0
         );
 
         foreach (var rail in _beforeCommandRails)
         {
             var result = rail.Evaluate(railContext);
             if (!result.Passed)
             {
                 await LogAsync("RAIL_LOG_ONLY", $"[{rail.Name}] {result.Reason}");
             }
         }
 
         switch (cmd.Command.ToLowerInvariant())
@@ -268,25 +273,25 @@ public sealed class AgentBackchannelCommandHandler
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
-                await _sendMessage(nudge, false);
+                await SendProtocolMessageAsync(nudge, false);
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
@@ -310,95 +315,97 @@ public sealed class AgentBackchannelCommandHandler
             normalized.StartsWith("SandBoxes/", StringComparison.OrdinalIgnoreCase) ||
             normalized.StartsWith("AgentConfigs/", StringComparison.OrdinalIgnoreCase);
 
         if (isAlreadyRooted)
             return normalized;
 
         var activeDirectory = (_getActiveDirectory() ?? "Brain/Experiments").Replace('\\', '/').Trim('/');
         return $"{activeDirectory}/{normalized}";
     }
 
     private async Task HandleChatRequestCommandAsync(string rootDir, BackchannelCommand cmd)
     {
-        if (cmd.Payload?.TryGetProperty("attachments", out var atts) == true && atts.ValueKind == JsonValueKind.Array)
+        var attachments = new List<AttachmentItem>();
+        var attachedPaths = new HashSet<string>(StringComparer.OrdinalIgnoreCase);
+
+        async Task AddFileAsync(string? path)
+        {
+            if (string.IsNullOrWhiteSpace(path) || !File.Exists(path))
+            {
+                await LogAsync("ATTACH_WARN", $"Attachment not found: {path}");
+                return;
+            }
+
+            if (!attachedPaths.Add(Path.GetFullPath(path)))
+                return;
+
+            attachments.Add(AttachmentItem.FromFile(path));
+            await LogAsync("ATTACHED", $"Loaded '{path}'");
+        }
+
+        if (cmd.Payload?.TryGetProperty("attachments", out var atts) == true &&
+            atts.ValueKind == JsonValueKind.Array)
         {
             foreach (var item in atts.EnumerateArray())
             {
                 if (item.TryGetProperty("path", out var pathElem))
                 {
                     var relPath = pathElem.GetString();
                     if (!string.IsNullOrWhiteSpace(relPath))
-                    {
-                        var fullPath = Path.IsPathRooted(relPath) ? relPath : Path.Combine(rootDir, relPath);
-                        if (File.Exists(fullPath))
-                        {
-                            _attachFile(AttachmentItem.FromFile(fullPath));
-                            await LogAsync("ATTACHED", $"Loaded '{fullPath}'");
-                        }
-                        else
-                        {
-                            await LogAsync("ATTACH_WARN", $"Attachment not found: {fullPath}");
-                        }
-                    }
+                        await AddFileAsync(Path.IsPathRooted(relPath) ? relPath : Path.Combine(rootDir, relPath));
                 }
             }
         }
-        else
+        else if (cmd.Attachments != null)
         {
-            if (cmd.Attachments != null && cmd.Attachments.Any())
-            {
-                foreach(var attachment in cmd.Attachments)
-                {
-                    _attachFile(AttachmentItem.FromFile(attachment.FilePath + ""));
-                    await LogAsync("ATTACHED", $"Loaded '{attachment.FilePath}'");
-                }
-            }
+            foreach (var attachment in cmd.Attachments)
+                await AddFileAsync(attachment.FilePath);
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
 
-        if (!string.IsNullOrWhiteSpace(message) || (cmd.Attachments != null && cmd.Attachments.Any()))
+        if (!string.IsNullOrWhiteSpace(message) || attachments.Count > 0)
         {
-            await LogAsync("CHAT_SEND", $"Prompt: \"{message}\", Attachments: {cmd.Attachments?.Count}");
-            await _sendMessage(message + "", false);
+            await LogAsync("CHAT_SEND", $"Prompt: \"{message}\", Attachments: {attachments.Count}");
+            await SendProtocolMessageAsync(message + "", false, attachments);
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
-            await _sendMessage(failureNudge, false);
+            await SendProtocolMessageAsync(failureNudge, false);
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
@@ -467,25 +474,25 @@ public sealed class AgentBackchannelCommandHandler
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
-                    await _sendMessage(promptText, false);
+                    await SendProtocolMessageAsync(promptText, false);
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
@@ -551,25 +558,25 @@ public sealed class AgentBackchannelCommandHandler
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
 
-        await _sendMessage(identityPrompt, false);
+        await SendProtocolMessageAsync(identityPrompt, false);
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
 
@@ -691,41 +698,42 @@ public sealed class AgentBackchannelCommandHandler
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
+        var attachments = new List<AttachmentItem>();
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
-            await _sendMessage(invalidRequest, false);
+            await SendProtocolMessageAsync(invalidRequest, false);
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
 
@@ -739,25 +747,25 @@ public sealed class AgentBackchannelCommandHandler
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
 
-            _attachFile(AttachmentItem.FromFile(fullPath));
+            attachments.Add(AttachmentItem.FromFile(fullPath));
             attachedCount++;
 
             var repositoryRelativePath = Path
                 .GetRelativePath(
                     Path.GetFullPath(rootDir),
                     fullPath)
                 .Replace('\\', '/');
 
             attachedRelativePaths.Add(repositoryRelativePath);
 
             await LogAsync("ATTACHED", $"Loaded '{fullPath}'");
         }
@@ -790,42 +798,41 @@ public sealed class AgentBackchannelCommandHandler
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
-        await _sendMessage(response, false);
+        await SendProtocolMessageAsync(response, false, attachments);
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
-                _attachFile(AttachmentItem.FromFile(fullPath));
-                await _sendMessage(string.Empty, true);
+                await SendProtocolMessageAsync(string.Empty, true, new[] { AttachmentItem.FromFile(fullPath) });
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
@@ -904,25 +911,25 @@ public sealed class AgentBackchannelCommandHandler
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
-            await _sendMessage(message, false);
+            await SendProtocolMessageAsync(message, false);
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
diff --git a/Dashboard/Engines/AgentResponseProtocolHandler.cs b/Dashboard/Engines/AgentResponseProtocolHandler.cs
index feb01de..837ae2e 100644
--- a/Dashboard/Engines/AgentResponseProtocolHandler.cs
+++ b/Dashboard/Engines/AgentResponseProtocolHandler.cs
@@ -240,47 +240,40 @@ public sealed class AgentResponseProtocolHandler
             {
                 if (cmd == null || string.IsNullOrWhiteSpace(cmd.Command) ||
                     (cmd.Command.Equals("chat_request", StringComparison.OrdinalIgnoreCase) && !HasActionablePayload(cmd)))
                 {
                     cmd = null;
                 }
             }
         }
         catch (JsonException)
         {
         }
 
+        var isFallback = cmd == null;
         if (cmd == null)
         {
             cmd = new BackchannelCommand
             {
                 Command = "chat_request",
                 From = senderName
             };
 
-            var hasAnyMarker = Regex.IsMatch(rawText, @"\[APPEND_TO\]:|\[REQUEST_FILE\]:|\[COMMAND\]", RegexOptions.IgnoreCase);
             if (hasUnrecognizedCommandBlock)
             {
                 cmd.Payload = JsonDocument.Parse(JsonSerializer.Serialize(new
                 {
                     message = "Your [COMMAND]{...}[/COMMAND] block didn't include a recognized 'command' field or actionable payload, so nothing was executed. Use the real schema, e.g. {\"command\": \"chat_request\", \"routeto\": \"...\", \"payload\": {\"message\": \"...\"}} - resend with a valid command."
                 })).RootElement;
             }
-            else if (!suppressMarkerRecoveryNudge && !hasAnyMarker && rawText.Trim().Length > 500)
-            {
-                cmd.Payload = JsonDocument.Parse(JsonSerializer.Serialize(new
-                {
-                    message = "Your last reply looked like real content, but it didn't start with a recognized action marker (`[APPEND_TO]: \"<filename>\"`, `[REQUEST_FILE]: \"<path>\"`, or a `[COMMAND]{...}[/COMMAND]` block), so nothing was saved and nothing was sent anywhere. If you meant to save that content, resend it now with the correct marker as the very first line, followed by the content again."
-                })).RootElement;
-            }
         }
         else if (string.IsNullOrWhiteSpace(cmd.From))
         {
             cmd.From = senderName;
         }
 
         if (string.IsNullOrWhiteSpace(cmd.CorrelationId))
         {
             cmd.CorrelationId = Guid.NewGuid().ToString("N");
         }
 
         var lines = blockContent.Split(new[] { '\r', '\n' }, StringSplitOptions.RemoveEmptyEntries);
@@ -348,24 +341,32 @@ public sealed class AgentResponseProtocolHandler
         {
             cmd.Payload = JsonDocument.Parse(JsonSerializer.Serialize(new
             {
                 paths = requestedFilePaths
             })).RootElement;
         }
 
         if (string.IsNullOrWhiteSpace(cmd.Command))
         {
             cmd.Command = "chat_request";
         }
 
+        // Ordinary conversation is not an executable command.
+        // Preserve explicit markers and attachment-only commands.
+        if (isFallback && cmd.Payload == null && cmd.Attachments.Count == 0 &&
+            !Regex.IsMatch(rawText, @"\[APPEND_TO\]:|\[REQUEST_FILE\]:|\[COMMAND\]|\[PASS:|\[BOARD\]", RegexOptions.IgnoreCase))
+        {
+            return null;
+        }
+
         return cmd;
     }
 
     private readonly record struct CommandSpan(
         int ContentStart,
         int ContentLength,
         int EndExclusive);
 
     private readonly record struct ProtectedStringInterval(
         int Start,
         int EndExclusive);
 
diff --git a/Dashboard/Engines/Rails/FlightDeckRails.cs b/Dashboard/Engines/Rails/FlightDeckRails.cs
index f492b28..6df64e1 100644
--- a/Dashboard/Engines/Rails/FlightDeckRails.cs
+++ b/Dashboard/Engines/Rails/FlightDeckRails.cs
@@ -14,25 +14,26 @@ public enum RailFailAction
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
-    IReadOnlyDictionary<string, string> StateSnapshot
+    IReadOnlyDictionary<string, string> StateSnapshot,
+    int AttachmentCount = 0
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
@@ -57,17 +58,23 @@ public sealed class NonEmptyPayloadRail : IFlightDeckRail
 
     public string Name => "NonEmptyPayload";
     public IReadOnlyList<RailHook> Hooks { get; } = [RailHook.BeforeCommand];
 
     public RailResult Evaluate(RailContext context)
     {
         if (!string.IsNullOrWhiteSpace(context.CommandName) &&
             _payloadOptionalCommands.Contains(context.CommandName))
         {
             return RailResult.Pass();
         }
 
+        if (string.Equals(context.CommandName, "chat_request", StringComparison.OrdinalIgnoreCase) &&
+            context.AttachmentCount > 0)
+        {
+            return RailResult.Pass();
+        }
+
         return string.IsNullOrWhiteSpace(context.Payload)
             ? RailResult.Fail($"Empty payload for command '{context.CommandName ?? "unknown"}'.")
             : RailResult.Pass();
     }
 }
diff --git a/Dashboard/ViewModels/AgentViewModel.cs b/Dashboard/ViewModels/AgentViewModel.cs
index a47b8de..6d20abc 100644
--- a/Dashboard/ViewModels/AgentViewModel.cs
+++ b/Dashboard/ViewModels/AgentViewModel.cs
@@ -184,26 +184,25 @@ public sealed class AgentViewModel : INotifyPropertyChanged, IDisposable
 
         _protocolHandler = new AgentResponseProtocolHandler(
             attachFile: AddAttachment,
             sendNextTurn: () => SendMessageAsync(string.Empty, waitForFollowUp: true)
         );
 
         _commandHandler = new AgentBackchannelCommandHandler(
             agentEngine: _agentEngine,
             getAgentName: () => AgentName,
             getActiveDirectory: () => ActiveDirectory,
             peerResolver: (target, sender) => PeerResolver?.Invoke(target, sender) ?? Enumerable.Empty<AgentViewModel>(),
             notifyUi: NotifyBackchannelUIAsync,
-            attachFile: item => System.Windows.Application.Current.Dispatcher.Invoke(() => AddAttachment(item)),
-            sendMessage: (text, wait) => System.Windows.Application.Current.Dispatcher.InvokeAsync(() => SendMessageAsync(text, wait)).Task.Unwrap()
+            sendMessage: (text, wait, attachments) => System.Windows.Application.Current.Dispatcher.InvokeAsync(() => SendMessageCoreAsync(text, wait, attachments)).Task.Unwrap()
         );
 
         _backchannelQueue = new AgentBackchannelQueue(_agentEngine, _commandHandler.ExecuteCommandAsync);
 
         SyncModelsFromSettings();
         
         if (!IsPaused)
         {
             _ = LoadModelsAsync();
         }
         
         // Auto-boot agent identity and artifact into FIFO queue
@@ -371,34 +370,47 @@ public sealed class AgentViewModel : INotifyPropertyChanged, IDisposable
         {
             savedPath = _agentEngine.SaveSettings();
         }
 
         OnPropertyChanged(nameof(AgentName));
         OnPropertyChanged(nameof(ActiveProvider));
         OnPropertyChanged(nameof(SelectedModel));
         _ = LoadModelsAsync();
 
         return savedPath;
     }
 
-    public async Task SendMessageAsync(string text, bool waitForFollowUp = false)
+    public Task SendMessageAsync(string text, bool waitForFollowUp = false)
+        => SendMessageCoreAsync(text, waitForFollowUp, null);
+
+    private async Task SendMessageCoreAsync(string text, bool waitForFollowUp,
+        IReadOnlyList<AttachmentItem>? protocolAttachments)
     {
-        if ((string.IsNullOrWhiteSpace(text) && PendingAttachments.Count == 0) || IsBusy) return;
+        if (IsBusy)
+        {
+            if (protocolAttachments != null)
+                throw new InvalidOperationException($"Agent '{AgentName}' is busy; machine turn not sent.");
+            return;
+        }
+
+        if (string.IsNullOrWhiteSpace(text) &&
+            (protocolAttachments?.Count ?? PendingAttachments.Count) == 0) return;
 
         IsBusy = true;
         ErrorMessage = null;
         _cts = new CancellationTokenSource();
 
-        var attachmentsList = PendingAttachments.ToList();
-        PendingAttachments.Clear();
+        var attachmentsList = protocolAttachments?.ToList() ?? PendingAttachments.ToList();
+        if (protocolAttachments == null)
+            PendingAttachments.Clear();
 
         var agentRoleName = _agentEngine.Service != null
             ? $"Agent ({_agentEngine.Service.ProviderName})"
             : $"Agent ({_agentEngine.Settings.ActiveAIServiceProvider ?? "Disconnected"})";
 
         var userMsg = new ChatMessage 
         { 
             Role = "USER", 
             Text = text,
             Attachments = attachmentsList
         };
 
```

## Q-036_Part2BuildReceipt.txt
```text
  Determining projects to restore...
C:\hurley-garage\HurleyRaptorAI-net10\Dashboard\Dashboard.csproj : warning NU1510: PackageReference System.Text.Json will not be pruned. This package is automatically available and does not need to be referenced explicitly. Remove the PackageReference item.
  All projects are up-to-date for restore.
C:\hurley-garage\HurleyRaptorAI-net10\Dashboard\Dashboard.csproj : warning NU1510: PackageReference System.Text.Json will not be pruned. This package is automatically available and does not need to be referenced explicitly. Remove the PackageReference item.
C:\hurley-garage\HurleyRaptorAI-net10\Dashboard\Dashboard_g0akvccj_wpftmp.csproj : warning NU1510: PackageReference System.Text.Json will not be pruned. This package is automatically available and does not need to be referenced explicitly. Remove the PackageReference item.
C:\hurley-garage\HurleyRaptorAI-net10\Dashboard\Views\MainWindow.xaml.cs(77,48): warning CS8622: Nullability of reference types in type of parameter 'sender' of 'void MainWindow.UpdateLoop(object sender, EventArgs e)' doesn't match the target delegate 'EventHandler' (possibly because of nullability attributes). [C:\hurley-garage\HurleyRaptorAI-net10\Dashboard\Dashboard_g0akvccj_wpftmp.csproj]
C:\hurley-garage\HurleyRaptorAI-net10\Dashboard\Views\MainWindow.xaml.cs(193,48): warning CS8622: Nullability of reference types in type of parameter 'sender' of 'void MainWindow.UpdateLoop(object sender, EventArgs e)' doesn't match the target delegate 'EventHandler' (possibly because of nullability attributes). [C:\hurley-garage\HurleyRaptorAI-net10\Dashboard\Dashboard_g0akvccj_wpftmp.csproj]
C:\hurley-garage\HurleyRaptorAI-net10\Dashboard\Views\MainWindow.xaml.cs(256,24): warning CS8618: Non-nullable property 'Shape' must contain a non-null value when exiting constructor. Consider adding the 'required' modifier or declaring the property as nullable. [C:\hurley-garage\HurleyRaptorAI-net10\Dashboard\Dashboard_g0akvccj_wpftmp.csproj]
C:\hurley-garage\HurleyRaptorAI-net10\Dashboard\Views\AgentView.xaml.cs(17,18): warning CS0169: The field 'AgentView._isBackchannelOpen' is never used [C:\hurley-garage\HurleyRaptorAI-net10\Dashboard\Dashboard_g0akvccj_wpftmp.csproj]
C:\hurley-garage\HurleyRaptorAI-net10\Dashboard\Services\AIServices\Gemini\BaseGeminiAIService.cs(78,17): warning CA2024: Do not use 'reader.EndOfStream' in an async method (https://learn.microsoft.com/dotnet/fundamentals/code-analysis/quality-rules/ca2024) [C:\hurley-garage\HurleyRaptorAI-net10\Dashboard\Dashboard_g0akvccj_wpftmp.csproj]
C:\hurley-garage\HurleyRaptorAI-net10\Dashboard\Views\MainWindow.xaml.cs(77,48): warning CS8622: Nullability of reference types in type of parameter 'sender' of 'void MainWindow.UpdateLoop(object sender, EventArgs e)' doesn't match the target delegate 'EventHandler' (possibly because of nullability attributes). [C:\hurley-garage\HurleyRaptorAI-net10\Dashboard\Dashboard.csproj]
C:\hurley-garage\HurleyRaptorAI-net10\Dashboard\Views\MainWindow.xaml.cs(193,48): warning CS8622: Nullability of reference types in type of parameter 'sender' of 'void MainWindow.UpdateLoop(object sender, EventArgs e)' doesn't match the target delegate 'EventHandler' (possibly because of nullability attributes). [C:\hurley-garage\HurleyRaptorAI-net10\Dashboard\Dashboard.csproj]
C:\hurley-garage\HurleyRaptorAI-net10\Dashboard\Views\MainWindow.xaml.cs(256,24): warning CS8618: Non-nullable property 'Shape' must contain a non-null value when exiting constructor. Consider adding the 'required' modifier or declaring the property as nullable. [C:\hurley-garage\HurleyRaptorAI-net10\Dashboard\Dashboard.csproj]
C:\hurley-garage\HurleyRaptorAI-net10\Dashboard\Views\AgentView.xaml.cs(17,18): warning CS0169: The field 'AgentView._isBackchannelOpen' is never used [C:\hurley-garage\HurleyRaptorAI-net10\Dashboard\Dashboard.csproj]
C:\hurley-garage\HurleyRaptorAI-net10\Dashboard\Services\AIServices\Gemini\BaseGeminiAIService.cs(78,17): warning CA2024: Do not use 'reader.EndOfStream' in an async method (https://learn.microsoft.com/dotnet/fundamentals/code-analysis/quality-rules/ca2024) [C:\hurley-garage\HurleyRaptorAI-net10\Dashboard\Dashboard.csproj]
  Dashboard -> C:\hurley-garage\HurleyRaptorAI-net10\Dashboard\bin\Debug\net10.0-windows\Dashboard.dll

Build succeeded.

C:\hurley-garage\HurleyRaptorAI-net10\Dashboard\Dashboard.csproj : warning NU1510: PackageReference System.Text.Json will not be pruned. This package is automatically available and does not need to be referenced explicitly. Remove the PackageReference item.
C:\hurley-garage\HurleyRaptorAI-net10\Dashboard\Dashboard.csproj : warning NU1510: PackageReference System.Text.Json will not be pruned. This package is automatically available and does not need to be referenced explicitly. Remove the PackageReference item.
C:\hurley-garage\HurleyRaptorAI-net10\Dashboard\Dashboard_g0akvccj_wpftmp.csproj : warning NU1510: PackageReference System.Text.Json will not be pruned. This package is automatically available and does not need to be referenced explicitly. Remove the PackageReference item.
C:\hurley-garage\HurleyRaptorAI-net10\Dashboard\Views\MainWindow.xaml.cs(77,48): warning CS8622: Nullability of reference types in type of parameter 'sender' of 'void MainWindow.UpdateLoop(object sender, EventArgs e)' doesn't match the target delegate 'EventHandler' (possibly because of nullability attributes). [C:\hurley-garage\HurleyRaptorAI-net10\Dashboard\Dashboard_g0akvccj_wpftmp.csproj]
C:\hurley-garage\HurleyRaptorAI-net10\Dashboard\Views\MainWindow.xaml.cs(193,48): warning CS8622: Nullability of reference types in type of parameter 'sender' of 'void MainWindow.UpdateLoop(object sender, EventArgs e)' doesn't match the target delegate 'EventHandler' (possibly because of nullability attributes). [C:\hurley-garage\HurleyRaptorAI-net10\Dashboard\Dashboard_g0akvccj_wpftmp.csproj]
C:\hurley-garage\HurleyRaptorAI-net10\Dashboard\Views\MainWindow.xaml.cs(256,24): warning CS8618: Non-nullable property 'Shape' must contain a non-null value when exiting constructor. Consider adding the 'required' modifier or declaring the property as nullable. [C:\hurley-garage\HurleyRaptorAI-net10\Dashboard\Dashboard_g0akvccj_wpftmp.csproj]
C:\hurley-garage\HurleyRaptorAI-net10\Dashboard\Views\AgentView.xaml.cs(17,18): warning CS0169: The field 'AgentView._isBackchannelOpen' is never used [C:\hurley-garage\HurleyRaptorAI-net10\Dashboard\Dashboard_g0akvccj_wpftmp.csproj]
C:\hurley-garage\HurleyRaptorAI-net10\Dashboard\Services\AIServices\Gemini\BaseGeminiAIService.cs(78,17): warning CA2024: Do not use 'reader.EndOfStream' in an async method (https://learn.microsoft.com/dotnet/fundamentals/code-analysis/quality-rules/ca2024) [C:\hurley-garage\HurleyRaptorAI-net10\Dashboard\Dashboard_g0akvccj_wpftmp.csproj]
C:\hurley-garage\HurleyRaptorAI-net10\Dashboard\Views\MainWindow.xaml.cs(77,48): warning CS8622: Nullability of reference types in type of parameter 'sender' of 'void MainWindow.UpdateLoop(object sender, EventArgs e)' doesn't match the target delegate 'EventHandler' (possibly because of nullability attributes). [C:\hurley-garage\HurleyRaptorAI-net10\Dashboard\Dashboard.csproj]
C:\hurley-garage\HurleyRaptorAI-net10\Dashboard\Views\MainWindow.xaml.cs(193,48): warning CS8622: Nullability of reference types in type of parameter 'sender' of 'void MainWindow.UpdateLoop(object sender, EventArgs e)' doesn't match the target delegate 'EventHandler' (possibly because of nullability attributes). [C:\hurley-garage\HurleyRaptorAI-net10\Dashboard\Dashboard.csproj]
C:\hurley-garage\HurleyRaptorAI-net10\Dashboard\Views\MainWindow.xaml.cs(256,24): warning CS8618: Non-nullable property 'Shape' must contain a non-null value when exiting constructor. Consider adding the 'required' modifier or declaring the property as nullable. [C:\hurley-garage\HurleyRaptorAI-net10\Dashboard\Dashboard.csproj]
C:\hurley-garage\HurleyRaptorAI-net10\Dashboard\Views\AgentView.xaml.cs(17,18): warning CS0169: The field 'AgentView._isBackchannelOpen' is never used [C:\hurley-garage\HurleyRaptorAI-net10\Dashboard\Dashboard.csproj]
C:\hurley-garage\HurleyRaptorAI-net10\Dashboard\Services\AIServices\Gemini\BaseGeminiAIService.cs(78,17): warning CA2024: Do not use 'reader.EndOfStream' in an async method (https://learn.microsoft.com/dotnet/fundamentals/code-analysis/quality-rules/ca2024) [C:\hurley-garage\HurleyRaptorAI-net10\Dashboard\Dashboard.csproj]
    13 Warning(s)
    0 Error(s)

BinaryLogger wrote to: C:\Users\Charlie Hurley\AppData\Local\Temp\Q036_Part2_2e5b8e228b7d45a0a762ab21aee7dacc\Q036_Part2.binlog

Time Elapsed 00:00:05.38
```

## Q-036_AttachmentIsolationReceipt.txt
```text
Exit code: -532462766
```

## Q-036_AttachmentIsolationRevalidationReceipt.txt
```text
Expected file: C:\Users\Charlie Hurley\AppData\Local\Temp\Q036_Isolation_4f65a31017384cd4be3e59e41c0f7f5e\bin\Debug\net10.0-windows\DisposableRoot_Revalidation\machine.md
Actual text: '', files: C:\Users\Charlie Hurley\AppData\Local\Temp\Q036_Isolation_4f65a31017384cd4be3e59e41c0f7f5e\bin\Debug\net10.0-windows\DisposableRoot_Revalidation\machine.md
PASS: Machine attachment-only delivery and deduplication
PASS: Machine send preserves human pending attachment
PASS: Human attachment-only send consumes only human files
PASS: Missing attachment does not trigger empty provider turn
PASS: Repository artifact delivery preserved
PASS: Startup artifact delivery preserved
PASS: Busy machine turn rejected without contaminating human attachments
All seven isolation checks passed. No external AI calls.
Exit code: 0
```

## Q-036_FinalIsolationReceipt.txt
```text
Expected file: C:\Users\Charlie Hurley\AppData\Local\Temp\Q036_Isolation_4f65a31017384cd4be3e59e41c0f7f5e\bin\Debug\net10.0-windows\DisposableRoot_Final\machine.md
Actual text: '', files: C:\Users\Charlie Hurley\AppData\Local\Temp\Q036_Isolation_4f65a31017384cd4be3e59e41c0f7f5e\bin\Debug\net10.0-windows\DisposableRoot_Final\machine.md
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
All thirteen isolation and rail checks passed. No external AI calls.
Exit code: 0
```

## Q-036_FinalParserRegressionReceipt.txt
```text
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
```

## Final isolation harness
```csharp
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

var root = Path.Combine(AppContext.BaseDirectory, "DisposableRoot_Final");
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

bool rejected = false;
try
{
    await handler.ExecuteCommandAsync(FileCommand("machine.md"));
}
catch (InvalidOperationException)
{
    rejected = true;
}
finally
{
    pending.TrySetResult("Acknowledged.");
    await active;
}

Check(rejected && fake.Calls.Count == 5 &&
      vm.PendingAttachments.Count == 1 &&
      vm.PendingAttachments[0].FilePath == human,
      "Busy machine turn rejected without contaminating human attachments");

var legacy = BackchannelCommand.Parse("[BOARD]: \"" + machine + "\"");
Check(legacy.Count == 1 &&
      legacy[0].Attachments.Count > 0,
      "Legacy BOARD attachment recognized");

await handler.ExecuteCommandAsync(legacy[0]);

Check(fake.Calls.Count == 6 &&
      fake.Calls[5].Files.SequenceEqual(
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

Console.WriteLine("All thirteen isolation and rail checks passed. No external AI calls.");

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


```

## Final parser harness
```csharp
using System;
using System.IO;
using System.Linq;
using System.Reflection;
using System.Text.Json;

const string Dll="Dashboard/bin/Debug/net10.0-windows/Dashboard.dll", O="\u005BCOMMAND\u005D", Z="\u005B/COMMAND\u005D", A="\u005BAPPEND_TO\u005D", AC="\u005B/APPEND_TO\u005D";
var dll=Path.GetFullPath(Dll,Directory.GetCurrentDirectory());
if(!File.Exists(dll))throw new FileNotFoundException("Required Dashboard DLL is missing",dll);
var type=Assembly.LoadFrom(dll).GetType("Dashboard.Engines.AgentResponseProtocolHandler")??throw new Exception("Handler type missing");
var parser=type.GetMethod("ParseEmbeddedCommand",BindingFlags.Static|BindingFlags.Public|BindingFlags.NonPublic)??throw new Exception("Parser missing");
static string J(object x)=>JsonSerializer.Serialize(x);
static string B(object x)=>O+J(x)+Z;
static JsonElement Run(MethodInfo p,string s){var x=p.Invoke(null,new object?[]{s,"Q-030-Harness",false});if(x is null)return default;using var d=JsonDocument.Parse(JsonSerializer.Serialize(x));return d.RootElement.Clone();}
static bool TryG(JsonElement x,string n,out JsonElement value){if(x.ValueKind==JsonValueKind.Object)foreach(var p in x.EnumerateObject())if(p.Name.Equals(n,StringComparison.OrdinalIgnoreCase)){value=p.Value;return true;}value=default;return false;}
static JsonElement G(JsonElement x,string n){if(TryG(x,n,out var value))return value;throw new Exception("missing "+n);}
static string S(JsonElement x,string n)=>G(x,n).GetString()!;
static void Eq(string a,string b,string n){if(!a.Equals(b,StringComparison.OrdinalIgnoreCase))throw new Exception(n);}
static void True(bool v,string n){if(!v)throw new Exception(n);}
static void Cmd(JsonElement x,string c)=>Eq(S(x,"Command"),c,"command");
static bool Actionable(JsonElement x){if(!TryG(x,"Payload",out var p)||p.ValueKind!=JsonValueKind.Object)return false;return p.EnumerateObject().Any(v=>(v.Name.Equals("message",StringComparison.OrdinalIgnoreCase)||v.Name.Equals("prompt",StringComparison.OrdinalIgnoreCase))&&v.Value.ValueKind==JsonValueKind.String&&!string.IsNullOrWhiteSpace(v.Value.GetString()))||p.EnumerateObject().Any(v=>(v.Name.Equals("paths",StringComparison.OrdinalIgnoreCase)||v.Name.Equals("attachments",StringComparison.OrdinalIgnoreCase))&&v.Value.ValueKind==JsonValueKind.Array&&v.Value.GetArrayLength()>0);}
static void NoFollow(JsonElement x)=>True(G(G(x,"Payload"),"followUpCommand").ValueKind==JsonValueKind.Null,"unexpected follow-up");
var nl=Environment.NewLine;var q=(char)34;var bs=(char)92;var dq=q.ToString()+q;
var cases=new (string,Action)[]{
 ("Q036 short acknowledgment",()=>{
     True(Run(parser,"Acknowledged. Stopping.").ValueKind==JsonValueKind.Undefined,"unexpected command");
 }),
 ("Q036 long conversational report",()=>{
     True(Run(parser,new string('a',1000)).ValueKind==JsonValueKind.Undefined,"unexpected recovery");
 }),
 ("Q036 boot acknowledgment",()=>{
     True(parser.Invoke(null,new object?[]{new string('a',1000),"Q036",true}) is null,"unexpected boot command");
 }),
 ("Q036 invalid explicit empty command",()=>{
     var r=Run(parser,B(new{command="chat_request",payload=new{}}));
     Cmd(r,"chat_request");
     True(S(G(r,"Payload"),"message").Contains("recognized"),"missing validation");
 }),
 ("Q036 file request preserved",()=>{
     var r=Run(parser,"[REQUEST_FILE]: \"Brain/test.md\"");
     Cmd(r,"load_artifact");
     Eq(G(G(r,"Payload"),"paths")[0].GetString()!,"Brain/test.md","path");
 }),
 ("Q036 structured attachment-only recognition",()=>{
     var r=Run(parser,B(new{command="chat_request",payload=new{attachments=new[]{new{path="Brain/test.md"}}}}));
     Cmd(r,"chat_request");
     True(G(G(r,"Payload"),"attachments").GetArrayLength()==1,"attachment lost");
 }),
("baseline",()=>{var r=Run(parser,B(new{command="chat_request",payload=new{message="base"}}));Cmd(r,"chat_request");Eq(S(G(r,"Payload"),"message"),"base","baseline");}),
("newest first",()=>{var r=Run(parser,B(new{command="chat_request",payload=new{message="old"}})+B(new{command="load_artifact",payload=new{paths=new[]{"Brain/new.md"}}}));Cmd(r,"load_artifact");Eq(G(G(r,"Payload"),"paths")[0].GetString()!,"Brain/new.md","newest");}),
("closed recovery and repeated markers",()=>{var marker=O+" "+Z;var first=O+J(new{command="chat_request",payload=new{message="closed",prompt=marker}})+Z+nl;var r=Run(parser,first+B(new{command="chat_request",payload=new{message=marker,prompt=marker}}));Cmd(r,"chat_request");Eq(S(G(r,"Payload"),"message"),marker,"message");Eq(S(G(r,"Payload"),"prompt"),marker,"prompt");}),
("raw lexical escape parity",()=>{var oddRun=new string(bs,3);var oddRaw=O+"{"+q+"command"+q+":"+q+"chat_request"+q+","+q+"payload"+q+":{"+q+"message"+q+":"+q+"a"+oddRun+q+"b "+O+" "+Z+q+"}}"+Z;var odd=Run(parser,oddRaw);Cmd(odd,"chat_request");Eq(S(G(odd,"Payload"),"message"),"a"+bs+q+"b "+O+" "+Z,"odd escape");var evenRun=new string(bs,2);var evenRaw=O+"{"+q+"command"+q+":"+q+"chat_request"+q+","+q+"payload"+q+":{"+q+"message"+q+":"+q+"a"+evenRun+q+"}}"+Z;var even=Run(parser,evenRaw);Cmd(even,"chat_request");Eq(S(G(even,"Payload"),"message"),"a"+bs,"even run before closing quote");}),
("incomplete recovery",()=>{var r=Run(parser,O+"{"+q+"command"+q+":"+q+"chat_request"+q+nl+B(new{command="load_artifact",payload=new{paths=new[]{"Brain/x.md"}}}));Cmd(r,"load_artifact");}),
("unmatched and missing close nonactionable",()=>{var r=Run(parser,O+"{"+q+"command"+q+":"+q+"chat_request"+q+","+q+"payload"+q+":{"+q+"message"+q+":"+q+"bad "+O+Z);Cmd(r,"chat_request");True(!Actionable(r),"unmatched actionable");var m=Run(parser,O+J(new{command="chat_request",payload=new{message="open"}}));Cmd(m,"chat_request");True(!TryG(m,"Payload",out var p)||p.ValueKind==JsonValueKind.Null||!Actionable(m),"missing-close payload/actionability");}),
("malformed then valid",()=>{var r=Run(parser,O+"{"+q+"command"+q+":"+Z+" "+B(new{command="chat_request",payload=new{message="valid"}}));Eq(S(G(r,"Payload"),"message"),"valid","malformed recovery");}),
("unrecognized",()=>{var r=Run(parser,O+"{"+q+"bogus"+q+":"+q+"x"+q+"}"+Z);Cmd(r,"chat_request");True(S(G(r,"Payload"),"message").Contains("recognized"),"nudge");}),
("append pre-close isolation",()=>{var r=Run(parser,A+": "+q+"tmp.md"+q+nl+"before close"+nl+AC+nl+"after close prose");Cmd(r,"append_file");Eq(S(G(r,"Payload"),"content"),"before close","pre-close content");NoFollow(r);}),
("empty append content",()=>{var r=Run(parser,A+": "+q+"tmp.md"+q+nl+nl+AC);Cmd(r,"chat_request");True(S(G(r,"Payload"),"message").Contains("Invalid append marker"),"empty content");}),
("append one terminal",()=>{var appendBase=A+": "+q+"tmp.md"+q+nl+"content"+nl+AC+nl;var r=Run(parser,appendBase+B(new{command="chat_request",payload=new{message="terminal"}}));Cmd(r,"append_file");using var d=JsonDocument.Parse(S(G(r,"Payload"),"followUpCommand"));Cmd(d.RootElement,"chat_request");Eq(S(G(d.RootElement,"Payload"),"message"),"terminal","terminal");}),
("terminal rejection matrix",()=>{var appendBase=A+": "+q+"tmp.md"+q+nl+"content"+nl+AC+nl;var tails=new[]{O+"{"+q+"command"+q+":"+Z,O+"{"+q+"command"+q+":"+q+"chat_request"+q+","+q+"payload"+q+":{"+q+"message"+q+":"+q+"bad"+Z,O+"{"+q+"command"+q+":"+Z+" "+B(new{command="chat_request",payload=new{message="later"}}),B(new{command="chat_request",payload=new{message="one"}})+" prose"};foreach(var tail in tails){var r=Run(parser,appendBase+tail);Cmd(r,"append_file");NoFollow(r);}}),
("invalid path variants",()=>{var paths=new[]{dq,q+"tmp.md","tmp.md"+q,string.Empty};foreach(var path in paths){var r=Run(parser,A+": "+path+nl+"content"+nl+AC);Cmd(r,"chat_request");True(S(G(r,"Payload"),"message").Contains("Invalid append marker"),"invalid path");}}),
("fenced close",()=>{var r=Run(parser,A+": "+q+"tmp.md"+q+nl+"```"+nl+AC+nl+"```"+nl+AC);Cmd(r,"append_file");True(S(G(r,"Payload"),"content").Contains(AC),"fence");})};
var failures=0;foreach(var test in cases){try{test.Item2();Console.WriteLine("PASS "+test.Item1);}catch(Exception e){failures++;Console.WriteLine("FAIL "+test.Item1+": "+e.Message);}}Environment.ExitCode=failures==0?0:1;

```
