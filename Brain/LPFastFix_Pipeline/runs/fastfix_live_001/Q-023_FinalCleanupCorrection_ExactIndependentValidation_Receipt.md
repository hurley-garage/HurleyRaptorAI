# Q-023 — Final Cleanup-Diagnostic Correction Validation Receipt

**Validator:** Spock2  
**Role:** AI-8 / Tester  
**Scope:** Exact review of `Q-023_CodePatch_Final.md` against the corrected proposal and supplied source  
**Implementation status:** No application, configuration, or queue changes made

## Final disposition

**Do not approve CMH implementation yet.**

The focused correction is directionally correct and preserves the intended architecture, synchronous write path, primary failure classification, recovery boundary, ordinary syntax-only JSON validation, and post-lock diagnostic intent. However, it is not a complete compile-ready patch because changing `ReplacementResult` from three fields to four requires updating every existing constructor call and every caller. The final artifact does not provide or enumerate all corrected call sites, and the base corrected proposal still contains three-argument constructors.

This is a concrete compile/blocking gap, not merely a test limitation.

## Replacement-result signature and call sites

The final record changes:

```csharp
ReplacementResult(
    bool Succeeded,
    string Code,
    bool RecoveryArtifactRetained,
    bool CleanupFailure)
```

The shown final `ReplaceExistingFileCore` returns four fields correctly.

However, the preceding `Q-023_CodePatch_Corrected.md` contains multiple three-argument constructions, including ordinary-handler paths such as:

```csharp
new ReplacementResult(false, "invalid_payload", false)
```

and the corrected ordinary `replace_file` handler still declares/uses the earlier three-field result shape.

The final artifact says the base remains unchanged except for the focused correction, but it does not supply complete updated ordinary-handler call sites with the fourth argument or demonstrate a complete replacement of the base code. Unless every construction becomes, for example:

```csharp
new ReplacementResult(false, "invalid_payload", false, false)
```

the proposed code will not compile.

Required before approval:

- update every `ReplacementResult` constructor;
- update every result variable/caller;
- capture `CleanupFailure` in both handlers;
- verify no duplicate old record/method remains;
- build the complete combined patch.

## Compile and API compatibility

The shown final core uses APIs already present in the supplied source:

- `JsonDocument.Parse`;
- synchronous `StreamWriter.Write`;
- `StreamWriter.Flush`;
- `FileStream.Flush(flushToDisk: true)`;
- existing replacement/path helper methods;
- record construction with named parameters matching the four declared properties.

No new invalid API is evident in the final core itself.

Compile compatibility remains unverified because the actual project file/target framework and the complete merged handler are not supplied. The final artifact is a focused fragment layered over another proposal, not a compilable unified diff.

The final `ReplacementResult` named arguments use exact property names:

```csharp
Succeeded:
Code:
RecoveryArtifactRetained:
CleanupFailure:
```

That portion is consistent.

## Synchronous writes and durability

The final core correctly retains:

```csharp
writer.Write(content);
writer.Flush();
stream.Flush(flushToDisk: true);
```

This matches the supplied original `replace_file` implementation and avoids the prior `FlushAsync` regression.

The helper retains exclusive temporary creation, temporary validation, atomic replacement, and existing backup cleanup behavior.

## Exception classifications and recovery

The final correction changes the broad outer `IOException` mapping to:

```csharp
failureCode = "replace_failed";
recoveryArtifactRetained = replacementStarted;
```

This correctly rejects the earlier `replace_started_io_failure` deviation.

The inner replacement catches `ReplacePathException` before broader `IOException`, preserving specific codes such as `not_found`. Once `replacementStarted` is true, expected replacement failures report retained recovery state. Before replacement begins, temporary cleanup is attempted and failure is captured in `CleanupFailure`.

The final core’s recovery behavior is therefore directionally consistent with the supplied original, subject to merged-call-site verification.

One required test remains: confirm the temporary path is actually retained for every post-start failure and removed/diagnosed for every pre-start cleanup failure.

## Ordinary `replace_file` behavior

The `validateJsonSyntax` switch correctly preserves syntax-only JSON validation for ordinary `replace_file` and allows queue-transition-generated JSON to enter after prior validation.

The original success wording is explicitly retained:

> “Continue only with your next action under the existing authorization; this acknowledgment grants no new authorization.”

The original failure wording and no-automatic-retry path are also intended to remain.

However, exact preservation cannot be confirmed because:

- the supplied actual handler is still the old implementation;
- the final artifact does not show the complete four-field ordinary handler;
- the old handler’s cleanup diagnostic must be removed from its `finally` block and replaced with deferred result handling;
- all result mappings and feedback branches must be compiled and tested together.

## Cleanup failure as data

The final core correctly captures cleanup failure without logging inside the helper:

```csharp
cleanupFailure = true;
```

and returns it as `ReplacementResult.CleanupFailure`.

This preserves the primary replacement result: cleanup failure before replacement does not change `Succeeded` or `Code`.

The intended caller sequence is correct:

1. replacement helper returns result;
2. caller stores cleanup flag;
3. caller releases per-path lock;
4. caller emits `temp_cleanup_failed`;
5. caller emits ordinary/queue primary feedback.

The final artifact does not provide the complete ordinary handler update needed to prove this sequence. The queue fragment gives the intended variable assignment, but the ordinary handler’s full integration is only described.

## Exactly-once diagnostic and feedback

The design intends one additional `temp_cleanup_failed` diagnostic per helper result with `CleanupFailure == true`, followed by the existing primary success/failure feedback.

That is acceptable as two distinct feedback records:

- cleanup diagnostic;
- primary operation result.

It must not be described as “only one total feedback message.” Exactly-once here means one diagnostic attempt plus one primary result attempt for a single operation, with no duplicate caller/helper emission.

The helper emits no feedback and no retry, which is correct.

Diagnostic failure cannot alter persistence because `TryLogReplaceFeedbackAsync` catches logging/UI failures and the primary result is already captured. The existing fallback log behavior may create a secondary diagnostic record when logging fails; this is an existing best-effort mechanism and should be documented.

Required test:

- force cleanup deletion failure;
- assert one `temp_cleanup_failed` attempt after lock release;
- assert primary success/failure classification is unchanged;
- force diagnostic logging failure;
- assert no retry and no result mutation;
- assert no helper-generated duplicate.

## Lock release

The intended placement after the lock-release `finally` is correct for both handlers.

The final artifact requires:

- cleanup diagnostic after `replacementLock.Release()`;
- primary feedback after the diagnostic;
- no logging/acknowledgment from the core.

This preserves the prior per-process lock architecture and introduces no external synchronization claim.

The complete merged ordinary handler must be checked for any remaining cleanup logging in its `finally`; leaving the old `TryLogReplaceFeedbackAsync(...temp_cleanup_failed...)` there would duplicate the new post-lock diagnostic and could log while the lock is held.

## Prior blockers remaining

1. **Incomplete four-field call-site update:** concrete compile blocker.
2. **No actual merged build:** .NET 10 compatibility remains unproven.
3. **Scotty2 configuration remains absent in supplied state:** `AgentSettings.cs` has no `QueuePath`, and supplied `Scotty2.json` has no `QueuePath`. This proposal does not itself authorize configuration mutation.
4. **Q-014 enforcement is still outside the patch and not evidenced by supplied source.**
5. **Authoritative transition-policy confirmation remains absent.**
6. **Complete lock coverage and direct-handler concurrency remain untested.**
7. **Raw outer-command duplicate-property behavior remains outside handler-level validation.**
8. **Semantic unknown-property/nested-value/array-order preservation remains test-required rather than proven.**

## No new claims or architecture

The final correction does not introduce:

- a journal;
- sidecar;
- database;
- second source of truth;
- automatic retry;
- `already_applied`;
- operation ID;
- human-authorization mechanism;
- external-writer protection;
- cross-process protection;
- restart protection;
- compare-and-swap;
- strong idempotency.

The intended per-process canonical-path lock remains the only concurrency mechanism.

## Explicit non-guarantees retained

The proposal correctly retains no guarantee against:

- external/direct filesystem writers;
- cross-process races;
- process restart races;
- compare-and-swap/revision conflicts;
- ambiguous post-replacement acknowledgment;
- strong retry idempotency.

## Test gaps

Before approval, tests must include:

- all four-field `ReplacementResult` construction paths;
- actual merged .NET 10 compilation;
- ordinary and queue handler cleanup-failure paths;
- no old in-lock cleanup diagnostic remaining;
- one diagnostic per cleanup failure;
- primary result unchanged after diagnostic failure;
- recovery temporary retention/removal;
- existing ordinary success/failure wording;
- synchronous `Flush()` and `Flush(flushToDisk:true)` behavior;
- queue transition versus every `replace_file` operation using one lock;
- feedback after release under success/failure/cleanup failure;
- Q-014 authorization boundary;
- prior preservation, duplicate-property, transition, and non-guarantee tests.

## Recommendation to Scotty2 / CMH

**Return the final focused correction for completion before approval.**

Required correction:

1. update every `ReplacementResult` constructor and caller to the four-field signature;
2. provide the complete merged ordinary and queue handlers, not only fragments;
3. remove all old in-lock cleanup diagnostics;
4. compile and test the merged .NET 10 implementation;
5. verify Scotty2 configuration separately without applying it during this review;
6. retain all explicit non-guarantees and Q-014 separation.

**Final finding:** The cleanup-diagnostic design is sound in isolation, but the submitted final artifact is not yet an exact compile-ready patch because its changed result signature is not propagated through all base call sites. 
