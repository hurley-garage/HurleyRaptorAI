# Q-021 Investigation Findings

## Objective

Improve reliable command-result feedback and continuation within existing authorization, using Q-020 failures as evidence. No application source mutations are authorized.

## Evidence-derived failure modes

### 1. Dispatch success was confused with execution success

The initial RLH attempt returned to the Manager session. It was later preserved as failed dispatch context, not specialist evidence. A request being emitted—or receiving a response—does not prove that the intended destination received or executed it.

The workflow must distinguish:

- Command/request emitted
- Request accepted by the dispatcher
- Intended recipient confirmed
- Work executed
- Artifact persisted
- Result independently validated

### 2. Persistence was asserted before confirmation

Q-020 repeatedly used wording such as “persistence pending confirmation,” while subsequent discussion proceeded as though artifacts and results were available.

A command result must explicitly identify whether persistence is:

- Not attempted
- Attempted
- Confirmed
- Failed
- Unknown or pending

### 3. Returned content was not a reliable result envelope

The RLH failure demonstrates that conversational output can resemble a result while lacking reliable provenance. A structured result must identify:

- Command identity
- Intended route or target
- Actual route or target
- Operation performed
- Target path or resource
- Execution status
- Persistence status
- Error or failure classification
- Whether continuation is permitted

### 4. Continuation could proceed from an unconfirmed state

Q-020 contained dependent stages: dispatch, execution, validation, acceptance, completion, and reconciliation. Without a structured result boundary, a later stage can incorrectly proceed from a command that was only emitted or acknowledged.

### 5. Authorization scope was not carried forward explicitly

Q-020 had a bounded metadata-only authorization, but the workflow still needed to distinguish:

- Actions covered by the original authorization
- Actions requiring new authorization
- Observations that require no action
- Queue changes, acceptance, or completion that remain separately gated

Continuation should reuse existing authorization only when the next action remains within its recorded scope. Authorization is not proof that the prior command succeeded.

### 6. Manual reconciliation increased ambiguity

Q-020 required separate coordination for dispatch, artifact persistence, independent validation, human acceptance, completion, and queue reconciliation. These should remain distinct gates, but their states should be explicit and composable.

### 7. Failure recovery was not first-class

The failed RLH dispatch was eventually preserved correctly, but only through later correction. A dispatch result should immediately record a terminal failure such as:

- `FAILED_WRONG_DESTINATION`
- `FAILED_RETURNED_TO_REQUESTER`
- `FAILED_MALFORMED_REQUEST`

This prevents a malformed or misrouted response from being treated as execution evidence.

## Smallest effective improvement

Adopt a mandatory structured command-result receipt for every authorized action.

The minimum receipt should correlate the command to its target and report execution, persistence, authorization scope, and continuation state:

```json
{
  "command_id": "unique-id",
  "command": "operation-name",
  "intended_target": "destination-or-resource",
  "actual_target": "confirmed-destination-or-resource",
  "status": "SUCCEEDED",
  "execution": "CONFIRMED",
  "persistence": "CONFIRMED",
  "authorization": {
    "source": "existing-authorization-id",
    "scope_check": "WITHIN_SCOPE"
  },
  "result": {
    "path": "root-relative/path",
    "summary": "what was actually performed"
  },
  "continuation": {
    "allowed": true,
    "reason": "prior operation confirmed and next step remains within scope"
  },
  "errors": []
}
```

The field names may be adapted to the existing implementation. The essential improvement is explicit state separation.

## Required status semantics

At minimum, the result contract should distinguish:

- `EMITTED` — command marker was produced
- `ACCEPTED` — dispatcher accepted the command
- `EXECUTING` — execution began
- `SUCCEEDED` — operation completed
- `PERSISTENCE_CONFIRMED` — requested artifact or resource change was verified
- `FAILED` — operation did not complete
- `REJECTED_OUT_OF_SCOPE` — authorization did not cover the operation
- `UNKNOWN` — no reliable result is available

A response must not be treated as execution evidence unless it contains a confirmed target, execution outcome, and—where relevant—persistence confirmation.

## Continuation rule

Continuation may proceed without new human authorization only when:

1. The original authorization is identified.
2. The next action remains within its scope.
3. The preceding command has a confirmed result.
4. The result is associated with the intended command and target.
5. No failure, ambiguity, or pending persistence state remains.
6. The next action is not a separately gated human decision, such as acceptance, completion, or queue transition.

If any condition fails, continuation must stop or request clarification. It must not infer success from silence, conversational output, or an unverified path claim.

## Why this is the smallest effective change

This directly addresses every observed Q-020 defect:

| Q-020 observation | Receipt-contract response |
|---|---|
| RLH request returned to Manager | Record intended versus actual target and fail routing |
| Specialist execution claims lacked proof | Require execution-confirmed receipt |
| Persistence was pending | Make persistence an explicit result state |
| Checklist readiness was confused with lifecycle completion | Separate artifact, validation, acceptance, and completion states |
| Manual handoffs were ambiguous | Carry a command ID and prior result into the next step |
| Queue changes required caution | Mark queue operations as separately gated |
| Failed dispatch required later correction | Emit an immediate terminal failure classification |

Atomic queue-item updates, capability discovery, and automated reconciliation may still be useful, but none is necessary to solve the immediate Q-021 problem.

## Proposed continuation model

```text
Authorized task
    ↓
Emit one command with command_id
    ↓
Receive structured result
    ↓
If result is unconfirmed or failed:
    stop and report; do not continue
    ↓
If result is confirmed and in scope:
    continue using same authorization
    ↓
For human-gated stages:
    pause for explicit human decision
```

For Q-020, this would have prevented progression after the RLH attempt and made the later Scotty2 → TARS2 → Spock2 chain independently traceable.

## Additional source context needed

No additional source context is required to establish the finding or proposed minimal solution. The Q-020 evidence is sufficient to justify the receipt contract.

The following context is needed before implementation or precise validation planning:

1. **Action-marker parser and dispatcher**
   - Where markers are recognized
   - How malformed commands are handled
   - Whether command identifiers already exist
   - How routing failures are surfaced

2. **Command execution and result path**
   - How completion is reported to the originating session
   - Whether execution and persistence are reported separately
   - Whether conversational text is currently being mistaken for a result

3. **Persistence confirmation mechanism**
   - How file creation, append, replacement, or dispatch persistence is verified
   - What constitutes authoritative confirmation
   - How failures and pending states are represented

4. **Authorization representation**
   - Where active authorization is stored
   - Whether scope, destination, allowed operations, and protected resources are machine-readable
   - How continuation can reference existing authorization without granting new scope

5. **Continuation and orchestration logic**
   - What currently triggers the next lifecycle step
   - Whether continuation occurs after emission or only after a response
   - How stop conditions are represented

6. **Existing receipt schemas**
   - Current command acknowledgments
   - Dispatch receipts
   - Persistence receipts
   - Validation receipts

7. **Test or harness coverage**
   - Wrong destination
   - Self-routing
   - Missing persistence
   - Malformed payloads
   - Delayed, failed, or ambiguous results
   - Successful in-scope continuation

## Validation criteria

The minimal solution is effective if:

1. A successful action reports command identity, intended target, actual target, execution success, and persistence confirmation.
2. A response routed back to the requester is marked failed, creates no execution evidence, and blocks continuation.
3. Pending persistence prevents artifact claims and dependent continuation.
4. Malformed commands produce structured rejection without success claims.
5. A confirmed in-scope result allows the next bounded action without duplicate authorization.
6. An out-of-scope continuation is rejected or paused for human authorization.
7. Successful execution does not automatically imply acceptance, completion, or queue reconciliation.
8. Every result maps unambiguously to one command and target.
9. A failed command remains failure context and cannot later be upgraded to execution evidence by a subsequent successful command.

## Recommended disposition

**Q-021 finding:** The smallest effective improvement is a structured, correlated command-result receipt with explicit execution, persistence, authorization-scope, and continuation states. This should be evaluated before broader queue or roster automation.
