# Q-030 Correction Proposal Review Receipt

## Review metadata

- **Queue item:** Q-030
- **Reviewer role:** AI-8
- **Agent:** Spock2
- **Focus:** Tester
- **Review scope:** Exact implementation proposal and regression plan
- **Proposal reviewed:** `Q-030_CorrectionProposalReceipt.md`
- **Source context:** `Dashboard/Engines/AgentResponseProtocolHandler.cs`
- **Application source modified:** No
- **Tests or jobs executed:** No
- **Implementation authorization:** Not granted
- **Unrelated work performed:** No

## Overall assessment

The proposal is technically aligned with the identified defect and addresses the principal concern from the independent review: a marker-like `[COMMAND]` opening inside a JSON string must not displace the enclosing real command when newest-opening-first selection is applied.

The shared JSON-lexical-aware span helper is an appropriate smallest correction, provided its use at both ordinary command parsing and explicit terminal append-chain parsing enforces the stated prefix, span, and trailing-shape constraints. The proposal correctly keeps append-close detection separate and unchanged.

**Recommendation: approve for separate implementation authorization and validation, subject to the clarifications below.**

## Confirmed strengths

The proposal correctly preserves or explicitly tests:

- Literal `[COMMAND]` and `[/COMMAND]` text inside JSON string values.
- Escaped quotes and escaped backslashes using stateful character-by-character handling.
- Newest-opening-first selection for real command spans.
- Existing deserialization, actionable-payload validation, sender fallback, correlation assignment, metadata, and attachment behavior.
- Existing malformed/unrecognized recovery intent.
- Q-029 append-close detection, fence isolation, path validation, and empty-content rejection.
- Explicit terminal append-chain coverage using the same boundary logic.
- Rejection of trailing prose and commands before the append close.
- No implicit chaining or unrelated command behavior.

The proposed scanner’s escape handling is sound: a backslash marks only the next character as escaped, including when that next character is another backslash. This correctly prevents an escaped quote from ending a JSON string while allowing a quote after an even number of backslashes to change string state.

## Required implementation clarifications

### 1. Terminal-chain shape must be enforced structurally

The terminal-chain replacement must not merely call the helper and accept the last emitted span. It must verify all of the following:

- The trailing text begins with optional whitespace followed by `[COMMAND]`.
- The helper emits the command span corresponding to that first opening.
- There is exactly one accepted command span in the terminal text.
- The text after the matching close is whitespace only.
- No command-like text before the append close is considered.
- No additional command block is accepted as implicit chaining.

This preserves the existing terminal-only shape represented by the current anchored regular expression.

### 2. Clarify malformed-recovery equivalence

The proposal says an incomplete candidate emits no span but retains `sawOpeningMarker = true`, then describes this as preserving existing malformed/unrecognized recovery. That is not necessarily byte-for-byte equivalent to the current implementation.

Currently, `hadAnyCommandSpan` becomes true only when an opening marker has a raw closing marker. An opening marker with no closing marker does not set `hasUnrecognizedCommandBlock`; it can therefore follow a different fallback path. Changing that condition to `sawOpeningMarker` may alter the recovery payload or nudge behavior for missing-close input.

This change may be desirable, but it must be explicitly classified as either:

- an intentional, tested correction to malformed-marker recovery, or
- behavior that must remain exactly unchanged by retaining the distinction between “opening seen” and “candidate span found.”

The regression plan should compare the existing expected behavior for missing-close, malformed JSON, and unrecognized-command cases rather than treating all of them as equivalent.

### 3. Define scanner behavior for non-JSON text inside a candidate

The helper tracks quotation marks after every opening marker, while it is inside a candidate. This is appropriate for valid JSON, but malformed content containing an unmatched quote can cause a real closing marker to be ignored. The result should remain non-actionable and must not execute, but the expected recovery path needs to be specified and tested.

The helper should remain a boundary recognizer rather than attempting full JSON validation. The implementation must nevertheless ensure that malformed input cannot produce an accepted command through an incorrectly recovered span.

### 4. Preserve source-order and newest-first semantics

The span collection must retain source order, and selection must iterate the collected real spans from last to first. A single-pass scanner must not accidentally make the first recognized block win, nor treat a marker inside a candidate string as a separate span.

## Regression-plan assessment

The regression plan is complete and covers the critical acceptance requirements. In particular, tests 9, 15–17, 19–22, and 24 directly address the risks identified in the prior review.

Before acceptance, add explicit assertions for:

1. A valid outer command containing an inner literal `[COMMAND]` followed by literal `[/COMMAND]`, where the inner text is located within one JSON string and the outer command remains selected.
2. A valid outer command containing multiple marker-like openings and closings in multiple string properties.
3. Odd and even backslash runs immediately before quotes.
4. A missing closing delimiter, distinguishing whether recovery is intentionally changed or preserved exactly.
5. A terminal append command with marker-like openings inside its payload, confirming only the first real terminal opening and its outer close are accepted.
6. A terminal append command with a second command block after the first, confirming trailing text/extra commands prevent acceptance.
7. A valid append content block containing command markers and fenced command-like text, confirming append-close behavior is unaffected.

## Scope and safety assessment

The proposal remains appropriately bounded if implementation is limited to:

- the new private span representation/helper;
- replacement of ordinary structured-command span discovery;
- replacement of only the explicit terminal-chain extraction;
- no changes to `FindStandaloneAppendCloseOutsideFence`.

It must not modify command schemas, filesystem behavior, attachment handling, dispatch scheduling, or ordinary follow-up behavior. The proposal does not authorize implementation, testing, builds, or execution.

## Disposition

The exact correction proposal and regression plan are **approved for separate implementation authorization**, with the malformed-recovery distinction and terminal-chain shape requirements treated as mandatory implementation/validation clarifications.

No application source was changed. No tests, jobs, builds, dispatches, or unrelated work were performed.
