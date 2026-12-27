# Q-023 — Corrected Complete Code Patch Proposal

**Status:** Proposal only; not applied  
**Target:** .NET 10  
**Review gate:** Spock2 review through Scotty2, then CMH approval  
**Configuration file:** `Dashboard/AgentConfigs/Scotty2.json`  
**Queue authorization:** `AgentIdentityConfig.QueuePath`  
**Queue path configured for Scotty2:** `Brain/LPFastFix_Pipeline/queue.json`

This corrected patch addresses the concrete implementation defects identified by Spock2:

- retains the original synchronous write and `Flush(flushToDisk: true)`;
- retains the original exception classifications and recovery-temporary behavior;
- leaves ordinary `replace_file` JSON validation as syntax-only validation;
- uses one canonical per-path lock for **every** `replace_file` target and every `queue_transition` target, independent of executing-agent configuration;
- releases locks before all logging and acknowledgments;
- provides complete replacement methods rather than insertion pseudocode;
- has no `already_applied` path;
- does not claim external-writer, cross-process, restart, compare-and-swap, or strong-idempotency protection;
- leaves human authorization to Q-014.

No application, configuration, or queue changes are included or applied.

---

## 1. Configuration model change

### File: `AgentSettings.cs`

Add the nullable setting to the existing `AgentIdentityConfig` class:

```csharp
public sealed class AgentIdentityConfig
{
    public string Name { get; set; } = "Main Agent";
    public string Designation { get; set; } = "AI-1";
    public string Focus { get; set; } = "Main Agent";
    public string? CurrentArtifact { get; set; }
    public string? ActiveDirectory { get; set; } = "Brain/Experiments";
    public string? QueuePath { get; set; }
}
```

### File: `Dashboard/AgentConfigs/Scotty2.json`

Add this property inside the existing `Agent` object:

```json
"QueuePath": "Brain/LPFastFix_Pipeline/queue.json"
```

No other agent configuration receives a queue path in this proposal.

The command payload does not accept `queue_path`. Queue authorization comes only from the executing agent's configuration.

---

## 2. Required using directives

In `AgentBackchannelCommandHandler.cs`, add:

```csharp
using System.Collections.Concurrent;
using System.Text.Json.Nodes;
```

The existing `using System.Text.Json;`, `using System.Text;`, and other directives remain.

---

## 3. Dispatch change

Add this case to the existing `ExecuteCommandAsync` switch:

```csharp
case "queue_transition":
    await HandleQueueTransitionCommandAsync(rootDir, cmd);
    break;
```

---

## 4. New fields, records, and exceptions

Add these members inside `AgentBackchannelCommandHandler`:

```csharp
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

The lock dictionary is process-lifetime state. Entries are intentionally retained; removing an entry after release could allow a remove/recreate race.

---

## 5. Complete lock helpers

Add:

```csharp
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
```

Every replacement operation uses these methods, regardless of agent identity or queue configuration.

---

## 6. Complete replacement result helper

Replace the persistence portion of the existing `HandleReplaceFileCommandAsync` with this complete synchronous-write helper. The existing methods `CreateReplaceTemporaryPath`, `ValidateTemporaryPath`, and `AtomicReplaceExistingFile` remain unchanged.

```csharp
private ReplacementResult ReplaceExistingFileCore(
    string rootDir,
    ReplaceTarget target,
    string content,
    bool validateJsonSyntax)
{
    string? temporaryPath = null;
    var replacementStarted = false;

    try
    {
        // Ordinary replace_file keeps its existing JSON syntax validation.
        // queue_transition passes false because its generated JSON was already
        // parsed and validated before entering this helper.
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
                return new ReplacementResult(
                    false,
                    "invalid_json",
                    false);
            }
        }

        temporaryPath = CreateReplaceTemporaryPath(target);

        // Deliberately retain the original synchronous write behavior.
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

        ValidateTemporaryPath(rootDir, target, temporaryPath);

        // Preserve the existing recovery boundary. Once this is true, a later
        // replacement failure retains the staged temporary file.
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
            return new ReplacementResult(
                false,
                ex.Code,
                true);
        }
        catch (DirectoryNotFoundException)
        {
            return new ReplacementResult(
                false,
                "not_found",
                true);
        }
        catch (FileNotFoundException)
        {
            return new ReplacementResult(
                false,
                "not_found",
                true);
        }
        catch (UnauthorizedAccessException)
        {
            return new ReplacementResult(
                false,
                "access_denied",
                true);
        }
        catch (IOException)
        {
            return new ReplacementResult(
                false,
                "replace_failed",
                true);
        }

        // File.Replace/File.Move consumed the temporary path.
        temporaryPath = null;

        // Preserve existing backup cleanup behavior. Cleanup failure does not
        // change the already completed replacement result.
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

        return new ReplacementResult(
            true,
            "replaced",
            false);
    }
    catch (ReplacePathException ex)
    {
        return new ReplacementResult(
            false,
            ex.Code,
            replacementStarted);
    }
    catch (DirectoryNotFoundException)
    {
        return new ReplacementResult(
            false,
            "not_found",
            replacementStarted);
    }
    catch (FileNotFoundException)
    {
        return new ReplacementResult(
            false,
            "not_found",
            replacementStarted);
    }
    catch (UnauthorizedAccessException)
    {
        return new ReplacementResult(
            false,
            "access_denied",
            replacementStarted);
    }
    catch (IOException)
    {
        return new ReplacementResult(
            false,
            "replace_failed",
            replacementStarted);
    }
    catch
    {
        return new ReplacementResult(
            false,
            "replace_failed",
            replacementStarted);
    }
    finally
    {
        // Preserve the original cleanup boundary exactly:
        // before replacement starts, remove an unused temporary;
        // after replacement starts, retain it for recovery inspection.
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
            }
        }
    }
}
```

The helper emits no log and no acknowledgment. Callers emit feedback only after releasing their lock.

---

## 7. Complete replacement `replace_file` handler

Replace the existing `HandleReplaceFileCommandAsync` method with:

```csharp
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
```

This preserves ordinary `replace_file` behavior while ensuring every target path participates in the same per-path lock. It does not inspect the executing agent's `QueuePath` before locking.

---

## 8. Queue-path authorization

Add:

```csharp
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
```

There is no `queue_path` command field. The configured value is read only from:

```csharp
_agentEngine.Settings.Agent?.QueuePath
```

An arbitrary `Brain/*.json` target cannot be selected by the command.

---

## 9. Complete duplicate-property validation

Add:

```csharp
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
```

Duplicate properties are rejected before `GetProperty` or `JsonNode` conversion. This avoids silent first/last-property selection. Unknown nested values and array order are retained semantically for accepted documents.

---

## 10. Complete queue command parsing

Add:

```csharp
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

        return value.GetString()!.Trim();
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
```

There is no operation ID and no `already_applied` handling.

---

## 11. Complete status-policy validation

Add:

```csharp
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
```

This executes before reading or mutating the queue target. Exact expected-status checking occurs later with `StringComparison.Ordinal`.

---

## 12. Complete queue mutation helper

Add:

```csharp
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
```

The helper does not add, remove, reorder, or reconstruct array elements. It does not alter any field other than `status` and optional `next_action`.

---

## 13. Complete queue feedback

Add:

```csharp
private async Task ReportQueueTransitionResultAsync(
    string relativePath,
    string code,
    bool succeeded,
    bool recoveryArtifactRetained)
{
    var message = succeeded
        ? $"queue_transition for '{relativePath}' completed: {code}."
        : $"queue_transition failed for '{relativePath}': {code}. " +
          "No automatic retry was performed.";

    if (recoveryArtifactRetained)
    {
        message +=
            " Recovery artifact retained for inspection.";
    }

    try
    {
        await LogAsync(
            "QUEUE_TRANSITION",
            $"{relativePath}: code={code}; " +
            $"succeeded={succeeded}; " +
            $"recovery={recoveryArtifactRetained}.");
    }
    catch
    {
        // Feedback failure does not change the persistence result.
    }

    try
    {
        await _sendMessage(message, false);
    }
    catch
    {
        // No automatic feedback retry.
    }
}
```

This method is called only after releasing the replacement lock.

---

## 14. Complete queue-transition handler

Add:

```csharp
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

    // Feedback is outside the lock. There is no already_applied branch.
    await ReportQueueTransitionResultAsync(
        target?.RelativePath ?? "<unresolved>",
        resultCode,
        succeeded,
        recoveryArtifactRetained);
}
```

The complete lock interval includes:

- queue read;
- duplicate-property validation;
- DOM parse;
- queue shape and unique-ID validation;
- status-policy precondition;
- target mutation;
- serialization;
- generated-document validation;
- temporary write;
- flush-to-disk;
- atomic replacement;
- recovery-result determination.

The lock is released before `ReportQueueTransitionResultAsync`.

---

## 15. Existing helper retention

These existing methods remain unchanged:

```csharp
private sealed record ReplaceTarget(
    string FullPath,
    string RelativePath,
    string ParentDirectory);
```

```csharp
private static ReplaceTarget ResolveReplaceTarget(
    string rootDir,
    string requestedPath)
```

```csharp
private static string CreateReplaceTemporaryPath(
    ReplaceTarget target)
```

```csharp
private static void ValidateTemporaryPath(
    string rootDir,
    ReplaceTarget target,
    string temporaryPath)
```

```csharp
private static string? AtomicReplaceExistingFile(
    string temporaryPath,
    string targetPath)
```

Their current path validation, temporary-file validation, Windows `File.Replace` backup behavior, non-Windows overwrite behavior, and recovery semantics remain the source of truth.

The old `HandleReplaceFileCommandAsync` and old replacement body must be replaced by the complete versions in this artifact; duplicate method definitions must not remain.

---

## 16. Expected failure classifications

Queue transition may return:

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

There is intentionally no `already_applied` classification. A retry after a successful transition is evaluated against the supplied expected status and normally returns `source_status_mismatch`.

Ordinary `replace_file` retains its current classifications and acknowledgment behavior.

---

## 17. Tests required before implementation approval

### Configuration

- `AgentIdentityConfig.QueuePath` deserializes.
- `Dashboard/AgentConfigs/Scotty2.json` resolves to `Brain/LPFastFix_Pipeline/queue.json`.
- agents without `QueuePath` cannot run `queue_transition`.
- command payload cannot select a path.
- arbitrary `Brain/*.json`, absolute, traversal, reparse-point, directory, and non-JSON targets are rejected.
- application code contains no hard-coded LPFastFix authorization path.

### Existing replacement behavior

- ordinary valid JSON `replace_file` remains accepted;
- ordinary malformed JSON `replace_file` remains `invalid_json`;
- ordinary non-JSON replacement behavior remains unchanged;
- path, access, write, replacement, cleanup, backup, and recovery classifications remain unchanged;
- ordinary feedback wording remains unchanged;
- feedback occurs after lock release.

### Queue validation

- malformed queue JSON;
- duplicate root, nested, and item properties;
- malformed DOM;
- invalid root/items/item shape;
- duplicate IDs;
- missing and ambiguous target;
- exact ordinal expected-status match;
- case-sensitive mismatch;
- invalid vocabulary;
- invalid transition;
- explicit JSON null `next_action`;
- omitted `next_action`;
- non-string and blank `next_action`;
- no `already_applied` path.

### Preservation

- unknown root and item properties survive;
- nested objects and arrays survive semantically;
- item array order survives;
- unrelated items are unchanged;
- only selected `status` changes when `next_action` is omitted;
- only selected `status` and `next_action` change when supplied.

### Locking

- every `replace_file` target uses a per-canonical-path lock;
- queue transition and `replace_file` for the same path serialize;
- different target paths have independent locks;
- complete read-through-replace operation is inside the lock;
- all feedback is after release;
- lock registry entries are retained;
- external writer, cross-process, restart, compare-and-swap, and strong-idempotency limitations are explicitly tested/documented.

---

## 18. Limitations and fallout

- Whole-file read/modify/replace remains the persistence mechanism.
- The per-path semaphore protects only competing operations using this process and these methods.
- External writers and other processes remain outside the guarantee.
- Restart races remain outside the guarantee.
- No compare-and-swap or revision token is added.
- No strong operation idempotency is added.
- Duplicate JSON properties are rejected rather than normalized.
- Formatting may change; semantic unknown-property, nested-value, and array-order preservation is the guarantee.
- Q-014 remains the human-authorization boundary.
- The Scotty2 configuration file must be updated only through a separately approved configuration action.
- No source, configuration, or queue changes were applied for this proposal.

`Q-023_CodePatch_Corrected.md` was prepared and saved as a proposal only. It incorporates the requested synchronous replacement behavior, uniform per-path locking, post-release feedback, complete methods, unchanged ordinary `replace_file` JSON validation, and explicit limitations.

No application, configuration, or queue changes were applied. The separate Scotty2 handoff is the next action.
