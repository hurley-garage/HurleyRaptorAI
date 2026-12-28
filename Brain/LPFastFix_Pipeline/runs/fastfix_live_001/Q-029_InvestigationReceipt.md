# Q-029 Investigation Receipt

## Scope and authorization

- Queue item: Q-029.
- Objective: investigate action-marker parsing and execution interactions that can truncate persisted artifacts or trigger unintended follow-up execution.
- Authorization: existing CMH authorization, investigation-only.
- Assigned specialist: TARS2 (AI-7, Builder).
- Source changes: none made. This receipt is the only requested artifact.

## Evidence reviewed

### Source files reviewed

1. `Dashboard/Engines/AgentResponseProtocolHandler.cs`
2. `Dashboard/Engines/AgentBackchannelCommandHandler.cs`

Both files were supplied in the task context and reviewed in full for the relevant parser and append execution paths.

### Historical evidence retrieval

- `Lesson/Lesson_Raptor_SpecialistEvidence.md` — retrieved successfully; persistence, validation, limitations, and handoff requirements applied.
- `Brain/LPFastFix_Pipeline/runs/fastfix_live_001/Q-008_Evidence.md` — retrieval outcome: `NOT FOUND`; no automatic retry performed.
- `Brain/LPFastFix_Pipeline/runs/fastfix_live_001/Q-028_Evidence.md` — retrieval outcome: `NOT FOUND`; no automatic retry performed.

Historical Q-008 and Q-028 evidence therefore was not available for direct comparison. The conclusions below are based on the supplied source and the explicit retrieval outcomes.

## Findings

### 1. Append parsing uses illustrative markers as structural boundaries

`AgentResponseProtocolHandler.TryParseCommandBlock` locates the first append marker and then scans the following text for any of:

- another append marker,
- a file-request marker,
- an append closing marker,
- a command marker.

The scan treats a command marker as a boundary when the text after it begins with an opening JSON object. It does not first establish that the marker belongs to a complete, valid, actionable command block.

Consequently, an artifact that explains or illustrates a command using a marker followed by JSON can be cut at that point. The persisted `content` then contains only the prefix before the illustrative marker. A malformed, incomplete, or non-executable example can still cause truncation because boundary detection occurs before successful command validation.

The same broad scan can also interpret illustrative append or file-request markers as boundaries. This creates additional truncation risk for artifacts that document the protocol.

### 2. The append handler deliberately executes a parsed trailing command

`AgentBackchannelCommandHandler.HandleAppendFileCommandAsync` persists the append and then examines the payload field carrying a trailing command. If that field contains deserializable command JSON with a nonblank command name, the handler executes it directly through `ExecuteCommandAsync`.

This behavior was intentionally added to preserve command chaining when an agent appends an artifact and emits a command in the same response. Removing it or replacing it with a generic nudge would break an existing workflow: the append would persist, but the chained action could stall or require an unreliable second turn.

### 3. The failure is an ambiguity boundary, not a general execution authorization failure

The parser currently promotes marker-looking text into structure too early. The handler then correctly honors the parser's structured result, including direct follow-up execution. Thus, the smallest safe correction belongs in append boundary recognition, not in disabling intentional chaining or changing general command dispatch.

## Smallest correction recommendation

Change append parsing so that only a complete, valid, actionable trailing command block can terminate append content and populate `followUpCommand`.

Recommended boundary rule:

1. Treat a command marker as a candidate only when a matching closing command marker exists.
2. Deserialize the enclosed JSON using the existing command model and case-insensitive options.
3. Require a nonblank command name.
4. For a chat request, require the existing actionable-payload predicate.
5. Require the validated command block to be the terminal chained action (apart from whitespace and any explicitly supported append closing marker).
6. If those checks fail, leave the marker and all following text inside the artifact content and do not populate `followUpCommand`.

For non-command markers encountered inside append content, do not use their mere presence as a truncation boundary. Preserve an explicitly supported append closing marker only if the protocol requires it, and otherwise retain marker-looking examples as content.

This is the smallest correction because it:

- prevents incomplete or illustrative markers from truncating artifacts;
- prevents invalid examples from becoming executable follow-ups;
- preserves a complete, intentional append-then-command chain;
- leaves routing, command execution, file persistence, and existing workflows unchanged.

A line-start check may reduce incidental matches but is insufficient by itself: a formatted illustrative block can also begin at line start. Complete-command validation plus terminal-position validation is the required boundary.

## Validation

- Static control-flow check: PASS. The identified truncation path is the append scanner's pre-validation boundary selection.
- Static execution check: PASS. Direct follow-up execution is confirmed in `HandleAppendFileCommandAsync`.
- Intentional chaining preservation check: PASS in design. A complete terminal command block remains available as `followUpCommand` and continues through `ExecuteCommandAsync`.
- Illustrative/incomplete marker safety check: NOT RUN. No source modification or executable test run was authorized.
- Historical correlation with Q-008: NOT PROVEN; requested evidence was not found.
- Historical correlation with Q-028: NOT PROVEN; requested evidence was not found.
- Persistence of this receipt: PENDING confirmation from the action system.

## Fallout, limitations, and recovery

- No application source file was modified.
- No job was executed.
- No command was dispatched to another agent.
- The two requested historical evidence artifacts were unavailable at the attempted paths; this limitation is preserved rather than silently retried.
- The recommendation is a code-change proposal only. It has not been implemented or runtime-validated.
- Existing behavior may intentionally support a nonterminal chained command format; if so, the terminal-position condition should be aligned with the established protocol fixture before implementation.

## Explicit no-source-changes confirmation

`Dashboard/Engines/AgentResponseProtocolHandler.cs` and `Dashboard/Engines/AgentBackchannelCommandHandler.cs` were reviewed only. No application source changes were made.

## Result

Q-029 investigation complete with a minimal parser-boundary correction identified. Receipt path: `Brain/LPFastFix_Pipeline/runs/fastfix_live_001/Q-029_InvestigationReceipt.md`.

The investigation receipt has been emitted to:

`Brain/LPFastFix_Pipeline/runs/fastfix_live_001/Q-029_InvestigationReceipt.md`

I am awaiting explicit persistence confirmation before returning it to the Manager.
