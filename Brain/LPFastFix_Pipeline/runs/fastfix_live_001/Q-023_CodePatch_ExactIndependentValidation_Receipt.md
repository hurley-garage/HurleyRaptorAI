# Q-023 — Exact Code Patch Independent Validation Receipt

**Validator:** Spock2  
**Role:** AI-8 / Tester  
**Scope:** Exact review of `Q-023_CodePatch.md` against supplied source and queue artifacts  
**Implementation status:** No application, configuration, or queue changes made

## Disposition

**Reject CMH implementation approval at this stage.**

The patch is directionally safer and correctly excludes `already_applied`, journals, sidecars, databases, external-writer protection, strong idempotency, and human-authorization enforcement. However, it contains material compatibility, behavior-preservation, durability, configuration, and lock-integration gaps. It is not an exact compile-ready patch against the supplied source.

## Configuration and Scotty2 authorization

The supplied `AgentSettings.cs` contains `AgentIdentityConfig`, but it has no `QueuePath`. Adding the nullable property is syntactically plausible and JSON binding should work through the existing `AgentSettings.Agent` object, but no Scotty2 configuration file or actual Scotty2 agent metadata was supplied.

Therefore the following claims remain unverified:

- Scotty2 alone receives `QueuePath`;
- its configured value is exactly `Brain/LPFastFix_Pipeline/queue.json`;
- all other agents have null `QueuePath`;
- the configuration is persisted and loaded by the existing `FromConfigFile` path.

The patch does not runtime-enforce “Scotty2 only.” Any agent whose configuration receives a non-null `QueuePath` can use the command. That may be acceptable as configuration-based authorization, but it must not be described as identity-enforced Scotty2-only access.

The patch correctly rejects queue path input in the command payload and uses configured metadata as the authorization source. `ResolveConfiguredQueueTarget` safely delegates root-relative/reparse/regular-file checks to `ResolveReplaceTarget`, but configured-path binding and exact configuration artifacts remain blocking evidence gaps.

## Compile and API review

Likely compatible or plausible:

- `using System.Collections.Concurrent`;
- `using System.Text.Json.Nodes`;
- `ConcurrentDictionary<string, SemaphoreSlim>`;
- `JsonObject`, `JsonArray`, `JsonNode.Parse`, and `ToJsonString`;
- `IReadOnlySet<T>` and tuple `HashSet` usage on the stated modern target framework;
- `AgentIdentityConfig.QueuePath` nullable property.

Unverified because no project file/target framework or actual build was supplied:

- exact target-framework support for every API;
- nullable/analyzer behavior;
- available `System.Text.Json.Nodes` package/version;
- test-project references and framework compatibility.

### Concrete compile-risk

The `ReplacementResult` record declares:

```csharp
bool RecoveryArtifactRetained
```

but construction uses named arguments such as:

```csharp
recoveryArtifactRetained: true
```

C# named-argument matching should be verified; the differing casing is a compile-risk and should be changed to the exact declared parameter name to remove ambiguity.

### Potential API/semantic issue

The proposed controlled writer uses:

```csharp
await writer.FlushAsync();
await stream.FlushAsync();
```

The existing source uses:

```csharp
stream.Flush(flushToDisk: true);
```

`FlushAsync()` is not evidence of the same flush-to-disk durability guarantee. This is a material regression against the stated safe replacement machinery. The controlled path must retain the established synchronous `Flush(flushToDisk: true)` behavior or use an explicitly equivalent supported API.

## Strict payload and duplicate-property validation

The patch correctly:

- removes `queue_path` from the payload;
- requires item ID, expected status, and new status;
- rejects unsupported payload fields;
- rejects explicit JSON null `next_action`;
- rejects blank `next_action`;
- validates policy before reading/mutating the queue;
- has no `already_applied` branch;
- uses ordinal comparisons.

`RejectDuplicateProperties` recursively rejects duplicate object names in the payload and parsed queue document before DOM conversion. This is a good preservation boundary.

Limitation: the handler receives an already-deserialized `BackchannelCommand`. Duplicate properties in the outer command envelope may already have been collapsed by deserialization and cannot be detected by `RejectDuplicateProperties(payload)`. The patch therefore proves duplicate detection for the payload and queue document, not necessarily for the complete raw command envelope. This must be documented or tested at the raw parser boundary.

The explicit-null behavior is clear: present null is rejected as `invalid_next_action`; omission preserves the existing field.

## Queue document and DOM preservation

The proposed `JsonNode` mutation strategy should preserve unknown properties, nested values, and array order semantically while changing only target `status` and optional `next_action`. The recursive duplicate-property rejection prevents `JsonNode` from silently normalizing duplicate names in accepted queue input.

Required caveats:

- formatting and whitespace change by design;
- duplicate-property input is rejected, not preserved;
- numeric representation/semantic equivalence should be tested;
- unknown nested objects/arrays, nulls, booleans, escaped strings, and large values require test evidence;
- `JsonValue.TryGetValue<string>` behavior and null handling require target-framework build/test confirmation.

The supplied queue has unique IDs and Q-023 in `IN_PROGRESS`, but the supplied artifacts do not prove that the hard-coded status vocabulary and transition table are the approved application policy. Those values remain a policy evidence gap.

## Validation ordering and mutation

The patch improves ordering over the previous proposal:

1. payload parse;
2. policy validation;
3. configured target resolution;
4. queue lock;
5. queue read/parse/duplicate validation;
6. unique-ID and target validation;
7. current status/precondition validation;
8. permitted-field mutation;
9. output validation;
10. controlled replacement.

There is no `already_applied` handling, so a retry after successful completion returns `source_status_mismatch`, as explicitly stated.

The mutation method correctly avoids reconstructing the item array and does not intentionally alter unrelated fields. It should nevertheless explicitly validate that the root is an object before `ValidateUniqueItemIdsAndMutate`; the cast in the handler handles a non-object root, while malformed nested node kinds are classified by the validator.

## Controlled replacement and ordinary `replace_file`

The private helper separation is correct in principle: queue transition must call an internal result-returning helper and must not manufacture a public `replace_file` command.

The patch does **not** yet prove preservation of ordinary `replace_file` behavior.

### Material behavior regression

`ReplaceControlledAsync` performs duplicate-property rejection for every `.json` content passed to it. The proposal also says the existing public `replace_file` handler should call this core. Existing `replace_file` only validates JSON syntax and accepts syntactically valid duplicate-property JSON. Routing ordinary `replace_file` through the proposed core would therefore change existing behavior.

To preserve ordinary behavior, either:

- retain the old public path’s syntax-only validation and use duplicate-property validation only for queue-transition-generated content; or
- parameterize the internal core with an explicit validation mode and prove identical ordinary behavior.

The patch’s assertion that ordinary behavior remains unchanged conflicts with the shown helper behavior.

### Failure-code regression

Inside `ReplaceControlledAsync`, `AtomicReplaceExistingFile` can throw `ReplacePathException`, which derives from `IOException`. The inner `catch (IOException)` maps it to `replace_failed`, potentially losing specific existing classifications such as `not_found`. The current outer `ReplacePathException` handling is therefore not preserved for all paths.

The helper must catch `ReplacePathException` before `IOException` and preserve its code.

### Recovery semantics

The `replacementStarted` boundary generally mirrors the existing behavior, and retaining the temporary artifact after a failure following that boundary is appropriate. However:

- the structured result must define whether a retained temporary is actually present;
- failure mappings must distinguish pre-replacement failure from post-start recovery-required failure;
- public `replace_file` feedback must preserve its established wording/classifications;
- queue feedback must not duplicate helper feedback.

The proposed helper’s result contract is a useful direction, but the exact public-handler mapping is not supplied sufficiently to verify.

## Shared canonical lock coverage

The patch correctly requires a process-static lock table shared by handler instances and requires queue-transition plus queue-targeted `replace_file` to use it.

The lock must cover:

- queue transition: read through replacement;
- queue-targeted replace_file: the complete replacement operation, including cleanup boundary.

The canonical key is safe against many textual aliases and deliberately retains semaphores. On case-sensitive filesystems, uppercasing can cause unrelated case-distinct paths to share a lock, which is conservative over-serialization rather than an unsafe split. The design should state platform assumptions and use a clearly defined canonical identity.

### Critical integration flaw

The proposed `IsConfiguredQueueTarget` catches all exceptions and returns `false`. If configured queue resolution fails, an ordinary `replace_file` targeting the queue can proceed without the shared lock. That violates the claimed queue-targeted lock guarantee and can reintroduce the exact race the patch intends to prevent.

Configuration-resolution failure for a target that may be the configured queue must not silently downgrade to “ordinary file.” It needs a deterministic authorization/error result, or the configured target must be resolved once and compared under a defined policy.

### Existing cleanup feedback violates lock-release requirement

The current `replace_file` implementation calls `TryLogReplaceFeedbackAsync` from its `finally` cleanup path if temporary cleanup fails. If the replacement body is wrapped in the proposed queue lock, this feedback occurs while the lock is still held unless the refactor explicitly converts cleanup failure to deferred state.

Therefore the stated requirement “lock release before all feedback” is not achieved by the shown extraction alone. Cleanup feedback must be recorded, the lock released, and all feedback emitted afterward.

The patch does not provide the complete refactored `HandleReplaceFileCommandAsync`, so exact lock coverage, result mapping, and feedback ordering remain unverified.

## Exactly-once feedback

The queue handler reports one result after releasing the lock and catches logging/send failures, which is directionally correct.

Remaining concerns:

- public `replace_file` must not also emit helper feedback;
- cleanup failures must be deferred rather than logged inside the lock;
- helper success/failure must not trigger an additional acknowledgment;
- exceptions during lock acquisition, release, configuration, or result reporting need deterministic handling;
- “exactly once” means one attempted log and one attempted acknowledgment, not guaranteed delivery.

The supplied `AgentBackchannelQueue` catches unhandled exceptions generically, so any path escaping the queue handler will not receive the proposed precise feedback.

## Q-014 human authorization separation

The patch explicitly excludes human-authorization enforcement and correctly states that transition policy is not approval. This separation is conceptually correct.

However, the supplied source contains no Q-014 enforcement boundary for this command. The patch’s statement that Q-014 is responsible is an integration assumption, not verified evidence. CMH must identify the caller/manager gate and confirm that a technically valid `queue_transition` cannot bypass required human authorization merely by being enqueued.

## Test review and missing tests

The proposed tests cover the intended categories, but add or strengthen:

1. actual Scotty2 config deserialization and all other-agent null/default cases;
2. absence of QueuePath and invalid configured path behavior;
3. outer command-envelope duplicate properties at raw parsing level;
4. exact target-framework compile/build;
5. `ReplacementResult` named-argument compilation;
6. ordinary duplicate-property `replace_file` compatibility;
7. flush-to-disk behavior, not merely `FlushAsync` completion;
8. `ReplacePathException` classification preservation;
9. retained temporary existence and `recovery_required` mapping;
10. queue-targeted `replace_file` when configuration resolution fails;
11. cleanup-failure feedback after lock release;
12. direct concurrent handler invocation bypassing `AgentBackchannelQueue`;
13. all in-process writers, not only the two named paths;
14. semaphore release on every exception and feedback reentrancy;
15. output semantic comparison for unknown nested values, numbers, nulls, Unicode, and array order;
16. human-authorization bypass attempts separate from policy tests;
17. external writer, cross-process, restart, compare-and-swap, and strong-idempotency limitation demonstrations.

## Explicit non-guarantees retained

The patch correctly retains these non-guarantees:

- no protection against external/direct writers;
- no cross-process race protection;
- no restart protection;
- no compare-and-swap or revision check;
- no strong operation idempotency;
- no operation identity from `CorrelationId`;
- atomic replacement protects file integrity, not logical merge safety.

## Limitations and fallout

- Exact target-framework compatibility cannot be certified without the project file/build.
- Scotty2-only configuration cannot be verified without actual agent configuration artifacts.
- The patch is not self-contained: the complete `replace_file` refactor is described but not supplied.
- Ordinary `replace_file` behavior can change because the controlled helper rejects duplicate JSON properties.
- `FlushAsync` may weaken the existing durability guarantee.
- Inner exception ordering can lose `ReplacePathException` classifications.
- Swallowing configured-target resolution errors can leave queue-targeted `replace_file` outside the shared lock.
- Existing cleanup feedback can occur while the lock is held.
- Q-014 authorization integration is asserted, not evidenced.
- No application, configuration, or queue state was modified.

## Recommendation to Scotty2 / CMH

Return the patch for correction and build/test evidence. Do not approve implementation yet.

Before approval, require:

1. actual Scotty2 configuration evidence and verified `QueuePath` binding;
2. compile/build validation against the real target framework;
3. correction of the flush-to-disk regression;
4. preservation of ordinary `replace_file` duplicate-property and failure-classification behavior;
5. safe handling of configured-target resolution failures;
6. complete shared-lock integration with feedback deferred until after release;
7. exact structured recovery-result mapping;
8. expanded preservation, concurrency, raw-duplicate, and authorization tests.

**Final independent finding:** The patch is a sound bounded design concept, but the supplied exact code is not yet compile-verified or behavior-preserving enough for CMH implementation approval. 
