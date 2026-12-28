# Q-030 Investigation Receipt — Structured Command Delimiter Parsing

## Investigation metadata

- **Queue item:** Q-030
- **Confirmed date:** 2026-12-28
- **Role:** AI-7
- **Agent:** TARS2
- **Focus:** Builder
- **Scope:** Investigation and proposed correction only
- **Source examined:** `Dashboard/Engines/AgentResponseProtocolHandler.cs`
- **Related evidence:** `Q-029_Completion.md`
- **Application source modified:** No
- **Unrelated work performed:** No

## Finding

`TryParseCommandBlock` locates structured command spans with regular-expression searches:

1. It finds every literal opening `[COMMAND]`.
2. For each opening, searched from the newest to the oldest, it finds the next literal `[/COMMAND]`.
3. The text between those delimiters is passed to `JsonSerializer.Deserialize<BackchannelCommand>`.

That delimiter search is not aware of JSON string boundaries or JSON escaping. Consequently, a valid JSON payload containing literal command delimiters in a string value can be mistaken for protocol structure. For example, a `message` or other string may contain `[COMMAND]` and `[/COMMAND]`; the regex can select the inner pair, produce a truncated or non-JSON candidate, reject it, and then fall through to generic parsing or recovery behavior. Depending on surrounding text and marker positions, the result can be rejection, loss of the intended command, or misleading marker-recovery handling.

The same class of risk exists wherever protocol delimiters are searched as raw text rather than recognized only outside the JSON string context. The explicit append-chain path already has separate boundary handling and must not be broadened or implicitly chained as part of this correction.

## Smallest responsible correction

Keep the existing command-selection, JSON deserialization, actionable-payload validation, fallback behavior, attachment handling, and explicit append chaining unchanged. Replace only the structured-command span discovery in `TryParseCommandBlock` with a delimiter scanner that tracks JSON lexical state while searching each candidate span:

- recognize a closing `[/COMMAND]` only when it is outside a JSON string;
- recognize literal delimiter text inside a quoted JSON value as payload content;
- honor JSON backslash escaping while tracking whether the scanner is inside a string;
- preserve the existing newest-opening-first candidate preference and candidate validation;
- leave the append parser and its `[/APPEND_TO]` fence-aware boundary logic untouched;
- retain the current behavior for malformed or unrecognized command blocks after candidate extraction.

The correction should be narrowly scoped to command-block boundary recognition. It should not add filesystem checks, path normalization, new command types, implicit chaining, or changes to payload schema.

## Proposed implementation shape

Introduce a private helper dedicated to structured command boundaries, conceptually returning candidate spans from an opening marker:

- begin immediately after a selected `[COMMAND]` opening marker;
- scan characters sequentially;
- maintain `inJsonString` and `escaped` state;
- toggle `inJsonString` only on unescaped quotation marks;
- while outside a JSON string, treat a literal `[/COMMAND]` as the closing boundary;
- while inside a JSON string, treat both command delimiter literals as ordinary content;
- feed the resulting candidate text to the existing `JsonSerializer.Deserialize` and validation path.

The helper may be used in place of the current `Regex.Match` close search, while retaining the outer opening-marker enumeration if desired. A more robust equivalent is a single pass that yields protocol delimiter locations only outside JSON strings; either form is acceptable if it preserves the current newest-candidate preference and does not alter append handling.

## Required regression coverage for implementation validation

1. A valid structured command whose payload message contains literal `[COMMAND]` and `[/COMMAND]` text remains fully deserializable and actionable.
2. Escaped quotes and escaped backslashes in JSON strings do not prematurely end string-state tracking.
3. A real outer `[/COMMAND]` delimiter after the JSON object is still recognized.
4. Existing newest-opening-first behavior remains unchanged when multiple command blocks are present.
5. Malformed or unrecognized command blocks retain the existing recovery behavior.
6. Explicit append chaining still recognizes only the standalone append close and a valid terminal command block after it.
7. Literal command delimiters inside append content remain governed by the existing fence-isolated append boundary logic.
8. No implicit follow-up execution is introduced.

## Risk and boundary assessment

This is a parser-boundary defect and is distinct from the accepted Q-029 append-boundary correction. The safest change is therefore a command-span lexical scan only. Reusing or modifying append-boundary logic would enlarge scope and could regress Q-029 guarantees. A full JSON parser cannot be used before the outer command span is found, so the minimum necessary lexical state is string/escape tracking; complete JSON validation remains the responsibility of the existing deserializer.

## Disposition

Investigation complete. Proposed approach is ready for separate implementation authorization and validation. No application source change, build, test execution, dispatch, or unrelated work was performed.

Investigation receipt append was issued for:

`Q-030_InvestigationReceipt.md`

The receipt documents the delimiter-scanning defect and proposes a narrowly scoped JSON-string-aware command-boundary scanner while preserving existing command handling and explicit append chaining.

Awaiting persistence confirmation.
