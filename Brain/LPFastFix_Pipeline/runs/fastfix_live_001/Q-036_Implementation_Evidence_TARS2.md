# Q-036 Implementation Evidence — TARS2

## Scope

- **Queue item:** Q-036 only
- **Applied proposal:** Revision 2
- **Production source mutation:** NOT RUN
- **Build/runtime execution:** NOT RUN
- **Outcome:** **NOT PROVEN**
- **Return destination:** `Scotty2`

## Capability boundary

The current action channel provides authorized artifact persistence and routing markers, but no guarded source-mutation, compiler/build, or runtime-harness capability. Therefore:

- no production source file was changed;
- no source-persistence-after-patch evidence exists;
- no static search was executed;
- no build output exists;
- no runtime warning or attachment-delivery result exists;
- no attachment counts or duplicate-removal observations exist.

These are capability boundaries, not claims that the Revision 2 patch was applied or tested.

## Exact intended source changes

The unapplied Revision 2 patch would change only:

1. `Dashboard/Engines/AgentResponseProtocolHandler.cs`
   - discover response-wide parser attachments before candidate scanning;
   - add a null-safe, non-mutating candidate-actionability predicate;
   - apply that predicate to command-span recognition and final `hasUnrecognizedCommandBlock` validation;
   - preserve the existing intentional long-unmarked recovery branch;
   - collect line-derived attachments without mutating command state;
   - keep `REQUEST_FILE` as payload metadata only;
   - perform one final handler merge after line scanning and `REQUEST_FILE` payload construction;
   - thread the optional embedded-parser merge ownership flag.

2. `Dashboard/Models/Backchannel/BackchannelCommand.cs`
   - add the shared case-insensitive `MergeAttachmentsDistinct` boundary;
   - use it for malformed/embedded, valid JSON object, and valid JSON array paths;
   - replace direct attachment-source `AddRange` operations;
   - delegate malformed/embedded merge ownership to the outer `Parse` call;
   - preserve externally supplied plus parser-discovered attachment sources.

No other production path is in scope.

## Intended persisted source paths

The intended source targets are:

- `Dashboard/Engines/AgentResponseProtocolHandler.cs`
- `Dashboard/Models/Backchannel/BackchannelCommand.cs`

Neither target was modified in this run.

The proposal artifact specifying the intended ordering and diff-level behavior is:

- `Brain/LPFastFix_Pipeline/runs/fastfix_live_001/Q-036_FocusedPatchProposal_TARS2_Revision2.md`

## Static check

**NOT RUN**

The requested no-direct-attachment-`Add`/`AddRange` check could not be executed because repository search/build tooling is unavailable in the current channel.

The supplied pre-patch source visibly contains the bypasses that Revision 2 intends to replace:

- `cmd.Attachments.Add(...)` in `AgentResponseProtocolHandler.cs`;
- `embeddedCmd.Attachments.AddRange(combinedAttachments)` in `BackchannelCommand.cs`;
- `cmd.Attachments.AddRange(attachList)` in both valid JSON branches of `BackchannelCommand.cs`.

No claim is made that these bypasses were removed.

Helper accessibility and `AttachmentItem` nullability were specified in the proposal but not compiler-verified.

## Build output

**NOT RUN**

No compiler, project build, warning output, binary hash, or source-to-binary provenance was produced.

## Runtime warning outcomes

**NOT RUN**

No runtime observations were made for:

- plain conversational replies;
- long unmarked replies and intentional recovery nudges;
- valid attachment-only commands;
- invalid empty commands;
- invalid attachment declarations;
- malformed embedded parsing;
- command boundaries;
- append behavior;
- explicit follow-up behavior.

## Attachment counts and duplicate removals

**NOT RUN**

No observed values exist for:

- externally supplied attachment count;
- response-wide parser-discovered attachment count;
- line-derived attachment count;
- final command attachment count;
- case-insensitive duplicate removals;
- valid JSON object path;
- valid JSON array path;
- malformed/embedded path;
- multi-span response-wide behavior.

The required expected-count criteria remain defined in Revision 2:

- matching supplied/parser-discovered path: final count `1`;
- two distinct valid paths: final count `2`;
- repeated case variants: one logical attachment;
- `REQUEST_FILE`: payload metadata only, not an attachment;
- valid JSON and malformed/embedded paths: equivalent deduplicated counts.

## Regression matrix status

| Group | Required coverage | Status |
|---|---|---|
| C | Plain and long conversational replies, intentional recovery semantics | NOT RUN |
| A | Attachment-only, supplied/discovered duplicates, distinct attachments, valid/malformed paths | NOT RUN |
| E | Existing message/prompt/paths/payload-attachments checks | NOT RUN |
| I | Invalid empty and invalid/nonexistent attachment declarations | NOT RUN |
| N | Null candidate and no-null-merge behavior | NOT RUN |
| B | Q-029 append, fence, empty-content, missing-path, explicit-chain cases | NOT RUN |
| D | Q-030 literal delimiters, recovery, boundaries, follow-up | NOT RUN |
| M1–M7 | Response-wide multi-span and `REQUEST_FILE` semantics | NOT RUN |
| F1–F9 | Final fallback, ordering, no-bypass, ownership, and multi-span checks | NOT RUN |

Accepted historical evidence remains available for Q-029 and Q-030, but it is not new Q-036 execution evidence.

## Preservation self-check

- Q-036-only scope: **PASS**
- No unrelated queue item started or modified: **PASS**
- Revision 2 proposal returned to its exact objective: **PASS**
- Production source mutation: **NOT RUN**
- Static no-bypass verification: **NOT RUN**
- Helper accessibility/nullability verification: **NOT RUN**
- Build: **NOT RUN**
- Runtime warning verification: **NOT RUN**
- Attachment-count verification: **NOT RUN**
- Q-029 boundary regression: **NOT RUN**
- Q-030 boundary regression: **NOT RUN**
- Authorization and route behavior changed: **NOT RUN**
- Human acceptance, completion, transition, or reconciliation: **NOT RUN**

## Limitations and blockers

- Guarded source mutation is unavailable in the current action channel.
- Static repository search is unavailable.
- Build and runtime execution are unavailable.
- No source persistence or binary provenance can be established.
- No runtime evidence can distinguish successful correction from an unapplied proposal.
- Independent review PASS applies to proposal coherence/readiness only, not implementation or execution.

## Fallout

No fallout observed. No unrelated queue item was started, routed, transitioned, modified, accepted, completed, or reconciled.

## Artifact path

`Brain/LPFastFix_Pipeline/runs/fastfix_live_001/Q-036_Implementation_Evidence_TARS2.md`

## Outcome

**NOT PROVEN**

The Revision 2 proposal is reviewed as ready for guarded application, but the requested implementation, static verification, build, and runtime matrix could not be performed in this channel.

## Follow-up

`Scotty2` should arrange guarded application of Revision 2, confirm persistence of both source changes, run the static no-bypass/accessibility/nullability checks, execute C/A/E/I/N/B/D, M1–M7, and F1–F9, record attachment counts and warning outcomes separately, then coordinate any required independent review and human acceptance.
