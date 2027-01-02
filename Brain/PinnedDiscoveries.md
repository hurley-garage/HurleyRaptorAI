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


## Discovery 5 - Repository security screening and credential protection

### Origin

CMH-directed repository security investigation, December 29, 2026.

### Confirmed observations

- Initial screening of 31 unpublished Raptor evidence files found no
  candidate credentials. Local Windows paths were identified as
  privacy information rather than authentication secrets.
- Repository history screening examined 63 commits, including
  55 commits reachable from the recorded public main reference.
- Raptor uses Windows DPAPI with CurrentUser protection for API keys
  saved through its configuration interface.
- Targeted configuration history screening identified 3,748 empty
  API key occurrences and 500 DPAPI-format occurrences, including
  repeated historical versions. No unclassified nonempty API key
  values were detected in the inspected configuration fields.
- These results are pattern-based evidence, not a comprehensive
  security certification or cryptographic verification.

### Implemented utility

- ScanRaptorSecurity.ps1 provides Working, Staged and History modes.
- Read-only screening reports candidate locations, reasons and
  recommended resolutions without displaying credential values.
- UTF-16 receipt handling corrects omissions in the earlier scanner.
- Working-mode execution inspected 429 text files, reported
  13 security candidate groups and 17 privacy candidate groups,
  and explicitly identified 21 skipped binary files.
- No repository modifications or network operations were reported.
- Staged and History modes require local execution validation.

### Fallout and follow-up research

- SEC-01: Investigate incorrect DPAPI classification in the reusable
  scanner. It reported zero protected matches despite the targeted
  configuration scan identifying 12 current DPAPI-format values.
  Possible JSON escaping of Base64 content requires investigation.
- SEC-02: Refine connection-string detection to distinguish actual
  credentials from password-field assignments in application code.
  Inspect AgentConfigurationView.xaml.cs lines 73, 75, 77 and 79.
- SEC-03: Review DecryptOrLegacy behavior. Failed DPAPI decryption
  currently returns the original stored value, making legacy
  plaintext indistinguishable from incompatible ciphertext.
  Consider explicit credential format identification and safer
  failure handling without breaking existing configurations.
- SEC-04: Review whether published agent configuration templates
  should contain empty credential fields instead of encrypted
  machine-specific values. Evaluate configuration separation,
  migration and portability before making changes.
- SEC-05: Extend security screening to ZIP evidence and log archives.
  Current binary exclusions leave archive contents unexamined.
- SEC-06: Validate all scanner modes with synthetic positive and
  negative fixtures, including UTF-8, UTF-16, JSON-escaped values,
  staged-only changes, historical credentials and binary exclusions.
- SEC-07: Review existing operational PowerShell utilities for
  consistent user-facing parameters, documentation, diagnostics,
  safety checks and explicit limitations. Preserve current behavior
  until changes are individually reviewed and validated.
- SEC-08: Consider incorporating manual security screening into
  the lightweight LP development process before publishing.
  No automatic Git hooks or enforcement have been authorized.

### Scope and authority

These discoveries are recorded for future investigation and
prioritization. They do not authorize application changes,
credential rotation, Git history rewriting, automated enforcement,
or removal of historical evidence.

Security investigation does not constitute acceptance of the
outstanding Raptor intervention and durable recovery live validation.


## Discovery 6 - Evidence continuity across reset boundaries

- Observation: ResetRaptorCleanRun.ps1 verifies current log content
  but does not verify complete run-folder evidence coverage before
  archiving the working evidence ZIP and establishing a new cutoff.
- Evidence: Five pre-reset Raptor development artifacts were absent
  from the current working ZIP and had no exact matching copies in
  the inspected historical archives. The files remain preserved
  locally and in GitHub.
- Follow-up: Investigate a reset preflight check that rejects
  incomplete or stale evidence. Preserve historical archives.
- Origin: CMH-supervised evidence refresh investigation,
  December 29, 2026.
- Status: Pinned for later investigation. No reset changes authorized.
  Current scope remains shared asset coverage in RefreshRaptorEvidence.ps1.
## Discovery 7 — Authorized additional read-only artifact roots

- **Observation:** Retrieval of the authorized G: collaboration receipt path returned `path_denied` because Raptor currently restricts artifact retrieval to its configured `RootPath`.
- **Origin:** Current Doc consultation, following attempted retrieval of a supporting receipt from `G:\My Drive\RaptorCollaboration\Downloads`.
- **Available evidence:** Retrieval response reporting `path_denied`; configured-root restriction described by CMH.
- **Relevance/potential improvement:** Consider a metadata-driven mechanism for explicitly authorized additional read-only file-access roots, such as approved collaboration folders, while preserving existing security boundaries.
- **Scope status:** Future enhancement; no implementation or promotion authorized.
- **Limitations/uncertainty:** No design, security review, implementation or runtime validation performed.
- **Follow-up/harvest note:** Review separately with explicit authorization and preserve the current configured-root protections.
## Discovery 7 closure

- **Disposition:** `CLOSED`
- **Rationale:** Raptor works directly on `C:`. The `G:` location is solely a collaboration mirror for external assistants, not an authorized Raptor filesystem root.
- **Decision:** No application changes or additional read-only root mechanism are needed.
- **Origin:** Human direction following the read-only investigation.
- **Evidence:** `Dashboard/Engines/AgentBackchannelCommandHandler.cs` (`TryResolveRepositoryReadFile()`); `Dashboard/Engines/AgentEngine.cs` (`GetRootDirectory()`); current collaboration/access decision.
- **Limitations:** This closure records the decision and does not alter or remove the original discovery entry.
- **Follow-up:** None unless the collaboration architecture or Raptor’s direct operating location changes.
## Discovery 7 disposition — closed

- **Disposition:** Closed by CMH.
- **Reason:** Raptor does not need G: collaboration-folder access. The existing configured `RootPath` security boundary is sufficient.
- **Preservation:** The original observation and retrieval failure remain unchanged as historical evidence.
- **Implementation status:** No implementation, access expansion or promotion authorized or performed.
- **Related limitation:** Supporting receipts outside the configured root remain inaccessible through Raptor retrieval, by design.
- Observation: A restart with a persisted hold required TARS2 to be manually reoriented, indicating that startup recovery did not provide a durable, human-authorized recovery context before normal agent interaction resumed.
- Origin: Consultant investigation request, 2025-? date not confirmed; date omitted rather than invented.
- Available evidence paths: "Lesson/Lesson_Raptor_StartupOrientation.md", "Lesson/Lesson_LivingProcess_Foundation.md", active run directory "Brain/LPFastFix_Pipeline/runs/fastfix_live_001"; implementation and persisted-hold artifacts not yet retrieved.
- Relevance / potential improvement: Add a reusable startup recovery handoff record or recovery-context envelope that is persisted with the hold and automatically presented on restart as a read-only pending-recovery state. It should identify the hold, prior objective, evidence boundary, required human authorization, and explicitly disabled replay actions. This would remove dependence on conversational reorientation while preserving human control.
- Scope status: Discovery and design recommendation only; not authorized for implementation, replay, transition, acceptance, or workflow change.
- Limitations / uncertainty: The exact root cause remains unverified until the existing startup, persistence, and recovery implementation is traced. The design must ensure stale, malformed, or ambiguous recovery records fail closed and require human review.
- Follow-up / harvest note: Inspect the startup/recovery path and persisted-hold schema when authorized; compare whether the recovery context is absent, not loaded, or discarded before the first post-restart interaction.

The discovery append has been issued to `Brain/PinnedDiscoveries.md`. I will wait for persistence confirmation before treating it as recorded.
- Observation: Agents know the approved file-retrieval mechanisms but lack a reliable, project-specific map from investigation concerns to repository-relative source and evidence paths.
- Origin: Consultant interaction during the TARS2 persisted-hold recovery investigation.
- Available evidence paths: "Lesson/Lesson_Raptor_StartupOrientation.md", "Lesson/Lesson_LivingProcess_Foundation.md", active run directory "Brain/LPFastFix_Pipeline/runs/fastfix_live_001", and the preceding discovery in "Brain/PinnedDiscoveries.md".
- Relevance / potential improvement: This path-knowledge gap causes avoidable human intervention before investigation can begin and increases the risk of guessed or incorrect paths.
- Simplest reusable recommendation: Maintain one canonical, repository-relative workspace source map indexed by concern or subsystem, with entries for startup, persistence, recovery, queue, workflow, and run evidence. Include each artifact's path, purpose, ownership, and whether it is authoritative. Make that map part of standard startup retrieval for investigative roles, while keeping retrieval read-only and requiring explicit authorization for any resulting action.
- Scope status: Discovery and recommendation only; no implementation, file restructuring, dispatch, or workflow change authorized.
- Limitations / uncertainty: The map's location, maintenance owner, and authoritative source hierarchy are not yet established. It must avoid stale duplicate indexes and should identify when an entry is unknown or needs confirmation.
- Follow-up / harvest note: Define the canonical map and maintenance responsibility during a separately authorized process-design task; use it to locate the TARS2 startup, persisted-hold, and recovery artifacts before drawing a root-cause conclusion.

The knowledge-gap discovery append has been issued to `Brain/PinnedDiscoveries.md`. I will wait for persistence confirmation.
- Observation: After restart, Scotty2 did not recognize Q-046 as the unfinished selected work and presented the queue for a new selection.
- Origin: Consultant observation reported in the current human direction.
- Available evidence paths: Current consultation context; no repository artifact path was provided.
- Relevance / potential improvement: Identifies a continuity gap in preserving and restoring the selected unfinished work across restart. Recovery should surface Q-046 for continuity while preserving the requirement for human authorization before resuming or taking action.
- Scope status: Discovery only; no workflow, queue, authorization, or implementation change is authorized.
- Limitations / uncertainty: The restart state, persistence mechanism, and exact recovery behavior were not independently inspected.
- Follow-up / harvest: Review restart and selected-work persistence behavior when separately authorized; retain the human authorization gate.
- **Observation:** Q-046’s corrected specialist artifact persistence is confirmed, but authorized delivery from `TARS2` to `Scotty2` remains **NOT PROVEN**. The incoming handoff contains the artifact, persistence acknowledgment, emitted-route information, and subsequent review results, but no independent route-level delivery receipt tied to sender, recipient, artifact identity, and delivery status.
- **Origin:** Q-046 authorized-delivery verification.
- **Evidence paths:** `Brain/LPFastFix_Pipeline/runs/fastfix_live_001/Q-046_SpecialistEvidence.md`; `Brain/LPFastFix_Pipeline/runs/fastfix_live_001/Q-046_SubsequentIndependentReview.md`; `Brain/LPFastFix_Pipeline/queue.json`; `Lesson/Lesson_LPFastFix_Workflow.md`; `Lesson/Lesson_Raptor_SpecialistEvidence.md`.
- **Relevance / relationship to Q-027:** This is a concrete Q-046 instance of the Q-027 concern—reliable acknowledgment delivery and detection/reporting of skipped or failed notifications—without extending application authorization or command-chain bounds.
- **Scope status:** Discovery only; pinned as a follow-up observation, not a queue item, implementation, retry, route change, acceptance, transition, completion, or reconciliation.
- **Limitations / uncertainty:** Current-conversation attachment availability and reported persistence do not prove authorized route delivery. No transport-level receipt, correlation ID, recipient acknowledgment, or independent filesystem/route inspection is available.
- **Follow-up / harvest:** Consider during Q-027 review; preserve the Q-046 stop condition and do not infer delivery or automatically retry.
- **Observation:** Repeated Q-048 queue-intake `replace_file` submissions were rejected before execution as lacking a recognized `command` field or actionable payload, despite using the documented `replace_file` schema and complete queue replacement content. The queue remains unchanged and Q-048 is not persisted.
- **Origin:** Manager Scotty2, Q-048 queue intake.
- **Evidence paths:** `Brain/LPFastFix_Pipeline/queue.json`; the rejected Q-048 replacement-command attempts in the current Manager session.
- **Relevance / potential improvement:** Add a deterministic pre-acceptance validation rail that parses and validates the complete action-marker command before emission, including marker boundaries, recognized command name, payload shape, root-relative path, complete replacement content, JSON validity, and balanced delimiters/braces.
- **Scope status:** Discovery/recommendation only; no parser, lesson, queue, or workflow change is authorized by this entry.
- **Limitations / uncertainty:** Persistence of the attempted Q-048 replacement was never confirmed. The precise parser rejection cause remains unisolated; the repeated failures are evidence of a validation or boundary defect, not proof of one specific implementation fault.
- **Follow-up:** Investigate the pre-acceptance validation rail and then retry Q-048 only after validating the corrected replacement command, specifically checking the extra closing brace identified in the latest command.
Observation: OpenAI model discovery, model switching, and reasoning configuration gaps are present in the inspected ChatGPT integration.
Origin: Consultant discovery review requested by the human.
Available evidence:
- Dashboard/Services/AIServices/ChatGPTAIService.cs
- Dashboard/ViewModels/AgentViewModel.cs
Confirmed code behavior:
- ChatGPTAIService.GetAvailableModelsAsync requests /v1/models when an API key is present, filters IDs to gpt-* models while excluding realtime, audio, image, moderation, search, and deprecated identifiers, and returns a hard-coded fallback list of gpt-5.6-sol, gpt-5.6-terra, and gpt-5.6-luna when credentials are absent, the request fails, the response is malformed, or no filtered models remain.
- The fallback model names and the preferred-model ordering are application-defined; their actual availability was not verified at runtime.
- ChatGPTAIService stores the selected model in readonly _model during construction, using settings.ChatGPT.SelectedModel or the default gpt-5.6-luna. Its Responses API request uses that value as model.
- AgentViewModel.SelectedModel persists the selected value into the active provider settings, but the active-service SetModel call is made only for BaseGeminiAIService. No equivalent ChatGPT model mutation is present. Service replacement can occur through SaveConfiguration(replaceService: true), but selection alone does not establish effective live switching for an existing ChatGPTAIService instance.
- The ChatGPT Responses API request body contains model, input, store, and optionally previous_response_id. No explicit reasoning or reasoning-effort configuration is supplied or exposed in the inspected code.
Unverified runtime behavior:
- Whether /v1/models succeeds with the configured credentials and what models it returns.
- Whether the fallback identifiers are accepted by the deployed OpenAI endpoint.
- Whether changing SelectedModel through the UI is followed by service reinitialization in actual use, and therefore whether the active ChatGPT request changes models.
- Whether any external configuration, binding, or provider behavior supplies reasoning settings outside these inspected files.
Relevance / potential improvement: Provide reliable, credential-aware model discovery; make model selection effective for the active ChatGPT service and persist it consistently; and expose explicit reasoning-effort configuration that is included in supported Responses API requests.
Scope status: Discovery only. No implementation, queue change, or runtime verification performed.
Limitations: Review was limited to the two supplied source files; no build, execution, API call, UI inspection, or broader configuration review was performed.
Follow-up / harvest note: Human or authorized implementation work should define supported-model validation, live/reinitialized ChatGPT switching semantics, and the reasoning configuration contract before changing code.
Observation: Raptor has an opportunity to extend multi-agent collaboration across heterogeneous OpenAI, Anthropic, and Gemini API models.
Origin: Consultant discovery request based on the current external collaboration between ChatGPT, Claude, and Gemini.
Available evidence:
- Current human-relayed collaboration involving ChatGPT, Claude, and Gemini, as described in this consultation.
- No repository implementation or runtime evidence was inspected for this discovery.
Relevance / potential improvement: Treat the existing ChatGPT, Claude, and Gemini collaboration as a reference model for evaluating heterogeneous teams within Raptor. Potential evaluation dimensions include complementary provider and model strengths, independent review and dissent, configurable reasoning effort, and provider usage costs. A future design could assess how roles, handoffs, evidence, and review quality vary across providers without assuming that one model is authoritative.
Confirmed scope boundary: This is a discovery opportunity only. Existing role ownership, workflow mappings, authorization gates, access boundaries, queue ownership, and specialist responsibilities remain unchanged.
Unverified behavior: No claims are made here about current Raptor support, provider capabilities in a specific deployment, comparative model quality, reasoning controls, pricing, latency, or runtime interoperability.
Limitations: The observation is based on the described external collaboration and was not validated through code inspection, API calls, cost measurement, or execution.
Follow-up / harvest note: Evaluate as a separately authorized design or research effort before proposing implementation, workflow changes, provider routing, or queue work.
Observation: Living Process roles, responsibilities, and workflows should remain independent of AI providers, model identities, and reasoning levels.
Origin: Consultant design-principle discovery requested by the human.
Available evidence:
- Lesson/Lesson_LivingProcess_Foundation.md, which distinguishes agent focus, workspace process role, and job responsibility, and preserves authorization and workflow boundaries.
- Current consultation request defining provider, model, and reasoning-level independence as a principle to test.
Design principle: An agent should be able to change AI provider, model, or reasoning level without requiring changes to its role lessons, workflow definitions, job responsibilities, or authorization boundaries. Provider- and model-specific capabilities should be handled as bounded implementation or configuration concerns rather than redefining process authority.
Validation need: Test provider and model substitutions while holding role lessons, workflow definitions, objective scope, evidence contracts, authorization gates, and return destinations constant. Check that the agent remains correctly scoped and that differences in capability or reasoning configuration are surfaced as evidence or limitations rather than silently changing responsibilities.
Status: Proposed design principle to be tested; not an established capability.
Limitations: No implementation, provider substitution, model comparison, runtime test, workflow execution, or authorization audit was performed.
Scope status: Discovery only. Existing role ownership, workflow mappings, authorization boundaries, queue ownership, and specialist responsibilities remain unchanged.
Follow-up / harvest note: Define an authorized validation scenario and acceptance evidence before treating provider/model independence as demonstrated.
### Discovery: Per-response model and reasoning-effort attribution

- **Observation:** Investigate displaying and recording the model and reasoning effort associated with each agent response in chat views and logs. Preserve attribution as recorded for each response so live model or effort changes do not relabel earlier responses.
- **Origin:** Human-directed Consultant discovery in `Brain/LPFastFix_Pipeline/runs/fastfix_live_001`.
- **Available evidence:** The consultation request identifies Q-047 as related message-origin work. No Q-047 artifact or provider response samples were supplied for review.
- **Potential improvement:** Track requested and provider-confirmed values separately for both model and reasoning effort. Use provider-confirmed values where available; otherwise show the confirmed value as unknown or unreported. Do not present requested values or current settings as historical facts.
- **Scope:** Discovery only. No implementation or queue change.
- **Limitations and follow-up:** Provider metadata availability and meaning are unverified. Review alongside Q-047 to see whether the two can share a per-response provenance record while keeping message origin distinct from model and effort attribution.
## Provider retry diagnostics lost at the overall deadline

- **Observation:** During Turn Integrity 1A live validation, Gemini requests timed out in both Raptor and a direct API test. A later direct request returned HTTP 503. The configured endpoint was verified against Google’s documentation.
- **Origin and evidence:** Turn Integrity 1A live validation in `Brain/LPFastFix_Pipeline/runs/fastfix_live_001`. No specific logs or request traces were supplied. The later 503 is evidence of provider unavailability for that request, not proof that it caused the earlier timeouts.
- **Follow-up to investigate:** Keep the overall deadline as the terminal outcome, but report the last observed provider or transport error separately, with the attempt count, retry reasons, and whether the deadline expired during an in-flight attempt or backoff. Use sanitized diagnostics and distinguish observed signals—such as a provider 503, an authentication rejection, a transport failure, or an application error—from an unknown cause. If no provider response arrived, say so explicitly.
- **Scope and safeguards:** Discovery only. Any future diagnostic change must preserve the existing timeout, Stop, hold, and no-replay safeguards. Recording retry context must not initiate another attempt or change request behavior. No implementation or queue changes.
## Hurley Garage — Living Process GitHub link

- **Observation:** Add a second GitHub link to the main Hurley Garage website’s `index.html`, alongside the existing HurleyRaptorAI GitHub link. Preserve the existing design and links.
- **Origin:** Human-requested website follow-up.
- **Evidence:** Website source: `G:\My Drive\hurley-garage-assets\hurley-garage-site\index.html` (provided, not inspected).
- **Proposed link:** [Living Process — Framework & Architecture](https://github.com/hurley-garage/HurleyRaptorAI/blob/main/docs/living-process.md)
- **Purpose:** Give visitors direct access to both the Living Process philosophy and Raptor, its working implementation. Process > Tool.
- **Scope and follow-up:** Outside Increment 1B. Record only; defer website edits and Netlify deployment until separately authorized.
## Increment 1A — Live provider validation

- **Origin:** Human-reported live validation through Raptor at baseline commit `b8a7710`.
- **Results:** OpenAI GPT-6.2 Sol previously returned `OPENAI-PASS`. Gemini Helium and Claude Opus 4.8 completed startup, normal conversation, Stop, recovery conversation, and the final `Held - Recover` → `Hold` transition. No replay of the canceled request was observed. All three providers demonstrated live conversational connectivity through Raptor.
- **Evidence:** `Downloads/ProviderValidation_20261230_200223`. All four copied logs passed source-to-destination SHA-256 verification. ChatGPT reviewed all four logs and the UI screenshots; recovery button transitions were verified visually. These findings are recorded as reported, not independently reverified for this pin.
- **Earlier failures:** Claude had insufficient API credits and worked after $5 was added using the existing API key. Earlier Gemini Flash requests timed out; Helium worked.
- **Separate follow-ups:** Support evidence refresh for newly created workspaces without losing workspace isolation; review Claude’s startup identity wording; improve provider model discovery, reasoning effort controls, and diagnostics.
- **Scope:** Record only. No changes to production code, settings, or runtime state. These follow-ups do not expand Increment 1B.
## Hurley Garage website — Independent software review and validation

- **Origin:** Human-proposed website enhancement.
- **Proposal:** Make Hurley Garage’s independent software review, testing, defect investigation, and validation work more prominent on the website.
- **Reference:** `Downloads/Hurley_Garage_Software_Review_and_Validation_Proposal.md`. The proposal is described as containing two conceptual Mermaid diagrams, proposed page content, and candidate case studies drawn from Raptor development. The document was not inspected for this pin.
- **Website backlog:** Review the proposal, decide which content and case studies to publish, and consider implementation as separately authorized website work. This pin records a backlog candidate only; it does not create or modify a queue item.
- **Scope:** Discovery only. Do not modify or deploy the website or interrupt current Raptor development.
## Agent Session Reset and Context Management

- **Origin:** Human-requested future discovery.
- **Open question:** Does the existing **Clear** button clear only the visible conversation, or does it also reset the context used by the provider and clear locally retained conversation history? Current behavior has not been verified; no supporting artifacts were supplied.
- **Concept for future review:** Consider an explicit **New Session** capability that starts an agent with fresh conversational context without restarting Raptor, while preserving agent identity, configuration, persistent knowledge, durable queues, logs, and recovery safeguards.
- **Potential benefit:** Support independent review cycles, reduce accumulated context, and potentially lower API costs.
- **Scope:** Discovery only and separate from Increment 1B. Record for future investigation; no implementation is authorized.
## Fresh-session handoffs using persistent artifacts

- **Observation and potential improvement:** Compare a fresh session that resumes from persistent handoff artifacts with a continued session on equivalent work. Compare output quality, time to resume and complete the work, reported provider usage, and continuity of objectives, evidence, and pending decisions.
- **Origin and evidence:** CMH discovery-capture request. Related: the existing “Agent Session Reset and Context Management” entry and the run’s `docs/Raptor_Session_Handoff.md` and `docs/Raptor_Updated_TODO.md`. This pin is about measuring handoff effectiveness, not adding a New Session feature.
- **Scope, limitations, and follow-up:** Discovery only. No comparison has been run; define comparable scenarios and measures if separately authorized.

## Independent reviews before sharing conclusions

- **Observation and potential improvement:** Have each reviewer record findings from the same underlying evidence before seeing other reviewers’ conclusions. Share the findings afterward for reconciliation, preserving disagreements and changes of view.
- **Origin and evidence:** CMH discovery-capture request. Existing pins recognize independent review but do not capture this sequencing rule. No review transcripts were supplied.
- **Scope, limitations, and follow-up:** Discovery only; no review procedure changed. Consider the sequence in a later supervised comparison.

## Human oversight with minimal conversational interference

- **Observation and potential improvement:** Let authorized agent conversations proceed without unnecessary human interjections while keeping the exchange visible and preserving human approval gates, escalation, and the ability to stop the work.
- **Origin and evidence:** CMH discovery-capture request. Related authority guidance: `Lesson/Lesson_LivingProcess_Foundation.md`. No comparative conversation records were supplied.
- **Scope, limitations, and follow-up:** Discovery only; no oversight or authorization changes. Clarify when intervention is required versus optional before evaluating the practice.

## Metadata-first investigation of pipeline failures

- **Observation and potential improvement:** Begin with available run identifiers, timestamps, stage and outcome metadata, and receipt references. Use those signals to narrow which logs or artifacts need inspection; do not infer root cause from metadata alone.
- **Origin and evidence:** CMH discovery-capture request. No specific failed run or diagnostic artifact was supplied for this pin.
- **Scope, limitations, and follow-up:** Discovery only; no investigation or retry initiated. Evaluate the approach on a separately authorized failure review.

## Separate review of validation and production promotion scripts

- **Observation and potential improvement:** Review validation and production promotion scripts separately, with distinct findings and evidence. A validation-script review should not stand in for review of the promotion script or its production controls.
- **Origin and evidence:** CMH discovery-capture request. The Increment 1B receipts `VALIDATION_REPORT.txt` and `promotion_receipt_223005.txt` are cited in the run’s `docs/Raptor_Session_Handoff.md`. Neither script nor receipt was inspected for this pin.
- **Scope, limitations, and follow-up:** Discovery only; no review, execution, or promotion initiated. Consider separate review records when authorized.

## Repeatable development demonstrations with inspectable receipts

- **Observation and potential improvement:** Record the baseline, prerequisites, steps, expected and observed outcomes, and evidence references so another reviewer can inspect the receipts without relying on the presenter’s account and can repeat the demonstration when authorized.
- **Origin and evidence:** CMH discovery-capture request. The Increment 1B closeout in the run’s `docs/Raptor_Session_Handoff.md` is a reference for receipt citation, not proof of repeatability.
- **Scope, limitations, and follow-up:** Discovery only; no demonstration was run or repeated. Consider a small example with independently inspectable receipts.

## Increment 1B reconciliation follow-ups — FU-1 and FU-2

- **Observation:** FU-1 records an inherited repository resolver existence-probe issue behind junctions. FU-2 records an improvement to per-path refusal assertions.
- **Origin and evidence:** CMH identified both items in the Increment 1B reconciliation report. The report path was not supplied and the report was not inspected for this pin.
- **Relevance and follow-up:** Preserve both identifiers for later review against the reconciliation report. This pin does not reopen Discovery 7 or propose expanding repository access.
- **Scope and limitations:** Discovery only. No reproduction, assertion changes, or resolver changes were performed.

## Architecture documentation for completed attachment integrity changes

- **Observation and potential improvement:** Update the architecture documentation to describe the attachment integrity behavior delivered in Increment 1B, distinguishing shipped behavior from open follow-ups.
- **Origin and evidence:** CMH discovery-capture request; commit `87d2cce` and the run’s `docs/Raptor_Session_Handoff.md` and `docs/Raptor_Updated_TODO.md` are closeout references. The architecture documents were not identified or reviewed for this pin.
- **Scope, limitations, and follow-up:** Discovery only. Identify the authoritative architecture document and verify the shipped behavior before any separately authorized edit.

## Clarification linked to the existing active-workspace initialization regression

- **Observation and potential improvement:** Clarify whether a paused workspace should prevent agent startup initialization, prevent only work execution, or affect both. Document the intended distinction before interpreting startup behavior.
- **Origin and evidence:** CMH discovery-capture request. The existing “Active workspace initialization regression” entry records the Paused-to-Active workaround and links to `BUG-001`; this clarification does not duplicate that regression.
- **Scope, limitations, and follow-up:** Discovery only. Intended semantics and runtime behavior were not independently verified. Review the clarification alongside the existing entry without creating a separate defect item.
### BUG-001 — Supplemental observation

- **Human report:** After clearing Spock2, the human switched the workspace to **Paused**, and initialization appeared to occur. The human also reported accidentally initiating startup twice.
- **Evidence and limits:** The report establishes the observed sequence, not its cause. It does not establish whether clearing Spock2, switching to **Paused**, or either startup attempt caused initialization.
- **Scope:** Supplement to the existing BUG-001 discovery only. No separate defect, implementation, or queue change.

## Managed AI Agent Integration

- **Mode:** DESIGN_OR_INVESTIGATE
- **Status:** Future investigation. Do not interrupt LPFastFix.
- **Objective:** Investigate managed AI agents as optional Raptor collaborators alongside existing API agents.
- **Initial scope:** OpenAI Agents API and Claude Managed Agents, with extensibility to additional providers.

**Investigate:**

- Existing collaborator contracts and backchannels.
- Asynchronous execution and persistent sessions.
- Canonical LP state versus provider-managed state.
- MCP and A2A interoperability.
- Interruption, reconnection and recovery.
- Authorization, resource limits and measured costs.

**Constraints:**

- Raptor remains provider-independent.
- LP owns canonical knowledge, authorization, job state and accepted outcomes.
- Provider-managed state is non-authoritative. Its loss must not compromise LP integrity.
- Provider memories cannot silently modify accepted LP lessons.
- Existing API agents remain supported.
- Managed agents are optional and replaceable.
- No unauthorized automatic replay.
- No production Raptor code changes during investigation.

**Proof of concept:** Permit a disposable external test harness with an approved spending limit. Perform an authorized read-only tool request, simulate host interruption, reconnect, reconcile state and verify authorization and execution integrity for each provider.

**Completion:** Dated findings, supporting evidence, measured costs, risks and GO / NO-GO / DEFER recommendation.

**Dependencies:** Confirm Q-002, Q-014 and app-level human authorization requirements before production integration.

## Progressive Living Process Capabilities

- **Status:** Future product vision.
- **Guiding principle:** Start simple enough for Jennifer, but build extensibly enough for Charlie.
- **Beginner:** Natural conversation, personal copilots, everyday assistance and guided approval.
- **Intermediate:** Specialized collaborators, project workspaces, validated lessons and bounded delegation.
- **Advanced:** Dynamic agent teams, sophisticated orchestration, configurable autonomy and validated process evolution.

These are configurable capability profiles, not rigid user classifications or subscription tiers.

Users should be able to expand their capabilities without replacing their Living Process or losing accumulated knowledge.

This vision is independent of any specific provider or managed agent implementation.
- Observation: TARS2’s BUG-001 investigation was interrupted by an incomplete Claude reply after the implementation’s requested 8,192-token output cap; `ClaudeAIService.cs` rejected the response because it did not end with `end_turn`. This was not evidenced as an HTTP rejection or timeout.
- Origin: Doc’s read-only BUG-001 fallout investigation, accepted by the human as fallout findings only.
- Evidence paths: `Dashboard/Agentlogs/TARS2_chat.log`; `Dashboard/Agentlogs/TARS2_backchannel.log`; `Dashboard/Services/AIServices/ClaudeAIService.cs`; `Brain/LPFastFix_Pipeline/runs/fastfix_live_001/BUG-001_Investigation.md`.
- Relevance / potential improvement: Investigate provider output-budget handling and bounded continuation behavior so long authorized investigations remain within provider limits without treating incomplete replies as persisted work.
- Scope status: Discovery only; no corrective work authorized. BUG-001 investigation and independent review are accepted, but BUG-001 is not complete and remains `READY_FOR_STAGE_1` on hold.
- Limitations / uncertainty: The exact effective model, measured token usage, context-window data, raw request/response, and activity outside the supplied log interval remain NOT PROVEN. No replay was observed in the supplied sequence-130 evidence.
- Follow-up / harvest: Prioritize later investigation of provider/model configuration and safe bounded continuation. Do not modify application code, alter queue state, or start corrective work without separate authorization.
## BUG-001 — Claude output-token cutoff and integrity rail

- **Origin:** Doc’s read-only review of TARS2’s BUG-001 investigation, backchannel sequence 130.
- **Confirmed:** `Dashboard/Agentlogs/TARS2_backchannel.log` records a Claude `IncompleteReplyException` with reason `max_tokens` and a Raptor provider-failure intervention at 03:27:53 on 2026-12-31. `Dashboard/Agentlogs/TARS2_chat.log` retains a partial draft marked `Incomplete - not acted on`, including an append directive targeting `Brain/LPFastFix_Pipeline/runs/fastfix_live_001/BUG-001_Investigation.md`. The runtime reports that nothing in the reply was executed and the reply was not added to conversation history. The integrity rail therefore blocked the incomplete reply from executing its write directive. The expected artifact was reported `not_found`; no executed write or persistence is evidenced.
- **Configuration and limits:** `Dashboard/Services/AIServices/ClaudeAIService.cs` sets the Anthropic Messages API request’s `max_tokens` to `8192` and reads the selected model per request. `Dashboard/WorkspaceConfigs/LPFastFix.json` does not identify that model. The effective model, raw provider response, request ID, token usage, and context-window headroom are **NOT PROVEN**. The supplied backchannel log ends at the failure; it does not establish later replay, human-authorized recovery, or successful bounded resumption. Those claims need a human authorization record and correlated post-failure runtime and state evidence.
- **Future investigation:** Evaluate configurable output budgets with validated per-model bounds and a log of the effective value and its configuration source. Evaluate redacted diagnostics for resolved provider/model, requested output cap, stop reason, token usage, provider request ID, and backchannel correlation ID. Preserve the rule that incomplete replies cannot execute action markers or enter accepted conversation history.
- **Scope:** Discovery only. No implementation, retry, recovery, or queue transition authorized by this entry. `Brain/LPFastFix_Pipeline/queue.json` records BUG-001 as `READY_FOR_STAGE_1` with the next action `Hold for integration review before baseline LPFastFix pass`.
## AgentEngine — Hardcoded 120-second request timeout

- **Observation:** `AgentEngine.SendMessageAsync` uses a fixed 120-second cancellation deadline for both streamed and non-streamed requests. It links the timeout token with the caller’s cancellation token and checks for cancellation before accepting a reply.
- **Origin and evidence:** Human-directed consultation. No existing pin specifically documenting this hardcoded value was found. Source inspection of `Dashboard/Engines/AgentEngine.cs` confirmed `_requestTimeout = TimeSpan.FromSeconds(120)` and its use in `SendMessageAsync`.
- **Potential limitation:** A legitimate request that needs more than 120 seconds may have its reply rejected even if the provider eventually finishes. This is a source-confirmed limit, not an observed failure. The existing provider retry diagnostics pin does not establish that this deadline caused the timeouts it describes.
- **Scope and follow-up:** Discovery only. No runtime test or code change was performed. Defer any fix until runtime evidence shows that the fixed deadline cuts off otherwise healthy requests. Preserve Stop and late-reply rejection safeguards in any future review.


### Minimal Demonstration Development

Start with the smallest useful working experiment. Observe its
behavior and add only what demonstrated needs justify.

Observed in the successful TicTacToe learning experiment.

Reference: docs/Minimal_Demo_Development_Approach.md

Future consideration for SDLC harvesting; no current workflow changes.


## Raptor start and close events are not logged

- **Observation:** The agent logs do not show when Raptor was opened or closed. A full close and restart looks the same as switching a workspace or agent from Paused to Active, because both only log the "NEW SESSION — HARD RESET — NO MEMORY" boot prompt.
- **Origin:** Charlie, January 2, 2027, during Happy's self-saving memory test. He had fully closed and restarted Raptor, but the logs could not confirm it.
- **Evidence:** `Dashboard/Agentlogs/Happy_chat.log`; `Dashboard/App.xaml.cs` (`OnStartup` and `OnExit` write no log entry); `Dashboard/ViewModels/AgentViewModel.cs` and `Dashboard/ViewModels/WorkspaceViewModel.cs` (the Paused-to-Active path calls `BootAgent` without clearing provider history).
- **Why it matters:** Only a full restart is known from the source to start a new provider conversation. Memory and restart tests need that evidence without asking the human for screenshots.
- **Potential improvement:** Write `RAPTOR_STARTED` and `RAPTOR_CLOSED` entries with a run ID, and record the run ID and boot reason (application start, workspace activated, agent activated) with each agent boot. A start with no earlier close would show a crash or forced exit.
- **Scope status:** Enhancement pinned for follow-up. No code changed by this entry.
- **Limitations:** Based on source inspection and one test session. Nothing has been built or tested.
- **Related:** "Agent Session Reset and Context Management" above.


## new_session command: three follow-ups

- **Observation:** `new_session` works as built. Three small improvements came out of its review and were left out on purpose.
- **Lost message:** if an agent cannot find itself, the message carried by `new_session` is dropped with no log entry. Raptor's lookup includes the agent itself today, so this should not happen.
- **Log label:** one log line says `QUEUE_HANDLER_RETURNED [chat_request]` where it should say `[new_session]`, because the same command object is reused. The queue itself is not affected.
- **Who can use it:** any agent that can message another can clear that agent's conversation. Limit this once more agents join class.
- **Origin:** ChatGPT and Gemini reviews, January 2, 2027. Charlie chose to keep the change small and pin these.
- **Evidence:** `Dashboard/Engines/AgentBackchannelCommandHandler.cs` (`case "new_session"`); `Dashboard/Agentlogs/Happy_backchannel.log`, 06:51:33 to 06:51:39.
- **Scope status:** Pinned for later. No code changed by this entry.

## Living Process repair after Bubble Portal R1

- **Origin:** ChatGPT's January 2, 2027 process handoff and Claude's review at commit `ad595e9`.
- **Eleven discoveries:** (1) shared learn-to-learn, (2) shared backchannel protocol, (3) replies return to the asking agent, (4) sender identity, (5) independent discovery of project files, (6) knowledge retention, (7) builder lessons, (8) validator lessons, (9) closing the loop with the original requester, (10) fresh-session regression, (11) malformed command recovery.
- **Step 1, lessons only:** addresses 2, 3, 5, 7, 8 and 9, and parts of 1, 4, 6 and 10. Not proven until tested in fresh sessions.
- **Next, one Raptor change each, not yet authorized:** reject a `[COMMAND]` with no closing marker through the existing single-correction path (11), then show the receiver the sender and full attachment paths (4).
- **Deferred:** personal memory files for TARS7 and Spock7, until routing is stable (1, 6).
- **Observed in logs, January 1 and 2:**
  - Raptor blocks an agent on its 12th automatic turn in 10 minutes. TARS7 and Spock7 were both blocked on January 1, and each peaked at 11 on January 2.
  - After sending a peer message, an agent got no further turn. Spock7 notified TARS7 at 08:48:18 and did nothing more until Charlie prompted him at 08:49:59.
  - Peer messages reach the model labeled `USER`, with no sender.
  - Spock7 reported bare attachment filenames in three reviews. The logs show TARS7 sent full paths.
- **Concluded from reading the code, not tested:**
  - A `chat_request` with no top-level `routeto` runs on the sender itself and looks successful.
  - An agent can write its own `from` value, so sender names are not guaranteed.
  - Agents can append to `Lesson/` files. Only the lesson wording forbids it.
  - A peer message with no name in it cannot be told apart from one typed by Charlie. Keep this for the sender-identity repair (4).
- **Possible risk, not observed:** Git may change line endings on checkout, which would change file hashes used as evidence.
- **Scope:** Record only. No code change is authorized by this entry.
