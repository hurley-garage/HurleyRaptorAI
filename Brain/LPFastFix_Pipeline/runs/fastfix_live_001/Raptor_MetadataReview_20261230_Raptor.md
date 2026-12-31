# Independent Review

**Verdict: PASS WITH LIMITATIONS — readiness to continue with a narrowly bounded application investigation, not readiness for broad metadata promotion or full live acceptance.**

## Sources actually reviewed

- The complete supplied handoff and embedded chronology, TODO, evidence distinctions, queue snapshot, metadata excerpts, and source excerpts.
- `Lesson/Lesson_LivingProcess_Foundation.md`
- `Lesson/Lesson_LPFastFix_Workflow.md`
- `Lesson/Lesson_LPFastFix_Manager_QueueIntake.md`
- `Lesson/Lesson_LPFastFix_Manager_StatusReport.md`
- `Lesson/Lesson_Raptor_SpecialistEvidence.md`
- `Dashboard/WorkspaceConfigs/LPFastFix.json`
- `Brain/LPFastFix_Pipeline/queue.json` as previously attached in this session.
- The supplied `RaptorRails.cs` and `AgentResponseProtocolHandler.cs` excerpts.

I did **not** inspect the complete parser call graph, runtime ledger, MIME-assignment code, or live UI state. Those conclusions remain bounded.

## 1. Root-cause assessment

### Confirmed

- **Metadata/process:** The workflow contains overlapping responsibilities for startup, mapping, routing, persistence, delivery, review, acceptance, and stopping. Several amendments improved specific observed pauses, but the growing workflow is now acting as a procedural program implemented in prose.
- **Agent reasoning/metadata:** Q-046 was not completed because the agent followed acceptance-shaped guidance without correcting the underlying discovery problem. The missing `Dashboard/` prefix was a concrete path-derivation error, not proof that another lesson or source map is required.
- **Runtime/parser:** Four `replace_file` submissions were malformed before execution. The recorded extra closing brace is sufficient to explain those attempts’ parse failure. The parser then returned a generic correction rather than the syntax location or error category.
- **Evidence/transport:** Artifact persistence, command admission, message delivery, provider acceptance, recipient receipt, review, and human acceptance are distinct states. The Q-046 artifact-existing observation and the uncertain corrected-result delivery are not contradictory once those states are separated.
- **Attachment handling:** `AgentView.xaml` was rejected locally by the adapter based on MIME/type classification. The evidence does not establish an OpenAI-side rejection or prove the correct fix.
- **Human direction:** Human selection and acceptance are legitimate gates. Repeated human prompting for path discovery, reviewer continuation, parser diagnosis, or machine-observable receipts is avoidable intervention.

### Hypotheses requiring source inspection

- The exact raw-output call site where a pre-admission validation rail can run.
- Whether `BeforeCommand` receives raw text or only a deserialized command. If the latter, it cannot diagnose malformed JSON.
- The root cause of restart/recovery failing to surface Q-046.
- Whether origin attribution is lost during message construction, persistence, rendering, or LLM-context assembly.
- Whether XAML MIME assignment, rather than the adapter allowlist, is the smallest attachment fix.

### Bad or overstated prior recommendations

- **More workflow amendments:** They address symptoms and increase instruction precedence/conflict risk. They should not continue as the primary repair strategy.
- **A mandatory source map:** Not justified yet. The existing generated inventory may be sufficient if it is discoverable and path semantics are handled correctly.
- **Automatic JSON repair or replay:** Unsafe. The system should provide precise diagnostics and permit bounded, already-authorized correction, but never silently repair or replay an action.
- **Treating a handler receipt as end-to-end delivery proof:** Incorrect; however, logged recipient inbound evidence should be retained and attributed rather than dismissed as “not proven.”
- **Treating Q-047 attribution as the same problem as Q-027 delivery:** They are related observability concerns but require separate state and identity fields.
- **Reopening accepted sync/reset work:** The handoff provides no evidence that those are the current intervention-loop blocker.

## 2. Metadata consolidation plan

### Keep, with narrow responsibilities

1. **`Lesson/Lesson_Raptor_StartupOrientation.md`**
   - Keep action-marker syntax, persistence-versus-emission distinction, retrieval rules, and “no action before authorization.”
   - Remove duplicated workflow-specific routing, handoff, and recovery detail if present in the effective production version.
   - It should define protocol safety, not LPFastFix orchestration.

2. **`Lesson/Lesson_LivingProcess_Foundation.md`**
   - Keep authority boundaries, focus/role/job distinction, Pin It, evidence-state distinctions, and finish-current-work behavior.
   - It should remain the common policy layer.

3. **`Lesson/Lesson_LPFastFix_Workflow.md`**
   - Reduce it to one selected-job contract:
     - exact selected item;
     - configured destinations;
     - objective and scope;
     - required inputs/artifact;
     - one authorized specialist-to-reviewer continuation;
     - human acceptance;
     - stop conditions for genuine authorization, access, conflict, or uncertain replay.
   - Remove repeated restatements of startup syntax, generic evidence rules, and every possible failure wording.

4. **Manager queue lessons**
   - Keep queue authority, preservation of original work versus acceptance criteria, targeted transition rules, and status reconciliation.
   - Do not make queue-intake or status lessons carry runtime routing logic.

5. **Specialist evidence lesson**
   - Keep the minimal artifact/result/limitations/return contract.
   - Avoid requiring duplicate artifacts or paperwork for simple work.

### Replace the workflow’s repeated gate language with one short rule

> After the human names exactly one queue item and directs continuation, Manager may execute only that item’s configured workflow. Already-authorized specialist handoff, required evidence persistence, and mapped independent review continue without another human prompt. Stop only for missing or contradictory mapping, unavailable access or destination, failed/uncertain persistence or delivery, conflicting review, human acceptance, or possible replay/side effect.

This preserves human control while eliminating the repeated “ask again before reviewer / ask again before ordinary continuation” pattern.

### Configuration, selected item, and application ownership

- **Workspace configuration:** agent names, lane, pause state, and role defaults only. Membership is not availability.
- **Selected queue item/job:** objective, scope, acceptance criteria, required inputs, run directory, and return destination.
- **Lessons:** human authority and reusable behavioral/evidence contracts.
- **Raptor application:** raw-command validation, parser diagnostics, provenance, delivery receipts, MIME policy, durable state, and replay prevention.
- **Legacy `Jobs/Job_LPFastFix_Manager.json`:** leave unchanged and treat as historical/staged unless an active call site proves otherwise. Do not harmonize it merely because it differs from the conversational path.

The current `Q-046` wording is too acceptance-oriented for corrective work. Its next action should eventually state both the discovery/correction objective and the acceptance condition, but that is a queue change requiring separate authorization.

## 3. Application repair order

I would change the proposed order slightly:

### 1. Trace and repair raw-candidate command validation first

This is the smallest direct reduction in repeated human intervention and protects every later live test.

- Find the actual raw agent-output admission point.
- Validate marker boundaries, JSON syntax, command name, payload shape, and command-specific fields before admission.
- Return structured diagnostics: error kind, position, and expected shape.
- Do not auto-correct, execute, or replay.
- Preserve the current accepted handling of literal delimiters and valid commands.
- Define a bounded correction policy tied to the existing authorization; exhaustion becomes a hold with evidence.

This should be an application rail or parser-adjacent validator, not another lesson. The supplied excerpts do not prove the correct hook, so implementation readiness is **NOT PROVEN** until the call path is inspected.

### 2. Fix XAML only to the observed scope

Trace `AttachmentItem`/`LibrarianService` MIME assignment into `ChatGPTAIService.AddAttachmentAsync`. If XAML is deliberately a text attachment, classify it as text through the normal type path; otherwise add a narrowly scoped, tested XAML policy. Do not accept arbitrary extensions or fake MIME types.

This is a prerequisite for a useful real workflow test, but it need not precede deterministic parser tests.

### 3. Run one controlled end-to-end workflow

Use one already-authorized, representative queue item after the above fixes. Do not introduce Q-048 or infer authorization from the handoff.

### 4. Repair attribution and correlated delivery evidence

Q-047 and Q-027 should follow the basic workflow path. They are important observability repairs, but neither should block deterministic parser validation. Preserve separate fields for sender identity, admission, execution, persistence, provider receipt, recipient receipt, review, and acceptance.

### 5. Investigate durable job continuity

Only after inspecting actual startup/recovery paths should Q-002/Q-035 evidence be generalized into a repair. The desired behavior is to surface the exact last confirmed selected job and pending action without replaying it or requiring manual reorientation.

### 6. Execute Q-026-style lifecycle validation last

Q-026 is a regression/acceptance exercise, not the first repair. It should be run only after the narrow blockers and their evidence are complete.

## 4. Minimal validation plan

Use deterministic tests first, then one live run:

1. Fresh startup retrieves the common, Manager, workflow, configuration, and queue sources without a corrective prompt.
2. Human names exactly one authorized item and directs continuation.
3. Manager performs no second gate for ordinary authorized specialist → evidence → reviewer continuation.
4. Malformed JSON:
   - extra brace;
   - truncated JSON;
   - missing command;
   - invalid payload;
   - invalid route.
   
   Each is rejected before admission with a precise diagnostic and no execution.
5. Valid JSON, including literal command-marker-like delimiters inside JSON strings, remains accepted exactly as before.
6. Rejected commands are never automatically replayed.
7. Unsupported XAML is rejected or accepted according to a deterministic, narrowly scoped MIME rule, with provider/adapter outcome recorded.
8. A bounded recovery attempt proceeds only within the original authorization; exhaustion produces a clear hold.
9. One real Manager → `TARS2` → `Spock2` flow demonstrates:
   - sender provenance;
   - valid command admission;
   - specialist artifact persistence;
   - route/recipient evidence;
   - independent review;
   - planned human acceptance.
10. Do not claim queue completion or reconciliation until human acceptance and all required evidence are separately confirmed.

This test does not prove universal concurrency, provider reliability, restart recovery, or UI-click certainty.

## 5. Next single action for CMH

**Authorize one narrowly scoped source investigation and deterministic test task: trace the raw agent-output path into `AgentResponseProtocolHandler`, identify the earliest pre-admission validation point, and define the smallest diagnostic-only JSON validation rail with tests for the four malformed submissions and valid literal-delimiter commands.**

Rationale: this directly addresses the repeated intervention loop, is independent of speculative metadata rewrites, preserves no-replay safety, and establishes the correct application boundary before any further lesson amendment or live retest.

**Genuine blockers:** the supplied excerpts do not establish the active raw-output call site or prove the correct rail hook. The complete parser call graph is required for implementation, specifically beginning with:

- `Dashboard/Engines/AgentResponseProtocolHandler.cs`
- its callers in `Dashboard/Engines/AgentEngine.cs`, `Dashboard/ViewModels/AgentViewModel.cs`, and relevant backchannel handlers.

No file modification, queue change, dispatch, retry, acceptance, or completion is recommended by this review.
