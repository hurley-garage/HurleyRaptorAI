# Q-023 — Safe Targeted Queue-Item Transitions

**Status:** Investigation artifact  
**Scope:** Minimal, production-ready safety approach for targeted queue-item transitions after repeated malformed full-document queue replacements  
**Constraint:** No application changes implemented  
**Approval target:** CMH  
**Independent validator:** Spock2

## Findings

- Repeated malformed full-document replacements create an unnecessarily large blast radius: one malformed serialization or incomplete write can affect unrelated queue items and queue capabilities.
- The requested objective is narrower than replacing the queue document: transition one known queue item while preserving all other queue data.
- A safe transition must identify the target by a stable item identifier, not by array position, display text, or an inferred offset.
- The current materials do not establish whether the queue already has a supported metadata, sidecar, journal, lock, version, or compare-and-swap facility. That capability must be confirmed before selecting an integration point.
- No evidence has been supplied that permits changing the queue schema, rewriting the application, or reconstructing the complete queue from partial data. Those approaches are therefore out of scope.

## Alternatives considered

### 1. Metadata-first targeted transition — preferred

Use an existing supported queue metadata/state mechanism, if present, to record a transition for exactly one stable item ID. Keep the original item payload and all unrelated queue entries untouched.

Minimum safety properties:

1. Stable target ID is required.
2. The requested source state and current queue revision/version are checked when the transition is prepared.
3. The transition is idempotent: replaying the same transition cannot duplicate or corrupt data.
4. The operation is atomic at the metadata/state-record level, or has a durable intent plus completion record.
5. The result is verifiable by reading the item ID and resulting state.
6. Unknown, missing, duplicated, or already-conflicting target IDs cause a no-op/error rather than a broad rewrite.
7. Existing queue data remains the source of truth; metadata does not replace or regenerate the queue document.

This is the smallest change surface if the queue already exposes such a mechanism.

### 2. Narrow item-level mutation through an existing queue API

If no metadata mechanism exists but a supported item-level update API does, use that API with the same stable-ID, precondition, idempotency, atomicity, and verification requirements above.

This is acceptable only if the API is already production-supported. It should not be introduced as part of this recovery action.

### 3. Full-document replacement or application-side reconstruction — rejected

Do not use another full-document replacement, whole-queue read/modify/write cycle, ad hoc parser, or partial-document reconstruction. These repeat the failure mode and risk loss of unrelated queue data and capabilities.

## Recommendation for CMH approval

Approve a **metadata-first, stable-ID, single-item transition protocol**, conditional on confirming that an existing supported metadata/state or equivalent item-level facility is available.

The protocol should:

- select one target by immutable queue-item ID;
- validate the requested precondition and current revision;
- record only the targeted state transition and its audit metadata;
- preserve the original queue payload and all non-target items;
- be atomic or durably recoverable;
- be idempotent and safely retryable;
- verify the post-transition state and report a precise failure for ambiguity or conflict.

If no supported metadata or item-level facility exists, stop and return that capability gap to CMH. Do not fall back to a full-document replacement. Any new application mechanism would require a separate approved change proposal and is outside Q-023.

## Limitations and open checks

- The queue format, persistence layer, concurrency model, stable-ID guarantees, and available metadata interfaces have not been provided here.
- Atomicity cannot be claimed until the actual persistence mechanism is identified and tested.
- Metadata-first is safe only if consumers honor the metadata/state overlay consistently; otherwise it may create divergent interpretations.
- A backup or snapshot policy, if already supported, should be confirmed before any authorized transition. Creating one is not authorized by this artifact.
- Recovery semantics for interrupted transitions require confirmation from the queue owner.
- Spock2 should independently verify that the proposal preserves all unrelated entries, capabilities, and existing read/write behavior.

## Fallout

- The malformed full-document replacement path should be treated as unsafe for targeted transitions until reviewed.
- The queue may require an operational freeze or conflict check during any future authorized transition; this is a deployment decision, not an implementation performed by Q-023.
- If no metadata or item-level primitive exists, the immediate outcome is a documented capability gap rather than a workaround.
- No queue data was changed, no application code was changed, and no job was executed for this investigation.

## Approval request

CMH approval is requested for the conditional recommendation above. Approval should cover evaluation/use of an already-supported metadata or item-level mechanism only; it should not authorize application changes or full-document queue replacement.

Q-023 investigation artifact prepared at:

`Q-023_safe_targeted_queue_transition_findings.md`

The recommendation for CMH approval is:

- Prefer an existing supported metadata/state or item-level mechanism.
- Target exactly one queue item by stable immutable ID.
- Require precondition/version checks, idempotency, atomicity or durable recovery, and post-transition verification.
- Preserve the original queue payload and all unrelated items.
- Reject ambiguous or conflicting targets without broad rewrites.
- Do not use another full-document replacement or reconstruct the queue.
- If no supported metadata or item-level facility exists, report the capability gap rather than introduce an unapproved application change.

No application changes, queue changes, or job execution were performed.
