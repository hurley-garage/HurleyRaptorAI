# LP SDLC — Lessons Learned

## Purpose
Capture useful discoveries, observations, ideas, and lessons from our human-AI collaboration and the development of HurleyRaptorAI through the Living Process.

This material provides food for future experiments in helping agents recognize problems, improve collaboration, contribute work, and adapt the processes through which they learn and operate.

These entries are not mandatory execution instructions. Their usefulness and application remain open to exploration.

## Initial Observations
- **Recognize different kinds of problems.** Difficulty completing a job may expose an application defect, a weakness in a lesson, insufficient context, a communication problem, a rail limitation, or a deficiency in the process itself.
- **Preserve the original objective.** Discovering a prerequisite or an unexpected problem does not mean the original work should be forgotten.
- **Capture meaningful fallout.** Unexpected successes, failures, friction, new capabilities, and emerging needs can all generate valuable opportunities for subsequent work.
- **Notice unnecessary human effort.** When a human repeatedly performs coordination or administrative work that the process could reasonably handle, capture that observation.
- **Distinguish contribution from compensation.** External human-AI collaboration can provide valuable insights. Manually compensating for deficiencies in Raptor should make those deficiencies visible rather than conceal them.
- **Give intelligence a chance.** Explore whether agents can apply lessons expressed in English before introducing additional hardcoded mechanisms.
- **Learn from the process itself.** Experience can improve not only the work being performed, but also the jobs, lessons, tools, relationships, and processes through which that work occurs.

## Ongoing Discoveries
- Add meaningful observations as they arise. Distinguish observed behavior from ideas and hypotheses where appropriate.
- Use Good Stewardship and KISS. Preserve what may be valuable without prematurely deciding how every discovery must be used.

When humans or external AI collaborators repeatedly perform runtime verification, evidence collection or coordination, recognize opportunities to transfer those responsibilities to the appropriate Raptor specialists. Preserve human judgment without requiring humans to carry the machinery.

When does isolated exploration improve the Living Process, and when does it unnecessarily obstruct collaboration and shared knowledge?

## Q-008 — Learning through experience

Agents can capture lessons from failures, refine them, and successfully apply them after a fresh initialization. Q-008 demonstrated supervised conversational queue intake without application code changes.

Prefer improving process metadata and lessons before changing application code. Separate Manager responsibilities from common agent capability guidance. Automatic lesson loading remains future work.

Distinguish illustrative commands from executable commands, proposed changes from confirmed persistence, and completion feedback from authorization to continue.

## Q-016 — Orientation before execution

Separate identity initialization, common capability orientation, role-specific lessons, and working artifacts. Load knowledge on demand where practical to reduce unnecessary context and API usage.

Existing CurrentArtifact and backchannel handoff metadata demonstrated automatic startup orientation, Manager readiness, and supervised specialist collaboration without application code changes.

Readiness is not authorization to execute. Corrective prompts and illustrative command markers can unintentionally initiate work. Preserve explicit human direction and treat application-level enforcement as separate work.

For the current repository structure, Brain retains run history, Lesson holds reusable knowledge, and Jobs define executable workflows. Promote validated lessons from run artifacts before making them permanent configuration dependencies. Preserve the original evidence and validate the promoted paths.

## Q-015 — Manager readiness and reconciliation

Derive work presentations and status reports from the authoritative queue. Compare each item field by field, separate held work from active work, and preserve completion history.

Refine working lessons through observed failures, validate corrections, and promote reusable knowledge to Lesson before testing in a fresh session.

Use exact agent names for specialist routing and attachment objects containing path properties. Distinguish command submission from confirmed persistence.

Q-015 demonstrated supervised specialist collaboration, Manager startup presentation and status-report reconciliation without application code changes. Automatic reconciliation remains future work.

## Q-020 — Complete supervised lifecycle

Demonstrated conversational intake, human authorization, specialist collaboration, independent validation, acceptance, completion and status reconciliation.

Human judgment is intentional. Human intervention required to keep the machinery running is fallout.

Distinguish dispatch from delivery, persistence from notification, and specialist evidence from self-reported claims. Preserve failed attempts and their corrections.

The supervised lifecycle is our baseline, not proof of autonomous continuity. Q-026 tracks repeated good-path validation after relevant fallout is resolved.

## Q-021 — Reliable persistence feedback

Separate persistence outcomes from notification failures. Acknowledgment permits continuation only within existing authorization.

Preserve recovery artifacts and never automatically retry failed replacements. Record actual queue transitions rather than reconstructing history.

Use absolute paths and guarded PowerShell blocks for external patch application.

Q-027 tracks skipped or failed acknowledgment delivery. Application-level authorization remains separate work.

## Q-022 — Reliable specialist routing

Reject unresolved destinations rather than silently executing locally. Prefer exact agent names and discover configured specialists from existing workspace metadata.

Distinguish configured membership, resolved destinations, queued commands and confirmed delivery.

Preserve existing routing compatibility without introducing new mapping mechanisms prematurely.

Repeated malformed full-document queue replacements demonstrate the need for targeted queue transitions under Q-023.

## Q-023 — Targeted intent and bounded implementation

Prefer small targeted commands over agent-generated complete documents for routine state transitions. Preserve one authoritative source of truth and reuse existing persistence machinery.

Distinguish genuine review blockers from runtime verification requirements and deferred capabilities. Move to controlled testing when further speculative review no longer provides value.

Validate configuration inheritance when introducing dynamic specialists. Successful persistence does not establish authorization or guaranteed delivery.

## Q-017 — Specialist evidence and handoffs

Keep evidence proportionate to the task. Preserve observations,
validation results, limitations, failures and recovery.

Saving an artifact is not delivering its result. Confirm persistence,
then route the result explicitly to the Manager.

Fresh-session validation demonstrated improved specialist handoff
behavior through reusable lessons without application code changes.

Restarting preserves files but does not automatically restore working
context. Authoritative queue retrieval and reconciliation still
require attention.

## Q-002 — Supervised restart/resume

A persisted checkpoint can restore working context after restart
without reconstructing the previous conversation.

Recover confirmed work, pending actions, evidence and blockers.
Require fresh human authorization before continuing.

Manual checkpoint recovery does not prove automatic recovery of
interrupted commands.

Authoritative queue retrieval through REQUEST_FILE repeatedly failed.
Human attachment resolved reconciliation. Preserve self-routing
restrictions and investigate the retrieval failure independently.

<!-- q028-learned -->
## Q-028 — Autonomous evidence retrieval

Resolve requested files against the repository root in the
execution handler rather than the response parser.

Report successful attachments and rejected paths explicitly.
Retrieve missing evidence before escalating to humans.

Illustrative action markers can interfere with artifact persistence.
Preserve this as separate protocol fallout.

Repository-wide file-access security belongs in HurleyRaptorAISDLC.
Do not expand a narrowly scoped repair into an architectural rewrite.

<!-- q029-learned -->
## Q-029 - Separate artifact content from executable intent

Use explicit boundaries for intentional command chaining. Reject incomplete append attempts without executable fall-through.
Preserve failures and corrections as evidence. Distinguish demonstrated defects from theoretical risks.
Validate promoted lessons in fresh sessions. Common capability knowledge can transfer across agents and workspaces.
Capability is not authorization. Human coordination intervention remains fallout.
Prefer metadata changes where sufficient and application changes where necessary.
Separate focused repairs from architectural SDLC work. Q-030 through Q-033 retain remaining fallout.

<!-- q030-learned -->
## Q-030 - Deterministic validation and evidence continuity

Use the compiler to establish compilation validity before repeated source reviews.
Use targeted runtime tests to prove behavior; do not substitute LLM predictions for executable evidence.
Carry forward unresolved findings and confirmed evidence across specialist handoffs.
Distinguish parser-only assertions from actual persistence and dispatch.
Preserve bounded test limitations without unnecessarily expanding accepted scope.
Q-034 through Q-036 address procedural prompting, workflow metadata and false recovery warnings.

<!-- q037-learned -->
## Q-037 - Consultant collaboration

An AI-enabled Consultant can be introduced through existing configuration and reusable lessons.
Allow curiosity and routine collaboration within authorized scope.
Preserve Manager ownership, specialist responsibilities and human acceptance authority.
Human-relayed external consultation was demonstrated without adding a provider or changing application source.

<!-- reset-evidence-policy -->
## Evidence preservation and agent collaboration

Preserve broadly, promote selectively.
Maintain separate working evidence packages and historical receipts for each workspace.
Verify archives before clearing live logs. Preserve supporting artifacts and recovery evidence.
Specialists report blockers; Managers resolve coordination issues; Consultants advise without assuming Manager responsibilities.
Explicit sender identity and complete attachment paths improve recovery. Sender visibility to receiving agents requires further investigation.
Avoid repeated theoretical review cycles when proportionate executable validation can establish behavior.

<!-- q034-learned -->
## Q-034 - Knowledge-driven workflow coordination

Load reusable workflow guidance and actual agent-role mappings during Manager orientation.
A brief human selection can initiate coordinated specialist work, evidence return and independent review.
Use confirmed delivery and persistence evidence rather than circular availability checks.
Preserve deterministic execution safeguards and human acceptance authority.
Separate fresh-session behavior from assumptions based on previous conversations.
Record automatic recovery, manual intervention and remaining fallout honestly.

<!-- deterministic-validation-first -->
## Deterministic validation before repeated review

Use existing approved tools and executable tests when they can establish facts.
Compile early. Inspect actual build output and compiler diagnostics before requesting repeated correction proposals.
Reuse accepted regression harnesses and extend them proportionately.
Investigate failed tests before modifying production code. Distinguish harness defects from application defects.
Capture failures, corrections, successful results and remaining limitations.
Use disposable artifacts and fake providers where appropriate to reduce cost and isolate behavior.
Independent AI reviews and human acceptance remain required before promoting production code.
Knowledge of a tool does not grant permission to execute it.

Origin: Q-036, December 28, 2026. Twenty parser regression groups and seven attachment-isolation checks passed without live AI calls.

<!-- q036-completed -->
## Q-036 - Validated interaction boundaries

Keep human and machine attachments separate.
Distinguish ordinary conversation from explicit protocol commands.
Distinguish unsupported agent syntax from application defects.
Preserve monitoring-only rails while improving observation accuracy.
Use deterministic regression evidence before repeated AI reviews.
Record demonstrated behavior separately from untested concurrency.
Three AI reviews and supervised live validation preceded CMH acceptance.

<!-- fresh-context-artifact-disposition -->
## Repository hygiene while context is fresh

Resolve artifact disposition during the current commit cycle.
Before pushing, review staged, unstaged and untracked files.
Promote valuable historical evidence and reusable artifacts.
Explicitly retain legitimate unfinished work.
Remove confirmed disposable files and obsolete development copies.
Investigate apparent modifications before restoring or committing.
Do not force a clean working tree at the expense of valuable evidence.
Verify repository status after pushing.

Context is cheapest when it is fresh. Deferred housekeeping
requires rediscovery, consumes resources and introduces avoidable
mistakes, distractions and unnecessary investigation.

Origin: December 28, 2026 - Repository housekeeping following Q-036.

<!-- shared-startup-knowledge -->
## Shared startup knowledge and job orientation

Reuse a common startup lesson as the knowledge index.
Retrieve relevant missing lessons together using load_artifact.
Complete required startup retrieval before acknowledging readiness.
Separate common knowledge, agent focus and job-specific responsibility.
Do not load unrelated context or recursively restart orientation.
Keep Manager job orientation separate from execution authorization.
Validate actual knowledge delivery rather than acknowledgment alone.
