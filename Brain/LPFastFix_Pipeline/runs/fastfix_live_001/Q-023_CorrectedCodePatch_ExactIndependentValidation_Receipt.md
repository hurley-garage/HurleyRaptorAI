# Q-023 — Corrected Code Patch Exact Independent Validation Receipt

**Validator:** Spock2  
**Role:** AI-8 / Tester  
**Scope:** Exact review of `Q-023_CodePatch_Corrected.md` against supplied source, queue, and Scotty2 configuration  
**Implementation status:** No application, configuration, or queue changes made

## Disposition

**Do not approve implementation yet.**

The corrected proposal resolves several prior defects: it restores synchronous `Flush(flushToDisk: true)`, removes `already_applied`, rejects explicit JSON-null `next_action`, separates queue-transition validation from ordinary JSON syntax validation, introduces structured replacement results, and places proposed feedback after lock release.

However, the supplied actual source is still unmodified, the proposed Scotty2 configuration is not present, and one material existing-behavior claim remains false: the corrected replacement core suppresses the existing ordinary `replace_file` cleanup-failure feedback. Additional configuration, build, and integration evidence is required before CMH approval.

## Configuration and Scotty2-only binding

The supplied `AgentSettings.cs` does not currently contain `QueuePath`. Adding a nullable `string? QueuePath` to `AgentIdentityConfig` is compatible with the visible model and should bind the exact JSON property through normal `System.Text.Json` deserialization.

The supplied `Scotty2.json` does **not** currently contain `QueuePath`. Its current `Agent` object has `Name`, `Designation`, `Focus`, `CurrentArtifact`, and `ActiveDirectory`, but no queue authorization.

Therefore:

- the proposal’s claimed Scotty2 binding is not yet persisted evidence;
- the exact file path `Dashboard/AgentConfigs/Scotty2.json` is asserted by the proposal but is not established by the supplied file label;
- no other supplied agent configuration was provided, so “Scotty2 only” cannot be independently verified;
- runtime authorization is configuration-based, not identity-based: any agent whose configuration receives a non-null `QueuePath` can use the command.

The proposed path `Brain/LPFastFix_Pipeline/queue.json` is consistent with the supplied authoritative queue location stated in the proposal and with the queue artifact’s lane/content, but it is not present in current Scotty2 configuration.

## .NET 10 and compile review

The proposed additions are generally compatible with a modern .NET 10 project:

- `System.Collections.Concurrent`;
- `System.Text.Json.Nodes`;
- `ConcurrentDictionary<string, SemaphoreSlim>`;
- `JsonObject`, `JsonArray`, `JsonNode.Parse`, and `ToJsonString`;
- `IReadOnlySet<T>`;
- tuple-valued `HashSet`;
- nullable `QueuePath`.

The supplied project file/target framework and actual `FromConfigFile` implementation were not supplied, so a real .NET 10 build cannot be independently confirmed.

No obvious remaining named-argument casing defect is present in the corrected proposal; `ReplacementResult` construction is predominantly positional and the named `validateJsonSyntax` argument matches the method parameter.

The proposed `using` additions are required in the actual handler. The supplied actual handler does not contain them because the proposal has not been applied.

## Queue-path authorization

The proposal correctly removes `queue_path` from the command payload and uses only:

```csharp
_agentEngine.Settings.Agent?.QueuePath
```

`ResolveConfiguredQueueTarget` delegates root-relative `Brain/` path, traversal, regular-file, root, and reparse-point checks to the existing `ResolveReplaceTarget`, then requires `.json`.

This rejects arbitrary caller-selected JSON paths, assuming the configuration itself is trusted and the configured value is the only source.

Limitations:

- it authorizes whichever path is configured, not specifically a lane or queue schema;
- it does not independently prove that the configured file is the LPFastFix queue;
- it does not enforce Scotty2 by agent identity;
- configuration mutation and persistence are outside the supplied patch and require separate approval.

## Strict validation order and transition behavior

The corrected queue flow is sound in ordering:

1. parse payload;
2. reject duplicate payload properties and unsupported fields;
3. reject explicit JSON null/blank/wrong-type `next_action`;
4. validate status vocabulary and permitted transition;
5. resolve configured queue;
6. acquire the canonical path lock;
7. read and validate the queue;
8. enforce unique IDs and exact target;
9. enforce exact ordinal expected status;
10. mutate only permitted fields;
11. serialize and validate output;
12. replace;
13. release lock;
14. report feedback.

There is no `already_applied` path. A retry after successful transition is expected to return `source_status_mismatch`.

The supplied queue contains Q-023 with `IN_PROGRESS`, and its visible statuses match the proposed vocabulary. The supplied artifacts do not establish that the hard-coded transition allowlist is the application’s authoritative policy. `IN_PROGRESS` → `COMPLETED` remains policy requiring confirmation.

## Null, duplicate-property, and DOM behavior

The corrected parser explicitly rejects present JSON null for `next_action`; omission preserves the existing field. This is clear and testable.

The recursive duplicate-property validator rejects duplicate object names in the payload and parsed queue document before DOM mutation. Accepted documents are converted to `JsonNode` and mutated in place, which should preserve unknown properties, nested values, and array order semantically.

Required qualifications:

- duplicate properties in the already-deserialized outer `BackchannelCommand` envelope may not be detectable at this handler boundary;
- formatting and whitespace are intentionally not preserved;
- duplicate-property input is rejected rather than normalized;
- numeric representation, Unicode escaping, nested arrays/objects, nulls, and unusual values require tests;
- actual .NET 10 behavior of `JsonValue.TryGetValue<string>` and DOM ordering should be build-tested.

## Ordinary `replace_file` behavior

The corrected proposal correctly passes `validateJsonSyntax: true` for ordinary `replace_file` and `false` for already-parsed queue output. This avoids the previous duplicate-property validation regression and retains syntax-only JSON acceptance in the normal path.

The proposed ordinary handler also acquires the same per-path lock for every replacement target, which is a deliberate concurrency behavior change but should not alter ordinary file content semantics.

### Remaining behavior discrepancy

The existing source logs cleanup failure from `HandleReplaceFileCommandAsync`’s `finally` block by calling `TryLogReplaceFeedbackAsync` when deletion of an unused temporary file fails.

The proposed `ReplaceExistingFileCore` suppresses cleanup exceptions silently:

```csharp
catch
{
}
```

Therefore ordinary `replace_file` no longer retains the existing cleanup-failure feedback behavior. This contradicts the proposal’s claim that ordinary feedback and behavior remain unchanged.

To satisfy both requirements, the core must return or carry a cleanup-failure classification/flag, and the public ordinary handler must emit the existing cleanup feedback after releasing the lock. Queue feedback must likewise remain exactly once and outside the lock.

## Synchronous replacement, classifications, and recovery

The corrected core restores:

```csharp
writer.Write(content);
writer.Flush();
stream.Flush(flushToDisk: true);
```

This matches the supplied existing source’s write/durability sequence.

The corrected inner catch order preserves `ReplacePathException` codes before broader `IOException`, including `not_found` and other path classifications. The replacement-started boundary generally preserves the existing recovery behavior: after replacement begins, the temporary file is retained on failure; before it begins, cleanup is attempted.

Remaining evidence requirements:

- verify that the refactored public handler maps every result code exactly as the current handler;
- verify retained temporary existence in each post-start failure case;
- verify backup cleanup failure does not change a successful replacement result;
- verify cleanup-failure feedback is restored without occurring under the lock;
- verify no helper-generated logging or acknowledgment duplicates caller feedback.

## Shared canonical lock

The proposal uses one static process-wide dictionary and applies it to:

- every ordinary `replace_file` target;
- every queue-transition target.

The queue-transition critical section covers read through replacement, including output validation and synchronous flush. The ordinary replacement operation is also inside the lock. Both handlers release before normal logging and acknowledgments.

The lock is process-local. It does not cover:

- direct file writes;
- append-based writes;
- other processes;
- restarts;
- external tools;
- code paths not routed through these handlers.

`CanonicalReplacementLockKey` uppercases the normalized full path. On case-sensitive filesystems this may conservatively serialize distinct case-sensitive paths rather than split one path, but the behavior should be documented. Reparse-point rejection reduces path-alias concerns, but no full filesystem identity guarantee is established.

The lock dictionary retains semaphores for process lifetime, avoiding remove/recreate races but potentially retaining entries indefinitely.

## Feedback and lock release

Queue-transition feedback is explicitly after the `finally` release and the helper emits no feedback. The ordinary handler also reports after release in the proposed replacement.

The remaining cleanup-feedback issue is material: the corrected core currently suppresses cleanup failure rather than deferring the existing ordinary feedback. It must be corrected before the “all feedback after release” and “ordinary behavior unchanged” claims can both be accepted.

“Exactly once” should mean one feedback sequence is attempted per completed handler result. Delivery is not guaranteed because UI/log/send operations can fail. Existing fallback logging can create diagnostic records in addition to the primary attempted log; this should be documented rather than presented as guaranteed exactly-once delivery.

## Human authorization / Q-014

The proposal correctly keeps transition policy separate from human authorization and explicitly leaves Q-014 responsible.

The supplied source does not show a Q-014 enforcement hook for `queue_transition`. The patch therefore does not prove that a technically valid transition cannot be enqueued directly without the required human gate. CMH must identify and validate the manager/caller enforcement boundary separately.

A permitted status edge is not evidence of human approval.

## Test gaps

Add or require:

1. actual .NET 10 build against the project file;
2. actual Scotty2 config deserialization with QueuePath;
3. proof no other agent config receives QueuePath;
4. exact path and file-location verification;
5. ordinary cleanup-failure feedback preservation;
6. ordinary replace_file result/classification equivalence;
7. queue-transition and replace_file direct concurrent invocation;
8. append/direct writer limitation tests;
9. duplicate outer command-envelope behavior;
10. nested unknown values, numbers, nulls, Unicode, and array-order preservation;
11. retained temporary and recovery result assertions;
12. all lock-release paths, including exceptions;
13. feedback reentrancy and failure tests;
14. transition-policy confirmation against authoritative application policy;
15. Q-014 authorization bypass tests;
16. external/direct-writer, cross-process, restart, compare-and-swap, and strong-idempotency limitation tests.

## Explicit non-guarantees retained

The corrected proposal correctly does not claim protection against:

- external/direct writers;
- cross-process races;
- process restart races;
- compare-and-swap or revision conflicts;
- strong operation idempotency.

There is no operation ID, journal, sidecar, database, or second source of truth. A retry after a successful transition normally fails the old expected-status precondition.

## Limitations and fallout

- The supplied actual handler remains the old implementation; the corrected code is not persisted or compiled.
- Scotty2 QueuePath is not currently present in the supplied configuration.
- The exact configuration file path and loading behavior require verification.
- Ordinary cleanup-failure feedback is lost by the proposed core unless explicitly restored.
- Adding a process-local lock to every `replace_file` changes timing/serialization behavior for ordinary files, though it is intended to preserve content behavior.
- Hard-coded status vocabulary/transition policy remains unverified application policy.
- Q-014 authorization enforcement is not evidenced.
- No application, configuration, or queue state was modified.

## Recommendation to Scotty2 / CMH

**Return the corrected patch for one more correction pass; do not approve implementation yet.**

Required correction before approval:

1. restore ordinary `replace_file` cleanup-failure feedback while keeping it outside the lock;
2. provide actual .NET 10 build/test evidence;
3. provide the actual Scotty2 configuration binding evidence and confirm no other agent is configured;
4. verify complete result/classification/recovery equivalence;
5. validate the authoritative transition policy and Q-014 caller boundary;
6. run the expanded preservation, lock, feedback, and limitation tests.

**Final finding:** The corrected proposal is substantially improved and conceptually bounded, but it still contains a concrete ordinary-behavior regression and lacks required configuration/build/integration evidence. 
