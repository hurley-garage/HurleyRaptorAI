# Q-036 Active-Path Compile-Complete Proposal Revision 4 — Independent Review

## Review scope

Independently reviewed `Q-036_ActivePath_ImplementationReadyProposal_TARS2_Revision4.md` against:

- the prior Revision 3 independent review;
- supplied `AgentViewModel.cs`;
- supplied `AgentBackchannelCommandHandler.cs`;
- supplied `AgentResponseProtocolHandler.cs`;
- supplied `BackchannelCommand.cs`;
- supplied `FlightDeckRails.cs`;
- accepted Q-029/Q-030 evidence;
- applicable workflow boundaries.

No other queue item was started or reviewed.

## Outcome

**FAIL**

Revision 4 resolves several prior design issues:

- `EmbeddedResponseContext` is now public;
- public compatibility overloads are defined;
- the inactive `ProcessResponseAsync` callback is given a context-bearing design;
- Q-030’s non-line-anchored command-span behavior is explicitly preserved;
- APPEND, REQUEST_FILE, PASS, and BOARD distinctions are specified;
- malformed-command and BOARD no-file results are defined;
- pending backchannel attachment ownership is described;
- Revision 2 merge/no-bypass, unused `BuildEmptyPayloadNudge`, and monitoring-only rail behavior are retained.

The proposal is still not compile-complete or implementation-ready as written. Remaining defects include:

1. a likely invalid named/positional argument sequence in the compatibility `ParseEmbeddedCommand` wrapper;
2. the proposal requires `FindCommandSpans` to report malformed openings, but the supplied method returns only spans and no concrete revised return contract is provided;
3. append-path attachment merge ownership is not fully reconciled with the “append first” early return;
4. the context-aware `BackchannelCommand.Parse` API is legal, but the proposal does not fully specify compatibility behavior for every existing caller and the supplied active source remains unchanged;
5. the no-bypass and callback changes remain proposal-only and are not statically or compiler verified.

Production source mutation, static verification, compilation, runtime behavior, persistence, delivery, human acceptance, completion, and reconciliation remain separately **NOT PROVEN**.

## Public context API and compatibility overloads

### Public enum/API legality

**PASS AS DESIGN**

Making `EmbeddedResponseContext` public resolves the prior inconsistent-accessibility problem for the proposed public context-bearing `BackchannelCommand.Parse` overload.

The two-argument public compatibility overload mapping to `ExplicitBackchannel` is also coherent for the explicit backchannel parsing API.

The two `AgentResponseProtocolHandler` constructors are overload-distinct:

- `Func<Task>` for legacy construction;
- `Func<EmbeddedResponseContext, Task>` for explicit context propagation.

### Compatibility wrapper syntax defect

**FAIL**

The proposed compatibility wrapper contains:

```csharp
return ParseEmbeddedCommand(
    rawText,
    senderName,
    context,
    mergeDiscoveredAttachments: true,
    suppressMarkerRecoveryNudge);
```

This places a positional argument after a named argument. Depending on the project language version and named-argument rules, this is a likely compile error. It must be changed to either:

```csharp
return ParseEmbeddedCommand(
    rawText,
    senderName,
    context,
    mergeDiscoveredAttachments: true,
    suppressMarkerRecoveryNudge: suppressMarkerRecoveryNudge);
```

or use all positional arguments in the declared order.

The proposal cannot be called compile-complete until this is corrected.

### Compatibility semantic boundary

**PASS WITH LIMITATION**

Mapping the legacy boolean overload to `BootAcknowledgment` when true and `OrdinaryConversation` when false is safe only if every internal protocol caller is migrated to the explicit context overload. Any omitted or undiscovered legacy caller would silently change from the previous behavior to ordinary-conversation behavior.

A static caller inventory remains mandatory.

## Inactive `ProcessResponseAsync` callback contract

**PASS AS DESIGN, NOT VERIFIED**

Revision 4 correctly gives `ProcessResponseAsync` a context parameter defaulting to `ActionExpected`, and changes the callback field to:

```csharp
Func<EmbeddedResponseContext, Task>
```

It also passes the context through the `waitForFollowUp` branch.

The legacy constructor wrapper intentionally ignores context, preserving construction compatibility. That is acceptable for inactive compatibility, provided the active constructor is used whenever context-sensitive behavior is required.

The proposal should still specify the exact revised `TryParseCommandBlock` signature and every call from `ProcessResponseAsync`; it currently shows the intended call but not a complete compile-level declaration for all overloads.

The supplied active `AgentViewModel` still constructs the old callback and calls the old parser signature. This is expected for a proposal, but means no current compile or behavior claim can be made.

## Q-030 non-line-anchored command-span preservation

**PASS AS DESIGN**

Revision 4 correctly avoids imposing a new line-start restriction on `[COMMAND]...[/COMMAND]` spans. This preserves the accepted Q-030 behavior:

- command spans may occur at non-line-anchored positions;
- protected JSON-string marker text remains protected;
- newest-first span selection remains unchanged;
- balanced command markers outside protected strings remain protocol content.

This is a necessary correction to Revision 3.

### Remaining malformed-span integration defect

**FAIL / INCOMPLETE**

Revision 4 states that the existing scanner “reports” an unmatched opening, but the supplied `FindCommandSpans` implementation returns only:

```csharp
List<CommandSpan>
```

It does not return a malformed-opening flag or scan result. Its current behavior can return an empty span list for an unmatched opening.

The proposal must provide a concrete source contract, such as:

```csharp
internal sealed record CommandScanResult(
    List<CommandSpan> Spans,
    bool HasMalformedOpening);
```

or an equivalent out parameter/result structure, and must define:

- whether the malformed opening is outside a protected string;
- how recovery openings affect the flag;
- whether later valid spans are still returned;
- which opening is selected when multiple malformed and valid spans coexist;
- how malformed status is passed into `ProtocolScan`.

Without this, the exact malformed-command result cannot be implemented from the supplied proposal.

## Parser-aware APPEND, REQUEST_FILE, PASS, and BOARD handling

### APPEND

**PASS AS DESIGN, WITH MERGE GAP**

The proposal correctly retains:

- line-anchored APPEND recognition;
- existing append path/content validation;
- fence-aware close detection;
- Q-029 explicit terminal follow-up behavior;
- no line-position change to command spans.

However, the ordering says append handling occurs first and returns before the later handler-level merge. Revision 2 requires attachment sources to enter command state through the shared merge boundary, including any affected response path. Revision 4 does not explicitly show whether valid append responses carrying BOARD/COMMAND/PASS-discovered attachments:

- intentionally exclude attachments because append owns no attachment result;
- merge them before returning `append_file`;
- or delegate them through another boundary.

This must be stated explicitly. Otherwise “one handler-level merge after line scanning” is not true for the early append return.

### REQUEST_FILE

**PASS AS DESIGN**

The proposal correctly preserves:

- line-based REQUEST_FILE metadata;
- exclusion from `ParseFileAttachments`;
- `load_artifact` path payload construction;
- downstream path validation/reporting;
- no conversion into an `AttachmentItem`.

### PASS

**PASS AS DESIGN, IMPLEMENTATION DETAIL REMAINS**

The proposal appropriately replaces the broad raw-response PASS fallback with a line-aware scan while retaining command-span precedence.

It must provide the exact line parser and malformed-PASS result path, including whether the line scan occurs before or after command-span selection and how a valid PASS line coexists with a balanced command span.

### BOARD

**PASS AS DESIGN**

The proposal now defines:

- line-start BOARD with an existing file: valid attachment-only command;
- line-start BOARD without an existing file: `null`;
- BOARD is not a command marker;
- literal BOARD inside protected content is ignored;
- inline BOARD prose is not extracted.

The parser must handle the BOARD no-file branch before generic fallback creation. This is specified behaviorally but not yet shown in a complete source diff.

## Malformed-command and BOARD no-file contracts

### Malformed command

**PASS AS CONTRACT, NOT IMPLEMENTATION-READY**

The diagnostic result contracts are clear enough at the behavior level:

- balanced invalid command: explicit diagnostic `chat_request`;
- malformed opening: explicit malformed-command diagnostic;
- no ordinary fallback;
- one queue entry;
- no ActionExpected long-unmarked recovery.

The unresolved malformed-span scan result described above prevents reliable implementation.

The proposal also needs to specify whether diagnostic commands receive discovered attachments before return. If a malformed command shares a response-wide valid BOARD attachment, the actionability/diagnostic precedence must be explicit. Otherwise the parser could both classify the response as malformed and treat it as attachment-only.

### BOARD no-file

**PASS AS CONTRACT**

Returning `null` before generic fallback construction is coherent and resolves the prior contradiction. C14/MK10 are appropriate tests.

The implementation must ensure that BOARD no-file does not fall into:

- ordinary ActionExpected recovery;
- generic unrecognized-command diagnostic;
- empty-payload rail processing;
- queue insertion.

## `SendBackchannelMessageAsync` pending-attachment and file-content ownership

**PASS AS DESIGN, NOT VERIFIED**

Revision 4 correctly distinguishes two documents:

1. the inbound text command, parsed with `attachmentsList`;
2. command JSON contained inside each attached file, parsed with null supplied attachments.

The case-insensitive `HashSet` prevents duplicate file reads from duplicate pending entries. This is a reasonable ownership model.

Required implementation clarifications:

- The supplied active source currently passes `null` rather than `attachmentsList` to the text parse. The proposed replacement must be applied exactly.
- The separate file-content loop must not re-enqueue the same parsed command merely because the file was also mentioned in the text command. The proposal intentionally treats distinct input documents separately, but this should be explicit in PA7 and runtime assertions.
- The file-content loop uses `Path.Combine(rootDir, attachment.FilePath)` and `File.ReadAllText`; this review does not validate path-policy behavior because it is outside the selected warning/attachment objective, but no new path behavior should be inferred.
- The public two-argument `BackchannelCommand.Parse` compatibility overload must default to `ExplicitBackchannel`, not ordinary conversation.

## `BackchannelCommand.Parse` context/merge ownership

**PASS AS DESIGN, NOT VERIFIED**

The public enum and overload arrangement is now legally structured:

- public two-argument compatibility overload;
- public three-argument context overload;
- explicit backchannel default.

The malformed/embedded outer merge ownership is coherent:

- handler parses with merge disabled;
- outer `BackchannelCommand.Parse` merges combined sources once.

Valid object/array paths use a local `attachList`, then merge command state only through `MergeAttachmentsDistinct`. The proposal correctly distinguishes local `attachList.AddRange` from prohibited command attachment mutation.

The actual supplied source still has:

- `embeddedCmd.Attachments.AddRange(combinedAttachments)`;
- `cmd.Attachments.AddRange(attachList)` in object and array paths.

No implementation or static result proves their removal.

## Revision 2 no-bypass requirements

**PASS AS DESIGN, NOT VERIFIED**

Revision 4 preserves the required rule that command attachment state is modified only inside `MergeAttachmentsDistinct`.

The required static check must confirm absence of:

- `cmd.Attachments.Add(...)`;
- `cmd.Attachments.AddRange(...)`;
- `embeddedCmd.Attachments.AddRange(...)`;
- equivalent direct command-state mutations outside the helper.

The proposal correctly permits local source-list construction such as `attachList.AddRange`, provided it does not mutate a command’s `Attachments`.

The early append return must be included in the no-bypass audit.

## `BuildEmptyPayloadNudge`

**PASS AS UNCHANGED, LIMITED EVIDENCE**

The proposal leaves the helper unchanged and introduces no caller. The supplied files show no caller.

This establishes only supplied-file absence. Repository-wide absence and runtime non-use remain unproven.

## `NonEmptyPayloadRail`

**PASS**

Revision 4 retains:

- `BeforeCommand` hook;
- `LogOnly` failure handling;
- no block, pause, reject, or parser suppression;
- configured payload-optional commands.

No rail behavior is intentionally changed. The regression criteria RAIL1 and RAIL2 are appropriate.

## Regression matrix assessment

**PASS IN SCOPE, INCOMPLETE FOR THE IDENTIFIED DEFECTS**

The API, marker, pending-attachment, context, existing-boundary, and rail matrices are broad and relevant.

Required additions:

1. **API7/API8 compile test:** verify the actual inactive `ProcessResponseAsync` and `_protocolHandler` constructor path after the context-bearing callback change.
2. **API9:** compile the legacy `ParseEmbeddedCommand` wrapper after correcting the named/positional argument syntax.
3. **SCAN1:** verify the revised scanner’s concrete malformed-opening result contract, including malformed plus later valid spans.
4. **APP1:** verify attachment merge/no-bypass behavior for valid append responses that also contain attachment-bearing markers.
5. **PASS1:** verify line-aware PASS behavior with non-line-anchored balanced command spans and literal PASS text.
6. **BOARD1:** verify BOARD no-file returns null before every generic fallback/recovery/rail path.
7. **PA9:** verify pending attachments are passed to the text parse exactly once and file-content parsing receives null supplied attachments.
8. **CTX13:** verify every `_sendMessage` call has an explicit third context argument, including all supplied handler methods.
9. **COMP1:** static search confirms no command attachment `Add`/`AddRange` exists outside the merge helper.
10. Retain C/A/E/I/N/B/D, M1–M7, F1–F9, Q-029/Q-030, and rail tests.

## Evidence separation

| Evidence category | Status |
|---|---|
| Public context API legality | Pass as design, pending compiler check |
| Compatibility overload intent | Pass as design; wrapper syntax defect identified |
| Inactive callback contract | Defined; not compiled |
| Q-030 span preservation | Pass as design |
| Malformed span reporting | Incomplete source contract |
| APPEND/REQUEST_FILE/PASS/BOARD rules | Defined as design; append merge integration incomplete |
| Malformed-command result contract | Defined behaviorally; scanner integration incomplete |
| BOARD no-file contract | Defined; not implemented or runtime-proven |
| Backchannel pending-attachment ownership | Coherent design; not implemented/tested |
| Backchannel context/merge ownership | Coherent design; source remains pre-patch |
| Revision 2 no-bypass | Preserved as requirement; static check not run |
| BuildEmptyPayloadNudge | Unchanged in supplied source; repository-wide absence not proven |
| BeforeCommand/LogOnly rails | Established from supplied source |
| Source mutation | NOT RUN |
| Static checks | NOT RUN |
| Compilation | NOT RUN |
| Runtime | NOT RUN |
| Persistence | NOT PROVEN |
| Delivery to Scotty2 | NOT PROVEN |
| Human acceptance | NOT RUN |
| Completion | NOT RUN |
| Reconciliation | NOT RUN |

## Disagreements

1. I disagree with the “compile-complete” label because the compatibility wrapper contains a likely invalid positional argument after a named argument.
2. I disagree that malformed-command handling is source-complete while `FindCommandSpans` has no specified malformed-opening result contract.
3. I disagree that the complete no-bypass merge contract is established until early append returns and all command-state mutations are covered by the static audit.
4. I do not disagree with the public enum/API direction, Q-030 span preservation, BOARD no-file disposition, backchannel input separation, unused-nudge decision, or rail preservation.

## Confidence boundary

- **High confidence** that Revision 4 addresses the major conceptual findings from Revision 3.
- **Moderate confidence** in the public API and context ownership design after correcting the wrapper syntax.
- **Moderate confidence** in the marker and result contracts as behavioral specifications.
- **Low to moderate confidence** in implementation readiness because malformed-span reporting, append merge ownership, and actual compile/static integration remain unresolved.
- **Not proven** for source mutation, compilation, runtime behavior, persistence, delivery, acceptance, completion, or reconciliation.

## Limitations

- No source mutation, static search, compiler, build, or runtime execution was performed.
- Supplied source remains pre-patch and visibly retains Revision 2 attachment bypasses.
- Historical Q-029/Q-030 results were not re-executed for Revision 4.
- Repository-wide caller and `BuildEmptyPayloadNudge` searches were not performed.
- No persistence or route delivery was independently confirmed.

## Follow-up

1. Correct the named/positional compatibility-wrapper call.
2. Define and implement a concrete malformed-opening result from the command scanner.
3. Specify attachment merge handling for the early APPEND return.
4. Produce a complete compile-level diff for all `_sendMessage`, parser, callback, and `BackchannelCommand.Parse` call sites.
5. Run API, scanner, marker, pending-attachment, context, static no-bypass, C/A/E/I/N/B/D, M/F, Q-029/Q-030, and rail tests.
6. Re-review after the source-level corrections.
7. Preserve **FAIL** until these defects are closed. Keep source mutation, static verification, compilation, runtime, persistence, delivery, acceptance, completion, and reconciliation separate.

## Review artifact path

`Brain/LPFastFix_Pipeline/runs/fastfix_live_001/Q-036_ActivePath_ImplementationReadyProposal_Revision4_IndependentReview_Spock2.md`

## Return destination

`Scotty2` via the authorized `chat_request` mechanism after persistence confirmation.
