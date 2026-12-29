# HurleyRaptorAI — External LLM Session Handoff

**Director and project owner:** Charlie Hurley (CMH)  
**Date:** December 29, 2026  
**Purpose:** Transfer the current state to another LLM without relying on a long conversation or repeating prior investigation.  
**Companion documents:** `Raptor_Lightweight_LP_Development_Process.md` and `Raptor_Updated_TODO.md`.

## 1. Read this first

The project is **HurleyRaptorAI**, or **Raptor**. Do not use obsolete application naming in new code or documentation. Historical evidence may retain its original terminology.

CMH collaborates directly with external LLMs and selectively uses Raptor. Raptor is a tool in Living Process (LP); LP is the human-directed adaptive process. CMH owns and directs the work.

The current implementation is a work-in-progress checkpoint: deterministic regression and independent review passed with limitations, several live scenarios passed, but the automatic intervention live test and full acceptance remain outstanding.

The driving assistant lost continuity of the test sequence in the previous session and gave conflicting instructions. CMH halted the work. The continuity failure belongs to the external collaboration process; it is not evidence of a proven Raptor rail failure or of a passing unperformed test. The next collaborator must reestablish actual state rather than pretend to know it.

**Do one action at a time.** Await actual results. Never infer a command was executed from the fact that it was printed. Do not change the planned next step without explaining the evidence that requires it.

## 2. Verified Git handoff

Repository on CMH's Windows machine:

```text
C:\hurley-garage\HurleyRaptorAI-net10
```

Remote: `https://github.com/hurley-garage/HurleyRaptorAI.git` (public repository).

| Ref / commit | Verified state at close |
|---|---|
| Prior baseline | `db032a8` — shared startup knowledge and workspace Manager orientation. |
| Public origin/main | `1bb52f887dd766d54169929924485ba616abbef7` — WIP: Raptor intervention and durable command recovery - live validation incomplete. |
| Local main / HEAD | `a514e28` — Evidence: Preserve Raptor intervention reviews, deterministic harnesses and validation receipts. |
| Local working tree | Clean. Local main ahead of origin/main by 1 commit. |

Application checkpoint: 15 Git changes (16 old/new paths including a detected rename), 1,122 insertions, 76 deletions.

Private evidence checkpoint: 31 files, 19,219 text insertions plus binary-detected UTF-16 receipts. All were committed locally. The user chose to publish only source/documentation and retain development evidence locally.

The explicit push of `1bb52f8` succeeded; a subsequent remote lookup confirmed its full hash. No raw evidence commit was published at the recorded checkpoint. A clean worktree means the files match local HEAD, **not** that they were all pushed.

### Safety boundary for Git

**Do not execute or recommend an ordinary push of local main** until the private-evidence disposition is reviewed. The raw evidence commit is in the local ancestry. Any future public commit descending from it would publish the raw evidence too. A subsequent edit does not remove earlier content from history.

Preserve the private commit and original files. Discuss and approve a sanitized public history or other publication method if needed; no hard reset, force-push, history rewrite, branch switch or deletion is authorized by this file. Ignored runtime state and archives are not protected by the local source commit.

### First read-only checkpoint

Ask CMH to execute only this read-only inspection and report the result before changing anything:

```powershell
git log -3 --oneline
git branch -vv
git status -sb --untracked-files=all
git --no-pager diff --name-status origin/main HEAD
git ls-remote origin refs/heads/main
```

Expected at recorded close: local HEAD `a514e28`, remote `1bb52f8`, only 31 evidence files in the local unpushed difference. If the state has changed, reconcile the new state; never enforce an obsolete baseline.

## 3. Repository and workflow context

Relevant workspaces and agents:

| Workspace | Agents |
|---|---|
| LPFastFix | Scotty2 (Manager), TARS2 (Builder), Spock2 (Tester), Doc (Consultant). |
| HurleyRaptorAISDLC | Scotty4 (Manager), TARS4 (Reviewer/Worker), Spock4 (Validator), ChristianWolff4 (Auditor). |

Authoritative work lists: `Brain/PinnedDiscoveries.md`, `Brain/LPFastFix_Pipeline/queue.json`, `Brain/HurleyRaptorAISDLC_Pipeline/queue.json`, and the respective status reports. Read all three priority sources together before choosing new work. Favor removing roadblocks, reducing resource waste and improving actual workflow capability.

The shared startup lesson is `Lesson/Lesson_Raptor_StartupOrientation.md`. The index retrieves `Lesson/Lesson_LivingProcess_Foundation.md` plus relevant focus knowledge, e.g., `Lesson/Lesson_Raptor_SpecialistEvidence.md`. Manager-specific workflow orientation is separate:

- `Jobs/Handoff_Orient_LPFastFix_Manager.json`
- `Jobs/Handoff_Orient_HurleyRaptorAISDLC_Manager.json`

Both orientation jobs were previously validated as read-only. No queue advancement, dispatch or execution is authorized solely by orientation.

The user prefers one current artifact, used as a shared knowledge index, and efficient batch retrieval of relevant lessons. Agent focus and job responsibility remain distinct. Existing agent configurations, workspace configuration, example appsettings, and Manager orientation were committed before the intervention checkpoint.

A prior application-start regression was observed: Active workspaces sometimes needed a Paused → Active toggle to start their agents. Parallel agent initialization must be preserved. That issue remains separate from intervention work.

## 4. What was implemented

The immediate objective was to stop sustained automated activity that had wasted AI calls and human time, while preserving outstanding requests. CMH requires real intervention, not merely a log message, and expects to be able to repair or reconcile state before restoring execution.

The final implementation consists of:

- `Dashboard/Engines/Rails/RaptorRails.cs`: original monitoring-only command rails, renamed from the prior name.
- `TurnActivityRail.cs` and `TurnActivityGate.cs` in the same folder: per-agent rolling machine activity threshold, default 12 attempted requests in ten minutes; first 11 pass, 12th blocks, explicit recovery resets history.
- `Dashboard/Engines/DurableBackchannelInbox.cs`: persistent sequence-based FIFO, exclusive writer, pending/in-flight/completed/resolved JSON records and persisted .paused marker.
- `Dashboard/Engines/DurableBackchannelConsumer.cs`: serialized durable consumption, persistent suspension, fault hold and interrupted-operation reconciliation.
- `Dashboard/Engines/AgentBackchannelQueue.cs`: adapter to the durable consumer, admission and execution receipts, sequence-aware boot handling.
- `Dashboard/Engines/AgentBackchannelCommandHandler.cs`: suspension/dispatch boundaries and protected RuntimeState path checks.
- `Dashboard/Services/LibrarianService.cs`: scoped runtime storage access protection.
- `Dashboard/ViewModels/AgentViewModel.cs`: durable startup, busy machine wait, intervention pre-provider check, provider-failure latch, explicit recovery/session confirmation, Stop and UI state.
- `Dashboard/ViewModels/WorkspaceViewModel.cs`: visible initialization failure diagnostics.
- `Dashboard/Views/AgentView.xaml` and `.xaml.cs`: Hold / Held - Recover control, Stop and reconciliation/resume dialogs.
- `.gitignore`: ignored `/RuntimeState/`.

The implementation keeps file-backed mutable operating state separate from Git-tracked Brain knowledge and disposable SandBoxes. New work continues to be admitted while consumption is held. A hard stop requests active cancellation and conservatively marks in-flight work unresolved. A human must reconcile and explicitly resolve it before separately resuming. Do not automatically replay uncertain work.

Recall: a completed JSON record is a ledger classification, not proof of business-level acceptance. Human chat remains available during hold. Workspace/application-wide interventions and retention policy are out of current demonstrated scope.

## 5. Deterministic evidence and reviews

### Results

Final suites: **147 unique passing deterministic checks**; no external AI calls in the harnesses.

- 96 component/parser checks (19 rail/gate, 34 inbox/suspension, 20 consumer/hard-stop, 23 parser).
- 36 integrated application checks.
- 15 revised Q-036 isolation/rail checks.

Builds succeeded with preexisting warnings; no clean-warning claim is made. Evidence includes an initial failed provider-failure integration test and corrected passing receipts. Failures were retained.

### Review progression

Initial reviews exposed direct startup bypass, busy machine sends becoming unresolved, session context loss after restart, a swallowed acknowledgment failure, missing UI diagnostics and scratch artifacts inside the working tree. Targeted fixes and regressions were completed. Disposable scratch records were verified and relocated outside the repository.

Final ChatGPT, Gemini and Claude verdicts: **PASS WITH LIMITATIONS for supervised live validation**. Reviewers read code and receipts; do not claim they independently ran the harnesses. No final CMH acceptance.

Claude's final review identified a remaining gap: a failed/stopped startup in the current process may not set the new-session recovery requirement. After resolution and resume, queued work might reach an incompletely oriented agent. The supervised workaround proposed was restart into persistent hold, restore context manually, explicitly confirm, then release. Correct or obtain explicit disposition before final acceptance.

Other limitations include real provider failures/cancellations, live UI concurrency, peer routing/legitimate workflow validation, workspace-wide/application-wide intervention, retention and broader filesystem security. These are not all demonstrated defects.

### Evidence location

Private local commit `a514e28` contains 31 files under:

```text
Brain/LPFastFix_Pipeline/runs/fastfix_live_001/
```

Key artifacts:

- `Raptor_Architectural_Investigation.md`
- `Raptor_ReviewPackage.md`
- `Raptor_PostReviewDelta.md`
- `Raptor_FinalIntegration_TestHarness.cs`
- `Raptor_FinalIntegration_TestReceipt.txt`
- `Raptor_FinalComponentRegressionReceipt.txt`
- `Raptor_Q036_RevisedIsolationHarness.cs`
- `Raptor_Q036_RevisedIsolationReceipt.txt`
- Earlier rail/gate, inbox/suspension, consumer/hard-stop, review correction, startup/recovery, initial integration and revalidation harnesses and receipts.
- `LPFastFix_Reset_20261228_212521_600.status.txt`.

Prior investigation archive names include `LPFastFix_Logs_20261228_212521_600.zip` and `LPFastFix_Evidence_20261228_212521_600.zip`. They were not part of the final evidence commit; verify local existence before relying on them. Do not force-add archives without inspecting their scope/privacy.

The raw packages and receipts may contain Windows user-directory paths. The credential screening references included ignore rules, blank test API keys, and ordinary authorization prose, not an actual credential value in supplied results. Keep private evidence private by default. Future evidence should avoid unnecessary personal paths.

## 6. Live validation: exact stopping point

### Observed

At the supervised live startup, both workspaces' eight agents booted and retrieved common/focus knowledge. The supplied logs showed 25 admitted commands, 25 executed, 25 handler returns, no queue errors and no unexpected intervention. Both Managers correctly awaited workspace-specific Manager orientation. It was not confirmed whether CMH needed an activation toggle on that particular launch.

TARS2 manual Hold test:

1. Human chat was accidentally used for a JSON probe; the AI responded in human chat. This demonstrated that human access was available while held.
2. The same harmless probe was entered through the backchannel:
   ```json
   {"command":"chat_request","payload":{"message":"Reply only HOLD-TEST-01. Do not execute commands or request files."}}
   ```
3. The log showed QUEUE_ADMITTED, sequence 4, but no execution while held.
4. CMH's filesystem check showed:
   ```text
   .paused
   .writer.lock
   00000000000000000001.completed.json
   00000000000000000002.completed.json
   00000000000000000003.completed.json
   00000000000000000004.pending.json
   ```
5. After explicit recovery, the log showed the probe executed and returned HOLD-TEST-01 once.

**This much is demonstrated.** The subsequent re-hold/reset procedure was interrupted by external-assistant confusion. A screenshot showed Held - Recover at one point; later CMH reported additional recovery actions. There is no reliable final button/ledger observation establishing current runtime state. Do not presume the agent is held, active, or that its activity counter is empty.

The proposed automatic threshold batch was not validated. No accepted result establishes that it ran or that the twelfth turn was blocked during live AI traffic. Do not report that test as passing or failing based on the interruption.

### Next controlled test, after CMH approves and confirms current state

1. Verify whether the application is running, the agent is ready, and no real work is in flight or pending. If currently held, inspect and reconcile any records before recovering. Do **not** clear or delete RuntimeState.
2. Decide which test agent to use. TARS2 was previously oriented and used for the benign manual test; use it only if its actual state is suitable.
3. Establish a known idle hold followed by explicitly confirmed recovery, which resets the activity gate. Observe button and ledger state. Do not assume a log-only check proves the UI action.
4. Only after the verified reset, prepare the following bounded batch on the Windows clipboard (this script by itself does not send requests):

```powershell
@(1..13 | ForEach-Object {
    @{
        command = "chat_request"
        payload = @{
            message = "Reply only RAIL-TEST-$_ as ordinary text. No commands or file requests."
        }
    }
}) | ConvertTo-Json -Depth 5 | Set-Clipboard
```

5. Explicitly confirm readiness, then paste once into the target agent's **backchannel** input and send. No other machine requests should interfere with the controlled test. This may make up to eleven paid provider calls; do not rerun blindly.
6. Expected: first 11 provider attempts admitted, 12th blocked pre-provider, gate latches Held - Recover, blocked command remains unresolved and next command remains pending. Observe actual behavior; stop on unexpected state.
7. Collect chat/backchannel logs, UI state and ledger filenames before recovery:
   ```powershell
   Get-ChildItem RuntimeState/Backchannel/TARS2 -Force |
       Select-Object Name, Length
   ```
8. Validate human chat is available during the hold. Reconcile the blocked probe and resolve it explicitly, preserving its record; then separately resume pending work. Do not automatically resend the interrupted probe.

**Do not execute this whole sequence in one turn.** It is a proposed test plan and must be driven one step at a time with CMH and evidence after each action.

Remaining tests and deferred decisions are in `Raptor_Updated_TODO.md`. The Hold/Recover button placement beside the backchannel is a user-requested UI improvement, not yet implemented.

## 7. Practical collaboration and repository discipline

- CMH operates local Windows PowerShell; the external LLM prepares scripts, not phantom changes. If a different environment is available, verify access and authority rather than assuming it is the live Windows repository.
- Long scripts can paste incompletely at a PowerShell continuation prompt. Prefer short, closed blocks, exact anchors, verified backup and explicit exit checks.
- Ask for the actual output; do not advance several steps at once. If context or model changes, pause, reread this handoff and reconcile the current checkpoint.
- Inspect existing source before modifications. Use deterministic harnesses and a three-review approach when warranted. Preserve the user-approved design and KISS boundary. Avoid unnecessary AI traffic and scope expansion.
- User-facing documentation and filenames must say Raptor / HurleyRaptorAI. Do not rename or rewrite historical receipts simply to erase obsolete terminology.
- When the current test cycle permits, refresh evidence, inspect reset preview and use offline reset only with the app/log writers closed and explicit authorization. RuntimeState is not disposable test output.
- Staged, unstaged and untracked file disposition belongs in the same commit cycle while context is fresh. Do not blanket stage or force-add ignored content. Do not commit user-private paths or tokens to public history.
- Keep public WIP status accurate. No unsupported claims that the application is production-ready, final acceptance is complete, or a defect is proven merely because a test was proposed.

## 8. Current continuation checkpoint

```text
OBJECTIVE:
  Preserve and finish Raptor's per-agent intervention/recovery capability.
CURRENT VERIFIED GIT:
  Public application WIP: 1bb52f8.
  Private local evidence: a514e28.
  Clean working tree at last check; local main ahead 1.
LAST LIVE RESULT:
  Manual hold, durable admission and explicit recovery demonstrated on TARS2.
CURRENT APP / RUNTIME STATE:
  Unknown at handoff; must inspect. Do not infer from last instructions.
NEXT SINGLE ACTION:
  Reverify Git checkpoint with the read-only commands in section 2.
  Then separately establish actual Raptor runtime state.
EXPECTED:
  Code is published, raw evidence is local, no unplanned repo changes.
STOP CONDITION:
  Unexpected ref, dirty working tree, unresolved state, missing verification
  or CMH asks to stop. No new jobs or test batch without explicit direction.
UNRESOLVED:
  Automatic live gate test, several live scenarios, startup recovery gap,
  UI feedback, private evidence disposition and final CMH acceptance.
```

This handoff contains no authorization to execute jobs, modify files, resume held agents, change queue metadata or publish private evidence. Confirm all actions with CMH.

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
- Discovery 7 is closed. Raptor does not need G: access, and the configured-root security boundary remains appropriate.
- No Git operations were performed.

Remaining limitations include the bounded live reset scope, the distinction between verified backup and tested restore, the bounded security-screening scope, preserved historical omissions and outstanding Hold/Recover application validation.

### Current continuation checkpoint

```text
OBJECTIVE:
  Complete supervised Hold/Recover application validation.

LAST COMPLETED OBJECTIVE:
  Evidence-continuity refresh/reset and collaboration-synchronization closeout.

NEXT SINGLE ACTION:
  Establish the actual C: application and RuntimeState checkpoint before any
  Hold/Recover test. Do not assume held, active, idle or recovered state.

STOP CONDITION:
  Uncertain runtime state, unexpected records, active unrelated work, missing
  evidence, or any unauthorized mutation request.
```

No Git operations were performed.

