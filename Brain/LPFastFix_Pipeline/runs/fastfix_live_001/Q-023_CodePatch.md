# Q-023 — Exact Code Patch Proposal

**Status:** Proposal only; not applied  
**Purpose:** Exact applicable C# changes for a controlled `queue_transition` command  
**Review:** Spock2 review through Scotty2 required before any implementation  
**Queue authorization:** `AgentIdentityConfig.QueuePath`  
**Queue mutation:** `status` and optional `next_action` only  
**Explicitly excluded:** `already_applied` handling, journal/sidecar/database, external-writer protection, strong idempotency, and human-authorization enforcement

No application, configuration, or queue changes were made.

---

## 1. `AgentSettings.cs`

### Add `QueuePath` to `AgentIdentityConfig`

```csharp
public sealed class AgentIdentityConfig
{
    public string Name { get; set; } = "Main Agent";
    public string Designation { get; set; } = "AI-1";
    public string Focus { get; set; } = "Main Agent";
    public string? CurrentArtifact { get; set; }
    public string? ActiveDirectory { get; set; } = "Brain/Experiments";

    // Null means this agent is not authorized to target a queue.
    public string? QueuePath { get; set; }
}
```

Only Scotty2's existing agent configuration should receive:

```json
"QueuePath": "Brain/LPFastFix_Pipeline/queue.json"
```

The application must not hard-code `LPFastFix`, derive a queue path from `ActiveDirectory`, or accept a queue path from the command payload.

---

## 2. `AgentBackchannelCommandHandler.cs` using directives

Add:

```csharp
using System.Collections.Concurrent;
using System.Text.Json.Nodes;
```

---

## 3. Add command dispatch

In `ExecuteCommandAsync`, add this case to the existing switch:

```csharp
case "queue_transition":
    await HandleQueueTransitionCommandAsync(rootDir, cmd);
    break;
```

---

## 4. Add types and shared state

Add these members inside `AgentBackchannelCommandHandler`:

```csharp
private static readonly ConcurrentDictionary<string, SemaphoreSlim> QueuePathLocks =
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
    bool RecoveryArtifactRetained);

private sealed class QueueTransitionException : Exception
{
    public QueueTransitionException(string code)
        : base(code)
    {
        Code = code;
    }

    public string Code { get; }
}
```

The status vocabulary and transition table must be confirmed against the application's approved queue policy before implementation. They are application policy, not human authorization.

---

## 5. Canonical queue lock helpers

Add:

```csharp
private static string CanonicalQueueLockKey(string fullPath)
{
    var canonical = Path.GetFullPath(fullPath)
        .TrimEnd(Path.DirectorySeparatorChar, Path.AltDirectorySeparatorChar);

    return canonical.ToUpperInvariant();
}

private static SemaphoreSlim GetQueuePathLock(string fullPath)
{
    var key = CanonicalQueueLockKey(fullPath);

    // Deliberately retain the semaphore for process lifetime. Removing it after
    // release would permit a remove/recreate race.
    return QueuePathLocks.GetOrAdd(
        key,
        static _ => new SemaphoreSlim(1, 1));
}
```

The lock lifecycle is:

1. Resolve the configured queue target.
2. Obtain the canonical-path semaphore.
3. Await it.
4. Perform the complete read/parse/validate/mutate/serialize/replace sequence.
5. Release it in `finally`.
6. Send feedback only after release.

The same lock must be used by `queue_transition` and by `replace_file` when `replace_file` resolves to the configured queue target.

---

## 6. Queue-path authorization

Add:

```csharp
private ReplaceTarget ResolveConfiguredQueueTarget(
    string rootDir,
    string? configuredQueuePath)
{
    if (string.IsNullOrWhiteSpace(configuredQueuePath))
        throw new QueueTransitionException("queue_not_configured");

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
        throw new QueueTransitionException("queue_path_denied");
    }

    var target = ResolveReplaceTarget(rootDir, normalized);

    if (!string.Equals(
            Path.GetExtension(target.FullPath),
            ".json",
            StringComparison.OrdinalIgnoreCase))
    {
        throw new QueueTransitionException("queue_path_denied");
    }

    return target;
}
```

`ResolveReplaceTarget` already enforces:

- root-relative `Brain/` paths;
- no traversal;
- existing regular file;
- no reparse-point root, target, or directory chain;
- target inside the application root.

The command payload must not contain `queue_path`. The executing agent's configured value is the only authorization source.

---

## 7. Strict command payload parsing

Add:

```csharp
private static QueueTransitionRequest ParseQueueTransitionRequest(
    BackchannelCommand cmd)
{
    if (!cmd.Payload.HasValue ||
        cmd.Payload.Value.ValueKind != JsonValueKind.Object)
    {
        throw new QueueTransitionException("invalid_payload");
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
            throw new QueueTransitionException("invalid_payload");
        }

        return value.GetString()!.Trim();
    }

    var itemId = ReadRequiredString(payload, "item_id");
    var expectedStatus = ReadRequiredString(payload, "expected_status");
    var newStatus = ReadRequiredString(payload, "new_status");

    var hasNextAction =
        payload.TryGetProperty("next_action", out var nextActionElement);

    string? nextAction = null;

    if (hasNextAction)
    {
        // Omission means preserve the existing field. JSON null is not
        // equivalent to omission and is intentionally rejected.
        if (nextActionElement.ValueKind != JsonValueKind.String ||
            string.IsNullOrWhiteSpace(nextActionElement.GetString()))
        {
            throw new QueueTransitionException("invalid_next_action");
        }

        nextAction = nextActionElement.GetString();
    }

    foreach (var property in payload.EnumerateObject())
    {
        if (!property.Name.Equals("item_id", StringComparison.Ordinal) &&
            !property.Name.Equals("expected_status", StringComparison.Ordinal) &&
            !property.Name.Equals("new_status", StringComparison.Ordinal) &&
            !property.Name.Equals("next_action", StringComparison.Ordinal))
        {
            throw new QueueTransitionException("unsupported_payload_field");
        }
    }

    return new QueueTransitionRequest(
        itemId,
        expectedStatus,
        newStatus,
        hasNextAction,
        nextAction);
}
```

There is intentionally no operation ID and no replay-success path. A retry after a successful transition will normally fail exact expected-status checking.

---

## 8. Duplicate-property validation

Add:

```csharp
private static void RejectDuplicateProperties(JsonElement element)
{
    switch (element.ValueKind)
    {
        case JsonValueKind.Object:
        {
            var names = new HashSet<string>(StringComparer.Ordinal);

            foreach (var property in element.EnumerateObject())
            {
                if (!names.Add(property.Name))
                    throw new QueueTransitionException("duplicate_property");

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
```

This must run before any `GetProperty` lookup and before converting the queue document to `JsonNode`. Duplicate JSON object names are rejected with a controlled result rather than silently applying first- or last-property semantics.

Unknown properties, nested values, and array order are preserved semantically by retaining the complete `JsonNode` document and mutating only the selected properties. Formatting and whitespace are not preserved.

---

## 9. Status policy validation

Add:

```csharp
private static void ValidateQueueTransitionPolicy(
    QueueTransitionRequest request)
{
    if (!QueueStatuses.Contains(request.ExpectedStatus) ||
        !QueueStatuses.Contains(request.NewStatus))
    {
        throw new QueueTransitionException("invalid_status");
    }

    if (!PermittedQueueTransitions.Contains(
            (request.ExpectedStatus, request.NewStatus)))
    {
        throw new QueueTransitionException("invalid_transition");
    }
}
```

This must run before reading the queue target's current status for mutation and before any other success decision.

There is no `already_applied` branch. If the current status is not exactly equal to `expected_status` using `StringComparison.Ordinal`, return `source_status_mismatch`.

---

## 10. Queue document validation and mutation

Add:

```csharp
private static void ValidateUniqueItemIdsAndMutate(
    JsonObject root,
    QueueTransitionRequest request)
{
    if (!root.TryGetPropertyValue("items", out var itemsNode) ||
        itemsNode is not JsonArray items)
    {
        throw new QueueTransitionException("invalid_queue_shape");
    }

    var ids = new HashSet<string>(StringComparer.Ordinal);
    JsonObject? target = null;

    foreach (var itemNode in items)
    {
        if (itemNode is not JsonObject item)
            throw new QueueTransitionException("invalid_queue_item");

        if (!item.TryGetPropertyValue("id", out var idNode) ||
            idNode is not JsonValue idValue ||
            !idValue.TryGetValue<string>(out var itemId) ||
            string.IsNullOrWhiteSpace(itemId))
        {
            throw new QueueTransitionException("invalid_queue_item");
        }

        if (!ids.Add(itemId))
            throw new QueueTransitionException("duplicate_item_id");

        if (string.Equals(
                itemId,
                request.ItemId,
                StringComparison.Ordinal))
        {
            if (target != null)
                throw new QueueTransitionException("ambiguous_item_id");

            target = item;
        }
    }

    if (target == null)
        throw new QueueTransitionException("item_not_found");

    if (!target.TryGetPropertyValue("status", out var statusNode) ||
        statusNode is not JsonValue statusValue ||
        !statusValue.TryGetValue<string>(out var currentStatus))
    {
        throw new QueueTransitionException("invalid_queue_item");
    }

    if (!QueueStatuses.Contains(currentStatus))
        throw new QueueTransitionException("invalid_status");

    if (!string.Equals(
            currentStatus,
            request.ExpectedStatus,
            StringComparison.Ordinal))
    {
        throw new QueueTransitionException("source_status_mismatch");
    }

    target["status"] = request.NewStatus;

    if (request.HasNextAction)
        target["next_action"] = request.NextAction;
}
```

The method must not add, remove, reorder, or reconstruct items. It must not modify `lane`, `updated_at`, `priority`, `source`, `target_lane`, `run_dir`, `summary`, or any unknown field.

---

## 11. Controlled replacement result

Replace the current replacement body with a private result-returning core. The existing public `replace_file` handler must continue to perform its current payload and path validation, then call this core and map the result to its existing feedback.

Add:

```csharp
private async Task<ReplacementResult> ReplaceControlledAsync(
    string rootDir,
    ReplaceTarget target,
    string content)
{
    string? temporaryPath = null;
    var replacementStarted = false;

    try
    {
        if (string.Equals(
                Path.GetExtension(target.FullPath),
                ".json",
                StringComparison.OrdinalIgnoreCase))
        {
            try
            {
                using var parsed = JsonDocument.Parse(content);
                RejectDuplicateProperties(parsed.RootElement);
            }
            catch (QueueTransitionException)
            {
                return new ReplacementResult(
                    false,
                    "duplicate_property",
                    false);
            }
            catch (JsonException)
            {
                return new ReplacementResult(
                    false,
                    "invalid_json",
                    false);
            }
        }

        temporaryPath = CreateReplaceTemporaryPath(target);

        await using (var stream = new FileStream(
            temporaryPath,
            FileMode.CreateNew,
            FileAccess.Write,
            FileShare.None,
            4096,
            FileOptions.SequentialScan))
        await using (var writer = new StreamWriter(
            stream,
            new UTF8Encoding(false),
            4096,
            leaveOpen: true))
        {
            await writer.WriteAsync(content);
            await writer.FlushAsync();
            await stream.FlushAsync();
        }

        ValidateTemporaryPath(rootDir, target, temporaryPath);

        replacementStarted = true;

        string? recoveryBackupPath;
        try
        {
            recoveryBackupPath =
                AtomicReplaceExistingFile(
                    temporaryPath,
                    target.FullPath);
        }
        catch (FileNotFoundException)
        {
            return new ReplacementResult(
                false,
                "not_found",
                recoveryArtifactRetained: true);
        }
        catch (DirectoryNotFoundException)
        {
            return new ReplacementResult(
                false,
                "not_found",
                recoveryArtifactRetained: true);
        }
        catch (UnauthorizedAccessException)
        {
            return new ReplacementResult(
                false,
                "access_denied",
                recoveryArtifactRetained: true);
        }
        catch (IOException)
        {
            return new ReplacementResult(
                false,
                "replace_failed",
                recoveryArtifactRetained: true);
        }

        temporaryPath = null;

        if (!string.IsNullOrWhiteSpace(recoveryBackupPath))
        {
            try
            {
                if (File.Exists(recoveryBackupPath))
                    File.Delete(recoveryBackupPath);
            }
            catch
            {
                // Preserve existing backup-cleanup behavior. The replacement
                // already succeeded; cleanup is not reported as a new write.
            }
        }

        return new ReplacementResult(
            true,
            "replaced",
            recoveryArtifactRetained: false);
    }
    catch (ReplacePathException ex)
    {
        return new ReplacementResult(false, ex.Code, false);
    }
    catch (DirectoryNotFoundException)
    {
        return new ReplacementResult(false, "not_found", false);
    }
    catch (FileNotFoundException)
    {
        return new ReplacementResult(false, "not_found", false);
    }
    catch (UnauthorizedAccessException)
    {
        return new ReplacementResult(false, "access_denied", false);
    }
    catch (IOException)
    {
        return new ReplacementResult(false, "write_failed", replacementStarted);
    }
    catch (JsonException)
    {
        return new ReplacementResult(false, "invalid_json", false);
    }
    catch
    {
        return new ReplacementResult(false, "replace_failed", replacementStarted);
    }
    finally
    {
        // Preserve the existing recovery boundary: before replacement begins,
        // remove an unused temporary; after replacement begins, retain it.
        if (!replacementStarted && !string.IsNullOrWhiteSpace(temporaryPath))
        {
            try
            {
                if (File.Exists(temporaryPath))
                    File.Delete(temporaryPath);
            }
            catch
            {
                // Existing cleanup is best effort.
            }
        }
    }
}
```

The implementation must retain the existing `CreateReplaceTemporaryPath`, `ValidateTemporaryPath`, and `AtomicReplaceExistingFile` methods unchanged unless compilation requires only visibility/signature adjustment.

`ReplaceControlledAsync` sends no log or acknowledgment. This is required so queue feedback can occur exactly once after lock release.

---

## 12. Existing `replace_file` preservation and queue lock participation

The current `HandleReplaceFileCommandAsync` behavior must remain unchanged for ordinary files:

- same payload validation;
- same path validation;
- same JSON syntax validation;
- same temporary-file and atomic replacement behavior;
- same cleanup/recovery boundary;
- same failure classifications;
- same success/failure acknowledgment wording.

Refactor its persistence section to call `ReplaceControlledAsync`.

Before invoking the core, determine whether the resolved target is the executing agent's configured queue:

```csharp
private bool IsConfiguredQueueTarget(
    string rootDir,
    ReplaceTarget target)
{
    var configuredPath =
        _agentEngine.Settings.Agent?.QueuePath;

    if (string.IsNullOrWhiteSpace(configuredPath))
        return false;

    try
    {
        var configuredTarget =
            ResolveConfiguredQueueTarget(rootDir, configuredPath);

        return string.Equals(
            configuredTarget.FullPath,
            target.FullPath,
            StringComparison.OrdinalIgnoreCase);
    }
    catch
    {
        return false;
    }
}
```

For a queue-targeted `replace_file`, acquire the same canonical lock before its existing read/validate/replace operation and release it before its existing feedback. Do not lock ordinary files.

The exact extraction must ensure feedback is outside the lock:

```csharp
SemaphoreSlim? queueLock = null;
var queueLockHeld = false;

try
{
    // Existing replace_file payload/path validation occurs here.
    // Resolve target before deciding whether a queue lock is needed.

    if (IsConfiguredQueueTarget(rootDir, target))
    {
        queueLock = GetQueuePathLock(target.FullPath);
        await queueLock.WaitAsync();
        queueLockHeld = true;
    }

    // Existing replacement operation, including any read/validation required
    // by the existing replace_file path, runs here.
}
finally
{
    if (queueLockHeld)
        queueLock!.Release();
}

// Existing replace_file feedback occurs here, after release.
```

The final implementation must not call `TryLogReplaceFeedbackAsync` or `TrySendReplaceAcknowledgmentAsync` while `queueLockHeld` is true.

---

## 13. Complete queue-transition handler

Add:

```csharp
private async Task HandleQueueTransitionCommandAsync(
    string rootDir,
    BackchannelCommand cmd)
{
    ReplaceTarget? target = null;
    SemaphoreSlim? queueLock = null;
    var lockHeld = false;
    ReplacementResult? replacement = null;
    string resultCode = "replace_failed";
    var success = false;

    try
    {
        var request = ParseQueueTransitionRequest(cmd);
        ValidateQueueTransitionPolicy(request);

        target = ResolveConfiguredQueueTarget(
            rootDir,
            _agentEngine.Settings.Agent?.QueuePath);

        queueLock = GetQueuePathLock(target.FullPath);
        await queueLock.WaitAsync();
        lockHeld = true;

        var originalJson =
            await File.ReadAllTextAsync(target.FullPath);

        using (var parsed = JsonDocument.Parse(originalJson))
        {
            RejectDuplicateProperties(parsed.RootElement);
        }

        var root = JsonNode.Parse(originalJson) as JsonObject
            ?? throw new QueueTransitionException("invalid_queue_shape");

        ValidateUniqueItemIdsAndMutate(root, request);

        var output = root.ToJsonString(new JsonSerializerOptions
        {
            WriteIndented = true
        });

        using (var outputDocument = JsonDocument.Parse(output))
        {
            RejectDuplicateProperties(outputDocument.RootElement);
        }

        replacement = await ReplaceControlledAsync(
            rootDir,
            target,
            output);

        resultCode = replacement.Code;
        success = replacement.Succeeded;
    }
    catch (QueueTransitionException ex)
    {
        resultCode = ex.Code;
        success = false;
    }
    catch (JsonException)
    {
        resultCode = "invalid_json";
        success = false;
    }
    catch (UnauthorizedAccessException)
    {
        resultCode = "access_denied";
        success = false;
    }
    catch (IOException)
    {
        resultCode = "replace_failed";
        success = false;
    }
    catch
    {
        resultCode = "malformed_dom";
        success = false;
    }
    finally
    {
        if (lockHeld)
            queueLock!.Release();
    }

    // Feedback is deliberately after the lock is released.
    await ReportQueueTransitionResultAsync(
        target?.RelativePath ?? "<unresolved>",
        resultCode,
        success,
        replacement?.RecoveryArtifactRetained ?? false);
}
```

Add:

```csharp
private async Task ReportQueueTransitionResultAsync(
    string relativePath,
    string code,
    bool success,
    bool recoveryArtifactRetained)
{
    var message = success
        ? $"queue_transition for '{relativePath}' completed: {code}."
        : $"queue_transition failed for '{relativePath}': {code}. " +
          "No automatic retry was performed.";

    if (recoveryArtifactRetained)
    {
        message += " Recovery artifact retained for inspection.";
    }

    try
    {
        await LogAsync(
            "QUEUE_TRANSITION",
            $"{relativePath}: {code}; success={success}; " +
            $"recovery={recoveryArtifactRetained}.");
    }
    catch
    {
        // Feedback failure does not change persistence result.
    }

    try
    {
        await _sendMessage(message, false);
    }
    catch
    {
        // No retry. Persistence result remains final.
    }
}
```

There is no `already_applied` branch. A retry after successful `IN_PROGRESS` → `COMPLETED` receives `source_status_mismatch`, which is intentional under this requested contract.

---

## 14. Failure classifications

The queue command may return:

```text
invalid_payload
unsupported_payload_field
invalid_next_action
queue_not_configured
queue_path_denied
path_denied
not_found
access_denied
invalid_json
duplicate_property
malformed_dom
invalid_queue_shape
invalid_queue_item
duplicate_item_id
item_not_found
ambiguous_item_id
invalid_status
invalid_transition
source_status_mismatch
write_failed
replace_failed
```

No automatic retry occurs. The queue remains unchanged for all failures before replacement begins. If replacement has begun, the existing recovery behavior and classification are retained.

---

## 15. Human authorization boundary

`queue_transition` does not enforce human approval. It only enforces:

- configured queue authorization;
- payload shape;
- JSON integrity;
- unique IDs;
- exact expected status;
- status vocabulary;
- permitted status transition;
- authorized field mutation.

Q-014 remains responsible for application-level human authorization before a mutating command is enqueued. Status policy must not be represented as human approval.

---

## 16. Required tests

### Configuration

- `QueuePath` deserializes into `AgentIdentityConfig`.
- Scotty2 resolves exactly `Brain/LPFastFix_Pipeline/queue.json`.
- agents without `QueuePath` receive `queue_not_configured`.
- a command cannot supply `queue_path`.
- arbitrary `Brain/*.json` targets are rejected.
- absolute, traversal, reparse-point, directory, and non-JSON paths are rejected.
- application authorization code contains no LPFastFix literal.

### Payload and policy

- required-field omission/wrong types;
- unsupported fields;
- duplicate command properties;
- omitted `next_action` preserves the existing value;
- explicit JSON `null` is rejected;
- non-string/blank `next_action` is rejected;
- invalid status vocabulary is rejected before any replay decision;
- invalid transition is rejected before any replay decision;
- exact ordinal expected-status checking;
- case-different statuses fail;
- no `already_applied` result exists.

### Queue preservation

- duplicate root, nested, and item properties are rejected;
- malformed DOM maps to controlled `malformed_dom`;
- duplicate IDs fail;
- missing and ambiguous item IDs fail;
- unknown root/item properties survive;
- nested values survive;
- array order survives;
- only target `status` changes when `next_action` is omitted;
- only target `status` and `next_action` change when supplied;
- all unrelated item fields survive semantically.

### Replacement and feedback

- ordinary `replace_file` behavior remains unchanged;
- queue-targeted `replace_file` uses the queue lock;
- controlled helper cannot receive agent-supplied replacement content;
- temporary write, flush, atomic replacement, backup, and recovery behavior remain;
- queue feedback is emitted exactly once;
- feedback occurs after semaphore release;
- no automatic retry occurs.

### Concurrency

- two queue transitions on the same canonical path serialize;
- queue transition and queue-targeted `replace_file` serialize;
- the lock covers read through replacement;
- locks for different paths are independent;
- semaphore lifecycle retains the registry entry;
- tests document, rather than overclaim, external-writer, cross-process, restart, compare-and-swap, and strong-idempotency limitations.

---

## 17. Explicit limitations and fallout

- This remains whole-file read/modify/replace.
- Existing atomic replacement prevents torn files, not uncontrolled external lost updates.
- The process-local semaphore does not protect another process, external tool, restart race, or writer that bypasses the handler.
- There is no compare-and-swap or revision check.
- There is no operation ID and no strong idempotency.
- A successful transition retried with the old expected status returns `source_status_mismatch`.
- Duplicate JSON property names are rejected rather than normalized or preserved.
- JSON formatting may change; semantic unknown-property, nested-value, and array-order preservation is required.
- Q-014 human authorization remains outside this command.
- The exact Scotty2 configuration file path must be confirmed before applying the configuration metadata.
- No application or queue state was modified by this proposal.

---

## 18. Review gate

This artifact must be independently checked by Spock2 for:

1. compile correctness against the actual target framework;
2. correct `AgentIdentityConfig` binding and Scotty2-only configuration;
3. preservation of existing `replace_file` behavior;
4. complete shared lock coverage;
5. lock release before all feedback;
6. strict validation order;
7. duplicate-property and DOM behavior;
8. semantic preservation claims;
9. exactly-once queue feedback;
10. explicit non-guarantees.

No code or configuration changes may be applied until Spock2 validation and subsequent CMH approval are complete.

`Q-023_CodePatch.md` was prepared and saved as a proposal only. No application, configuration, or queue changes were applied.

The artifact is ready for the separate Scotty2 handoff with Spock2 review requested.
