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
using Dashboard.Services.AIServices.Gemini;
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
    private static readonly IRaptorRail[] _beforeCommandRails =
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
            throw new InvalidOperationException("Raptor Intervention: command execution suspended.");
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

            // Clears this agent's provider conversation and boots it again, like an app restart.
            // An optional message is queued last, so it arrives after any file the boot asks for.
            case "new_session":
                _agentEngine.ClearHistory();
                await LogAsync("NEW_SESSION", $"Conversation cleared. Requested by {cmd.From}.");
                await HandleBootIdentityCommandAsync();
                await HandleLoadCurrentArtifactCommandAsync(rootDir);
                if (AgentResponseProtocolHandler.HasActionablePayload(cmd))
                {
                    cmd.Command = "chat_request";
                    _peerResolver?.Invoke(agentName, agentName)?.FirstOrDefault()?.EnqueueExternalCommand(cmd);
                }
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
                if (cmd.Payload.Value.TryGetProperty("followUpRejection", out var rejectionElem) &&
                    rejectionElem.ValueKind == JsonValueKind.String)
                {
                    nudge = $"{AgentResponseProtocolHandler.FollowUpRejectedMarker} {rejectionElem.GetString()} " +
                        $"Saved to '{Path.GetFileName(resolvedRelPath)}'; do not append it again. Send only the corrected " +
                        "follow-up command under the existing authorization. If it is also rejected, Raptor will stop and report to the human.";
                }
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

    // Checks the file while the agent can still be told about it, and keeps the checked bytes, so what is
    // sent is what was checked even if the file changes. Returns null if the file cannot be sent.
    private async Task<AttachmentItem?> TryAttachAsync(string path)
    {
        try
        {
            var item = AttachmentItem.FromFile(path);
            (item.RawBytes, _) = await item.ReadAsync(allowBmp: _agentEngine.Service is BaseGeminiAIService);
            return item;
        }
        catch (Exception ex)
        {
            await LogAsync("ATTACH_REJECTED", ex.Message);
            return null;
        }
    }

    // An absolute path as seen from the repository, or null if it is not a usable path at all.
    private static string? ToRepositoryPath(string rootDir, string? path)
    {
        try { return Path.IsPathRooted(path) ? Path.GetRelativePath(rootDir, path) : path; }
        catch (Exception ex) when (ex is ArgumentException or NotSupportedException or IOException) { return null; }
    }

    private static bool IsRuntimeStateFile(string rootDir, string path)
    {
        try { return LibrarianService.IsRuntimeStatePath(rootDir, path) && File.Exists(Path.Combine(rootDir, path)); }
        catch (Exception ex) when (ex is ArgumentException or NotSupportedException or IOException) { return false; }
    }

    private async Task HandleChatRequestCommandAsync(string rootDir, BackchannelCommand cmd)
    {
        var attachments = new List<AttachmentItem>();
        var rejected = new HashSet<string>();
        var anyRefused = false;
        var attachedPaths = new HashSet<string>(StringComparer.OrdinalIgnoreCase);

        // Files named in a command follow the same repository boundary as load_artifact. Files the human
        // attaches to a message do not come through here.
        async Task AddFileAsync(string? named, string? requested)
        {
            var relPath = ToRepositoryPath(rootDir, named);
            if (!TryResolveRepositoryReadFile(rootDir, relPath, out var path, out var failureCode))
            {
                if (failureCode == "path_denied" && IsRuntimeStateFile(rootDir, relPath!))
                    throw new InvalidOperationException("RuntimeState attachments are reserved for human recovery.");

                await LogAsync("ATTACH_WARN", $"Attachment {failureCode}: {named}");
                rejected.Add($"'{requested?.Replace("\0", "")}': {failureCode}");
                anyRefused |= failureCode != "not_found";
                return;
            }

            if (!attachedPaths.Add(path))
                return;

            if (await TryAttachAsync(path) is not { } item)
            {
                rejected.Add($"'{requested}': unsupported_file");
                anyRefused = true;
                return;
            }

            attachments.Add(item);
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
                        await AddFileAsync(relPath, Path.IsPathRooted(relPath) ? Path.GetFileName(relPath) : relPath);
                }
            }
        }
        else if (cmd.Attachments != null)
        {
            foreach (var attachment in cmd.Attachments)
                await AddFileAsync(attachment.FilePath, attachment.DisplayName);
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

        // The agent must know that evidence is missing from what it was given. A request whose only
        // content was files that do not exist still starts no turn, as before.
        if (rejected.Count > 0 && (anyRefused || attachments.Count > 0 || !string.IsNullOrWhiteSpace(message)))
            message = $"{message}\n\nRejected file requests: {string.Join("; ", rejected)}. No automatic retry was performed.".Trim();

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

            if (await TryAttachAsync(fullPath) is not { } item)
            {
                requestedPathFailures.Add($"'{requestedPath}': unsupported_file");
                continue;
            }

            attachments.Add(item);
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