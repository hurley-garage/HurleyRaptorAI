# Q-003 Independent Review

- **Item:** Q-003
- **Reviewer:** Spock2
- **Objective reviewed:** Define the simplest duplicate-artifact prevention design using the existing LPFastFix workflow.
- **Scope:** Independent review of the persisted specialist design only. Investigation/design review; no application-code modification, run execution, promotion, queue transition, acceptance, reconciliation, or work on another item.
- **Reviewed artifact:** `Brain/LPFastFix_Pipeline/runs/fastfix_live_001/Q-003_Design.md`
- **Outcome:** **NOT PROVEN**

## Review checks

Assessed whether the proposed deterministic artifact keys, canonical run-local paths, preflight collision checks, exclusive or serialized creation, digest comparison, idempotent append handling, and post-write verification are proportionate, internally consistent, and bounded by the available evidence.

## Confirmed observations

1. The reviewed specialist artifact identifies Q-003, the LPFastFix run directory, the design-only scope, and the required return destination.
2. The supplied queue snapshot contains Q-003 exactly once, with status `BACKLOG`, and assigns the run directory `Brain/LPFastFix_Pipeline/runs/fastfix_live_001`.
3. The applicable lessons support run-local specialist artifacts and distinguish persistence, notification, review, acceptance, transition, reconciliation, and completion.
4. The specialist correctly states that artifact-writer implementation, append implementation, locking, retry, crash-recovery, and concurrency behavior were not inspected or exercised.
5. The specialist correctly preserves its own result as `NOT PROVEN`; no independent evidence supplied here supports upgrading that result.

## Proposals that are internally sound

- A deterministic logical identity is an appropriate basis for duplicate detection.
- Run/item/type/revision components are relevant identity inputs.
- Canonical run-local paths and containment checks appropriately limit artifact placement.
- Same-key/same-digest replay versus same-key/different-digest collision is a useful distinction.
- Exclusive creation or an equivalent serialized operation is necessary to address the preflight time-of-check/time-of-use race.
- Queue replacement and queue transitions should remain outside append handling.
- Post-write verification is proportionate for detecting an immediate write or routing failure.
- Explicit preservation of failures and limitations is consistent with the workflow and evidence contracts.

## Gaps and required clarifications

### 1. “Simplest” design boundary is not fully resolved

The recommendation introduces an idempotency record in addition to a deterministic path and digest. That may be justified, but the artifact does not establish whether the existing LPFastFix workflow already has metadata storage or locking facilities. A simpler design may be possible if the canonical path is the sole identity and exclusive create plus content comparison is sufficient. Conversely, a separate idempotency record may be necessary for append records or aliases. The design should identify the minimum required state and avoid assuming a new record store.

### 2. Artifact-key canonicalization is underspecified

The key formula is useful but does not define:

- allowed character sets and escaping;
- normalization of each component;
- delimiter-collision prevention;
- treatment of absent or empty logical revisions;
- key versioning;
- whether `run_id` is the directory name, a metadata value, or both;
- whether artifact type and filename are required to agree.

Without these rules, logically different inputs could produce ambiguous keys or semantically identical inputs could produce different keys.

### 3. Revision semantics are unclear

`logical_revision` can either distinguish legitimate new versions or accidentally permit duplicates by allowing each retry to select a new revision. The design needs a rule for who assigns the revision, when it changes, and whether retries must reuse the original key. No such evidence is supplied.

### 4. Preflight cannot provide uniqueness by itself

The proposed existing-key check is only advisory unless paired with an atomic create or lock covering the check and write. The design recognizes this generally, but the sequencing and failure behavior are not specified. In particular, two writers can both pass preflight. The exclusive/serialized mechanism must define the winner, loser result, and replay behavior.

### 5. Idempotency-record consistency is unresolved

The proposal writes the artifact and then records its key, digest, producer, and timestamp. A crash between those operations can leave an artifact without a record; a record-before-write strategy has the opposite risk. The specialist notes this limitation but does not bound it with a recovery rule, reconciliation rule, or declaration that the record is advisory rather than authoritative.

### 6. Digest comparison needs a byte-level contract

The design should specify that the digest covers the exact persisted bytes, including encoding and line-ending policy. It should also define behavior for an existing truncated, malformed, or partially written artifact. A digest match proves byte equality to the hashed content, not semantic correctness or successful downstream processing.

### 7. Append idempotency is materially more complex than file creation

A deterministic record key is appropriate, but the design does not specify how keys are located, indexed, framed, or protected from partial records. “Skip an identical existing key” requires reading and parsing prior content or maintaining an index. Concurrent append serialization must cover the key check and write as one operation. The approach must also preserve append-only semantics and avoid treating a partially persisted record as a valid replay.

### 8. Post-write verification has a bounded guarantee

Path existence, containment, and digest verification can confirm an observed persisted state after the write. They do not prove durability across provider failure, crash recovery, later mutation, or downstream delivery. The design should state this explicitly rather than allowing “persistence success” to imply universal durability.

### 9. Existing workflow integration is not demonstrated

The evidence establishes procedural lessons and queue data, not implementation compatibility. No artifact writer, append helper, provider, locking primitive, retry policy, or existing idempotency mechanism was supplied. Therefore the review can assess design coherence but cannot establish that the proposal is implementable without introducing new infrastructure or conflicting with current behavior.

## Proportionality assessment

The following controls are proportionate for a duplicate-prevention design:

- deterministic identity;
- canonical run-local containment;
- atomic or serialized creation;
- same-content replay versus conflicting-content collision;
- serialized idempotent append handling;
- post-write verification;
- explicit failure and crash limitations.

The following elements may exceed the “simplest” design unless existing workflow evidence justifies them:

- a separate idempotency record for every artifact;
- a persistent key index for append records;
- generalized locking or concurrency infrastructure;
- timestamp and producer metadata as uniqueness inputs rather than audit metadata.

These should be retained only if required by the actual writer/append interfaces or by a demonstrated concurrency requirement.

## Disagreements

No direct contradiction was found between the specialist’s observations and recommendations. The principal qualification is that the recommendation is a coherent candidate design, not a demonstrated description of existing LPFastFix behavior. The phrase “canonical path” is also stronger than the evidence supports unless the workflow configuration or writer contract formally defines canonical naming.

## Limitations

- Review was based on the supplied Q-003 design, workflow/evidence lessons, and queue snapshot.
- No application implementation paths or writer contracts were supplied.
- No write, retry, append, crash, filesystem, provider, or concurrency test was authorized or executed.
- No persistence confirmation for the reviewed specialist artifact was independently generated by this review.
- No human acceptance, queue transition, reconciliation, or completion was performed or inferred.

## Fallout and follow-up

Potential fallout is an implementation that appears idempotent in sequential cases but duplicates or loses records during concurrent writes, interrupted artifact/record updates, malformed existing artifacts, or retry paths that change the logical revision.

Before implementation or validation, clarify:

1. The minimum identity state required by the existing writer.
2. Canonical key encoding and revision rules.
3. Atomicity/serialization guarantees available from the current storage provider.
4. Recovery behavior for artifact/idempotency-record divergence.
5. Append record framing, lookup, partial-record handling, and key-check/write atomicity.
6. Exact digest bytes and post-write guarantee boundary.
7. Test cases for first write, identical retry, conflicting retry, duplicate append, interrupted write, malformed/truncated content, and concurrent writers.

Any later implementation or runtime validation requires separate authorization and must remain within Q-003.

## Return

- **Exact return destination:** Manager `Scotty2`
- **Independent review status:** Review findings prepared; persistence and delivery are separate states.
- **Human acceptance:** Not performed.
- **Queue reconciliation:** Not performed.
