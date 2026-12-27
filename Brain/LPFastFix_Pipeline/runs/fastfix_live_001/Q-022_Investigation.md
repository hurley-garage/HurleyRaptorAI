# Q-022 Investigation — Specialist Destination Discovery and Invalid-Route Handling

- **Item:** Q-022
- **Status:** Investigation in progress
- **Investigator:** TARS2
- **Scope:** Existing specialist discovery and routing behavior, invalid destinations, silent self-routing, and preservation of intentional local execution
- **Change boundary:** No application code, routing implementation, queue item, or permanent lesson was modified by this investigation.

## Evidence reviewed

1. `Q-020_Completion.md`
2. `queue.json` supplied in the investigation request

No source-code, runtime-router, specialist-registry, or capability-metadata artifact was supplied for direct inspection. Findings below distinguish documented observations from hypotheses requiring independent validation.

## Concrete findings

### 1. The current queue does not expose specialist capabilities or destinations

`Q-020_Completion.md` explicitly records:

> “Specialist roster/capability knowledge was not discoverable from the queue alone.”

The supplied `queue.json` contains queue-item metadata such as `id`, `priority`, `status`, `source`, `target_lane`, `run_dir`, `summary`, and `next_action`. It contains no specialist roster, capability declarations, route aliases, destination validation rules, or routing endpoint metadata.

**Affected metadata/path:**

- `Brain/LPFastFix_Pipeline/runs/fastfix_live_001/queue.json`
- Q-020 accepted limitation concerning undiscoverable specialist roster/capability knowledge

**Implication:** Queue metadata alone is insufficient to safely select a specialist destination. A separate existing capability or identity metadata source should be located before proposing application changes.

### 2. An invalid or incorrect RLH destination was accepted far enough to route back to the Manager session

Q-020 documents:

> “The RLH dispatch initially routed back to the Manager session and required correction to the TARS2/Spock2 specialist path.”

It also states that the failed RLH dispatch was:

> “preserved as failed context only and not treated as specialist evidence.”

This is concrete evidence of incorrect destination handling. The observed behavior was not a clean rejection at dispatch-intake time; the request reached an unintended local/Manager destination and required correction.

**Affected evidence/path:**

- `Brain/LPFastFix_Pipeline/runs/fastfix_live_001/Q-020_Completion.md`
- Q-020 lifecycle evidence referenced by that completion receipt
- The failed RLH dispatch context, which must remain failure context rather than specialist evidence

### 3. The supplied evidence supports silent self-routing or fallback-to-local behavior, but does not yet identify its mechanism

The phrase “routed back to the Manager session” establishes the outcome. It does not establish whether the cause was:

- an unrecognized human identifier silently defaulting to the current session;
- an omitted or malformed destination being interpreted as local execution;
- an alias-resolution fallback;
- a dispatch adapter behavior; or
- an explicit local-execution rule applied incorrectly to a specialist request.

Therefore, “silent self-routing” is a confirmed investigation target and observed outcome, but the exact implementation mechanism remains unproven from the supplied artifacts.

### 4. Intentional local execution must remain distinguishable from specialist dispatch

Q-020 records successful local/manual lifecycle steps and a successful Scotty2-to-TARS2 dispatch followed by TARS2-to-Spock2 dispatch. The startup orientation establishes that Raptor executes action markers emitted by agents and that ordinary conversation does not require an action marker.

These facts imply two distinct valid modes:

- **Intentional local execution:** work explicitly performed in the current session under the applicable authorization.
- **Specialist dispatch:** work addressed to a named, authorized specialist destination.

A safe routing behavior must not convert an invalid specialist destination into local execution, while also not rejecting intentional local work merely because no specialist destination is present.

### 5. Existing routing success is evidenced, but destination discovery remains under-specified

Q-020 provides evidence for:

- successful Scotty2-to-TARS2 dispatch;
- TARS2 persistence;
- successful TARS2-to-Spock2 dispatch; and
- a failed RLH dispatch preserved as context.

This demonstrates that at least some specialist handoffs can succeed. It does not reveal the authoritative source used to discover TARS2, Spock2, or their capabilities, nor whether the successful routes were selected through metadata, pre-existing session knowledge, or manual correction.

## Preliminary routing interpretation

Based on the available evidence, the current behavior appears to have this gap:

1. Specialist destinations are not discoverable from `queue.json`.
2. At least one invalid or unintended human identifier was not rejected explicitly.
3. The request instead reached the Manager/local session.
4. The supplied artifacts do not demonstrate that the system distinguishes a rejected specialist route from intentional local execution.

This interpretation is deliberately limited. It does not claim a specific code defect or prescribe an application implementation.

## Proposed non-mutating follow-up for independent validation

1. Locate and inspect the existing specialist roster, identity metadata, capability declarations, route aliases, and dispatch adapter documentation/configuration under the workspace.
2. Trace one known-good route (Scotty2 → TARS2) and the failed RLH route using logs or preserved action-marker/dispatch evidence.
3. Determine whether the router:
   - validates destination existence before dispatch;
   - distinguishes Manager/current-session identity from specialist identities;
   - applies a local fallback for unknown destinations;
   - records rejection versus successful local execution distinctly; and
   - exposes capability metadata to the selecting agent.
4. Perform a metadata-only validation using:
   - one known valid specialist destination;
   - one invalid human identifier;
   - one explicitly intentional local-execution request.
5. Confirm that invalid specialist destinations are rejected with an explicit failure and are not counted as specialist evidence, while intentional local execution still succeeds.
6. Preserve all failed-route context and do not alter application code during validation.

## Independent-validation questions

- What is the authoritative specialist registry or capability metadata source?
- Is `RLH` a valid specialist identifier, an alias, or an invalid human identifier in the current environment?
- What exact field or action-marker content caused the RLH request to reach the Manager session?
- Is local execution selected explicitly, or is it the fallback for unresolved destinations?
- Can the router return a structured rejection without dispatching?
- Are route rejection, local execution, and specialist completion separately represented in persisted evidence?

## Conclusion

The supplied evidence confirms a discoverability gap and an incorrect RLH routing outcome that reached the Manager session instead of being explicitly rejected. It does not yet identify the underlying router mechanism or the authoritative capability source. The appropriate next step is independent, read-only inspection and metadata-only validation of existing routing behavior. No application change is proposed as part of this investigation, and intentional local execution must remain supported and explicitly distinguishable from specialist dispatch.
