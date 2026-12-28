# Q-030 Disposable Regression Harness Manifest

## Persistence and execution status

- Corrected harness replacement: persisted and explicitly confirmed
- Corrected manifest replacement: persisted and explicitly confirmed after this update
- Harness executed: no
- Production or unrelated files modified: no
- Review gate: Spock2 must review both persisted artifacts before execution

## Exact artifacts

- Harness: `Brain/LPFastFix_Pipeline/runs/fastfix_live_001/Q-030_DisposableRegressionHarness.cs`
- Manifest: `Brain/LPFastFix_Pipeline/runs/fastfix_live_001/Q-030_DisposableRegressionManifest.md`

## Final correction summary

- Added `TryG`, a case-insensitive structured JSON property lookup helper.
- Routed `Actionable`, the missing-close assertion, and all existing structured-result assertions through case-insensitive lookup; no direct case-sensitive `Payload` lookup remains.
- Retained valid raw odd/even escape-parity fixtures, own-line append closes, missing-close non-actionability, pre-close isolation, empty append-content coverage, explicit usings, and structured follow-up assertions.

## DLL provenance and pre-execution requirement

The exact external runtime target is the supplied repository-relative text path:

`Dashboard/bin/Debug/net10.0-windows/Dashboard.dll`

The binary's hash, build timestamp, compiler provenance, and correspondence to the reviewed source were not supplied and are not claimed. Compiled-DLL verification and source/binary correspondence remain external pre-execution requirements. The harness was not executed and did not load the DLL during preparation.

## Implemented parser-only coverage

The persisted executable C# harness covers:

1. Ordinary structured baseline and newest-first selection.
2. Closed-candidate recovery and repeated markers across properties.
3. Valid raw lexical odd/even escape parity, including an even backslash run immediately before a closing JSON quote.
4. Incomplete recovery, unmatched quote fallback, and missing-close non-actionability.
5. Malformed span recovery and unrecognized-span nudge.
6. Append pre-close isolation with trailing prose and empty append content.
7. One structured append terminal with nested property assertions.
8. Terminal incomplete, malformed, unmatched, multiple, and trailing-prose rejection.
9. Empty and unbalanced append-path variants.
10. Fenced append-close handling.

All returned command and payload properties are inspected with `TryG`/`G` case-insensitive lookup, including `Payload`, `Command`, `RouteTo`, nested payload values, and `followUpCommand`.

## Evidence boundaries

- **Parser-only:** covered by reflection and structured assertions, subject to authorized execution after external DLL verification.
- **Persistence:** not tested by this harness; it performs no file writes, replace actions, append actions, or cleanup.
- **Live Raptor dispatch:** not tested; no action marker or dispatcher is emitted.
- **Terminal follow-up execution:** not tested; parsed follow-up JSON is inspected but never sent or executed.
- **Previously confirmed live tests:** earlier replace-file and primary append persistence tests remain complementary live evidence only; they do not prove parser completeness, dispatch, or follow-up execution.

Do not execute until Spock2 reviews both persisted artifacts and compiled-DLL/source correspondence is externally verified.
