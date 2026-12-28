# Q-036 TARS2 Result

## Work performed

- Applied the Living Process Foundation and LPFastFix workflow boundaries.
- Limited work to Q-036.
- Reviewed the authorized workspace configuration and queue context.
- Inspected the Q-029 and Q-030 accepted parser-boundary evidence.
- Inspected `Dashboard/Engines/AgentResponseProtocolHandler.cs`.
- Inspected `Dashboard/Models/Backchannel/BackchannelCommand.cs`.
- Investigated the missing-marker and empty-payload warning path, with specific attention to attachment-only messages and command validation.

## Observations

1. `TryParseCommandBlock` validates a candidate `chat_request` with `HasActionablePayload` before it performs its later line-by-line attachment extraction.
2. `HasActionablePayload` considers `cmd.Attachments` actionable, but parser-discovered attachments are added only after candidate recognition. Therefore, a valid attachment-only command can be rejected as non-actionable before its attachment is recognized.
3. `BackchannelCommand.Parse` also adds externally supplied and parser-discovered attachments after `ParseEmbeddedCommand` has attempted recognition.
4. This ordering explains false empty-payload/missing-marker recovery behavior for attachment-only messages.
5. Existing payload checks for `message`, `prompt`, non-empty `paths`, and non-empty `attachments` arrays should remain unchanged.
6. Existing command-boundary, append-boundary, authorization, and action-marker behavior should remain unchanged.

## Authorized correction documented

The targeted correction is to make command candidate recognition aware of parser-discovered attachments before applying the `chat_request` actionable-payload gate:

- Extract valid file attachments from the raw response before candidate validation.
- Treat a `chat_request` as actionable when either its existing payload/attached-command checks pass or the response contains a valid parser-discovered attachment.
- Preserve the existing attachment de-duplication behavior when attachments are assigned after recognition.
- Do not weaken validation for commands without actionable payloads or valid attachments.
- Do not alter marker recovery, command-span scanning, append handling, route validation, authorization, or command-boundary logic.

A narrow implementation should add an internal actionable check scoped to the current raw response, equivalent in behavior to:

```text
isActionable = HasActionablePayload(candidateCommand)
               || ParseFileAttachments(rawText).Count > 0
```

and use that check only where `chat_request` candidates are currently rejected during embedded-command recognition and fallback recovery. The existing `HasActionablePayload(BackchannelCommand)` contract remains intact.

## Result

The cause of the false warnings was identified as validation occurring before parser-discovered attachments are attached to the command. The authorized correction is documented narrowly and preserves the requested existing behaviors.

No production source file was modified in this run because runtime/build execution and guarded source-patch confirmation were not available in the current evidence channel.

## Self-check against Q-036

- **False missing-marker and empty-payload warning cause investigated:** PASS
- **Attachment-only messages preserved by the documented correction:** PASS
- **Command validation preserved by the documented correction:** PASS
- **Production correction applied and runtime-validated:** NOT PROVEN
- **Unrelated queue item started, routed, or modified:** PASS
- **Existing action-marker, attachment-only, command-boundary, and authorization behavior intentionally preserved:** PASS

## Outcome

**NOT PROVEN**

The investigation and scoped correction documentation are complete, but production application and runtime regression evidence are unavailable in this run.

## Limitations

- No source patch was applied.
- No build or focused regression harness was executed.
- No independent review was performed.
- No human acceptance, queue transition, completion, or reconciliation is claimed.
- The supplied source and prior accepted Q-029/Q-030 evidence were inspected, but current runtime behavior was not directly reproduced.

## Blockers

- Guarded source mutation and execution capability were not available through the current evidence channel.
- Runtime confirmation is required to prove that attachment-only commands no longer trigger false warnings while invalid empty-payload commands remain rejected.

## Fallout

None observed. No unrelated queue item was started or modified. No new queue item or follow-up work was initiated.

## Exact artifact path

`Brain/LPFastFix_Pipeline/runs/fastfix_live_001/Q-036_TARS2_Result.md`

## Return destination

`Scotty2`

## Follow-up

Scotty2 should arrange authorized implementation, focused regression testing, and independent review of the documented narrow correction. Preserve the `NOT PROVEN` boundary until those results are available.
