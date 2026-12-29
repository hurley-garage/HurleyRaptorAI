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
