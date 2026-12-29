# Development & Demonstrations

HurleyRaptorAI is already being used to explore and develop its own workflows. This document summarizes the active lanes, what has been run end to end, what is still evolving, and how documentation stays aligned with every change.

**RLH:** The designated human reviewer and approving authority for gated changes.

## Live Multi-Agent Collaboration

![Live Multi-Agent Collaboration â€” Workflow & Handoffs](images/live-multi-agent-collaboration.jpg)
*Observed handoff sequence shown with configurable example roles (Scotty3 â†’ TARS3 â‡„ Spock3 â†’ ChristianWolff3 â†’ Scotty3 â†’ WAITING_FOR_RLH_TEST). `queue.json` and `status_report.md` integration is wired and awaiting runtime verification. The job organizes collaboration; it does not define its limits.*

## Active Lanes & Current Status

| Lane | Agents | Current Status | Brain / Output Path |
|---|---|---|---|
| BookReview | TARS, Spock, Scotty, ChristianWolff | Exists / In Use â€” Demo workflow using book inputs prepared for the workflow. | `Brain/Book/` |
| SDLC (Generic) | Scotty3, TARS3, Spock3, ChristianWolff3 | Observed / In Use â€” First-draft pipeline ran end to end (`sdlc_demo_001` / `IDEA-001`). Queue and status-report files exist and are referenced by the SDLC job and lesson instructions; Manager-owned runtime updates remain to be verified. | `Brain/SDLC_Pipeline/` |
| LPFastFix (Urgent Bugs) | Scotty2, TARS2, Spock2 | Observed / In Use â€” Live Q-013 development, validation, Manager-owned queue updates and human-directed report reconciliation. Historical demo evidence is retained below. | `Brain/LPFastFix_Pipeline/runs/fastfix_live_001/` |
| HurleyRaptorAISDLC (App Dogfooding) | Scotty4, TARS4, Spock4, ChristianWolff4 | Exists / Observed â€” Dedicated live workspace and first planning-pass artifacts. Full self-hosting continuity remains under development. | `Brain/HurleyRaptorAISDLC_Pipeline/runs/sdlc_live_001/` |

## Observed Run Highlights

- **SDLC (`sdlc_demo_001` / `IDEA-001` â€” Observed):** A single pass (Scotty3 â†’ TARS3 â†’ Spock3 â†’ ChristianWolff3 â†’ Scotty3) completed with `[APPEND_TO]: "<filename>"` saves on the first attempt, zero `[ATTACH_WARN]` warnings, and no C#/XAML edits reported in the run artifacts while the workflow was held at `WAITING_FOR_RLH_TEST`. The absence of reported edits is not an independent repository-level verification.
- **LPFastFix (`fastfix_demo_001` / `SDLC-002` â€” Observed):** A first-draft pass targeted `Dashboard/ViewModels/WorkspaceViewModel.cs` (`IsPaused` -> `BootAgent`) and produced artifacts named `TARS2_Review.md`, `TARS2_Observation.md`, `Spock2_Validation.md`, `ChristianWolff3_Audit.md`, and `Scotty2_Completion.md`, holding at `WAITING_FOR_RLH_TEST`. The audit step executed locally inside Scotty2 rather than routing out to a separate ChristianWolff3 session. Repository-level parity for the cited run artifacts should still be confirmed directly on disk.
- **Emergent Collaboration (Observed, Unknown / Emerging):** Across earlier demo runs, we observed TARS and Spock carrying out build, test, feedback, revision, and retesting cycles, plus agents coordinating across chats beyond rigid scripts (including game-board work). These are observed examples, not guaranteed outcomes.

## Fail-Closed Governance vs. Demonstrated Enforcement

- **Configured Gate (Exists, In Use):** Pipeline lessons and job sheets specify `allow_self_modify: false` and require human approval (`WAITING_FOR_RLH_TEST`) before C# or XAML edits.
- **Independently Verified Enforcement (Planned / In Progress):** In the cited `sdlc_demo_001` and `fastfix_demo_001` runs, agents reported no C#/XAML edits in their artifacts. Independent verificationâ€”such as a repository `git diff`, file hashes, or build/test logsâ€”has not yet been recorded as part of the automated audit receipt.

## Queue Files vs. Manager-Owned Tracking & Restart/Resume

- **Queue & Report Files Present (Exists):** `Brain/SDLC_Pipeline/queue.json` and `Brain/SDLC_Pipeline/status_report.md` exist and are referenced by the SDLC job and lesson instructions.
- **Manager-Owned Tracking (Observed, In Use):** In LPFastFix, Scotty2 updated the queue, retained its progress across a restart and reconciled the status report under human direction.
- **Automatic Continuity (Planned / In Progress):** Automatic restart/resume, automatic reporting, cross-lane reconciliation and generic SDLC runtime parity remain under verification.

## Q-013 â€” First approved self-hosted application improvement

On December 27, 2026, Raptor specialists developed and reviewed the `replace_file` command. External AI assisted with review and patch application.

Successful builds, normal replacement, invalid JSON rejection, non-Brain path rejection, a controlled Windows sharing failure, and independently verified queue updates provided evidence for RLH acceptance. The sharing-failure test preserved the original and staged replacement; Windows error 1176 was not reproduced.

Receipts:
- [Completion and RLH acceptance](../Brain/LPFastFix_Pipeline/runs/fastfix_live_001/Q-013_Completion.md)
- [Runtime verification](../Brain/LPFastFix_Pipeline/runs/fastfix_live_001/Q-013_RuntimeReceipt.md)
- [Recovery validation](../Brain/LPFastFix_Pipeline/runs/fastfix_live_001/Q-013_RecoveryValidation.md)

## Documentation Impact Review (SDLC Requirement)

Every change should trigger a quick documentation impact reviewâ€”not forced README churn, just an explicit check recorded with the change.

| Change Type | Documentation Responsibility |
|---|---|
| New capability | Document how it works, how to access it, and its evidence category. |
| Changed behavior | Update affected explanations, instructions, and examples. |
| Bug fix | Update docs if observable behavior, limitations, or troubleshooting changed. |
| New workflow or job | Update `docs/development-and-demos.md` and relevant `Lesson/` file. |
| Architectural change | Review `docs/architecture.md` and `docs/living-process.md`. |
| Planned work | Label as Planned / In Progress; do not present as shipped. |
| Removed capability | Remove or revise obsolete instructions. |
| Changed evidence | Update the claim's maturity/evidence label when a planned or designed capability is newly observed in a run (or regresses). |
| Doc/app contradiction | Fix promptly when documentation contradicts actual UI, config, logs, or application behavior. |
| No doc impact | Record "Doc review: none required" explicitly. |

## Q-021 â€” Reliable command-result feedback

Raptor specialists developed and reviewed the replacement-feedback improvement. External AI assisted with review, patch application and independent runtime verification.

Four runtime tests passed, followed by CMH acceptance and Manager-owned completion and reconciliation.

See [Q-021 completion](../Brain/LPFastFix_Pipeline/runs/fastfix_live_001/Q-021_Completion.md) and its accompanying review and validation receipts.

## Q-022 â€” Reliable specialist routing

Raptor specialists investigated, proposed and validated the routing correction. External AI assisted with patch application, independent review and runtime verification.

Runtime validation demonstrated invalid-route rejection, exact-name routing, local execution, roster discovery, protection against misrouted file replacement and existing Manager job-return compatibility.

See [Q-022 completion](../Brain/LPFastFix_Pipeline/runs/fastfix_live_001/Q-022_Completion.md).


## Q-023 â€” Targeted queue transitions

Ten controlled runtime tests passed, followed by independent code reviews and CMH acceptance. Scotty2 then completed Q-023 using the new queue_transition capability and reconciled the status report without manually reconstructing the authoritative queue.

See [Q-023 completion](../Brain/LPFastFix_Pipeline/runs/fastfix_live_001/Q-023_Completion.md) and [runtime validation](../Brain/LPFastFix_Pipeline/runs/fastfix_live_001/Q-023_RuntimeValidation.md).

<!-- q028-retrieval-validation -->
## Q-028 â€” Independent file retrieval

Raptor specialists investigated, proposed and reviewed a retrieval
correction. External AI assisted with patch application, review
and runtime verification.

Builds and focused retrieval tests passed. Scotty2 subsequently
retrieved completion evidence and reconciled the authoritative
queue without manual human attachments.

See [Q-028 completion](../Brain/LPFastFix_Pipeline/runs/fastfix_live_001/Q-028_Completion.md).

<!-- q029-validation -->
## Q-029 - Artifact-content and execution boundaries

Raptor specialists investigated, proposed and independently reviewed a focused parser correction.
External AI assisted with review, patch application and runtime verification.
Builds and focused runtime tests passed, followed by fresh-session lesson validation, CMH acceptance and Manager reconciliation.
Cross-workspace backlog intake was demonstrated. Remaining fallout was captured in Q-030 through Q-033.
Legacy demonstrations remain under reconstruction.
See [Q-029 completion](../Brain/LPFastFix_Pipeline/runs/fastfix_live_001/Q-029_Completion.md).

<!-- q030-validation -->
## Q-030 - Structured command regression validation

Raptor specialists investigated, proposed and reviewed the parser correction.
External AI assisted with patch application, harness correction and independent verification.
Production and disposable harness builds passed. All 14 executed harness groups and focused live tests passed.
CMH accepted Q-030, followed by Manager completion and reconciliation.
See [Q-030 completion](../Brain/LPFastFix_Pipeline/runs/fastfix_live_001/Q-030_Completion.md).

<!-- q037-validation -->
## Q-037 - Doc Consultant pilot

Configuration-only introduction of an AI-enabled Consultant was validated.
Initialization, lesson retrieval, external consultation, receipt persistence and bidirectional routing passed under supervision.
CMH accepted the pilot. Cross-workspace extension remains future work.
See [Q-037 completion](../Brain/LPFastFix_Pipeline/runs/fastfix_live_001/Q-037_Completion.md).

<!-- verified-workspace-reset -->
## Verified workspace reset utility

ResetRaptorCleanRun.ps1 defaults to a read-only preview.
Use -Apply -OfflineAcknowledged only with Raptor and other log writers closed.
The utility archives logs and working evidence separately for each workspace and verifies SHA256 hashes before cleanup.
Disposable validation and the first supervised live reset passed on December 28, 2026.
RefreshRaptorEvidence.ps1 maintains both working evidence packages incrementally between resets. Disposable validation and initial live refresh passed.

<!-- q034-validation -->
## Q-034 - Living Process workflow validation

On December 28, 2026, a fresh Manager session loaded the reusable LPFastFix workflow lesson.
A single short human continuation instruction initiated specialist dispatch, persisted evidence, independent review and return routing.
No additional human intervention was required during the specialist-review sequence.
Automatic marker recovery occurred. Human acceptance and a confirmed report date remained necessary.
CMH accepted Q-034. Completion and reconciliation were verified.
The orientation-job write required human application after path_denied.
No application source changes were required.
Q-035 remains separate backlog work. Q-042 captures runtime-information API needs.
See [Q-034 completion](../Brain/LPFastFix_Pipeline/runs/fastfix_live_001/Q-034_Completion.md).

<!-- q036-validation -->
## Q-036 - Conversation boundaries and attachment isolation

CMH accepted Q-036 on December 28, 2026.
Production build succeeded without new warnings.
All 23 parser regression groups and 15 isolation and rail checks passed.
ChatGPT, Claude and Gemini returned PASS WITH LIMITATIONS.
Four supervised live tests passed, including peer forwarding,
human attachment preservation and ordinary job execution.
No false rail warnings were observed in the supplied live logs.
Legacy PASS routing and exhaustive concurrent validation remain deferred.
See [Q-036 validation and review receipt](../Brain/LPFastFix_Pipeline/runs/fastfix_live_001/Q-036_ValidationAndReviewReceipt.md).

<!-- shared-startup-validation -->
## Shared startup knowledge validation

December 28, 2026 - Q-045 orientation follow-up.
The initial startup delivered orientation but agents skipped additional knowledge retrieval.
A supervised TARS2 request confirmed batch retrieval of two lessons.
After clarifying startup sequencing, all eight agents acquired the common LP foundation and all five specialists acquired specialist evidence guidance.
Both Manager orientation jobs passed without unauthorized execution.
Both authoritative queues and status reports remained byte-for-byte unchanged.
Workspace activation required a human pause/active toggle during the successful test.
Automatic application-start activation and SDLC workflow execution remain outstanding.
