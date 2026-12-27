# Q-023 — `queue_transition` Code Proposal

**Status:** Proposal only; not implemented  
**Authorization:** CMH authorized preparation of this proposal only  
**Review gate:** Exact Spock2 review, then CMH approval  
**Authoritative queue under review:** `Brain/LPFastFix_Pipeline/queue.json`

## 1. Decision

Propose one new controlled command, `queue_transition`, in `AgentBackchannelCommandHandler`. Do not reinterpret or broaden `replace_file`.

The command accepts only:

```json
{
  "command": "queue_transition",
  "payload": {
    "queue_path": "configured queue path",
    "item_id": "Q-023",
    "expected_status": "IN_PROGRESS",
    "new_status": "COMPLETED",
    "next_action": "optional replacement text"
  }
}
```

The application, not the agent, constructs the replacement document. It reads the configured authoritative queue, validates it, changes only the selected item's `status` and optional `next_action`, serializes the complete preserved document, and invokes a private controlled replacement helper shared with the existing safe replacement machinery.

No journal, sidecar, database, transition ledger, or second source of truth is proposed.

## 2. Configuration metadata finding

The supplied source shows `AgentEngine.Settings.Agent` being used for agent metadata such as designation, focus, active directory, and current artifact. The supplied materials do **not** include the settings/configuration model or a workspace configuration file that exposes an authoritative queue path.

Therefore:

- do not hard-code `LPFastFix` or derive the queue path from string conventions;
- resolve the queue path through an existing queue-path configuration property/service if one is already present in the omitted configuration metadata;
- if no such configured path exists, return `queue_not_configured` and do not guess or fall back;
- the corrected path `Brain/LPFastFix_Pipeline/queue.json` is the expected configured value for validation, not a value to embed in application logic.

Spock2 must inspect the actual configuration model and confirm the exact property/API before code approval. Adding a new configuration property is a separate design decision and is not included as an assumed implementation.

## 3. Affected files

### Required

`AgentBackchannelCommandHandler.cs`

Proposed changes:

1. Add a `case "queue_transition":` branch in `ExecuteCommandAsync`.
2. Add `HandleQueueTransitionCommandAsync`.
3. Add small private validation/mutation helpers.
4. Add a per-process queue-path lock table.
5. Refactor the existing replacement body into a private controlled helper that accepts an internally generated target and complete content, while retaining the current `replace_file` validation boundary and feedback behavior.

### Tests

Add or update the repository's existing test project(s), exact project path not supplied:

- handler command tests;
- JSON-preservation tests;
- replacement/concurrency tests;
- configuration-resolution tests.

No queue file or source file should be changed by this proposal.

## 4. Exact controlled flow

The proposed handler flow is:

```csharp
private static readonly ConcurrentDictionary<string, SemaphoreSlim> QueueLocks = new();

private async Task HandleQueueTransitionCommandAsync(
    string rootDir,
    BackchannelCommand cmd)
{
    QueueTransitionRequest request;
    try
    {
        request = ParseAndValidateQueueTransitionPayload(cmd);
    }
    catch (QueueTransitionException ex)
    {
        await ReportQueueTransitionFailureAsync(ex.Code, ex.RelativePath);
        return;
    }

    var configuredPath = ResolveConfiguredQueuePath(request.QueuePath);
    if (configuredPath is null)
    {
        await ReportQueueTransitionFailureAsync("queue_not_configured", request.QueuePath);
        return;
    }

    ReplaceTarget target;
    try
    {
        target = ResolveReplaceTarget(rootDir, configuredPath);
    }
    catch (ReplacePathException ex)
    {
        await ReportQueueTransitionFailureAsync(ex.Code, configuredPath);
        return;
    }

    var key = Path.GetFullPath(target.FullPath);
    var gate = QueueLocks.GetOrAdd(
        key,
        _ => new SemaphoreSlim(1, 1));

    await gate.WaitAsync();
    try
    {
        var originalJson = await File.ReadAllTextAsync(target.FullPath);
        using var document = JsonDocument.Parse(originalJson);

        var mutable = JsonNode.Parse(originalJson)
            ?? throw new QueueTransitionException("invalid_json");

        ValidateQueueRootAndUniqueIds(mutable);
        var item = FindExactlyOneItem(mutable, request.ItemId);

        var currentStatus = ReadRequiredString(item, "status");
        if (currentStatus == request.NewStatus &&
            (request.NextAction is null ||
             ReadOptionalString(item, "next_action") == request.NextAction))
        {
            await ReportQueueTransitionSuccessAsync(
                target.RelativePath, "already_applied");
            return;
        }

        if (!string.Equals(
                currentStatus,
                request.ExpectedStatus,
                StringComparison.Ordinal))
        {
            throw new QueueTransitionException("source_status_mismatch");
        }

        ValidatePermittedStatusTransition(
            request.ExpectedStatus,
            request.NewStatus);

        item["status"] = request.NewStatus;
        if (request.NextAction is not null)
            item["next_action"] = request.NextAction;

        var replacementJson = SerializePreservingJsonSemantics(mutable);
        await ReplaceControlledQueueContentAsync(
            rootDir,
            target,
            replacementJson);
    }
    catch (QueueTransitionException ex)
    {
        await ReportQueueTransitionFailureAsync(
            ex.Code,
            target.RelativePath);
    }
    catch (JsonException)
    {
        await ReportQueueTransitionFailureAsync(
            "invalid_json",
            target.RelativePath);
    }
    catch (UnauthorizedAccessException)
    {
        await ReportQueueTransitionFailureAsync(
            "access_denied",
            target.RelativePath);
    }
    catch (IOException)
    {
        await ReportQueueTransitionFailureAsync(
            "replace_failed",
            target.RelativePath);
    }
    finally
    {
        gate.Release();
    }
}
```

The snippet is a design-level exact flow, not source to apply verbatim. `JsonNode` or an equivalent mutable DOM must be used so unknown properties and array order are retained semantically. A narrow typed model must not be used if it can discard properties.

The actual configuration-resolution call must be bound to the real existing workspace configuration API after that metadata is supplied. `ResolveConfiguredQueuePath` must reject arbitrary caller-selected paths and must not contain an LPFastFix literal.

## 5. Request validation

`ParseAndValidateQueueTransitionPayload` must require:

- object payload;
- `queue_path` string;
- `item_id` string;
- `expected_status` string;
- `new_status` string;
- optional `next_action` string or explicit JSON null;
- no unsupported mutation fields.

It must reject blank values and enforce reasonable configured length limits. It must not accept replacement `content`, array indexes, JSON patches, item arrays, or arbitrary file paths.

The configured queue path must resolve to the corrected authoritative path in the supplied environment:

`Brain/LPFastFix_Pipeline/queue.json`

That is a configuration-validation expectation, not a hard-coded command-path fallback.

## 6. Queue validation and permitted mutation

Under the per-path gate:

1. Read the current file.
2. Parse valid JSON.
3. Require a root JSON object.
4. Require an `items` array.
5. Require every item to be an object with a nonblank string `id`.
6. Require IDs to be unique using ordinal comparison.
7. Find exactly one item matching `item_id`.
8. Require its `status` to be a string.
9. Require exact ordinal equality with `expected_status`.
10. Validate the simple permitted transition policy.
11. Set only `status`.
12. Set `next_action` only when supplied.
13. Preserve every other property and item order semantically.
14. Serialize and validate the complete generated JSON before replacement.

No human-authorization decision is inferred from a status transition. `queue_transition` enforces data and transition policy only. Human authorization remains an independent lifecycle gate and must be checked by the caller/manager workflow where required.

The transition policy must be a small explicit application rule, for example an allowlist of permitted status pairs. It must not be presented as proof of human approval.

## 7. Reuse of replacement and feedback machinery

Refactor the current `HandleReplaceFileCommandAsync` persistence body into a private helper with two boundaries:

- **uncontrolled public path:** existing `replace_file`, retaining its current payload/path/content validation and behavior;
- **controlled internal path:** queue transition passes an already-resolved `ReplaceTarget` and application-generated complete JSON only.

The controlled helper must retain:

- temporary file creation with exclusive access;
- UTF-8 write and flush-to-disk;
- temporary path validation;
- atomic Windows `File.Replace` behavior and existing recovery backup handling;
- existing non-Windows replacement behavior;
- cleanup boundary;
- classified failure feedback;
- acknowledgment behavior;
- no automatic retry.

The queue handler must never invoke the public replacement command by manufacturing a command payload. It must call the private controlled helper directly, preventing unrestricted replacement content from entering the queue path.

## 8. Failure behavior

All validation failures must occur before replacement begins and leave the queue unchanged.

Use precise classifications:

- `invalid_payload`
- `queue_not_configured`
- `path_denied`
- `not_found`
- `access_denied`
- `invalid_json`
- `invalid_queue_shape`
- `duplicate_item_id`
- `item_not_found`
- `ambiguous_item_id`
- `source_status_mismatch`
- `invalid_transition`
- `already_applied`
- `write_failed`
- `replace_failed`
- `recovery_required`

Feedback should use the existing safe acknowledgment style, include only the relative queue path and classification, and never include complete queue content or exception details.

If replacement has started and the existing machinery retains a recovery temporary, preserve that behavior. A recovery artifact must not be silently treated as successful completion.

## 9. In-process concurrency boundary

The complete read/validate/mutate/serialize/replace sequence must execute while holding a per-canonical-queue-path `SemaphoreSlim`.

This protects against competing queue replacement operations using the same handler process and lock table, including the existing `replace_file` path **only if** that path is routed through the same per-path gate for the configured queue.

Therefore the proposal requires one additional adjustment: the existing `replace_file` handler must acquire the same queue-path gate whenever its resolved target is a configured queue file. Other ordinary files need no queue lock.

The gate must cover the whole operation, not only replacement. Locking only the final `File.Replace` still permits stale read/modify/write loss.

Explicit non-guarantees:

- no protection against another process;
- no protection against external tools or direct writers;
- no protection after process termination;
- no strong operation idempotency;
- no compare-and-swap against an external writer.

The design has best-effort replay behavior only: if the target already has the requested new status and supplied next action, return `already_applied`; otherwise an expected-status mismatch is reported. This is not a durable operation identity.

## 10. Tests required before approval

### Configuration and routing

- configured path resolves to `Brain/LPFastFix_Pipeline/queue.json`;
- no LPFastFix literal is required in handler logic;
- missing configuration returns `queue_not_configured`;
- arbitrary path selection is rejected;
- traversal, absolute path, reparse-point, directory, and non-queue JSON paths are rejected.

### Validation

- malformed payload;
- missing and wrong-type fields;
- unsupported fields;
- malformed JSON;
- non-object root;
- missing/non-array `items`;
- malformed item;
- duplicate IDs;
- missing and duplicate target;
- exact expected-status match;
- case-sensitive status mismatch;
- valid and invalid policy transitions;
- optional `next_action` absent, string, null, and wrong type.

### Preservation

- only target `status` changes;
- optional target `next_action` changes only when supplied;
- unrelated items remain semantically identical and in the same order;
- unknown root/item properties remain present;
- lane, date, priority, source, routing, summary, and run directory remain unchanged;
- generated output remains valid JSON.

### Replacement and feedback

- existing temp/flush/atomic replacement path is exercised;
- replacement failure classifications are preserved;
- no replacement occurs on precondition failure;
- recovery behavior is preserved;
- success and failure acknowledgments contain no queue content;
- existing unrestricted `replace_file` behavior remains covered.

### Concurrency

- two in-process `queue_transition` commands for the same queue serialize;
- a `queue_transition` and `replace_file` targeting the same configured queue serialize;
- different non-queue files are not unnecessarily serialized;
- the test demonstrates that an uncontrolled external writer remains outside the guarantee;
- process restart and cross-process races are documented, not falsely reported as protected.

## 11. Limitations and fallout

- The supplied materials do not include the workspace configuration model or metadata file, so the exact queue-path property/API cannot be named or compiled from the evidence provided.
- If no existing queue-path metadata exists, adding one requires a separate approved configuration change; silently hard-coding `Brain/LPFastFix_Pipeline/queue.json` is rejected.
- Whole-file read/modify/replace remains the persistence model.
- Atomic replacement prevents torn files but not uncontrolled external lost updates.
- The in-process lock is effective only when every relevant in-process queue replacement path uses the same lock table.
- The five-field command has no operation ID and cannot provide strong crash/retry idempotency.
- Formatting may change; semantic unknown-property and array-order preservation is required.
- Status-transition policy is not human authorization.
- No application or queue state was modified.
- Introducing a command before configuration metadata and exact helper integration are validated could recreate a false sense of safety; Spock2 review is a blocking gate.

## 12. Handoff recommendation

Recommend that Scotty2 send this exact proposal to Spock2 for review before CMH approval:

> Review the proposed controlled `queue_transition` design and verify the missing configuration metadata/API, private replacement-helper integration, complete in-process lock coverage, JSON semantic preservation, validation/failure behavior, and explicitly limited concurrency/idempotency claims. Do not implement until Spock2 validates the exact affected files and configuration binding.
