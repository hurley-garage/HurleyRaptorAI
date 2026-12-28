# Q-036 Active-Path Compile-Level Proposal Revision 6 — Independent Review

## Review scope

Independently reviewed `Q-036_ActivePath_ImplementationReadyProposal_TARS2_Revision6.md` against:

- the prior Revision 5 independent review;
- supplied `AgentViewModel.cs`;
- supplied `AgentBackchannelCommandHandler.cs`;
- supplied `AgentResponseProtocolHandler.cs`;
- supplied `BackchannelCommand.cs`;
- supplied `FlightDeckRails.cs`;
- accepted Q-029/Q-030 evidence;
- applicable LPFastFix workflow boundaries.

No other queue item was started or reviewed.

## Outcome

**FAIL**

Revision 6 resolves the prior omitted `TryExtractSingleTerminalCommandJson` migration and substantially improves the scanner, APPEND ownership, API, callback, caller, pending-attachment, and regression specifications.

Two concrete source-level defects remain:

1. the proposed public context-bearing `BackchannelCommand.Parse` signature places a required parameter after an optional parameter, which is not legal C#;
2. the scanner contract says failed-candidate protected intervals are retained, but the supplied conceptual implementation only adds candidate intervals on successful scans.

These defects prevent a claim of compile-level readiness. Production mutation, static verification, compilation, build/runtime behavior, persistence, delivery, human acceptance, completion, and reconciliation remain separately **NOT PROVEN**.

## Verification matrix

| Check | Outcome | Assessment |
|---|---|---|
| `FindCommandSpans` caller migration | PASS AS PROPOSAL | `TryParseCommandBlock` and `TryExtractSingleTerminalCommandJson` now use `.Spans`; scanner tests/helpers are included in the inventory. |
| Terminal command extraction | PASS AS PROPOSAL | The list-to-`CommandScanResult.Spans` migration is explicitly shown and preserves Q-029/Q-030 checks. |
| Malformed/recovery state | PASS AS DESIGN | Malformed and recovery openings, newest valid selection, and no malformed override of a later valid span are defined. |
| Q-030 non-line-anchored selection | PASS | No line-anchor restriction is added to command spans. |
| Protected-state boundary | FAIL / INCONSISTENT | The prose says failed-candidate intervals are retained, but the conceptual scanner adds `candidateStrings` only in the successful-span branch. |
| APPEND valid early return | PASS AS DESIGN | Discovery precedes APPEND; valid append commands merge discovered attachments through the shared helper when handler-owned. |
| APPEND invalid early return | PASS AS DESIGN | Invalid append diagnostics may merge discovered attachments under handler ownership and do not execute append/follow-up. |
| APPEND outer nonduplication | PASS AS DESIGN | `mergeDiscoveredAttachments: false` delegates malformed/embedded ownership to the outer parser. |
| Public context API | FAIL | The context-bearing `BackchannelCommand.Parse` signature has an optional `attachments = null` parameter before required `context`. |
| Callback and caller contracts | PASS AS DESIGN | Context-aware constructors, `_sendMessage`, `SendMessageAsync`, parser, and internal caller categories are specified. |
| Pending attachment/file-content ownership | PASS AS DESIGN | Text parsing receives pending attachments; attached-file parsing receives null; duplicate pending file reads are suppressed. |
| Revision 2 no-bypass | PASS AS DESIGN, NOT VERIFIED | Helper-only command-state mutation is retained; static verification has not run. |
| `BuildEmptyPayloadNudge` | PASS AS UNCHANGED | No activation or modification is proposed; repository-wide caller absence remains unproven. |
| `NonEmptyPayloadRail` | PASS | `BeforeCommand` and `RAIL_LOG_ONLY` behavior remain unchanged. |
| API9/API10 | PASS AS CRITERIA | Defined but not run. |
| SCAN1/SCAN2/SCAN3 | PASS AS CRITERIA | Defined but not run; SCAN3 exposes the protected-state consistency issue. |
| APP1/APP2 | PASS AS CRITERIA | Defined but not run. |
| PASS1/BOARD1 | PASS AS CRITERIA | Defined but not run. |
| PA9/CTX13/CTX14 | PASS AS CRITERIA | Defined but not run. |
| COMP1 | PASS AS CRITERIA | Defined but not run. |
| Source mutation | NOT RUN | No patch was applied. |
| Static checks | NOT RUN | No no-bypass or call-site search was executed. |
| Compilation | NOT PROVEN | The proposed public `Parse` signature is not compile-legal as written. |
| Build/runtime | NOT RUN | No execution evidence. |
| Persistence/delivery | NOT PROVEN | No confirmations supplied. |
| Acceptance/completion/reconciliation | NOT RUN | Not claimed. |

## Defect 1: invalid public `BackchannelCommand.Parse` parameter ordering

Revision 6 proposes:

```csharp
public static List<BackchannelCommand> Parse(
    string json,
    IEnumerable<AttachmentItem>? attachments = null,
    EmbeddedResponseContext context)
```

C# requires optional parameters to follow required parameters. A required `context` parameter cannot follow `attachments = null`.

### Required correction

Use one of these legal forms:

```csharp
public static List<BackchannelCommand> Parse(
    string json,
    EmbeddedResponseContext context,
    IEnumerable<AttachmentItem>? attachments = null)
```

with the compatibility overload:

```csharp
public static List<BackchannelCommand> Parse(
    string json,
    IEnumerable<AttachmentItem>? attachments = null)
{
    return Parse(
        json,
        EmbeddedResponseContext.ExplicitBackchannel,
        attachments);
}
```

Or make `context` optional as well, with a deliberate default. The call sites in `SendBackchannelMessageAsync` and file-content parsing must be updated to the selected legal ordering.

This is a direct compile-readiness blocker.

## Defect 2: protected-interval implementation contradicts its contract

Revision 6 states that failed-candidate intervals are retained and exposes:

```csharp
IReadOnlyList<ProtectedStringInterval>
    ProtectedStringIntervals
```

But the conceptual scanner shown does:

```csharp
if (TryScanCommandCandidate(...))
{
    spans.Add(span);
    protectedStrings.AddRange(candidateStrings);
    nextSearch = span.EndExclusive;
    continue;
}

malformedOpenings.Add(opening);
...
```

`candidateStrings` is not added to `protectedStrings` on failure. Therefore the implementation does not satisfy the stated “failed candidate intervals are retained” contract.

### Required correction

Choose and document one behavior:

- add all lexically completed candidate string intervals before handling success/failure; or
- explicitly state that failed-candidate intervals are not returned and revise the protected-state contract/tests accordingly.

The choice must preserve Q-030’s actual recovery rule:

- marker-like text inside an active JSON string cannot close or recover;
- an outside-string recovery opening may resynchronize;
- unmatched quote/end-of-input must not resynchronize later markers.

SCAN3 must assert the chosen behavior, including malformed candidates before and after valid spans.

## `FindCommandSpans` migration assessment

**PASS AS PROPOSAL**

Revision 6 explicitly updates:

```csharp
var commandScan = FindCommandSpans(trailingText);

if (commandScan.Spans.Count != 1)
    return false;

var span = commandScan.Spans[0];
```

This closes the specific Revision 5 omission. API10 should still statically verify that no remaining caller expects list semantics.

## APPEND ownership and outer nonduplication

**PASS AS DESIGN**

Revision 6 correctly establishes:

1. response-wide discovery before APPEND processing;
2. valid append merge through `MergeAttachmentsDistinct` when handler-owned;
3. invalid append diagnostic merge under the same ownership rule;
4. disabled handler merge for outer malformed/embedded parsing;
5. one outer merge in `BackchannelCommand.Parse`;
6. unchanged terminal follow-up payload and downstream execution.

APP2 must verify that `lineAttachments` are not separately added after the APPEND early return and that no outer merge duplicates handler-owned attachments.

## API, callback, and caller assessment

**PASS AS DESIGN, BLOCKED BY `Parse` SIGNATURE**

The callback chain is now explicitly described:

```text
handler call
→ _sendMessage(text, wait, context)
→ SendMessageAsync(..., responseContext: context)
→ boot override
→ ParseEmbeddedCommand(..., context)
```

The internal caller categories and inactive `ProcessResponseAsync` contract are also specified.

However, the public `BackchannelCommand.Parse` parameter-order defect must be corrected before API9/CTX13 can be considered compile-valid.

## Pending attachments and file-content ownership

**PASS AS DESIGN**

Revision 6 preserves the intended separation:

- pending attachments are supplied once to text parsing;
- attached-file content is parsed as a separate document with no supplied attachment list;
- duplicate pending file paths are read once;
- command deduplication across distinct documents is not implicitly introduced.

PA9 remains unexecuted.

## Revision 2 merge/no-bypass behavior

**PASS AS DESIGN, NOT VERIFIED**

The proposal correctly retains:

- one shared case-insensitive merge helper;
- no direct command attachment `Add`/`AddRange` outside that helper;
- local source-list operations permitted;
- APPEND early-return coverage;
- malformed/embedded outer ownership;
- valid object/array per-command ownership.

The supplied source remains pre-patch and still contains the old direct attachment mutations. COMP1 is therefore a required post-mutation check, not evidence of conformance.

## Marker, BOARD, PASS, and Q-030 behavior

**PASS AS DESIGN**

Revision 6 preserves:

- non-line-anchored Q-030 command spans;
- line-based APPEND, REQUEST_FILE, PASS, and BOARD handling;
- BOARD valid-file actionability;
- BOARD no-file null return;
- PASS precedence after command-span selection;
- protected-string and unmatched-quote recovery semantics as intended.

The protected-state inconsistency must be resolved before these claims are implementation-ready.

## Regression matrix

**PASS IN SCOPE, NOT EXECUTED**

The proposal includes API9/API10, SCAN1–SCAN3, APP1/APP2, PASS1, BOARD1, PA9, CTX13/CTX14, COMP1, and retained C/A/E/I/N/B/D, M1–M7, F1–F9, Q-029, Q-030, and rail matrices.

Required additions:

1. **API11:** compile the corrected legal ordering of the public `BackchannelCommand.Parse` overload and all call sites.
2. **SCAN4:** verify the final chosen policy for failed-candidate protected intervals.
3. **APP3:** verify valid and invalid APPEND paths under both direct-handler and outer-parser merge ownership.
4. Retain all existing no-bypass, context, attachment, boundary, and rail checks.

## Evidence separation

| Evidence category | Status |
|---|---|
| `FindCommandSpans` caller migration | Defined; not statically verified |
| `TryExtractSingleTerminalCommandJson` migration | Defined; not compiled |
| Protected-state semantics | Contract/code inconsistency identified |
| APPEND valid/invalid ownership | Defined; not tested |
| Outer merge nonduplication | Defined; not tested |
| Public context API | Design contains invalid parameter ordering |
| Callback/caller contracts | Defined; not compiled |
| API9/API10 | Criteria defined; not run |
| SCAN1–SCAN3 | Criteria defined; not run |
| APP1/APP2 | Criteria defined; not run |
| PASS1/BOARD1 | Criteria defined; not run |
| PA9/CTX13/CTX14 | Criteria defined; not run |
| COMP1 | Criteria defined; not run |
| Revision 2 no-bypass | Preserved; source remains pre-patch |
| BuildEmptyPayloadNudge | Unchanged; repository-wide absence not proven |
| BeforeCommand/LogOnly rail | Preserved; runtime not run |
| Source mutation | NOT RUN |
| Static checks | NOT RUN |
| Compilation/build | NOT PROVEN / NOT RUN |
| Runtime | NOT RUN |
| Persistence/delivery | NOT PROVEN |
| Acceptance/completion/reconciliation | NOT RUN |

## Disagreements

1. I disagree with the “compile-level” characterization because the public context-bearing `BackchannelCommand.Parse` signature is not legal C# as written.
2. I disagree with the claim that the protected-state contract is fully concrete while the shown scanner omits failed-candidate interval accumulation.
3. I do not disagree with the completed `FindCommandSpans` caller migration, Q-030 preservation, APPEND ownership direction, context chain, pending attachment separation, no-bypass design, unused-nudge decision, or rail preservation.

## Confidence boundary

- **High confidence** that Revision 6 addresses the prior terminal-scanner call-site omission at the design level.
- **Moderate confidence** in the APPEND ownership and context-propagation design.
- **Moderate confidence** in the bounded scanner model.
- **Low to moderate confidence** in compile readiness due to the invalid public overload signature and protected-interval implementation mismatch.
- **Not proven** for source mutation, static checks, compilation, build/runtime behavior, persistence, delivery, acceptance, completion, or reconciliation.

## Limitations

- No source mutation, static search, compiler, build, or runtime execution was performed.
- Supplied source remains pre-patch and retains direct attachment-state mutations.
- No repository-wide caller search was performed.
- Historical Q-029/Q-030 evidence was not re-executed for Revision 6.
- No persistence or route delivery was independently confirmed.

## Follow-up

1. Reorder the public `BackchannelCommand.Parse` parameters or make all parameters legally optional/ordered.
2. Reconcile the protected-interval contract with the scanner implementation.
3. Add API11, SCAN4, and APP3.
4. Run API9/API10, SCAN1–SCAN4, APP1–APP3, PASS1, BOARD1, PA9, CTX13/CTX14, COMP1, and all retained matrices.
5. Re-review after these corrections.
6. Preserve **FAIL** until the API-signature and protected-state defects are closed. Keep mutation, static checks, compilation, build/runtime, persistence, delivery, acceptance, completion, and reconciliation separate.

## Review artifact path

`Brain/LPFastFix_Pipeline/runs/fastfix_live_001/Q-036_ActivePath_ImplementationReadyProposal_Revision6_IndependentReview_Spock2.md`

## Return destination

`Scotty2` via the authorized `chat_request` mechanism after persistence confirmation.
