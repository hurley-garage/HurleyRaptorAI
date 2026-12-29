# HurleyRaptorAI — Current TODO and Open Decisions

**Owner / Director:** CMH  
**As of:** December 29, 2026  
**Status:** Development checkpoint preserved; final live validation and CMH acceptance outstanding.

This is a handoff task list. It does not replace or modify the authoritative LPFastFix or HurleyRaptorAISDLC queues. Do not mark queue entries complete or create new IDs without reviewing the current queue and obtaining CMH's direction.

## 0. Immediate checkpoint and protections

- [x] Application WIP committed as `1bb52f8` and pushed explicitly to public GitHub main.
- [x] 31 development evidence files committed separately as `a514e28`, retained locally only.
- [x] Verified GitHub main points to `1bb52f887dd766d54169929924485ba616abbef7`.
- [x] Verified local main is one commit ahead of origin/main, with a clean working tree.
- [x] Credential-reference screening performed on the 46 changed/current evidence files; no actual credential values appeared in the supplied results. Personal Windows user paths were found in historical evidence.
- [ ] On the next session, reverify local and remote refs, working tree, current app/runtime state, and whether the partial live logs remain available.
- [ ] Keep raw evidence private. Do not use an ordinary push of local main while `a514e28` or its descendants are unpublished. Never remove historical evidence or rewrite Git history without a reviewed, authorized preservation plan.
- [ ] Preserve unarchived live-validation logs before any reset. Do not delete or clear `RuntimeState`, pending/in-flight records, or sandboxes just to clean the repository.

## 1. Immediate priority — finish Raptor Intervention and Recovery

### Completed design and deterministic implementation

- [x] Per-agent rolling activity rail and intervention gate: default twelfth attempted machine provider turn in ten minutes is blocked.
- [x] Durable FIFO admission, including while suspended; separate pending, in-flight, completed and resolved records.
- [x] Persistent hold, exclusive inbox writer, explicit recovery, no automatic replay of interrupted work.
- [x] Human chat remains available while machine execution is held.
- [x] Hard-stop marking plus application cancellation path; interrupted work remains unresolved.
- [x] Machine send waits for a busy human chat turn; preserves human/machine attachment isolation.
- [x] Provider and acknowledgment failures hold uncertain work.
- [x] Startup identity and current-artifact delivery routed through durable inbox.
- [x] New-session recovery confirmation and visible initialization/recovery errors.
- [x] Runtime-state Git exclusion and scoped agent file-access guards.
- [x] Final deterministic regression suite: 147 unique passing checks (96 component/parser, 36 integration, 15 revised Q-036 isolation); no external AI calls in those harnesses.
- [x] Three reviewers: PASS WITH LIMITATIONS for supervised live validation, not final acceptance.

### Supervised live test checklist

| ID (handoff label, not queue ID) | Scenario | Actual status |
|---|---|---|
| L1 | Startup and knowledge retrieval for all 8 agents | PASS in supplied startup logs; 25 queue admissions/executions/handler returns, zero reported queue errors. Whether an activation toggle was required remains unconfirmed. |
| L2 | Human access while held | PASS in demonstrated TARS2 conversation. |
| L3 | Accept backchannel while held | PASS; sequence 4 admitted but not executed. |
| L4 | Durable pending state during hold | PASS; .paused, three completed startup records, one pending record observed. |
| L5 | Explicit recovery / delivery once | PASS for sequence 4; HOLD-TEST-01 returned once. |
| L6 | Automatic activity-gate intervention against actual provider calls | **NOT COMPLETED / NOT ACCEPTED.** Test instruction sequence was interrupted. Do not infer results from earlier deterministic checks. |
| L7 | Live peer handoff while destination is busy with human chat | Outstanding. |
| L8 | Human Stop during a live provider call, no replay | Outstanding. |
| L9 | Restart with held pending/in-flight work; reconciliation and explicit recovery | Outstanding. |
| L10 | Representative authorized Manager / specialist / reviewer workflow to verify normal work is not falsely interrupted | Outstanding. |
| L11 | Controlled startup failure and recovery | Outstanding; current-session startup recovery gap identified by reviewer. Prefer fake provider coverage before any failure-inducing live test. |
| L12 | CMH final acceptance | Not given. |

### Next action recommendation

- [ ] First establish actual app and TARS2 state from CMH and read-only ledger/log inspection. Confirm whether Raptor is running, whether TARS2 is held, whether any new work exists, and whether the prior clipboard batch was ever submitted. Do not assume the final state from the old chat.
- [ ] Confirm no real jobs or unrelated autonomous work are active, or choose a disposable test agent/workspace.
- [ ] Finish L6 with CMH approval. Reset the gate only by an observed explicit recovery from an idle hold, after confirming outstanding work is reconciled. Generate one bounded 13-request batch and send once to the **backchannel**, never ordinary chat. Expect 11 provider calls, the 12th blocked and unresolved, the 13th pending, and Held - Recover latched. Startup requests count toward the rolling window unless the gate has actually been reset. Capture chat/backchannel logs, button state and actual persistent records before any recovery.
- [ ] Test human-chat availability during automatic hold. Inspect and reconcile the blocked record; explicitly resolve it without auto-replay, then separately resume remaining work. Preserve evidence.
- [ ] Finish remaining L7–L11 in controlled, independent cases. Do not manufacture a real provider failure by exposing or modifying credentials without authorization.
- [ ] Record actual live results; seek CMH acceptance only after required corrections and validations are complete.

## 2. Required follow-ups identified during review and live use

### Raptor intervention

- [ ] **Current-session failed startup recovery:** reviewer found that session recovery confirmation is initialized when opening a held inbox, but a startup that fails or is interrupted within the same application session may be resolved/resumed without requiring identity/context restoration. Queued work could reach an incompletely oriented agent. Temporary supervised workaround: restart with the persisted hold, restore identity and knowledge manually while held, explicitly confirm recovery. Analyze and add targeted deterministic coverage for same-session failed-startup resume; correct before final acceptance or explicitly obtain CMH disposition.
- [ ] **Hold/Recover placement:** CMH requested locating Hold/Recover alongside the backchannel controls, not ordinary chat Send. Preserve semantics and make held status discoverable if the panel is collapsed. Minimal UI-only adjustment after review.
- [ ] Evaluate whether blocked-before-provider/waiting commands can be distinguished safely from uncertain side-effect-bearing interrupted commands. Current conservative rule preserves unresolved work and prevents automatic replay. Do not weaken continuity or reconciliation just to simplify the UI.
- [ ] Explicitly record Stop semantics: even canceling an ordinary chat turn suspends autonomous processing under the current implementation. Revisit only if CMH wants a separate cancel-chat action.
- [ ] Confirm provider error behavior when a service returns error text rather than throwing; this is a theoretical limitation, not a demonstrated regression.

### Existing startup roadblock

- [ ] Investigate active workspace initialization at application startup (previously pinned; compare with BUG-001 before creating a duplicate). Workaround demonstrated earlier: toggle workspace Paused then Active. Preserve parallel agent initialization and existing pause semantics. The intervention changes do not establish that this separate bug is fixed.

## 3. Knowledge and workflow priorities after intervention

- [x] Shared Raptor startup lesson is used as the index; common/focus knowledge can be batch retrieved.
- [x] Both workspace-specific Manager orientation jobs created or preserved and validated in prior supervised work. Manager orientation is read-only; it grants no execution authority.
- [x] Q-036 human/machine interaction boundary regression coverage maintained and extended to the reviewed candidate.
- [ ] Before the next queue assignment, reread all three priority sources together:
  - `Brain/PinnedDiscoveries.md`
  - `Brain/LPFastFix_Pipeline/queue.json`
  - `Brain/HurleyRaptorAISDLC_Pipeline/queue.json`
- [ ] Read their status reports and assess which roadblocks have been cleared or partially addressed. Identify the most beneficial next objective with CMH rather than blindly following queue order.
- [ ] Update pins, reusable lessons, status reports or queue records only after actual evidence and authorization. The previous cycle did not change the authoritative queues.

## 4. Deferred improvements — not automatic scope expansion

- [ ] Workspace-wide intervention, then application-wide red-button intervention if CMH chooses. Keep human oversight and durable admission/continuity.
- [ ] Additional rails for repeated revisions, repeated command failures, continuation and resource consumption, based on observed data rather than speculation.
- [ ] Sandbox and runtime evidence retention/archival policies: inspect, back up and trim based on safe criteria/time; never silently blow away pending/in-flight state.
- [ ] Explicit startup/resume diagnostics and multi-workspace/duplicate-agent ownership considerations.
- [ ] Broader filesystem protection as separately scoped work. Existing RuntimeState guards are not comprehensive filesystem security.
- [ ] Review legacy PASS routing and dormant response-handler dependencies before retirement.
- [ ] Improve automated test reproducibility and privacy-safe evidence generation; keep exact private originals when needed.
- [ ] Harvest relevant legacy documentation/scripts only when useful, rather than restoring obsolete architecture or cleanup scripts wholesale.

## 5. Evidence and closeout

- [ ] Determine disposition of the private evidence commit. Preserve its exact contents privately. Before public release, remove unwanted user-directory paths from public copies and review a public commit ancestry that does not include raw evidence; do not merely append a redaction commit or blindly push the existing local branch. CMH must approve any history/branch changes.
- [ ] Record final independent reviews and live validation receipts if they are not already saved in the project. The final review verdicts were supplied in the external conversation and should not be assumed to be separately committed files.
- [ ] Refresh evidence while the context remains fresh. Use `RefreshRaptorEvidence.ps1`; use the reset script's preview and offline apply only after checking app/log writers are closed and preserving required logs. Do not reset merely to tidy Git.
- [ ] Update `Brain/PinnedDiscoveries.md`, `Lesson/LPSDLClessonsLearned.md` and `docs/development-and-demos.md` with accurately demonstrated outcomes after approval; maintain `docs/architecture.md` if design changes.
- [ ] Review every staged, unstaged, untracked and intentionally ignored artifact before further commits; no blanket staging.
- [ ] Correct unsafe or unwanted path/credential disclosure before publication. Privacy-screen all evidence copies.
- [ ] Obtain CMH acceptance; final commit/push with explicit scope and verified remote/local refs.

## Final reminder

No live test is authorized by this TODO itself. The 147 deterministic checks and three review verdicts are evidence, not final acceptance. Maintain a one-action-at-a-time checkpoint and stop if the actual state cannot be verified.

## Documentation closeout correction â€” CMH-approved

This addendum supersedes conflicting stale checkpoint statements above while preserving their historical record.

- The process guide `docs/Raptor_Lightweight_LP_Development_Process.md` has already been promoted.
- Refresh/reset preflight implementation, review, promotion and live validation passed; CMH accepted the result with limitations.
- Positive capture of the modified process guide and new evidence-continuity lesson was verified byte-for-byte in both workspace ZIPs.
- Collaboration synchronization passed five disposable test groups, two live runs and independent review.
- `Sync-RaptorCollaboration.ps1` is present in the repository root.
- `.gitignore` was corrected to permit timestamped run-folder Evidence and Logs archives while retaining working ZIP exclusions.
- Archive security screening inspected 299 text items: zero security candidates, 11 accepted local-path privacy findings and ten skipped images.
- Git staging and publication remain pending; CMH controls Git.
- Hold/Recover application validation is the next development task and remains outstanding.
- Discovery 7, concerning additional G: read-only artifact roots, is closed. Raptor does not need G: access; existing configured-root security boundaries remain appropriate.
- No Git operations were performed.

Remaining limitations include the bounded live reset scope, the distinction between verified backup and tested restore, the bounded security-screening scope, preserved historical omissions and outstanding Hold/Recover application validation.

