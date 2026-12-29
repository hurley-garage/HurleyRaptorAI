# HurleyRaptorAI — Lightweight Living Process Development

**Owner and Director:** Charlie Hurley (CMH)  
**Recorded:** December 29, 2026  
**Revision:** v2 — evidence-refresh/reset process learning, candidate for CMH review.  
**Purpose:** A portable operating guide for working with any capable LLM on Raptor when the fully orchestrated Raptor SDLC is not the most efficient or reliable way to accomplish the work.

This document captures the process CMH and his AI collaborators developed while working on Raptor itself. It also records the intervention/recovery implementation as a practical example, including its outstanding issues and the interruption in the external assistant's continuity. It is a reusable CMH project artifact, not a platform-specific operating requirement.

## 1. Why this process exists

Living Process (LP) is the human-directed adaptive process. Raptor is one implementation and tool within LP; it is not LP itself.

Raptor has two development workspaces of interest:

- **LPFastFix:** small fixes, investigations, evidence gathering, and regression validation.
- **HurleyRaptorAISDLC:** more complete application-development workflow, with workspace-specific Manager, specialist, validator and auditor responsibilities.

The full SDLC can be valuable, but a developing orchestration system must not become a prerequisite for repairing itself. If the infrastructure obstructs progress, repeatedly consumes resources, or lacks a necessary intervention capability, the human may deliberately bypass part of it.

The lightweight path is not abandonment of LP. It is another execution path within LP, using the same principles of human authority, documented knowledge, independent scrutiny, deterministic evidence, controlled live validation, and learning.

**Primary rule: Choose the least expensive reliable process that achieves the objective. Do not make the process itself the objective.**

**Current collaboration contract:** maintain the evolving process in this document, not in an LLM's memory. The current dated handoff and TODO establish the next decision. Read them and the relevant current source before offering implementation. Historical examples and commit states below are not current instructions.

**Current scope:** review, correct and test reset preflight, then finish combined live reset/refresh validation. Do not reconstruct historical missing evidence. Hold/intervention application live acceptance remains pending.

## 2. Roles and authority

| Role | Responsibility |
|---|---|
| CMH / human Director | Select the objective, approve scope and decisions, supervise execution, authorize publication and give final acceptance. |
| Driving external LLM | Maintain context, investigate, design, prepare small scripts, review results, propose the next action and document evidence. |
| Independent LLM reviewers | Examine the actual implementation and receipts independently; identify genuine blockers, limitations and regressions. |
| Raptor agents | Contribute targeted investigations, consultation, workflow reasoning or supervised demonstrations when useful. |
| Application and deterministic test harnesses | Provide observable behavior; they do not grant themselves authorization or declare human acceptance. |

In the example, ChatGPT drove the implementation with CMH executing the PowerShell. Claude and Gemini independently reviewed the code and receipts. Raptor contributed a targeted architectural investigation. CMH remained the Director.

These are roles, not fixed vendors. Substitute other LLMs as appropriate. Never claim that an external reviewer ran code if they only inspected source and receipts.

## 3. The lightweight workflow

### A. Orient and establish priorities

1. Read the applicable LP lessons and current repository state.
2. Review the pinned discoveries, LPFastFix queue and HurleyRaptorAISDLC queue together. Compare actual roadblocks and dependencies; do not automatically pick the first queue entry.
3. Determine what would most improve progress or prevent resource waste.
4. Agree with the human on the selected objective and scope. Record whether it fully resolves, partially advances, or merely investigates each related discovery or queue item.
5. Avoid inventing queue identifiers or changing authoritative queue/status records without authorization.

Useful orientation sources include:

- `Brain/PinnedDiscoveries.md`
- `Brain/LPFastFix_Pipeline/queue.json`
- `Brain/HurleyRaptorAISDLC_Pipeline/queue.json`
- The corresponding `status_report.md` files.
- `Lesson/Lesson_LivingProcess_Foundation.md`
- `Lesson/LPSDLClessonsLearned.md`
- `Lesson/Lesson_Raptor_StartupOrientation.md`
- `Lesson/Lesson_Raptor_SpecialistEvidence.md`

The startup orientation is a shared knowledge index. Common and focus-specific knowledge are retrieved based on role. Workspace/job-specific Manager orientation is a separate, read-only action. Receiving knowledge is not permission to execute a job.

### B. Establish a known baseline

Inspect the actual local repository before preparing changes:

```powershell
git branch -vv
git log -3 --oneline
git status -sb --untracked-files=all
git --no-pager diff HEAD --stat
git --no-pager diff HEAD --name-status
```

Inspect the relevant source files and existing contracts. Prefer the current implementation over assumptions based on old documentation. Historical copies are references, not authoritative current source.

Agree on an implementation boundary: which files may change, what must remain unchanged, and what is deferred. For example, the intervention project initially focused on new rail code, then expanded with CMH's agreement to the minimal necessary durable inbox, queue adapter, view-model, and UI integration.

### C. Investigate with Raptor selectively

Use Raptor when it adds useful independent thinking or exercises existing capability:

- Orient the relevant Manager and specialists using the established jobs.
- Give a bounded investigation, not an open-ended implementation assignment.
- Ask for a recommendation, tradeoffs, evidence, risks and a small proposed change.
- Preserve the actual result and relevant logs.
- Compare the recommendations against the human/external-LLM design.
- Adopt improvements that earn their place. Do not invite an unnecessary rewrite simply because an LLM can generate one.

In the intervention project, Raptor was invited to examine the design before full integration. This produced useful additional observations while keeping the human and external collaborator in control of implementation. Raptor did not need to carry every coding, testing or review step.

### D. Design small and preserve evidence

Use KISS: build the smallest useful mechanism with clear boundaries, then expand when evidence requires it.

Discuss and agree on behavior before editing. Identify failure modes and recovery behavior, not just the successful path. Distinguish an observed defect from a theoretical risk and an accepted limitation.

Build changes in independently verifiable increments. A typical increment is one component or one narrowly related change set, followed by a build and deterministic check.

When preparing a PowerShell patch:

- Inspect the actual source and use exact, unique anchors; abort if the baseline differs.
- Validate all required anchors before writing any file.
- Preserve encoding, BOM and line endings where practical.
- Keep a verified backup outside the Git repository when modifying existing source.
- Guard against overwriting valuable existing artifacts.
- Run the relevant build and inspect the exit code.
- Never continue silently after a failed prerequisite.
- If a patch or test fails, inspect the precise failure and correct it; retain useful evidence of the failure rather than presenting a false success story.

Do not hide a large rewrite inside a supposed minor fix. Do not add dependencies or refactor unrelated application code without a separately approved reason.

#### Versioned candidate lifecycle

1. Verify the actual baseline and scope; preserve existing files. Reuse current source and prior receipts already supplied, rather than repeatedly requesting them.
2. Deliver complete runnable versioned candidates to the existing repository Downloads/ directory (e.g. `Downloads/ResetRaptorCleanRun_v1.ps1`). Increment version on correction; do not ask CMH for hand edits to an earlier candidate. State exact destination, invocation and expected receipt. A short one-off read-only command can be inline; reusable utilities and larger test launchers belong in versioned files.
3. Exercise the candidate and its harness in an isolated TEMP workspace. No real repository changes at this stage. Guard exact baseline and candidate identities. TEMP is appropriate for disposable test data and private backup checkpoints, not a competing delivery workflow.
4. Deliver one self-contained Markdown review package with actual code, diff, candidate hashes, test receipts, scope and limitations. Reviewers need not open ZIPs when text is sufficient. CMH decides disposition of missing/unavailable reviewers.
5. Promote only the approved, exact tested pair to its production location, with a verified independent backup of modified source. Confirm installed hashes and run relevant regression once; report actual result. A candidate does not earn its place in the root merely by being generated or downloaded.
6. Obtain supervised live evidence and CMH acceptance. Preserve artifacts and pin separate fallout. Stage only approved paths. Never blanket-stage Downloads/ or temporary checkpoints.

#### Independent pre-test rollback checkpoint

Before testing changes to persistent state, copy affected files to a separate location outside the repository, verify SHA-256 against originals, record the exact checkpoint path, and establish restoration boundaries. The run-folder historical evidence/log ZIPs and reset receipts intended for publication do NOT constitute this independent test checkpoint. A verified backup is not a tested restore; distinguish those claims. Do not replace/delete real evidence to manufacture a test baseline.

### E. Test deterministically before using paid AI calls

Prefer small repeatable harnesses with a fake provider, fake clock, temporary storage and explicit assertions. Test the production component, not only a parallel reimplementation of the idea.

For Raptor, the development sequence was:

1. Build and test turn observation.
2. Add and test the intervention gate.
3. Test durable inbox admission, FIFO ordering and restart.
4. Test persistent suspension and explicit resume.
5. Test the consumer and fault recovery.
6. Test hard-stop marking and unresolved in-flight records.
7. Integrate into the actual application and exercise the real view-model/handler boundaries with a simulated provider.
8. Re-run original parser and human/machine attachment isolation regressions.
9. Correct demonstrated failures, then re-run both targeted and regression suites.

Record exact source, expected behavior, actual result, exit code, test environment and limitations. Report unique checks rather than inflating totals by repeatedly running the same suite.

A passing build proves compilation, not successful live behavior. A test with a simulated provider does not prove a real provider's cancellation, latency, network failure or GUI behavior.

### F. Independent review gate

Assemble a review package containing the actual changed source, relevant diff, design decisions, known limitations, harnesses and receipts. Remove sensitive information from copies intended for external or public distribution. Keep the original evidence privately when its exact form is important.

Give reviewers the same candidate and request:

- A verdict: PASS, PASS WITH LIMITATIONS, or FAIL.
- Confirmed blockers and exact evidence.
- Regressions against prior contracts.
- Demonstrated behavior versus theoretical concerns.
- Minimum necessary corrections.
- Live-validation recommendations.

Do not ask a reviewer to simply agree with the driving LLM. Accept a good objection even if it contradicts the current design. Distinguish essential fixes from optional simplification.

After correcting a blocker, run the relevant tests again and issue a post-review delta. The reviewers should evaluate the correction and new receipts rather than repeatedly redesigning the whole application.

All reviews are advisory. The human alone decides to proceed and gives final acceptance. A PASS WITH LIMITATIONS for supervised validation is not final approval.

### G. Supervised live validation

Use one controlled scenario at a time and the smallest useful real workload. Avoid a runaway autonomous loop or an unrelated real job in order to test a guardrail.

Before each action, write the current test checkpoint, preconditions, exact action, expected observation and evidence to collect. For a Raptor UI test distinguish the human chat input from the backchannel input explicitly. If a request is to be held, do not resume it until its pending record is observed.

After the action, compare the actual evidence against the expected result. Only then authorize the next action.

For evidence refresh/reset, distinguish working ZIPs (operational evidence, current-cycle supporting delta, cumulative index), historical archives/receipts (run-folder publication artifacts), and independent rollback checkpoints (private local state). Confirm applicable source hashes, starting ZIP contents and checkpoint before mutation. Preview is not Apply; an instruction sent is not an action executed. Verify the resulting archives and receipts, new cycle, operational content, supporting deltas and index continuity. Distinguish migration of an already populated ZIP from a genuine new-cycle incremental test. Check unchanged suppression and positive new/changed capture separately. Use genuine intended documentation changes for live tests where possible instead of synthetic artifacts in production.

Do not repeat a live test without an explicit reason. Reuse verified results, distinguish disposable from actual production behavior, and do not inflate unique checks by rerunning the same harness. The human does not need to compensate for the assistant's uncertainty by repeating costly steps.

If a test fails, HOLD the relevant execution path when safe; preserve pending/in-flight records and logs. Investigate, reconcile, and recover explicitly. Do not retry uncertain side effects automatically.

### H. Close the loop while context is fresh

Document results and lessons before discarding live state. Update related pins and queues only with CMH's authorization and only to reflect the actual demonstrated progress.

Separate current-run logs, reusable knowledge, source, regression evidence, and machine runtime state. Each has a different lifecycle.

When possible, perform artifact disposition before the commit cycle ends. Waiting until later makes rediscovery costly and increases mistakes. This does not require rushing publication: staging can be refreshed or a local checkpoint retained until review is complete.

## 4. Case study: Raptor Intervention and Recovery

### Objective

Previous live runs showed excessive continuation cycles and expensive repeated AI activity. CMH wanted Raptor to intervene, initially at the per-agent level, and preserve outstanding work for human-controlled recovery.

The analogy was a plant-floor red button: the human must retain the ability to stop an operation promptly. A stopped process may require human repair before it can safely continue.

### Agreed implementation

- The original command rails remain monitoring-only.
- A new per-agent activity gate monitors machine provider requests: the twelfth attempted machine request within a rolling ten-minute window is blocked under the configured default. Human conversation is not counted by this gate.
- The inbox is durable file-based FIFO storage, rather than an in-memory queue that could lose work on restart.
- Admission continues during a hold; execution stops before claiming further work.
- Operational files use ignored `RuntimeState/Backchannel/<AgentConfigName>/` storage, separate from Brain evidence and disposable sandboxes.
- Pending, in-flight, completed and manually resolved states are represented by separate sequence-numbered JSON filenames.
- A persisted `.paused` marker prevents automatic continuation after restart. A writer lock provides exclusive inbox ownership.
- Hold suspends further machine execution; an already-running operation may finish. Stop additionally requests cancellation of the active operation and preserves interrupted work as unresolved rather than falsely recording completion.
- An interrupted operation is never automatically replayed. The human must inspect and reconcile it, explicitly resolve it, then separately resume.
- Human chat remains available during intervention. After a held restart, the human must restore identity and knowledge and explicitly confirm session readiness before releasing preserved FIFO work.
- Application-start identity and current-artifact loading now travel through the durable inbox; machine sends wait for a busy human chat turn rather than failing merely because the agent is busy.
- Provider failures during machine handling must latch recovery even if a nested acknowledgment handler catches an exception.
- Runtime storage is excluded from ordinary agent file access and Git publication. This is a scoped protection, not proof of comprehensive filesystem security.

The original concept was deliberately evolved during discussion and tests. File-backed state and a human-controlled latch were selected with CMH rather than introducing a broad new workflow architecture.

### Key source files

- `Dashboard/Engines/DurableBackchannelInbox.cs`
- `Dashboard/Engines/DurableBackchannelConsumer.cs`
- `Dashboard/Engines/AgentBackchannelQueue.cs`
- `Dashboard/Engines/Rails/RaptorRails.cs`
- `Dashboard/Engines/Rails/TurnActivityRail.cs`
- `Dashboard/Engines/Rails/TurnActivityGate.cs`
- `Dashboard/Engines/AgentBackchannelCommandHandler.cs`
- `Dashboard/Services/LibrarianService.cs`
- `Dashboard/ViewModels/AgentViewModel.cs`
- `Dashboard/ViewModels/WorkspaceViewModel.cs`
- `Dashboard/Views/AgentView.xaml` and its code-behind.

### Evidence and independent review

Final deterministic results: **147 passing checks**.

| Suite | Unique checks |
|---|---:|
| Component and parser regressions | 96 |
| Integrated application checks | 36 |
| Revised Q-036 interaction/attachment isolation | 15 |
| Total | 147 |

A real provider-failure propagation defect appeared in an earlier integration test. It was corrected and the failing original receipt retained. Review also exposed busy-machine handoff, swallowed acknowledgment failure, startup and recovered-session gaps; corrections were tested deterministically. All three reviewers subsequently gave PASS WITH LIMITATIONS for supervised live validation.

The final review package and receipts are stored under `Brain/LPFastFix_Pipeline/runs/fastfix_live_001/`. These include `Raptor_ReviewPackage.md`, `Raptor_PostReviewDelta.md`, the final integration and component receipts and harnesses, and the Q-036 revised isolation materials.

### Actual live results at interruption

| Scenario | Evidence / disposition |
|---|---|
| Startup of eight agents across both workspaces | All eight initialized; 25 commands admitted, executed and returned. Common and relevant specialist lessons acquired. No unexpected holds or queue errors in the supplied startup logs. Whether manual workspace activation was required was not confirmed in the handoff. |
| Human access during hold | Human conversation returned a reply while TARS2 was held. |
| Machine admission during hold | Backchannel test admitted sequence 4 without execution; filesystem inspection showed three completed startup records, one pending record and persisted suspension. |
| Manual recovery | Sequence 4 executed after human recovery; the agent replied HOLD-TEST-01 exactly once in the supplied chat log. |
| Automatic threshold against live AI traffic | **Not completed or accepted.** The proposed batch had 13 bounded requests. The conversation lost reliable step continuity during the re-hold/reset procedure. No live threshold result was established. |
| Live Stop, live restart recovery and normal multi-agent workflow | Outstanding. Deterministic evidence exists, but supervised live results are not established. |

No final CMH acceptance was given. The external driving assistant lost track of the requested step, repeated or changed instructions, and confused a re-hold/reset checkpoint with completion of the next test. CMH stopped the work. This was a collaboration/continuity failure, not proof that Raptor itself failed the automatic rail test.

### Outstanding issues and decisions

- Complete the controlled live activity-threshold test, live provider Stop/recovery, restart with held work, busy peer handoff and a representative legitimate multi-agent cycle.
- Correct or explicitly address the reviewer-identified current-session startup failure recovery gap: a failed/stopped startup may need renewed session context before any pending work is released. The temporary supervised workaround was restart, restore identity and required knowledge while held, and explicitly confirm recovery.
- CMH requested moving the Hold/Recover button beside the backchannel controls because it governs autonomous execution, not ordinary human chat. This was feedback, not an implemented UI change.
- Investigate the previously pinned active-workspace auto-start problem separately; preserve parallel initialization and normal pause behavior.
- Workspace-wide and application-wide intervention, additional triggers, broader path security, and runtime/sandbox retention policies remain deferred. Do not turn these into scope creep for the current checkpoint.

## 5. Commit, evidence and public/private separation

The following **historical intervention checkpoint** was verified from CMH's terminal output at that time. Later publication and synchronization occurred. Verify actual current refs and staging; do not treat this example as current instructions:

| Commit | Content and location |
|---|---|
| `db032a8` | Prior shared startup knowledge and Manager orientation baseline. |
| `1bb52f8` | Application and documentation checkpoint; 15 changes (including the rail rename), 1,122 insertions and 76 deletions. Pushed to GitHub main. Commit message explicitly says live validation incomplete. |
| `a514e28` | Separate commit of 31 investigation, test and review evidence files. Preserved locally, not pushed. |

At that historical checkpoint, local main was at `a514e28`; remote main was at `1bb52f8`. The working tree was clean and local main was one commit ahead. This means the files match the **local** commit, not that local main matches GitHub. The 31 files still exist on the machine and in the local Git history.

An explicit push of the application checkpoint was used:

```powershell
git push origin 1bb52f8:refs/heads/main
```

Verification showed the remote at the intended application commit and the local branch still ahead by one.

**Do not blindly run an ordinary push while the raw evidence commit is ahead of the public remote.** An ordinary push can publish that evidence and later commits whose ancestry includes it. Editing the paths in a subsequent commit does not remove the originals from history. If the evidence is to be published, first make and verify a private preservation copy/ref, prepare a sanitized public version and plan its ancestry without the raw commit; review any branch operation with CMH. No such history operation was performed during this cycle.

Read-only verification:

```powershell
git log -3 --oneline
git status -sb --untracked-files=all
git --no-pager diff --name-status origin/main HEAD
git ls-remote origin refs/heads/main
```

### General commit hygiene

1. Review all staged, unstaged and untracked paths. Identify what each is for before staging.
2. Stage explicit reviewed paths, not blanket changes. Separate source/config/lessons/jobs from large evidence packages when useful.
3. Review exact staged names, renames, statistics and diffs. Check whitespace where appropriate; preserve original historical receipts rather than silently rewriting evidence.
4. Screen both source and evidence for credentials, personal paths and private material **before** public publication. Include UTF-16 receipts in the screening. Credential references in ignore rules or empty test key assignments are not credentials. A regex scan is not complete assurance.
5. Keep `appsettings.json`, credential files, runtime state and disposable storage out of public commits. Only publish an intentionally sanitized example configuration.
6. Verify archive scope and contents before starting a cleanup. Archive logs while the relevant context is fresh; use reset scripts only with the application and writers offline, authorized and appropriately backed up. Do not clear durable runtime state just to clean a working tree.
7. Commit legitimate work locally even when publication or live acceptance is not ready, with an honest WIP checkpoint if necessary.
8. Push only the intended commit(s), then verify remote refs and the final local status. Never force-push, delete, reset, amend or rewrite history casually.

Ignored logs and ZIP archives were not force-added as part of the final checkpoint. They remain local where previously preserved. The partial live-test logs should be preserved before any future reset or cleanup.

## 6. Mandatory continuity protocol for external LLM sessions

This is a process improvement derived from the failure in this development cycle. It is a recommended operating contract for the next collaborator, not an already implemented Raptor feature.

### One step at a time

At every transition, maintain a visible checkpoint:

```text
OBJECTIVE:
CURRENT COMMIT / WORKING TREE:
CURRENT TEST AND EXACT STEP:
LAST ACTION ACTUALLY EXECUTED:
OBSERVED RESULT AND EVIDENCE:
CURRENT AGENT / QUEUE / HOLD STATE:
NEXT SINGLE ACTION:
EXPECTED RESULT:
STOP CONDITION:
UNRESOLVED RISKS / DECISIONS:
```

Never advance because an instruction was sent. Advance only because CMH reports the action and its result, and the evidence supports it. A screenshot showing Held - Recover means held; a log without a new provider call is not proof that a button was clicked or that a gate counter was reset.

If a message is truncated, the editor shows a continuation prompt, a tool is unavailable, context is lost, the model changes, or the state cannot be determined, **stop** and establish the checkpoint from actual evidence. Do not guess. Do not ask CMH to execute conflicting actions or repeat costly tests to cover an assistant's uncertainty.

Record explicit action receipts, including failed or incomplete runs. Keep the current step readable in the conversation and, when appropriate, in a small private handoff file, so another LLM can continue without reconstructing a very long chat.

**Resource and continuity discipline:** use the least expensive reliable route. One scoped action and expected result at a time; do not give competing instructions, change candidate paths midway, or ask CMH to hunt for information already established. Stop on a failed or uncertain prerequisite, reconcile the exact state, then resume the next actual action. No speculative execution or claims of successful tests. Do not assert a model switch or usage-limit cause without evidence. Separate technical test success from process success.

Maintain this guide as the process evolves, as well as the handoff and TODO. Pin observed fallout before moving to a new scope. The next LLM must read this contract, not require CMH to teach it from scratch. Record failures of collaboration and the corrective rule; technical success does not excuse avoidable rework.

### Confidence and publication rules

- No claim of execution without a receipt.
- No claim of regression success without relevant evidence.
- No claim of live success from fake-provider tests.
- No claim of CMH acceptance until given.
- No destructive action or public disclosure merely to tidy the workspace.
- No automatic queue transition, job execution, or dispatch solely because the LLM received knowledge.
- Report uncertainty directly. A new model or session must first recover the checkpoint rather than pretend continuity.

## 7. Copy/paste starting instructions for another LLM

> You are collaborating with Charlie Hurley (CMH), the human Director of HurleyRaptorAI, using the Lightweight Living Process Development guide. Raptor is a tool within LP, not LP itself. We may use Raptor for targeted investigations or validation and bypass orchestration when that is the more reliable and economical route. Read the current source, relevant lessons, pins and queues, and establish the actual Git baseline. Do not assume the last instructed action was performed.
>
> Work one small, clearly defined step at a time. Before each action state its purpose, expected result, and what would cause us to stop. Wait for the actual result before advancing. CMH executes the local PowerShell scripts and authorizes design, scope, queue changes, publication and final acceptance. Preserve existing creative/workflow decisions and prefer KISS. Use Raptor naming in new files and docs.
>
> Propose minimal changes, protect existing assets, use deterministic tests before unnecessary real AI calls, retain failures and successes as evidence, and obtain independent reviewer scrutiny prior to supervised live validation when warranted. Never invent test results, permissions, or acceptance. If evidence disagrees with your assumptions, stop and reconcile the state before issuing another script.
>
> Review staged, unstaged and untracked changes in the same context; separate source and evidence; protect credentials, personal paths and ignored runtime data. Publish only explicitly reviewed commits. Report current limitations honestly and leave a concise continuity checkpoint for the next collaborator.

---

**Current handoff status:** Refresh continuity passed eight disposable test groups, live index migration, and actual unchanged supporting-file suppression across a real reset (both working ZIPs contain queue and report plus cycle marker/index, zero index differences). Positive live added/modified supporting-file validation and CMH acceptance remain pending. Next: review and correct reset preflight evidence verification, test the fix, then conduct combined live acceptance with genuine documentation changes. Preserve present artifacts; do not reconstruct missing historical evidence. The Raptor intervention/recovery application remains a published WIP with 147 deterministic checks and outstanding supervised live acceptance. Do not clear RuntimeState, assume any agent is held/resumed, or run another real reset without a verified checkpoint and approval.

**Process fallout:** CMH assessed driving assistant handling as FAIL despite passing technical checks. It misplaced candidates, asked for manual edits, confused historical evidence with rollback backups, repeated actions, and treated a pre-populated ZIP as proof of incremental capture. The preceding process refinements explicitly address these failures. The latest dated TODO and handoff contain exact implementation hashes, receipts and checkpoint locations. This revision is a review candidate, not a claim of CMH acceptance.
