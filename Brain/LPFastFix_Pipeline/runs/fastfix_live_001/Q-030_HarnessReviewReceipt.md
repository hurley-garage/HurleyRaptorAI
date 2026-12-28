# Q-030 Disposable Harness Review Receipt

- **Reviewer:** Spock2 / AI-8
- **Review target:** `Brain/LPFastFix_Pipeline/runs/fastfix_live_001/Q-030_DisposableRegressionHarness.cs`
- **Manifest:** `Brain/LPFastFix_Pipeline/runs/fastfix_live_001/Q-030_DisposableRegressionManifest.md`
- **Execution performed:** No
- **Files modified during review:** No
- **Disposition:** **CHANGES REQUIRED**

## Terminal JSON property-name findings

The handler constructs the append payload using an anonymous object with these exact properties:

- `path`
- `content`
- `followUpCommand`

Therefore the harness expectation of `followUpCommand` is correct for the handler-produced append payload.

The terminal command itself uses the expected action-marker structure:

```json
{
  "command": "chat_request",
  "payload": {
    "message": "terminal"
  }
}
```

However, the harness serializes the returned `BackchannelCommand` and assumes PascalCase result properties such as `Command`, `RouteTo`, and `Payload`. That assumption cannot be confirmed without reviewing `BackchannelCommand` declarations and any `JsonPropertyName` attributes.

Required correction:

- Review the actual `BackchannelCommand` model, or
- Make result-property inspection explicitly compatible with the model’s actual serialization contract.

The harness must not treat casing as established merely from the handler source.

## Malformed and incomplete-input findings

The existing expectations are generally accurate for the covered cases:

- An incomplete candidate outside a JSON string can be abandoned at a later opening.
- Marker-like text inside an unmatched JSON string must not resynchronize parsing.
- A valid JSON candidate with no closing marker produces no completed span and falls back neutrally.
- A malformed completed span may be skipped while a later valid span remains selectable.
- Multiple terminal spans must prevent terminal extraction.

The harness does not cover enough terminal malformed/incomplete variants to establish the full contract.

## Case-by-case coverage

| Case | Coverage | Finding |
|---:|---|---|
| 1 | Partial | Valid structured command is exercised, but no isolated ordinary baseline case. |
| 2 | Covered | Literal `[COMMAND]` inside a JSON string. |
| 3 | Covered | Literal `[/COMMAND]` inside a JSON string. |
| 4 | Missing | No repeated markers across multiple JSON string properties. |
| 5 | Partial | Quote/backslash characters are present, but escape-parity variants are not independently asserted. |
| 6 | Covered | Incomplete outside-string candidate followed by a valid candidate. |
| 7 | Missing | No incomplete candidate with a closed string followed by a later opening. |
| 8 | Covered | Unmatched active string consumes marker-like text and expects neutral fallback. |
| 9 | Covered | Missing-close input expects neutral fallback. |
| 10 | Covered | Malformed complete span followed by valid span. |
| 11 | Missing | No multiple completed spans with explicit newest-first assertion. |
| 12 | Covered | Unrecognized completed span and nudge payload. |
| 13 | Partial | Append without terminal command is present, but boundary variants are absent. |
| 14 | Covered | One terminal command and `followUpCommand` inspection. |
| 15 | Partial | Literal append markers and basic escapes only; no terminal escape-parity matrix. |
| 16 | Missing | No incomplete terminal opening followed by another opening. |
| 17 | Missing | No unmatched-quote terminal candidate. |
| 18 | Partial | Multiple terminal commands are rejected, but malformed-complete terminal input is not isolated. |
| 19 | Missing | No trailing-prose rejection case. |
| 20 | Missing | No explicit assertion that text before the append close is excluded from terminal extraction. |
| 21 | Partial | Fence, invalid-path, and empty-content cases appear; unbalanced quote/path variants and the full close matrix do not. |
| 22 | Partial | Null `followUpCommand` is checked, but actual dispatch and no-unrelated-follow-up behavior are not exercised. |

## Manifest accuracy

The manifest claims coverage for:

- newest-first selection,
- repeated markers across properties,
- multiple/trailing/malformed/incomplete terminal spans,
- unintended follow-up detection.

Those claims exceed the cases actually present in the harness. The manifest must be corrected or the missing cases must be added.

## Required corrections before approval

1. Add multiple completed standalone spans and assert newest-first selection.
2. Add incomplete-candidate recovery after a closed string.
3. Add repeated marker values across multiple JSON string properties.
4. Add explicit escape-parity cases for quotes and backslashes.
5. Add terminal malformed, incomplete, unmatched-quote, trailing-prose, and pre-close-text cases.
6. Add invalid append path variants, including unbalanced outer quotes.
7. Verify `BackchannelCommand` serialization/property casing.
8. Separate parser-result coverage from persistence and live-dispatch claims.
9. Record the exact provenance of `Dashboard/bin/Debug/net10.0-windows/Dashboard.dll` before any execution.
10. Update the manifest to match actual implemented cases.

## Blockers

- The required compiled assembly is an external runtime dependency:
  `Dashboard/bin/Debug/net10.0-windows/Dashboard.dll`
- The harness performs parser-only reflection tests; it does not test filesystem persistence, Raptor dispatch, or actual follow-up execution.
- The `BackchannelCommand` model was not supplied, so serialized property casing remains unresolved.
- No execution evidence exists, by design.

No harness execution occurred, and no harness or manifest file was modified.
