# Architecture & Concepts

HurleyRaptorAI is structured to separate human interaction from machine-to-machine coordination while keeping both inspectable.

![HurleyRaptorAI System Architecture](images/raptor-system-architecture.jpg)
*Conceptual architecture diagram. Current implementation status, evidence boundaries, and run receipts are tracked below.*

## Live Multi-Agent Collaboration

![Live Multi-Agent Collaboration — Workflow & Handoffs](images/live-multi-agent-collaboration.jpg)
*Observed handoff sequence shown with configurable example roles (Scotty3 → TARS3 ⇄ Spock3 → ChristianWolff3 → Scotty3 → WAITING_FOR_RLH_TEST). `queue.json` and `status_report.md` integration is wired and awaiting runtime verification. The job organizes collaboration; it does not define its limits.*

## Evidence & Maturity Categories

Across the documentation, significant capabilities use six practical labels to distinguish what exists today from what is evolving or planned:

| Category | What it means |
|---|---|
| Exists | Implemented in the current application or repository. |
| Observed | Actually seen happening during operation (backed by run output or logs). |
| In Use | Actively used in real development or workflows. |
| Designed to Support | Architecture or mechanisms intended to enable it; full behavior not yet established. |
| Unknown / Emerging | Behaviors or possibilities not yet fully characterized. |
| Planned / In Progress | Explicitly decided or actively being built, not yet complete as a working capability. |

A single capability can carry more than one label (for example, it can Exist, be In Use, and show Observed behaviors beyond its original design).

## Separation of Planes

- **Human Control Plane (Exists, In Use):** Workspace tabs, specialist chat windows, file attachments (+), Stop, Clear, and independent specialist/workspace Paused / Active toggles. Humans steer priorities and observe progress without acting as manual message relays.
- **Backchannel / Raw IO Bus (Exists, In Use):** An independent communication layer where agents exchange metadata-driven commands.

## Backchannel Capabilities (Verified Individually)

A logged event or existing configuration flag does not automatically prove complete end-to-end behavior. Each mechanism is described according to the evidence currently available.

### `chat_request` command (Exists)

The command is part of the backchannel command vocabulary. Logs have also recorded empty-payload `chat_request` entries (`[NonEmptyPayload] Empty payload for command 'chat_request'`) during boot or completion passes. Those entries demonstrate that the command was encountered, not that a useful prompt or attachment was successfully delivered. Successful non-empty prompt and attachment delivery should be supported by positive run receipts.

### Routing (Exists, Observed)

Forwarding `stage_artifact` and `do_job` commands between specialists has been observed in SDLC runs (Scotty3 → TARS3 → Spock3 → ChristianWolff3 → Scotty3). In LPFastFix (`fastfix_demo_001`), where no dedicated `ChristianWolff2.json` config existed, the audit step executed locally inside Scotty2 (appending `ChristianWolff3_Audit.md`) rather than routing out to a separate ChristianWolff3 session. Preserving that distinction helps diagnose roster/config routing behavior.

### Workflow state progression (Exists, Observed)

Advancing job state through `INIT` → `STEP_1_REVIEW` → `STEP_2_VALIDATION` → `STEP_3_AUDIT` has been observed in single-pass logs. This demonstrates workflow progression in those runs; it does not by itself establish robust cross-agent state synchronization or behavior across mid-run crashes, out-of-order returns, and restarts.

### Pause controls (Exists, In Use)

`IsPaused` flags exist in workspace and agent configs and persist across saves. Automatic pause triggers and race-free enforcement under concurrent traffic are not yet verified and should not be inferred from the existence of these controls.

### `replace_file` command (Exists, Observed, In Use)

Introduced through Q-013, this command replaces an existing file using a root-relative `Brain/` path and complete replacement content. JSON syntax is validated before writing. Same-directory temporary files are flushed before replacement. Windows recovery backup handling is implemented and statically reviewed. Controlled sharing-failure testing verified preservation of the original file and staged replacement; a recovery backup was not created in that test. Windows error 1176 remains unreproduced.

`LOCAL_EXEC` redacts replacement content, but other logs may retain payloads. Command-level authorization and concurrent-write protection remain pending. Existing `append_file` behavior is unchanged.

### Credential handling (Exists, verification required)

Agent configuration files have been observed containing encrypted-looking `ChatGPT.ApiKey` values rather than readable plaintext keys. The precise protection mechanism, where encryption/decryption occurs, and key rotation, decryption-failure, and cross-machine recovery behavior need verification against the implementation before making a stronger security claim.

### Event names & logging behavior (Exists, Observed)

Two separate log streams are written under `Dashboard\Agentlogs`:

- Chat logs (`*_chat*.log`) record session initialization, user prompts, and agent replies (including `[APPEND_TO]` and `[COMMAND]` blocks).
- Backchannel logs (`*_backchannel*.log`) record bus telemetry such as `QUEUE_EXEC`, `LOCAL_EXEC`, `ROUTED_OUT`, `ATTACHED`, `APPEND_FILE`, and `QUEUE_COMPLETE`.

Event names confirm the harness recorded an action, not that downstream consumers or recovery paths handled every edge case.

## Specialists & Multi-Provider Rails

- **Configurable Specialists (Exists, In Use):** Agent configs in `Dashboard/AgentConfigs/*.json` define name, designation, focus, ActiveDirectory, provider, credentials, and selected model. Role names like Scotty, TARS, Spock, and Christian Wolff are starting configurations, not hardcoded identities.
- **Multi-Provider Rails (Exists, Designed to Support):** Each specialist carries its own provider and model configuration rather than forcing an entire workspace into one model conversation. Broad multi-provider hardening and edge-case recovery remain an evolving area as more workloads run through the system.

## Jobs, Lessons & Persistent Outputs

- **Jobs (Exists, In Use):** JSON state machines under `Jobs/` (protocol: `vertex-agent-backchannel-v1`) coordinate staging, prompts, attachments, and hand-off return tags.
- **Lessons (Exists, In Use):** Markdown files under `Lesson/` establish shared conventions (forward-slash paths, one action per turn, `[APPEND_TO]: "<filename>"` save format, and fail-closed boundaries).
- **Outputs & Persistence (Exists, Observed):** Appended Markdown deliverables land in the agent's configured ActiveDirectory (for example, `Brain/SDLC_Pipeline/runs/sdlc_demo_001/`). Raw chat turns are logged in `Dashboard\Agentlogs` rather than automatically becoming structured deliverables.

## Emergent Agent Coordination

**Observed:** Beyond scripted handoffs, agents have coordinated across chats in ways we did not explicitly script, including collaborating on game-board work. In TARS/Spock runs, we have also observed iterative build, test, feedback, revision, and retesting cycles.

**Unknown / Emerging:** What additional collaboration patterns, recovery strategies, or failure modes may emerge when contributors pair different models, prompts, and domains remains open to exploration. These behaviors are documented as observed possibilities, not guaranteed reliability.

### Q-021 — Command-result feedback

The replace_file handler provides success and classified failure feedback to the executing agent while preserving Q-013 recovery behavior.

Success permits continuation only within existing authorization. Failures do not initiate automatic retries. Guaranteed acknowledgment delivery and application-level authorization remain pending.

### Q-022 — Specialist routing

Unresolved nonblank routing destinations are rejected before local execution, with best-effort feedback and no automatic retry.

Existing peer resolution remains unchanged. Manager orientation includes the workspace configuration for specialist discovery. Configured membership does not guarantee runtime availability.

### Q-023 — Targeted queue transitions

The queue_transition command uses an optional agent-configured QueuePath, exact item identity, expected status and permitted status transitions. It changes only status and an optional next_action while preserving unrelated JSON data semantically.

Existing safe replacement machinery is shared with replace_file. Process-local per-path locking serializes those operations. Uncontrolled writers, authorization enforcement and guaranteed feedback delivery remain outside this guarantee.

<!-- q028-retrieval-architecture -->
### Q-028 — Repository-relative file retrieval

REQUEST_FILE and load_artifact retrieval resolve payload.paths
within the repository root, rejecting invalid paths, traversal,
absolute paths, alternate data streams and reparse points.

Retrieval reports attached files and rejected paths in one response.
Legacy attachment-only load_artifact payloads are not supported.

Ordinary chat_request attachment handling remains unchanged.
Repository-wide file-access security remains separate SDLC work.

<!-- q029-append-architecture -->
### Q-029 - Explicit artifact boundaries

Append content remains literal until an explicit standalone closing append marker outside the supported triple-backtick fence convention.
Missing or blank paths and empty content terminate with rejection feedback. Fence counting begins within append content.
Valid explicit terminal follow-up commands remain supported. Implicit chaining is no longer inferred.
Filesystem policy remains unchanged. Structured JSON delimiter handling, advanced Markdown parsing and application authorization remain separate work.

<!-- q030-architecture -->
### Q-030 - Structured command lexical boundaries

Command scanning distinguishes JSON string content from executable delimiters.
Escaped quotes and backslashes are handled during boundary recognition.
Incomplete candidates and terminal append follow-ups retain conservative rejection behavior.

<!-- q037-consultant -->
### Q-037 - Consultant agent

Doc uses the existing agent configuration, ChatGPT provider and LPFastFix workspace.
A reusable Consultant lesson defines collaboration responsibilities.
External ChatGPT collaboration is human-relayed. Doc does not own the authoritative queue.

<!-- q036-isolation -->
### Human and machine message isolation

Human messages consume human pending attachments only.
Machine messages carry their own explicit attachment collection.
Peer forwarding preserves parser-discovered attachments.
Ordinary conversation does not require an action marker.
The original Raptor command rails remain monitoring-only. The separate per-agent activity gate supports active intervention and human-controlled recovery.
Shared-view architecture is unchanged.
