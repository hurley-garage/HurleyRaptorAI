# Q-029 Design Recommendation Receipt

## Scope and authorization

- Queue item: Q-029.
- Review type: design-only follow-up under existing CMH authorization.
- Objective: separate artifact content from executable actions while preserving intentional append chaining.
- Scope: `Dashboard/Engines/AgentResponseProtocolHandler.cs`, `Dashboard/Engines/AgentBackchannelCommandHandler.cs`, and the historical Q-008 and Q-028 receipts.
- Assigned specialist: TARS2 (AI-7, Builder).

## Evidence paths

- `Dashboard/Engines/AgentResponseProtocolHandler.cs`
- `Dashboard/Engines/AgentBackchannelCommandHandler.cs`
- `Brain/LPFastFix_Pipeline/runs/fastfix_live_001/Q-008_QueueIntakeLesson.md`
- `Brain/LPFastFix_Pipeline/runs/fastfix_live_001/Q-028_Completion.md`

Q-008 supports strict marker placement, complete-payload validation, root-relative paths, and separating proposed changes from confirmed persistence. Q-028 supports explicit metadata, dedicated parsing boundaries, rejection of unsupported shapes, mixed-result reporting, and preservation of unrelated workflows.

## Findings

The response parser constructs a structured `append_file` payload containing `path`, `content`, and optional `followUpCommand`. The backchannel handler persists `content`, then directly executes a nonblank deserializable `followUpCommand`. That direct execution is intentional and must remain to preserve same-response chaining.

The current parser instead scans for append, request, close, and command-looking markers before proving that a command is complete and actionable. This allows illustrative or incomplete command text inside an artifact to become a content boundary, causing truncation and possibly populating executable follow-up metadata.

The source recognizes an explicit standalone append closing boundary, but currently treats it as only a generic scan boundary. It does not enforce a protocol in which the closing boundary ends content and only a complete command immediately afterward can become follow-up metadata.

## Smallest reliable solution

Use the existing explicit standalone append closing boundary as the authoritative content/action separator. The parser should recognize that boundary only outside fenced examples, set the structured append `content` to the literal text before it, and inspect only the immediately following terminal command block for `followUpCommand`.

Accept the follow-up only when a matching command close marker exists, JSON deserialization succeeds, the command name is nonblank, and chat requests pass the existing actionable-payload check. Require no non-whitespace material after the accepted command. Without the explicit boundary, marker-looking text remains literal artifact content and no follow-up is inferred.

Retain the handler's existing direct execution of validated `followUpCommand`. Migrate producers from ambiguous implicit chaining to the explicit close-boundary form. Existing implicit chaining should not be silently reinterpreted as executable behavior; compatibility handling, if required, must be an explicit migration decision.

## Lesson/protocol versus application changes

Lesson and orientation changes: require a standalone append close outside fenced examples; require a complete terminal command after that boundary for intentional chaining; treat marker-looking examples inside content as data; validate complete command JSON before emission; distinguish proposal, command emission, and persistence confirmation.

Required application change: narrow `TryParseCommandBlock` so the explicit close boundary is recognized only outside fenced examples, arbitrary literal content is preserved in the structured `content` field, and follow-up metadata is populated only from a complete validated terminal command after the boundary. No handler, routing, persistence, or unrelated command workflow change is required.

## Exact patch status

An un-applied minimal diff is to be persisted separately at:
`Brain/LPFastFix_Pipeline/runs/fastfix_live_001/Q-029_MinimalParserPatch.diff`

The diff is design output only and is not application code execution.

## Validation status

- Supplied source review: PASS.
- Historical receipt review: PASS.
- Existing structured append metadata review: PASS.
- Explicit close-boundary capability review: PASS.
- Current illustrative-marker safety: FAIL as a property of the existing parser.
- Proposed patch build validation: NOT RUN; patch not applied.
- Runtime tests: NOT RUN.
- Persistence of this repaired receipt: PENDING confirmation.

## Limitations and fallout

- The supplied source does not expose a separate public contract for `followUpCommand`; its contract is inferred from parser serialization and handler consumption.
- Producer inventory is unavailable, so the number of legacy implicit-chain emitters is not proven.
- Fence recognition must be implemented consistently with the protocol's supported fence form; this receipt recommends ordinary triple-backtick fences.
- No jobs were executed and no agents were dispatched.

## Explicit no-application-source-changes confirmation

`Dashboard/Engines/AgentResponseProtocolHandler.cs` and `Dashboard/Engines/AgentBackchannelCommandHandler.cs` were reviewed only. No application source files were modified. The separate diff is not applied source.

## Recommendation

Implement only the narrow parser boundary change described above, require explicit close-boundary chaining for new producers, preserve arbitrary literal append content, and retain direct execution of validated follow-up metadata. This is the smallest reliable solution that prevents truncation and unintended execution without disabling intentional chaining.
