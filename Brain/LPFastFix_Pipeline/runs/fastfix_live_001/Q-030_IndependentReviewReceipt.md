# Q-030 Independent Review Receipt

## Review metadata

- **Queue item:** Q-030
- **Reviewer role:** AI-8
- **Agent:** Spock2
- **Focus:** Tester
- **Scope:** Independent design review only
- **Source reviewed:** `Dashboard/Engines/AgentResponseProtocolHandler.cs`
- **Investigation receipt reviewed:** `Q-030_InvestigationReceipt.md`
- **Related evidence reviewed:** `Q-029_Completion.md`
- **Application source modified:** No
- **Implementation authorization:** Not granted
- **Tests or jobs executed:** No
- **Unrelated work performed:** No

## Findings

The investigation correctly identifies the defect in the current structured-command parsing. The existing code searches for a raw closing `[/COMMAND]` with a regular expression and therefore can mistake delimiter text inside a JSON string for the protocol boundary.

A narrowly scoped lexical scanner is an appropriate minimum correction. Tracking JSON string state and backslash escaping is sufficient for locating a closing delimiter after a selected opening marker; complete JSON syntax validation can remain with `JsonSerializer.Deserialize`.

The proposed design preserves the following existing behaviors when implemented carefully:

- Existing JSON deserialization and command validation.
- Newest-opening-first selection.
- Fallback and malformed/unrecognized-command recovery.
- Existing attachment and metadata handling.
- No new command types, filesystem policy, or payload-schema behavior.
- Explicit append chaining semantics, provided the append parser remains unchanged.

Escaped quotes and backslashes require standard JSON lexical handling. A quote toggles string state only when it is not escaped; backslash parity must be handled correctly so an escaped backslash does not incorrectly cause the following quote to be treated as escaped.

## Important boundary concern

The outer opening-marker enumeration remains a raw-text search. Consequently, an opening `[COMMAND]` appearing inside a JSON string may be considered as a newer candidate. Retaining newest-opening-first is acceptable only if each candidate is scanned with sufficient lexical context and invalid inner candidates are allowed to fail before the valid outer candidate is attempted.

At minimum, the implementation must ensure that the scanner used for the actual outer command starts in the correct state and recognizes the real outer `[/COMMAND]`, despite literal opening and closing marker text embedded in payload strings. A scanner that simply starts every candidate in `inJsonString = false` can misinterpret a candidate opening located inside an already-open JSON string. The implementation should either:

1. establish lexical state from the beginning of the candidate’s enclosing command text, or
2. otherwise prove that an inner marker candidate cannot be accepted and that the outer candidate is still reliably recovered.

This is the principal implementation risk.

## Explicit append-chain assessment

Leaving `FindStandaloneAppendCloseOutsideFence` unchanged is correct for the Q-029 append boundary and avoids unrelated scope expansion. It preserves standalone append-close detection, fence isolation, and explicit-only chaining.

However, the existing trailing chained-command extraction still uses a non-JSON-aware regular expression:

```csharp
@"^\s*\[COMMAND\]([\s\S]*?)\[/COMMAND\]\s*$"
```

Therefore, the proposed Q-030 correction does not make a command embedded after an append close robust against `[/COMMAND]` text inside a JSON string. This is a residual limitation, not a reason to alter the accepted Q-029 append logic during this review. The implementation acceptance criteria should state clearly whether Q-030 covers only ordinary structured command blocks or also the terminal command in an explicit append chain. If chained-command payloads are in scope, the same boundary helper must be applied specifically to that terminal command without changing append-close or implicit-chaining behavior.

## Regression requirements

Before implementation is accepted, validation should cover:

1. A valid command whose string payload contains literal `[COMMAND]` and `[/COMMAND]`.
2. Escaped quotes, escaped backslashes, and combinations of both in string values.
3. Recognition of the real outer closing delimiter after the JSON object.
4. A marker-like opening inside a payload string, confirming newest-opening-first does not prevent recovery of the valid outer command.
5. Multiple real command blocks, confirming newest-opening-first remains unchanged.
6. Malformed and unrecognized blocks, confirming existing recovery/nudge behavior.
7. Existing append close detection, fence isolation, invalid append rejection, and valid explicit chaining.
8. If chained command payloads are included in scope, literal delimiters inside that terminal command’s JSON strings.
9. Confirmation that no implicit follow-up execution is introduced.

## Recommendation

**Approve the investigation’s smallest-correction direction for separate implementation authorization, with a qualification.**

The correction should remain limited to JSON-aware structured-command boundary discovery and preserve current validation, fallback, selection, and append semantics. The implementer must explicitly address lexical context for marker-like openings inside JSON strings and must document whether terminal commands in explicit append chains are covered. No application source change, implementation, build, test execution, dispatch, or unrelated work is authorized by this review.

## Disposition

Independent review complete. Findings and residual risk are recorded. Awaiting persistence confirmation.
