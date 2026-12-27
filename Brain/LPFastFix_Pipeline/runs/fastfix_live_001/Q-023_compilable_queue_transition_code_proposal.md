# Q-023 — Corrected Compilable `queue_transition` Proposal

**Status:** Proposal only; not applied  
**Approval state:** CMH authorized preparation; exact Spock2 review required before approval  
**Authoritative configured queue:** `Brain/LPFastFix_Pipeline/queue.json`  
**Agent authorized for this queue setting:** `Scotty2`

## 1. Scope and safety decision

Add one controlled `queue_transition` command. Do not accept replacement content from that command and do not broaden generic `replace_file`.

The command:

- resolves one configured queue path from `AgentIdentityConfig.QueuePath`;
- rejects arbitrary `Brain/*.json` targets;
- reads the complete existing JSON;
- rejects malformed JSON, duplicate property names, invalid queue shape, and duplicate item IDs;
- validates status vocabulary and the permitted transition before checking replay;
- requires exact ordinal expected-status equality;
- distinguishes omitted `next_action` from an explicit JSON `null`, rejecting the latter;
- mutates only `status` and, when supplied, `next_action`;
- preserves unknown properties, nested values, and item array order semantically;
- uses the existing safe temporary-file/atomic-replacement machinery through an internal controlled path;
- serializes the complete operation under one canonical per-queue-path in-process lock;
- emits exactly one queue-specific result;
- does not enforce human approval. Q-014 remains the application-level human-authorization gate.

The design does **not** claim protection against external writers, other processes, restart races, compare-and-swap races, or strong operation idempotency.

## 2. Configuration change

### `AgentSettings.cs`

Add the optional setting:

```csharp
public sealed class AgentIdentityConfig
{
    public string Name { get; set; } = "Main Agent";
    public string Designation { get; set; } = "AI-1";
    public string Focus { get; set; } = "Main Agent";
    public string? CurrentArtifact { get; set; }
    public string? ActiveDirectory { get; set; } = "Brain/Experiments";

    // Queue authorization metadata. Null means this agent cannot issue
    // queue_transition for any queue.
    public string? QueuePath { get; set; }
}
```

The only proposed non-null production setting is in `Scotty2`'s agent configuration:

```json
{
  "Agent": {
    "Name": "Scotty2",
    "QueuePath": "Brain/LPFastFix_Pipeline/queue.json"
  }
}
```

The actual existing `Scotty2` configuration file and its surrounding properties must be updated by the authorized configuration owner using the repository's existing settings serializer. No other agent receives `QueuePath` from this proposal.

Do not place `QueuePath` in `WorkspaceConfig`; queue authorization is agent-specific. Do not infer it from `ActiveDirectory`, `Designation`, lane name, or agent name.

## 3. Affected files

### `Dashboard/Models/Settings/AgentSettings.cs`

Add `AgentIdentityConfig.QueuePath`.

### `AgentBackchannelCommandHandler.cs`

Add:

- `queue_transition` dispatch;
- immutable request parsing;
- queue-path authorization;
- canonical lock registry;
- duplicate-property and queue-shape validation;
- status vocabulary/transition validation;
- DOM mutation;
- controlled replacement result handling;
- queue-specific feedback.

Refactor the existing replacement implementation so its persistence core returns a structured result rather than sending feedback internally.

### `AgentConfigs/Scotty2.json` or the repository's actual Scotty2 settings path

Add only:

```json
"QueuePath": "Brain/LPFastFix_Pipeline/queue.json"
```

The exact file location must be confirmed from `AgentEngine.GetAgentConfigsDirectory()` before applying any configuration change.

### Tests

Add tests in the repository's existing test project. No test may modify the authoritative live queue.

## 4. Command payload

```json
{
  "command": "queue_transition",
  "payload": {
    "item_id": "Q-023",
    "expected_status": "IN_PROGRESS",
    "new_status": "COMPLETED",
    "next_action": "CMH accepted. See Brain/LPFastFix_Pipeline/runs/fastfix_live_001/Q-023_Completion.md"
  }
}
```

`queue_path` is intentionally not accepted from the command. The authorized path comes from the executing agent's `AgentIdentityConfig.QueuePath`. This eliminates arbitrary JSON target selection.

`next_action` omission and JSON `null` are different:

- omitted: do not change the existing `next_action`;
- present with string: replace `next_action`;
- present with `null`: reject with `invalid_next_action`;
- present with any other type: reject with `invalid_next_action`.

## 5. Exact implementation design

The following is the proposed compilable shape. Names shown here are intended to be used consistently in the implementation.

### Additional using directives

```csharp
using System.Collections.Concurrent;
using System.Text.Json.Nodes;
```

### Request and result types

Add inside `AgentBackchannelCommandHandler`:

```csharp
private sealed record QueueTransitionRequest(
    string ItemId,
    string ExpectedStatus,
    string NewStatus,
    bool HasNextAction,
    string? NextAction);

private sealed record ReplacementResult(
    bool Succeeded,
    string Code,
    string RelativePath,
    bool RecoveryArtifactRetained);

private sealed class QueueTransitionException : Exception
{
    public QueueTransitionException(string code) : base(code) => Code = code;
    public string Code { get; }
}
```

### Dispatch

Add to the existing command switch:

```csharp
case "queue_transition":
    await HandleQueueTransitionCommandAsync(rootDir, cmd);
    break;
```

### Canonical lock registry

Add at class scope:

```csharp
private static readonly ConcurrentDictionary<string, SemaphoreSlim> QueuePathLocks =
    new(StringComparer.OrdinalIgnoreCase);
```

Add:

```csharp
private static string CanonicalizeQueuePath(string fullPath)
{
    return Path.GetFullPath(fullPath)
        .TrimEnd(Path.DirectorySeparatorChar, Path.AltDirectorySeparatorChar)
        .ToUpperInvariant();
}

private static SemaphoreSlim GetQueuePathLock(string fullPath)
{
    return QueuePathLocks.GetOrAdd(
        CanonicalizeQueuePath(fullPath),
        static _ => new SemaphoreSlim(1, 1));
}
```

The semaphore is process-lifetime state. It is intentionally not removed from the dictionary after release; retaining it avoids a remove/recreate race. The lifecycle is:

1. resolve and authorize the configured queue path;
2. canonicalize its full path;
3. get the stable process-wide semaphore;
4. await it;
5. perform read, parse, validation, mutation, serialization, temporary write, and atomic replacement;
6. emit exactly one queue-specific feedback result;
7. release in `finally`.

The same gate must be used by queue-targeted `replace_file`.

## 6. Configuration authorization

Add:

```csharp
private ReplaceTarget ResolveConfiguredQueueTarget(
    string rootDir,
    string? configuredQueuePath)
{
    if (string.IsNullOrWhiteSpace(configuredQueuePath))
        throw new QueueTransitionException("queue_not_configured");

    var normalized = configuredQueuePath.Replace('\\', '/').Trim();

    if (Path.IsPathRooted(normalized) ||
        Path.IsPathFullyQualified(normalized) ||
        Regex.IsMatch(normalized, @"^[A-Za-z]:", RegexOptions.CultureInvariant))
    {
        throw new QueueTransitionException("queue_path_denied");
    }

    var target = ResolveReplaceTarget(rootDir, normalized);

    var expected = Path.GetFullPath(
        Path.Combine(rootDir, "Brain/LPFastFix_Pipeline/queue.json"));

    // This comparison is a test/environment assertion, not an application
    // fallback or LPFastFix authorization rule.
    if (!string.Equals(
            target.FullPath,
            expected,
            StringComparison.OrdinalIgnoreCase))
    {
        throw new QueueTransitionException("queue_path_denied");
    }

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

**Correction:** The literal comparison above must **not** be included in the application implementation because it hard-codes LPFastFix. The actual implementation must instead authorize against the configured path only:

```csharp
private ReplaceTarget ResolveConfiguredQueueTarget(
    string rootDir,
    string? configuredQueuePath)
{
    if (string.IsNullOrWhiteSpace(configuredQueuePath))
        throw new QueueTransitionException("queue_not_configured");

    var normalized = configuredQueuePath.Replace('\\', '/').Trim();

    if (Path.IsPathRooted(normalized) ||
        Path.IsPathFullyQualified(normalized) ||
        Regex.IsMatch(normalized, @"^[A-Za-z]:", RegexOptions.CultureInvariant))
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

The corrected path is asserted in the Scotty2 configuration test, not embedded in handler logic. Any arbitrary `Brain/*.json` path is rejected unless it is the exact configured `QueuePath` for the executing agent.

The handler obtains the setting from the existing engine settings:

```csharp
var configuredQueuePath = _agentEngine.Settings.Agent?.QueuePath;
```

## 7. Strict payload parsing

Use property-presence detection on the original `JsonElement`:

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

    static string RequiredString(JsonElement obj, string name)
    {
        if (!obj.TryGetProperty(name, out var value) ||
            value.ValueKind != JsonValueKind.String ||
            string.IsNullOrWhiteSpace(value.GetString()))
        {
            throw new QueueTransitionException("invalid_payload");
        }

        return value.GetString()!.Trim();
    }

    var itemId = RequiredString(payload, "item_id");
    var expectedStatus = RequiredString(payload, "expected_status");
    var newStatus = RequiredString(payload, "new_status");

    var hasNextAction = payload.TryGetProperty("next_action", out var nextAction);
    string? nextActionText = null;

    if (hasNextAction)
    {
        if (nextAction.ValueKind != JsonValueKind.String ||
            string.IsNullOrWhiteSpace(nextAction.GetString()))
        {
            throw new QueueTransitionException("invalid_next_action");
        }

        nextActionText = nextAction.GetString();
    }

    foreach (var property in payload.EnumerateObject())
    {
        if (property.Name is not
            ("item_id" or "expected_status" or "new_status" or "next_action"))
        {
            throw new QueueTransitionException("unsupported_payload_field");
        }
    }

    return new QueueTransitionRequest(
        itemId,
        expectedStatus,
        newStatus,
        hasNextAction,
        nextActionText);
}
```

Before this method is called, the command payload itself should be checked for duplicate property names using the same duplicate-property validator described below. Duplicate command fields must not be silently resolved as first- or last-value-wins.

## 8. Duplicate-property and DOM handling

`JsonDocument.Parse` retains object members during enumeration, but `GetProperty` is last-value oriented. Therefore validate every object recursively before any property lookup or `JsonNode` conversion:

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

The queue file must pass this check before `JsonNode.Parse`. This gives controlled behavior instead of silently collapsing duplicate properties in a DOM that cannot represent them. Duplicate-property input is rejected and left unchanged; it is not claimed to be preserved.

Use:

```csharp
var document = JsonDocument.Parse(originalJson);
RejectDuplicateProperties(document.RootElement);

var root = JsonNode.Parse(
    originalJson,
    nodeOptions: null,
    documentOptions: new JsonDocumentOptions
    {
        AllowTrailingCommas = false,
        CommentHandling = JsonCommentHandling.Disallow
    })
    as JsonObject
    ?? throw new QueueTransitionException("invalid_queue_shape");
```

If the target framework's `JsonNode.Parse` overload differs, use the equivalent overload available in the repository's actual target framework. The implementation must convert DOM exceptions to `invalid_json` or `malformed_dom`, never leak them through the queue worker.

Nested objects and arrays are not reconstructed from typed models. `JsonNode` mutation retains unknown nested values and array order semantically. Formatting/whitespace is not promised.

## 9. Status policy before replay handling

Define the supported vocabulary and permitted transitions in one immutable policy:

```csharp
private static readonly IReadOnlySet<string> QueueStatuses =
    new HashSet<string>(StringComparer.Ordinal)
    {
        "BACKLOG",
        "IN_PROGRESS",
        "READY_FOR_STAGE_1",
        "COMPLETED"
    };

private static readonly IReadOnlySet<(string From, string To)> PermittedTransitions =
    new HashSet<(string From, string To)>
    {
        ("BACKLOG", "IN_PROGRESS"),
        ("IN_PROGRESS", "COMPLETED"),
        ("READY_FOR_STAGE_1", "IN_PROGRESS")
    };
```

The actual vocabulary and transition pairs must be confirmed against the application's queue policy before implementation. The important ordering is fixed:

1. validate `expected_status` and `new_status` are in the vocabulary;
2. validate the pair is permitted;
3. only then evaluate `already_applied`;
4. otherwise require exact current status equality;
5. mutate.

Do not treat `already_applied` as a bypass for invalid status or invalid transition policy.

## 10. Queue document validation and mutation

```csharp
private static JsonObject ValidateAndMutateQueue(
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

    foreach (var node in items)
    {
        if (node is not JsonObject item)
            throw new QueueTransitionException("invalid_queue_item");

        if (!item.TryGetPropertyValue("id", out var idNode) ||
            idNode is not JsonValue idValue ||
            !idValue.TryGetValue<string>(out var id) ||
            string.IsNullOrWhiteSpace(id))
        {
            throw new QueueTransitionException("invalid_queue_item");
        }

        if (!ids.Add(id))
            throw new QueueTransitionException("duplicate_item_id");

        if (string.Equals(id, request.ItemId, StringComparison.Ordinal))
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

    if (!QueueStatuses.Contains(currentStatus) ||
        !QueueStatuses.Contains(request.ExpectedStatus) ||
        !QueueStatuses.Contains(request.NewStatus))
    {
        throw new QueueTransitionException("invalid_status");
    }

    if (!PermittedTransitions.Contains(
            (request.ExpectedStatus, request.NewStatus)))
    {
        throw new QueueTransitionException("invalid_transition");
    }

    if (string.Equals(currentStatus, request.NewStatus, StringComparison.Ordinal) &&
        (!request.HasNextAction ||
         (target.TryGetPropertyValue("next_action", out var existingNext) &&
          existingNext is JsonValue existingValue &&
          existingValue.TryGetValue<string>(out var existingText) &&
          string.Equals(existingText, request.NextAction, StringComparison.Ordinal))))
    {
        throw new QueueTransitionException("already_applied");
    }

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

    return root;
}
```

The implementation should represent `already_applied` as a successful no-write result if the feedback contract requires it to be non-error. It must occur only after policy validation. An omitted `next_action` does not require comparison and does not alter the existing field.

## 11. Controlled replacement result

Refactor the current replacement body into:

```csharp
private async Task<ReplacementResult> ReplaceControlledAsync(
    string rootDir,
    ReplaceTarget target,
    string content)
```

This method must:

- accept only an internally resolved target and internally generated content;
- validate JSON content where the target is `.json`;
- create and exclusively write the temporary file;
- flush to disk;
- validate the temporary path;
- call the existing `AtomicReplaceExistingFile`;
- retain the existing recovery temporary behavior after replacement starts;
- return `ReplacementResult` with `Succeeded`, code, path, and recovery flag;
- never send feedback.

The existing public `HandleReplaceFileCommandAsync` continues to parse/authorize its unrestricted command exactly as today, then calls `ReplaceControlledAsync` and maps the result to its existing `replace_file` feedback. It must not lose current behavior.

For a configured queue target, public `replace_file` must acquire the same canonical queue lock before reading its content/replacing it. The lock must cover its existing complete operation. Generic non-queue replacements remain unchanged.

Queue transition feedback is emitted by `HandleQueueTransitionCommandAsync` exactly once after the controlled result is known:

```csharp
private async Task ReportQueueTransitionResultAsync(
    string relativePath,
    string code,
    bool success,
    bool recoveryRetained)
{
    var tag = "QUEUE_TRANSITION";
    var message = success
        ? $"queue_transition for '{relativePath}' completed: {code}."
        : $"queue_transition failed for '{relativePath}': {code}. No automatic retry was performed.";

    await TryLogReplaceFeedbackAsync(tag, message);
    await TrySendReplaceAcknowledgmentAsync(message);
}
```

`already_applied` should use `success: true` and perform no replacement. Every other result is sent once. The controlled replacement helper sends nothing, preventing duplicate queue-specific feedback.

## 12. Complete handler lock flow

The queue handler must follow this sequence:

```csharp
private async Task HandleQueueTransitionCommandAsync(
    string rootDir,
    BackchannelCommand cmd)
{
    ReplaceTarget? target = null;
    SemaphoreSlim? gate = null;
    var locked = false;

    try
    {
        var request = ParseQueueTransitionRequest(cmd);
        RejectDuplicateProperties(cmd.Payload!.Value);

        target = ResolveConfiguredQueueTarget(
            rootDir,
            _agentEngine.Settings.Agent?.QueuePath);

        gate = GetQueuePathLock(target.FullPath);
        await gate.WaitAsync();
        locked = true;

        var original = await File.ReadAllTextAsync(target.FullPath);
        using var parsed = JsonDocument.Parse(original);
        RejectDuplicateProperties(parsed.RootElement);

        var root = JsonNode.Parse(original) as JsonObject
            ?? throw new QueueTransitionException("invalid_queue_shape");

        ValidateAndMutateQueue(root, request);

        var output = root.ToJsonString(new JsonSerializerOptions
        {
            WriteIndented = true
        });

        using var outputDocument = JsonDocument.Parse(output);
        RejectDuplicateProperties(outputDocument.RootElement);

        var replacement = await ReplaceControlledAsync(
            rootDir,
            target,
            output);

        await ReportQueueTransitionResultAsync(
            target.RelativePath,
            replacement.Code,
            replacement.Succeeded,
            replacement.RecoveryArtifactRetained);
    }
    catch (QueueTransitionException ex)
    {
        await ReportQueueTransitionResultAsync(
            target?.RelativePath ?? "<unresolved>",
            ex.Code,
            success: ex.Code == "already_applied",
            recoveryRetained: false);
    }
    catch (JsonException)
    {
        await ReportQueueTransitionResultAsync(
            target?.RelativePath ?? "<unresolved>",
            "invalid_json",
            success: false,
            recoveryRetained: false);
    }
    catch (Exception)
    {
        await ReportQueueTransitionResultAsync(
            target?.RelativePath ?? "<unresolved>",
            "malformed_dom",
            success: false,
            recoveryRetained: false);
    }
    finally
    {
        if (locked)
            gate!.Release();
    }
}
```

**Ordering correction:** `RejectDuplicateProperties(cmd.Payload.Value)` must occur before `ParseQueueTransitionRequest(cmd)`, because parsing with `GetProperty` before duplicate detection could apply last-value semantics. The final implementation order is:

```csharp
var requestPayload = cmd.Payload
    ?? throw new QueueTransitionException("invalid_payload");

RejectDuplicateProperties(requestPayload);
var request = ParseQueueTransitionRequest(cmd);
```

The broad `Exception` catch must log a safe internal diagnostic and return `malformed_dom` or a more precise controlled code. It must not expose exception details or let the queue worker silently swallow the operation.

## 13. Human authorization boundary

`queue_transition` validates data integrity and the configured status-transition policy only.

It does not:

- interpret `source: "human"` as current authorization;
- approve a queue item;
- bypass paused state;
- infer CMH acceptance;
- replace Q-014;
- create a human gate.

The manager/application lifecycle must enforce Q-014's explicit human authorization before enqueueing a mutating command. The command handler must not add a second, inconsistent authorization policy.

## 14. Tests

### Configuration

- `AgentIdentityConfig.QueuePath` deserializes.
- only Scotty2 has `Brain/LPFastFix_Pipeline/queue.json`;
- missing `QueuePath` returns `queue_not_configured`;
- arbitrary `Brain/*.json` path is rejected;
- absolute, traversal, reparse-point, non-JSON, and directory paths are rejected;
- no handler code contains an LPFastFix queue authorization literal.

### Payload

- missing required fields;
- wrong types;
- unsupported fields;
- duplicate command properties;
- omitted `next_action` leaves the existing value unchanged;
- JSON null `next_action` returns `invalid_next_action`;
- non-string `next_action` returns `invalid_next_action`.

### Queue document

- malformed JSON;
- duplicate root and nested properties return `duplicate_property`;
- malformed DOM returns `malformed_dom`;
- root/items/item shape errors;
- duplicate IDs;
- missing and ambiguous item;
- exact ordinal expected-status mismatch;
- status case mismatch;
- invalid vocabulary;
- invalid transition;
- policy validation occurs before `already_applied`;
- valid `IN_PROGRESS` → `COMPLETED` transition for `Q-023`.

### Preservation

- all unrelated items remain semantically equal and in original array order;
- unknown root and item properties remain;
- nested objects and arrays remain semantically equal;
- only selected `status` changes when next action omitted;
- only selected `status` and `next_action` change when supplied;
- duplicate-property documents are rejected rather than silently normalized;
- output is valid JSON.

### Replacement, feedback, and recovery

- controlled helper cannot be called with agent-supplied replacement content;
- existing temporary write/flush/atomic replacement behavior remains;
- structured success, failure, and recovery results map correctly;
- queue transition emits exactly one queue-specific feedback result;
- `already_applied` emits one success result and performs no write;
- replacement failure emits one failure result and no automatic retry;
- existing generic `replace_file` feedback remains unchanged.

### Locking

- two queue transitions on the same canonical path serialize;
- queue transition and queue-targeted `replace_file` serialize;
- lock covers read through replacement and result generation;
- different paths do not share a lock;
- semaphore is retained and not removed during release;
- tests explicitly demonstrate that external writers, other processes, restarts, and stale copies remain outside the guarantee.

## 15. Explicit limitations

- No external-writer protection.
- No cross-process protection.
- No restart recovery guarantee beyond existing replacement recovery artifacts.
- No compare-and-swap or revision check.
- No strong operation idempotency or durable transition identity.
- Whole-file read/modify/replace remains the persistence operation.
- Atomic replacement prevents torn files but not races outside the shared in-process lock.
- Duplicate JSON property names are rejected, not preserved, because a controlled mutable DOM cannot safely preserve duplicate object keys.
- Formatting may change; semantic unknown-property, nested-value, and array-order preservation is the guarantee.
- Human authorization remains Q-014's responsibility.
- The exact Scotty2 config file path must be confirmed from the repository's actual agent-config directory before any configuration change.

## 16. Fallout

- `replace_file` targeting the configured queue must join the queue lock or it remains a competing in-process path.
- Adding only the new command without refactoring replacement feedback risks duplicate or inconsistent acknowledgments.
- Adding `QueuePath` to an agent config without restricting it to Scotty2 could unintentionally authorize other agents.
- The supplied current queue has `Q-023` with `IN_PROGRESS`; no transition was issued or applied.
- No application source, configuration, or queue state was modified.

## 17. Handoff recommendation

Return this artifact to Scotty2 for exact Spock2 review of:

1. compile correctness against the actual target framework and existing helper signatures;
2. actual Scotty2 configuration file and `AgentIdentityConfig` binding;
3. status vocabulary and transition policy;
4. duplicate-property rejection and DOM behavior;
5. controlled replacement result/feedback refactor;
6. complete shared lock coverage;
7. preservation and limitation claims.

Do not implement until Spock2 validates the proposal and CMH grants implementation approval.
 
