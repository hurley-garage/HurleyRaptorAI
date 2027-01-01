# Raptor SDLC operating profile
Owner: CMH | Revision: v4.2, tightened for live Raptor use | December 31, 2026

Use this with `docs/Raptor_Lightweight_LP_Development_Process.md` (the core) only when the selected item changes C#, XAML, scripts or configuration, or when its job says so. It adds no command, permission or gate.

**Which rule wins:** runtime rails, access boundaries and action schemas; then the human's authorized scope; then workspace configuration, queue and job; then the workspace lessons; then this profile and the core. Report a conflict with the exact paths. Do not work around it.

## Roles
| Core role | LPFastFix role | Agent |
|---|---|---|
| CMH | Human/acceptance owner (RLH in older lessons) | Human |
| Coordinator | Manager | `Scotty2` |
| Builder | Specialist/implementer | `TARS2` |
| Independent reviewer and validator | Reviewer/Validator | `Spock2` |
| Consultant, only when mapped or authorized | Consultant | `Doc` |

LPFastFix uses one independent reviewer. A second takes part only if the selected item's mapping names one. Other workspaces use their own configured mapping.

## Knowledge
Reuse what the startup lesson already supplied; do not reload it.
- Action syntax and retrieval: `Lesson/Lesson_Raptor_StartupOrientation.md`
- Authority, evidence states and Pin It: `Lesson/Lesson_LivingProcess_Foundation.md`
- Artifact naming and return fields: `Lesson/Lesson_Raptor_SpecialistEvidence.md`
- Human gate, dispatch, review and acceptance: `Lesson/Lesson_LPFastFix_Workflow.md`

## Files and state
- `Brain/LPFastFix_Pipeline/queue.json` is the authority for item state. The selected item's `run_dir` holds all of its artifacts and any resume checkpoint.
- Read with complete repository-relative paths.
- `docs/` is read-only to agents. An append to a `docs/` path is saved under the agent's active directory, not in the repository's `docs/` folder.
- Agents do not edit source. The candidate is an artifact in `run_dir`: the exact diff or before/after, plus tests. CMH runs Windows validation and promotion through a reviewed script.

## Flow for one item
1. The human names one item and directs continuation. That is the scope decision. It does not cover promotion, acceptance, publication or a paid test.
2. Manager validates the mapping and dispatches Builder with the exact inputs and both SDLC documents.
3. Builder saves the candidate and self-check, waits for confirmation, then returns it to Manager.
4. Manager opens the actual artifact and dispatches it to the reviewer under the same authorization.
5. The reviewer saves one verdict on that exact version and returns it. Changes go back for a delta review.
6. Manager presents result, verdict, limits and the next human decision.
7. Queue transition and status report follow only confirmed, authorized outcomes.

Keep emitted, saved, delivered, reviewed, accepted and reconciled as separate states. Preserve holds. No automatic retry or replay.

## Live trial
Pass only if, without corrective human prompts, agents load the right knowledge, use the selected `run_dir`, acknowledge handoffs and return durable results. Report FAIL if a manual rescue was needed, even if the work finished.
