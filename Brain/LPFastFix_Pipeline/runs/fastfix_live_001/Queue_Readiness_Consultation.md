# LPFastFix queue readiness — approved sequencing

**Purpose:** Record the human-approved sequencing for the next workday. The approval covers the recommendation, not task selection or execution. This note is a planning handoff for the Manager, not a queue update.

**Basis:** `Brain/PinnedDiscoveries.md`, the supplied snapshot of `Brain/LPFastFix_Pipeline/queue.json`, and the human’s approval of Doc’s recommendation.

## Recommended sequence

| Order | Item | Readiness and next decision |
|---|---|---|
| 1 | **BUG-001 — P1** | **Preserve the integration-review hold before the baseline LPFastFix pass**, despite the `READY_FOR_STAGE_1` status. Clarify whether **Paused** should prevent initialization, work execution, or both. Keep both startup observations under BUG-001: the earlier Paused-to-Active workaround and the later apparent initialization after clearing Spock2 and switching to Paused, with two accidental startup initiations also reported. No cause is established. No duplicate defect. |
| 2 | **Q-046 — P1** | Leave in `BACKLOG`. For a future authorized review, check whether an agent can discover and retrieve relevant project knowledge after a clean startup without corrective prompts or manually supplied paths. The file-request and source-map pins are useful inputs. Prior artifact persistence does not establish clean-start success or routed delivery. |
| 3 | **Q-027 — P2** | Leave in `BACKLOG` at P2; recommend reviewing it before Q-026. Use Q-046’s confirmed persistence but **NOT PROVEN** TARS2-to-Scotty2 delivery to define evidence that distinguishes a delivered acknowledgment from a skipped or failed notification. Do not infer delivery or retry the handoff. |
| Independent track | **Q-047 — P1** | Leave in `BACKLOG`. If separately selected and authorized, assess sender attribution in chat, backchannel views, and receiving-model input. Keep sender identity separate from route delivery and per-response model or reasoning-effort attribution. |
| Gated follow-on | **Q-026 — P1** | Leave in `BACKLOG`. Do not begin repeated lifecycle validation until relevant Q-020 fallout is resolved. Compare the persisted-hold and unfinished-work restart observations against the accepted Q-002 and Q-035 scope before proposing any reopening. Reduce unplanned corrective intervention without removing explicit human authorization or acceptance gates. |

## Outstanding discovery candidates

- **Evidence continuity across resets (Discovery 6):** Prioritize a separately scoped review of evidence coverage before archive and cutoff. Keep this distinct from shared-asset coverage in evidence refresh (Discovery 1); broadening collection does not prove a reset archive is complete.
- **Credential-screening reliability (Discovery 5):** Prioritize SEC-01 and SEC-06: protected-value classification and synthetic-fixture validation of scanner modes. The pinned screening results do not establish comprehensive credential coverage.
- **Intervention and recovery acceptance (Discovery 3):** Check the latest supervised live-validation and human-acceptance receipts before deciding whether work remains. Q-036 completion is not proof of acceptance for the broader intervention and recovery work.
- **Q-048 intake:** Not present in the supplied queue snapshot. Preserve the rejected-intake observation for a separately authorized review; do not treat Q-048 as queued or retry intake.
- **Deferred:** Keep Discovery 7 closed. Leave website work, provider expansion, and process experiments behind the reliability work above. Per-response model and reasoning-effort attribution remains a separate discovery, not an extension of Q-047.

**Next human decision:** Review the current queue and holds with the Manager before selecting any work. This handoff does not change queue entries, release holds, initiate or dispatch tasks, retry commands, or establish delivery, acceptance, reconciliation, or completion.
