# Pinned Discoveries

Shared append-only Living Process discovery list.

Each entry records an observation, origin, available evidence, relevance or potential improvement, scope status, limitations, and follow-up when known. Entries are harvested by humans and collaborators later. A discovery is not a queue item, assignment, authorization, route, execution, acceptance, transition, reconciliation, or completion.
## Discovery 1

- **Observation:** The evidence-refresh utility does not currently capture shared Living Process assets.
- **Origin:** Q-045 shared-asset retrieval and evidence-refresh observation.
- **Available evidence:** Observation supplied in the current authorized instruction; no additional artifact was investigated.
- **Relevance:** Improve shared Living Process asset coverage in future evidence refreshes.
- **Scope status:** `FOLLOW_UP_RECOMMENDED`
- **Limitations:** Not investigated or runtime-validated here.
- **Follow-up:** Human and collaborators may harvest and authorize later review.

## Discovery 2

- **Observation:** Scotty4 lacks the equivalent of Scotty2's Manager orientation job. Review reusable workspace and job orientation opportunities later.
- **Origin:** Q-045 Living Process orientation observation.
- **Available evidence:** Observation supplied in the current authorized instruction; no additional artifact was investigated.
- **Relevance:** Consider reusable workspace and job orientation patterns in later authorized work.
- **Scope status:** `FOLLOW_UP_RECOMMENDED`
- **Limitations:** Not investigated or runtime-validated here.
- **Follow-up:** Human and collaborators may harvest and authorize later review.
- Observation: TARS2 and Spock2 recognized the new foundational lesson during fresh startup but used malformed file-request markers, preventing retrieval.
- Origin: Human-reported discovery.
- Available evidence: Current consultation message; no specialist artifact path supplied.
- Relevance/potential improvement: Validate file-request marker syntax during startup and add a retrieval-format check to prevent blocked lesson loading.
- Scope status: Discovery only; outside the current consultation scope.
- Limitations/uncertainty: The exact malformed markers and failure details were not provided.
- Follow-up/harvest note: Review later with the affected startup transcripts or artifacts.

## Discovery 3 — Raptor observability and intervention

Expand monitoring-only rails to observe repeated specialist revisions, command failures, excessive continuation cycles and resource consumption. Validate existing rails for false positives, including attachment-only messages. Collect evidence before introducing automated intervention or enforcement.

Progress: Per-agent activity intervention, durable command continuity and human-controlled recovery implemented. All 147 deterministic checks passed. Supervised live validation and CMH acceptance remain pending. Workspace-wide intervention, additional triggers and retention policies remain outstanding.

Origin: Q-036 investigation, December 28, 2026.

## Discovery 4 — Human and machine interaction isolation

Shared AgentView input drafts are not agent-bound. Machine-driven commands also use the human chat pending-attachment collection. Investigate draft isolation, attachment ownership, busy-agent delivery and concurrent agent switching while preserving the shared-view architecture.

Origin: Q-036 source investigation. Runtime reproduction pending.

Legacy PASS routing and dormant response handler

Origin: Q-036 post-review, December 28, 2026.

## Review legacy PASS routing and inactive response-handler code as metadata-driven workflows are replaced by knowledge-driven LP workflows. 

Confirm dependencies before modifying or retiring either mechanism. No current workflow dependency was identified in the inspected sources, lessons or jobs. Deferred outside Q-036.

## File-request protocol knowledge

- Origin: Q-036 live validation, December 28, 2026.
- Observation: Scotty2 repeatedly emitted opening and closing REQUEST_FILE
  markers instead of the supported single-line request syntax.
- Impact: Retrieval did not occur, leaving authorized work waiting.
- Learning: Agents need clear examples of supported protocol syntax,
  including the colon and quoted repository-relative path.
- Follow-up: Review startup orientation and reusable protocol lessons.
- Scope: Knowledge improvement; no application change demonstrated necessary.
- Disposition: Pinned for later harvesting.

## Active workspace initialization regression: Workspaces and agents configured Active do not consistently initialize at application startup. 

Toggling the workspace Paused and then Active initiates its agents. Agent initialization is parallel. Preserve parallel initialization and pause semantics when investigating. Compare against existing BUG-001 before creating another queue item. Origin: December 28, 2026, shared startup orientation validation. Activation workaround demonstrated by CMH; root cause not yet established.
