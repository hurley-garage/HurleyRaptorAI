# Q-036 Active-Path Compile-Level Proposal Revision 5 — Independent Review

## Review scope

Independently reviewed `Q-036_ActivePath_ImplementationReadyProposal_TARS2_Revision5.md` against:

- the prior Revision 4 independent review;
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

Revision 5 closes several prior design gaps:

- the compatibility wrapper now uses named arguments consistently;
- `CommandScanResult` is concretely defined;
- malformed and recovery openings are recorded;
- Q-030 non-line-anchored command selection is explicitly retained;
- APPEND early-return merge ownership is addressed;
- public/context-aware APIs and caller categories are specified;
- pending text attachments and attached-file command documents are separated;
- API9, SCAN1, APP1, PASS1, BOARD1, PA9, CTX13, and COMP1 are added;
- `BuildEmptyPayloadNudge` and `BeforeCommand`/`LogOnly` rail behavior remain unchanged.

A remaining compile-level omission blocks readiness: changing `FindCommandSpans` from returning `List<CommandSpan>` to `CommandScanResult` requires updates to all existing call sites, but Revision 5 does not update `TryExtractSingleTerminalCommandJson`. That method currently relies on list members such as `.Count`, index access, and span properties. Without explicit changes to `.Spans.Count` and `.Spans[0]`, the proposed patch will not compile.

Additional source-level details remain incomplete around protected-state discovery and complete call-site migration. Therefore the proposal remains **FAIL** for guarded-application readiness.

Production source mutation, static verification, compilation, build/runtime behavior, persistence, delivery, human acceptance, completion, and reconciliation remain separately **NOT PROVEN**.

## Verification matrix

| Check | Outcome | Assessment |
|---|---|---|
| Compatibility-wrapper syntax | PASS | Revision 5 correctly names `suppressMarkerRecoveryNudge` after the named merge argument. |
| Public context API | PASS AS DESIGN | Public enum plus public context-bearing `BackchannelCommand.Parse` is accessibility-correct in principle. |
| CommandScanResult definition | PASS AS DESIGN | Span, malformed-opening, recovery-opening, and protected-interval state are concretely represented. |
| Q-030 non-line-anchored spans | PASS | Revision 5 explicitly preserves the existing anywhere-outside-protected-string command-span rule. |
| Malformed/recovery recording | PASS AS DESIGN | The scanner contract records malformed openings and recovery boundaries without allowing a malformed opening to supersede a later actionable span. |
| Protected-state behavior | PASS WITH LIMITATION | The intended protected-string behavior is retained, but the proposal does not fully establish how protected intervals are discovered before the first successful span. |
| APPEND early-return merge | PASS AS DESIGN | Valid and invalid append return paths now have a stated merge ownership rule. |
| APPEND terminal follow-up | PASS | Existing Q-029 extraction and downstream direct follow-up execution remain unchanged by design. |
| REQUEST_FILE handling | PASS | Metadata remains separate from parser attachments. |
| PASS handling | PASS AS DESIGN | Line-aware PASS handling and command-span precedence are specified. |
| BOARD valid/no-file handling | PASS AS DESIGN | Valid BOARD is attachment-actionable; missing-file BOARD returns null before generic fallback. |
| Callback/API/caller edits | PASS AS DESIGN | Public and internal signature changes plus explicit context categories are listed. |
| Inactive `ProcessResponseAsync` | PASS AS DESIGN | Context-bearing callback and ActionExpected default are specified. |
| Pending attachment/file-content ownership | PASS AS DESIGN | Text parsing receives pending attachments; attached-file parsing receives null supplied attachments and is separately deduplicated by path. |
| Backchannel parse ownership | PASS AS DESIGN | Outer malformed merge and per-command valid JSON merge use the shared helper. |
| Revision 2 no-bypass | PASS AS DESIGN, NOT VERIFIED | The required helper-only command-state mutation rule is retained, but source still shows pre-patch bypasses. |
| `BuildEmptyPayloadNudge` | PASS AS UNCHANGED | No activation or text change is proposed; repository-wide caller absence remains unproven. |
| `NonEmptyPayloadRail` | PASS | `BeforeCommand` and `RAIL_LOG_ONLY` behavior are preserved. |
| API9 | PASS AS CRITERION | Defined but not run. |
| SCAN1 | PASS AS CRITERION | Defined but not run. |
| APP1 | PASS AS CRITERION | Defined but not run. |
| PASS1 | PASS AS CRITERION | Defined but not run. |
| BOARD1 | PASS AS CRITERION | Defined but not run. |
| PA9 | PASS AS CRITERION | Defined but not run. |
| CTX13 | PASS AS CRITERION | Defined but not run. |
| COMP1 | PASS AS CRITERION | Defined but not run. |
| Compilation | NOT PROVEN | A remaining call-site update is missing from the proposal. |
| Static verification | NOT RUN | No source search was executed. |
| Runtime/build | NOT RUN | No execution evidence exists. |

## Critical remaining defect: `FindCommandSpans` call-site migration

### Defect

Revision 5 changes:

```csharp
private static List<CommandSpan> FindCommandSpans(string rawText)
```

to:

```csharp
internal static CommandScanResult FindCommandSpans(string rawText)
```

But `TryExtractSingleTerminalCommandJson` in the supplied source currently uses the return value as a list:

```csharp
var spans = FindCommandSpans(trailingText);

if (spans.Count != 1)
    return false;

var span = spans[0];
...
candidateJson =
    trailingText[span.ContentStart..(
        span.ContentStart + span.ContentLength)].Trim();
```

Revision 5 does not specify the required updates:

```csharp
var scan = FindCommandSpans(trailingText);

if (scan.Spans.Count != 1)
    return false;

var span = scan.Spans[0];
```

All other `FindCommandSpans` callers, tests, and helper references must likewise be migrated. This is a concrete compile-readiness defect, not merely a runtime limitation.

### Required correction

Add an explicit call-site inventory and update for:

- `TryParseCommandBlock`;
- `TryExtractSingleTerminalCommandJson`;
- any tests or internal helpers;
- any other source references to `FindCommandSpans`.

API9/SCAN1 should include this migration check.

## Command-scan malformed/recovery/protected-state assessment

### Malformed and recovery state

**PASS AS DESIGN**

The proposed scanner correctly preserves Q-030’s behavior:

- balanced spans may begin anywhere outside protected strings;
- a failed candidate with a later outside-string opening records malformed and recovery state;
- scanning resumes at the recovery opening;
- an unmatched quote stops resynchronization;
- malformed openings do not override a later actionable valid span;
- a valid span remains selectable even if malformed state exists elsewhere.

### Protected intervals

**PASS WITH LIMITATION**

The proposal returns protected intervals from successful scans and preserves the existing `TryScanCommandCandidate` behavior for strings inside a candidate.

However, the current scanner’s protected-interval list is populated from previously successful candidate scans. It is not a general raw-response JSON-string map. Therefore, the broad statement that all marker-like text inside JSON strings is protected requires a precise boundary:

- markers inside an active command candidate’s JSON string are protected by `TryScanCommandCandidate`;
- markers in arbitrary prose or JSON-like content before any successful candidate may not be covered by previously recorded intervals;
- a marker inside a successful candidate’s string is protected only while scanning that candidate and through the recorded interval afterward.

SCAN1 should include markers before the first valid span, inside failed candidates, and inside subsequent candidates. The proposal should avoid claiming broader protection than the scanner actually provides.

## Parser-aware marker handling

**PASS AS DESIGN**

Revision 5 correctly reconciles the prior conflict:

- `[COMMAND]...[/COMMAND]` retains Q-030 non-line-anchored span semantics;
- APPEND remains line-anchored;
- REQUEST_FILE remains trimmed line metadata;
- PASS and BOARD use trimmed line positions;
- no broad whole-response marker regex is introduced for these non-command markers.

The exact PASS helper implementation is not shown, but its required position and precedence are clear enough for guarded implementation after the compile defect is corrected.

## APPEND early-return merge ownership

**PASS AS DESIGN, NEEDS IMPLEMENTATION CHECK**

Revision 5 now explicitly merges discovered attachments into valid append commands before returning and permits merging into invalid append diagnostics.

This resolves the previous ownership gap. The implementation must ensure:

- `MergeHandlerAttachmentsIfOwned` does not duplicate the later outer `BackchannelCommand.Parse` merge;
- `mergeDiscoveredAttachments: false` suppresses handler ownership only where the outer parser owns the merge;
- `lineAttachments` are not silently omitted if the append response contains line-recognized attachments not already included in `discoveredAttachments`;
- no direct command attachment mutation occurs on either append return path.

APP1 and COMP1 should inspect both valid and invalid append returns.

## API/callback/caller assessment

**PASS AS DESIGN, NOT COMPILED**

The proposal now defines:

- public `EmbeddedResponseContext`;
- public two-argument `BackchannelCommand.Parse` compatibility overload;
- public three-argument context overload;
- explicit context-aware `ParseEmbeddedCommand`;
- context-aware `ProcessResponseAsync`;
- context-aware `AgentResponseProtocolHandler` constructor;
- context-aware `_sendMessage` callback;
- explicit contexts for internal handler-generated turns.

The supplied source remains unchanged and still contains old signatures, including:

```csharp
sendMessage: (text, wait) => ...
```

and:

```csharp
ParseEmbeddedCommand(responseText, AgentName, isBootAckTurn)
```

That is expected for a proposal, but CTX13 and API9 must verify every actual call site, including inactive compatibility paths.

## Pending attachment and file-content ownership

**PASS AS DESIGN**

Revision 5 clearly separates:

1. text parsing with `attachmentsList`;
2. attached-file content parsing with null supplied attachments.

The case-insensitive path set prevents duplicate reads of duplicate pending files. The proposal intentionally does not deduplicate commands across distinct input documents, which is a reasonable explicit boundary.

PA9 must verify that:

- text parsing receives the pending list exactly once;
- file content parsing receives null;
- the same pending file is read once;
- command attachments are merged through the shared helper;
- duplicate commands from separate documents are not accidentally treated as attachment merge duplicates.

## Revision 2 no-bypass behavior

**PASS AS DESIGN, NOT VERIFIED**

Revision 5 preserves the helper-only command-state mutation rule and correctly distinguishes local source-list `AddRange` from command attachment mutation.

The supplied source still contains the targeted direct operations. COMP1 must run after mutation and include:

- normal line scan;
- valid append return;
- invalid append diagnostic;
- malformed embedded path;
- valid object path;
- valid array path;
- any follow-up command attachment state.

## BuildEmptyPayloadNudge and rail behavior

### `BuildEmptyPayloadNudge`

**PASS AS UNCHANGED**

The method remains unchanged and no caller is added. The supplied evidence shows no caller in the supplied files, but repository-wide absence is not proven.

### `NonEmptyPayloadRail`

**PASS**

The proposal preserves:

- `BeforeCommand`;
- `RAIL_LOG_ONLY`;
- no block/pause/reject/suppression;
- payload-optional command exemptions.

No production rail execution evidence exists.

## Regression matrix assessment

**PASS IN SCOPE, REQUIRES CALL-SITE ADDITION**

Revision 5 includes the requested API9, SCAN1, APP1, PASS1, BOARD1, PA9, CTX13, and COMP1 criteria, plus the retained Q-029/Q-030 and C/A/E/I/N/B/D/M/F matrices.

Add the following explicit tests:

1. **SCAN2 — terminal append follow-up scanner migration:** `TryExtractSingleTerminalCommandJson` uses `CommandScanResult.Spans` and preserves Q-029 behavior.
2. **SCAN3 — protected markers before first successful span:** verify actual scanner behavior and document whether those markers are protected or intentionally treated as malformed.
3. **APP2 — append line-derived attachments:** verify all handler-owned attachment sources are included before the append early return.
4. **API10 — all `FindCommandSpans` callers:** static/source inspection confirms no caller still expects list return semantics.
5. **CTX14 — all `_sendMessage` calls:** static/source inspection confirms every call supplies context.
6. Retain API9, SCAN1, APP1, PASS1, BOARD1, PA9, CTX13, COMP1, C/A/E/I/N/B/D, M1–M7, F1–F9, Q-029, Q-030, and rail tests.

## Evidence separation

| Evidence category | Status |
|---|---|
| Compatibility-wrapper syntax | Corrected in proposal |
| Public context API | Defined legally |
| CommandScanResult | Defined |
| Malformed/recovery state | Defined |
| Q-030 non-line-anchored selection | Preserved by design |
| Protected-state semantics | Defined with boundary limitation |
| APPEND early-return merge | Defined by design |
| API/callback/caller edits | Defined; not compiled |
| Pending attachment/file-content ownership | Defined; not tested |
| API9 | Criteria defined; not run |
| SCAN1 | Criteria defined; not run |
| APP1 | Criteria defined; not run |
| PASS1 | Criteria defined; not run |
| BOARD1 | Criteria defined; not run |
| PA9 | Criteria defined; not run |
| CTX13 | Criteria defined; not run |
| COMP1 | Criteria defined; not run |
| `FindCommandSpans` all-call-site migration | **Missing from proposal** |
| Revision 2 no-bypass | Preserved; static check not run |
| `BuildEmptyPayloadNudge` | Unchanged; repository-wide absence not proven |
| `BeforeCommand`/`LogOnly` rail | Preserved; runtime not run |
| Source mutation | NOT RUN |
| Static verification | NOT RUN |
| Compilation | NOT RUN |
| Build/runtime | NOT RUN |
| Persistence | NOT PROVEN |
| Delivery to Scotty2 | NOT PROVEN |
| Human acceptance | NOT RUN |
| Completion | NOT RUN |
| Reconciliation | NOT RUN |

## Disagreements

1. I disagree with the “compile-level” characterization because `TryExtractSingleTerminalCommandJson` still requires explicit migration from list semantics to `CommandScanResult.Spans`.
2. I disagree with any unrestricted claim that all raw-response JSON-string marker text is protected; the supplied scanner’s protected intervals are not a general raw-response string map.
3. I do not disagree with the corrected wrapper syntax, public context API, Q-030 span preservation, APPEND ownership direction, pending-file separation, rail behavior, or no-bypass design.

## Confidence boundary

- **High confidence** that Revision 5 addresses the prior high-level design findings.
- **Moderate confidence** in the command-scan state model and result contracts.
- **Moderate confidence** in the context and merge ownership design.
- **Low to moderate confidence** in compile readiness because of the missing `FindCommandSpans` call-site migration and incomplete protected-state boundary.
- **Not proven** for source mutation, static checks, compilation, build/runtime behavior, persistence, delivery, acceptance, completion, or reconciliation.

## Limitations

- No source mutation, static search, compiler, build, or runtime execution was performed.
- Supplied source remains pre-patch and retains the prior direct attachment mutations.
- No repository-wide call-site search was performed.
- Historical Q-029/Q-030 evidence was not re-executed for Revision 5.
- No persistence or route delivery was confirmed.

## Follow-up

1. Update `TryExtractSingleTerminalCommandJson` and every other `FindCommandSpans` caller to consume `CommandScanResult.Spans`.
2. Add API10 and SCAN2/SCAN3 coverage.
3. Clarify the exact protected-string boundary for markers before the first successful span.
4. Verify APPEND line-derived attachment inclusion before early return.
5. Run the full API, marker, context, attachment, no-bypass, C/A/E/I/N/B/D, M/F, Q-029/Q-030, and rail matrices.
6. Re-review after source-level corrections.
7. Preserve **FAIL** until the compile-level omission and protected-state boundary are resolved. Keep mutation, static checks, compilation, build/runtime, persistence, delivery, acceptance, completion, and reconciliation separate.

## Review artifact path

`Brain/LPFastFix_Pipeline/runs/fastfix_live_001/Q-036_ActivePath_ImplementationReadyProposal_Revision5_IndependentReview_Spock2.md`

## Return destination

`Scotty2` via the authorized `chat_request` mechanism after persistence confirmation.
