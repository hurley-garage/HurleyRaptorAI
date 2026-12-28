# Q-030 Exact Correction Proposal — Separate Review

## Proposal metadata

- **Queue item:** Q-030
- **Confirmed date:** 2026-12-28
- **Prepared by:** AI-7 / TARS2
- **Review target:** Spock2 / AI-8
- **Scope:** Implementation proposal and regression plan only
- **Application source modified:** No
- **Tests or jobs executed:** No
- **Unrelated work performed:** No
- **Inputs examined:**
  - `Dashboard/Engines/AgentResponseProtocolHandler.cs`
  - `Q-030_InvestigationReceipt.md`
  - `Q-030_IndependentReviewReceipt.md`
  - `Q-029_Completion.md`

## Confirmed defect

The ordinary structured-command branch currently enumerates raw `[COMMAND]` opening text and pairs each opening with the next raw `[/COMMAND]` using regular expressions. Neither search recognizes JSON string context. Therefore, both marker forms can occur as ordinary payload text, while the parser treats them as protocol boundaries. The resulting candidate may be truncated or otherwise invalid, causing rejection, fallback, or recovery behavior even though the enclosing JSON is valid.

The independent review identifies a second requirement: a raw opening-marker enumeration can itself select an opening marker embedded inside a payload string as the newest candidate. A correction that merely makes closing-boundary search string-aware, while starting every candidate with `inJsonString = false`, does not fully address that lexical-context problem.

The append parser and Q-029 guarantees are separate and remain protected.

## Exact proposed correction

Replace only the ordinary structured-command span discovery and the terminal explicit-chain command extraction with a shared, private, JSON-lexical-aware delimiter helper. Keep all downstream deserialization, actionable-payload checks, fallback/nudge construction, correlation assignment, metadata handling, and attachment behavior unchanged.

### 1. Add a command-span scanner

Add a helper with behavior equivalent to:

```text
FindCommandSpans(rawText) -> ordered spans plus sawOpeningMarker
```

The helper performs one left-to-right pass over the response and maintains:

- `insideCommandCandidate`
- `candidateStart`
- `inJsonString`
- `escaped`
- `sawOpeningMarker`

Rules:

1. When not inside a candidate, recognize `[COMMAND]` as an opening marker and start a candidate at the character after that marker.
2. Once a candidate starts, treat JSON quotation marks as string-state transitions only when not escaped.
3. While `inJsonString` is true:
   - `[COMMAND]` is payload text;
   - `[/COMMAND]` is payload text;
   - neither marker can open or close a protocol span.
4. While `inJsonString` is false, recognize `[/COMMAND]` as the candidate close and emit the span between the markers.
5. A backslash inside a JSON string sets `escaped` for the next character; the next character clears that state. This handles escaped quotes and escaped backslashes by character parity rather than by inspecting only the immediately preceding character.
6. After a real close, reset candidate and lexical state, allowing the next real standalone command block to be collected.
7. A marker-like opening encountered while `insideCommandCandidate` and `inJsonString` is true is never treated as a newer candidate. This directly addresses Spock2's opening-marker finding.
8. If the input ends while a candidate is open, emit no span for that incomplete candidate but retain `sawOpeningMarker = true`, so existing malformed/unrecognized recovery remains available.

The scanner is a boundary recognizer, not a JSON validator. `JsonSerializer.Deserialize<BackchannelCommand>` remains the authority for JSON validity.

### 2. Preserve newest-opening-first selection

After collecting spans in source order, iterate the emitted spans from last to first, matching the existing newest-opening-first behavior. For each candidate:

- trim the candidate text;
- deserialize using the existing `JsonOptions`;
- require a non-empty command;
- retain the existing actionable-payload condition for `chat_request`;
- select the first recognized candidate.

If no emitted candidate is recognized, retain the existing `hasUnrecognizedCommandBlock` path using `sawOpeningMarker` plus the existing recognition result. Do not change the existing recovery/nudge text or its conditions.

This preserves ordinary multiple-block behavior while preventing a marker inside a valid JSON string from entering the candidate list.

### 3. Keep append-close handling unchanged

Do not modify `FindStandaloneAppendCloseOutsideFence`. It remains responsible for:

- standalone append-close recognition;
- fence isolation;
- CRLF/LF boundary behavior;
- selecting append content;
- the Q-029 invalid-path and empty-content protections.

Do not use the new command scanner to find the append close. This preserves Q-029's accepted append boundary and prevents command-marker logic from changing append content boundaries.

### 4. Apply the same boundary helper to the terminal explicit chain

The terminal command in an explicit append chain is covered, but only at its existing authorized location and under its existing explicit conditions.

After `closeBoundary` has been found and validated by the unchanged append logic:

1. Take the trailing text after the append close.
2. Require the existing terminal shape: optional whitespace, then an opening `[COMMAND]`, then only optional whitespace after the matching command close.
3. Use the same JSON-aware command-span helper on that trailing text.
4. Accept exactly the span representing the terminal command, deserialize it with the existing options, and apply the existing non-empty-command and actionable-payload checks.
5. Store the original candidate JSON in `followUpCommandJson` exactly as before.

The helper must not search for or invent a command before the append close, and it must not accept trailing prose or an additional implicit command. If no valid terminal span exists, leave `followUpCommandJson` null exactly as today.

Thus Q-030 explicitly covers literal `[COMMAND]` and `[/COMMAND]` text, escaped quotes, and escaped backslashes inside the terminal command's JSON payload, without changing append-close detection or enabling implicit chaining.

### 5. Do not change unrelated behavior

The implementation must not alter:

- command names or payload schema;
- `JsonSerializerOptions`;
- command validation and actionable-payload rules;
- attachment extraction;
- `REQUEST_FILE` handling;
- filesystem path policy;
- append path validation;
- fence semantics;
- dispatcher behavior;
- follow-up scheduling outside the already explicit append-chain payload.

## Proposed implementation boundary

The source change should be limited to:

1. replacing the raw ordinary-command opening/closing regex loop with the new span helper;
2. replacing only the trailing terminal-command regex extraction inside the existing `closeBoundary != null` branch with the same helper;
3. adding the private helper and any small private span representation needed by those two call sites.

No public API change is proposed. No application source change is authorized by this receipt.

## Regression plan for separate validation

### A. Ordinary standalone structured commands

1. Parse a normal standalone structured command with a non-empty `chat_request` payload.
2. Parse a command whose message contains literal `[COMMAND]`.
3. Parse a command whose message contains literal `[/COMMAND]`.
4. Parse a command whose message contains both literals in either order and multiple occurrences.
5. Parse a command whose strings contain escaped quotes.
6. Parse a command whose strings contain escaped backslashes.
7. Parse a command combining escaped quotes, escaped backslashes, and both marker literals.
8. Confirm the real outer `[/COMMAND]` closes the command after the JSON object.
9. Confirm a marker-like `[COMMAND]` inside a payload string is not treated as a newer candidate.
10. Provide multiple real command blocks and confirm the newest recognized real block still wins.
11. Provide malformed JSON and unrecognized command fields and confirm existing recovery/nudge behavior remains unchanged.
12. Confirm a missing close remains non-actionable under the existing malformed-command path.

### B. Explicit append-chain commands

13. Confirm an ordinary valid append with no follow-up remains an `append_file` result.
14. Confirm a valid append followed by one valid terminal command still sets `followUpCommandJson`.
15. Confirm the terminal command's payload may contain literal `[COMMAND]` and `[/COMMAND]`.
16. Confirm the terminal command's payload may contain escaped quotes and escaped backslashes.
17. Confirm a literal command close inside the terminal JSON string does not terminate the terminal command early.
18. Confirm the standalone append close remains selected only outside a fenced append region.
19. Confirm command-like text and literal command delimiters in append content do not become an implicit follow-up.
20. Confirm malformed terminal JSON leaves `followUpCommandJson` null and does not execute it.
21. Confirm text after the valid terminal command prevents acceptance, preserving the existing terminal-only shape.
22. Confirm no command before the append close is accepted as the terminal follow-up.

### C. Preservation and safety checks

23. Confirm empty append content and invalid append markers retain Q-029 rejection behavior.
24. Confirm no implicit chaining is introduced for ordinary responses or append content.
25. Confirm attachment and `REQUEST_FILE` metadata behavior is unchanged.
26. Confirm correlation assignment and sender fallback are unchanged.
27. Confirm both ordinary and terminal command paths use the same JSON string/escape boundary rules.

## Acceptance criteria

Spock2 validation should accept the proposal only when:

- marker-like openings inside JSON strings cannot displace the valid enclosing command;
- both marker literals are ignored while inside JSON strings;
- escaped quote and backslash handling is correct;
- newest-opening-first behavior for real command blocks is retained;
- malformed/unrecognized recovery is retained;
- terminal explicit-chain commands are covered by the same boundary logic;
- append-close detection remains unchanged;
- no implicit chaining is introduced;
- no unrelated source or behavior changes are present.

## Disposition

This is a precise proposal for separate review and implementation authorization. It is not an implementation patch. No application source, tests, jobs, or unrelated artifacts were modified or executed.

Proposal receipt append was issued for:

`Q-030_CorrectionProposalReceipt.md`

It contains the exact JSON-aware scanner proposal, lexical handling requirements, preservation rules, explicit terminal-chain coverage, append-boundary protections, and regression plan.

Awaiting persistence confirmation before routing it to Spock2.
