# Q-036 Focused Patch Proposal — TARS2

## Scope and authority

- **Queue item:** Q-036 only
- **Objective:** Correct false missing-marker and empty-payload warnings while preserving attachment-only messages and command validation.
- **Return destination:** `Scotty2`
- **Production source modified:** No
- **Runtime/build execution:** Not performed

This is a guarded, source-level patch proposal. It does not claim production application, runtime proof, acceptance, completion, or reconciliation.

## Source-level findings

### Finding 1 — actionable validation precedes parser attachment discovery

In `Dashboard/Engines/AgentResponseProtocolHandler.cs`, `TryParseCommandBlock` evaluates candidate `chat_request` commands with `HasActionablePayload(candidateCmd)` while scanning command spans.

`HasActionablePayload` correctly treats `cmd.Attachments` as actionable, but parser-discovered attachments are added later during line processing. Consequently, an attachment-only command can fail the candidate gate before its valid attachment is attached.

The same ordering is visible across the malformed/embedded path in `Dashboard/Models/Backchannel/BackchannelCommand.cs`: `ParseEmbeddedCommand` runs before `combinedAttachments` are added to the returned command.

### Finding 2 — invalid empty commands must remain rejected

The existing checks for nonblank `message`, `prompt`, non-empty `paths`, non-empty payload `attachments`, and attached `AttachmentItem` instances are valid safeguards. The correction must not make an empty command actionable merely because it contains no payload.

### Finding 3 — ordinary conversational content must not gain a new warning path

The existing long-unmarked-response recovery nudge is gated by:

- no recognized marker;
- no suppressed recovery flag; and
- response length greater than 500 characters.

The proposal does not broaden that condition or add a warning for ordinary conversational content. Existing recognized marker and command-span behavior remains unchanged.

## Exact narrow patch proposal

### `AgentResponseProtocolHandler.cs`

At the start of `TryParseCommandBlock`, after the null/whitespace guard, extract the same parser-discovered attachments already recognized by the current parser:

```csharp
var discoveredAttachments = ParseFileAttachments(rawText);
```

Add a local helper inside `TryParseCommandBlock`:

```csharp
void AttachDiscoveredAttachments(BackchannelCommand command)
{
    if (discoveredAttachments.Count == 0)
        return;

    command.Attachments ??= new List<AttachmentItem>();

    foreach (var attachment in discoveredAttachments)
    {
        if (!command.Attachments.Any(existing =>
                string.Equals(
                    existing.FilePath,
                    attachment.FilePath,
                    StringComparison.OrdinalIgnoreCase)))
        {
            command.Attachments.Add(attachment);
        }
    }
}
```

Before each `chat_request` actionable-payload decision for a deserialized candidate, attach the already-discovered attachments:

```csharp
AttachDiscoveredAttachments(candidateCmd);

if (candidateCmd != null &&
    !string.IsNullOrWhiteSpace(candidateCmd.Command) &&
    (!candidateCmd.Command.Equals(
         "chat_request",
         StringComparison.OrdinalIgnoreCase) ||
     HasActionablePayload(candidateCmd)))
{
    ...
}
```

Apply the same helper before the later `hasUnrecognizedCommandBlock` validation of `cmd`:

```csharp
if (cmd != null)
{
    AttachDiscoveredAttachments(cmd);
}
```

Do not change:

- `HasActionablePayload` payload checks;
- command-span scanning or protected-string handling;
- append close/fence handling;
- route parsing or authorization;
- marker recovery wording or thresholds;
- the existing later line-by-line de-duplication logic.

The later line scan may encounter the same files again; its existing case-insensitive de-duplication remains the safety boundary.

### `BackchannelCommand.cs`

No mandatory production change is proposed.

The current `Parse` behavior can remain unchanged because it already combines supplied and parser-discovered attachments before returning a successfully parsed command. The source-level defect is in embedded candidate validation occurring before those attachments are available to `HasActionablePayload`.

If a future implementation chooses to pass attachments into `ParseEmbeddedCommand`, that is an alternative design, not part of this narrow proposal. Do not apply both designs without a separate review.

## Three-case regression matrix

| Case | Input shape | Expected result | Warning expectation |
|---|---|---|---|
| 1. Ordinary conversational reply | Plain response without action markers, including long content that does not contain a valid parser attachment | No command or attachment execution; existing conversational handling preserved | No false missing-marker or empty-payload warning in ordinary conversational handling |
| 2. Legitimate attachment-only message | Recognized command/attachment line resolving to an existing file, with no message or prompt payload | Command is recognized as actionable, attachment is delivered once, and existing de-duplication is preserved | No empty-payload or missing-marker warning |
| 2a. Supplied plus parser-discovered attachment | Same message with an externally supplied attachment matching a parser-discovered file | One logical attachment after case-insensitive path de-duplication | No warning |
| 3. Invalid empty command | Recognized `chat_request` with absent/null/empty payload and no valid attachment | Command remains rejected/non-actionable and existing invalid-command or empty-payload reporting remains active | Appropriate rejection/reporting remains; no silent execution |
| 3a. Invalid attachment declaration | Attachment-like text that does not resolve to a valid parser attachment | Not actionable unless another existing payload check succeeds | Existing rejection behavior remains |
| Boundary regression | Literal command delimiters inside JSON strings, malformed/recovered command spans, append content and explicit terminal command | Q-029/Q-030 behavior unchanged | No new execution, truncation, or boundary warning |

## Regression acceptance criteria

1. The source compiles without warnings/errors attributable to the patch.
2. Case 1 produces no false recovery warning and no attachment.
3. Case 2 recognizes and delivers a valid parser-discovered attachment despite absent message/prompt payload.
4. Case 2 delivers a duplicate supplied/parser-discovered attachment only once.
5. Case 3 remains non-actionable and is reported through the existing invalid/empty-command path.
6. Payload checks for `message`, `prompt`, `paths`, and payload `attachments` remain unchanged.
7. Q-029 append, fence, empty-content, and missing-path cases remain unchanged.
8. Q-030 command-boundary, literal-delimiter, recovery, and explicit-follow-up cases remain unchanged.
9. No route validation, authorization, queue, or unrelated workflow behavior changes.
10. Production modification, build result, runtime result, persistence, and delivery are recorded separately.

## Self-check against Q-036

- Source-level cause established from both supplied implementation files: **PASS**
- Focused patch proposal supplied: **PASS**
- Ordinary conversational replies explicitly protected: **PASS AS PROPOSAL**
- Legitimate attachment-only messages explicitly protected: **PASS AS PROPOSAL**
- Invalid empty commands explicitly preserved as rejected: **PASS AS PROPOSAL**
- Command boundaries and append behavior preserved: **PASS AS PROPOSAL**
- Attachment de-duplication preserved: **PASS AS PROPOSAL**
- Production source modified: **NOT RUN**
- Build/runtime regression evidence: **NOT RUN**
- Independent review of this proposal: **NOT RUN**

## Outcome

**NOT PROVEN**

The source-level cause and narrow correction are established and documented, but the patch was not applied and no build or runtime evidence is available.

## Limitations and blockers

- This artifact is a proposal, not a production patch.
- No guarded source mutation capability was used.
- No focused harness or application build was executed.
- No runtime delivery or warning capture was performed.
- Independent review and human acceptance remain separate steps.

## Fallout

No fallout observed. No unrelated queue item was started, routed, transitioned, modified, accepted, completed, or reconciled.

## Artifact path

`Brain/LPFastFix_Pipeline/runs/fastfix_live_001/Q-036_FocusedPatchProposal_TARS2.md`

## Follow-up

`Scotty2` should authorize or arrange application of this narrow proposal, then obtain focused regression evidence for the three required cases plus Q-029/Q-030 boundary regressions. Preserve **NOT PROVEN** until source persistence and runtime evidence are confirmed.
