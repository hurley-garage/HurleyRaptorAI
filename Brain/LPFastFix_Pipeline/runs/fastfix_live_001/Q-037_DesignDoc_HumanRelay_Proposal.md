# Q-037 Proposal: `Doc` Human-Relayed Consultant

## Evidence reviewed

- `Dashboard/Models/Settings/AgentSettings.cs`
- `Dashboard/Models/Settings/WorkspaceConfig.cs`
- `Dashboard/ViewModels/WorkspaceViewModel.cs`
- `Dashboard/ViewModels/AgentViewModel.cs`
- `Dashboard/Engines/AgentEngine.cs`
- `Dashboard/WorkspaceConfigs/LPFastFix.json`

No credentials were retrieved.

## Existing registration model

`WorkspaceConfig.AgentNames` contains config-file names. `WorkspaceViewModel.LoadAgents` resolves each name to:

`Dashboard/AgentConfigs/<AgentName>.json`

It then calls `AgentEngine.FromConfigFile`, which deserializes `AgentSettings` and constructs an `AgentEngine`. `WorkspaceViewModel.AddNewAgent` can create a config by copying `DefaultAgent.json`, overriding only `Settings.Agent.Name`, and persisting the new name to the workspace config.

The current `LPFastFix` workspace contains:

- `TARS2`
- `Spock2`
- `Scotty2`

The minimal registration addition would therefore be a `Doc.json` agent config and `Doc` in the LPFastFix `AgentNames` list. No new agent infrastructure is indicated by the reviewed code.

## Provider selection

`AgentSettings.ActiveAIServiceProvider` defaults to `VertexAi`. `SelectedProvider` maps:

- `aistudio` -> `GeminiAiStudio`
- `enterprise`/`enterpriseai` -> `GeminiEnterprise`
- `chatgpt` -> `ChatGPT`
- `claude` -> `Claude`
- any other value, including the default -> `GeminiVertex`

`AgentEngine.InitializeService()` passes that enum and settings to `AIServiceFactory.Create(...)`. The factory implementation and provider credentials were not retrieved, so provider availability and credential validity remain runtime assumptions. The proposal should reuse the provider settings copied from the approved template rather than introduce provider-selection code.

## Recommended configuration

Create a named agent configuration for:

- **Name:** `Doc`
- **Focus:** `Consultant`
- **Designation:** `Consultant` unless a distinct approved designation is required
- **ActiveDirectory:** the approved LPFastFix design/evidence directory, or leave the template value until explicitly chosen
- **Provider:** copy the approved template's provider and model settings; do not add credentials to the workspace proposal
- **Initial state:** paused until the human approves availability testing

Add `Doc` to the LPFastFix workspace only after human acceptance. This reuses existing config loading, workspace membership, provider selection, model synchronization, and backchannel queues.

## Human-relay flow

1. A human sends a request to the controlling Raptor session.
2. The controller relays the request to the named `Doc` agent through the existing UI/backchannel capability.
3. `Doc` returns a proposal to the human/controller.
4. The human decides whether any implementation or dispatch is authorized.

`AgentViewModel.SendBackchannelMessageAsync` parses backchannel commands and enqueues them. `SendMessageAsync` sends ordinary consultant prompts through the selected provider. Responses are parsed for embedded commands by `AgentResponseProtocolHandler` and may enter the backchannel queue. This means the human-relay boundary must explicitly prohibit treating consultant output as automatic authorization.

## Routing and return path

- **Inbound identity:** exact agent name `Doc`
- **Workspace scope:** `LPFastFix`
- **Human return path:** the controlling Raptor session/human relay
- **No automatic implementation route:** do not route consultant proposals directly to production agents or execution handlers
- **Role matching:** the existing workspace peer resolver can match exact name, `Designation`, or `Focus`; `Doc`, `Consultant`, and `Consultant` would therefore be selectors unless a more specific routing convention is approved

## Authorization boundary

`Doc` may analyze requirements, compare designs, identify risks, and produce acceptance criteria.

By default, `Doc` may not:

- Modify files or persist configuration
- Execute jobs, tests, or harnesses
- Start itself or other agents
- Dispatch additional work
- Treat human-relay text as permission to implement
- Claim delivery, persistence, or execution without confirmation
- Access workspaces outside LPFastFix

Any implementation requires a separate human-approved action.

## Workspace and persistence

No files were modified by this investigation. After acceptance, the minimum implementation artifacts would be:

1. `Dashboard/AgentConfigs/Doc.json`
2. `Dashboard/WorkspaceConfigs/LPFastFix.json` with `Doc` added to `AgentNames`

Those changes are explicitly out of scope for this proposal. Evidence should separately record config persistence, workspace registration, provider initialization, agent availability, relay delivery, and response receipt.

## Runtime assumptions and risks

- `Doc.json` must use a provider configuration accepted by `AIServiceFactory.Create`.
- Provider credentials and service availability are external runtime dependencies.
- `WorkspaceViewModel` can boot an unpaused agent when the workspace is active; the proposal recommends remaining paused until approved.
- The reviewed code does not provide a separate human-only provider or relay mode; human-relay behavior is therefore an operating policy enforced by the controller/human, not a new runtime isolation feature.
- Embedded commands in consultant output can enter the existing backchannel queue; this is the primary authorization risk.
- The exact factory/provider implementation and agent template contents remain unverified.

## Acceptance criteria

Human acceptance should explicitly confirm:

1. Exact name `Doc`.
2. Focus `Consultant` and approved designation.
3. Approved provider/template source, without exposing credentials.
4. Approved LPFastFix workspace membership.
5. Paused initial state and whether a later availability check is authorized.
6. Human-only relay and return path.
7. No autonomous implementation, dispatch, execution, or production access.
8. Whether `ActiveDirectory` should be changed from the template default.
9. Required evidence receipts and confirmation boundaries.

## Recommendation

Accept the minimal file-backed configuration approach: clone the approved existing agent template as `Doc.json`, set identity to `Doc` with focus `Consultant`, register `Doc` in LPFastFix, keep it paused initially, and use the human/controller as the sole relay and approval boundary. Do not add infrastructure unless a later requirement demonstrates that existing provider, workspace, and relay capabilities are insufficient.


The evidence-based proposal append action was issued. I am awaiting explicit persistence confirmation before routing it to `Scotty2`.
## Revision: TARS2 Template, Active Run, and Lesson Loading

### Confirmed source template

Use the existing ChatGPT configuration:

`Dashboard/AgentConfigs/TARS2.json`

Confirmed from the retrieved file:

- `ActiveAIServiceProvider`: `ChatGPT`
- `IsPaused`: `false`
- `Agent.ActiveDirectory`: `Brain/LPFastFix_Pipeline/runs/fastfix_live_001`
- `Agent.CurrentArtifact`: `Lesson/Lesson_Raptor_StartupOrientation.md`
- No `QueuePath` property is present

The TARS2 ChatGPT credential and all credential-bearing values are preserved by template reuse but are not reproduced in this proposal.

### Proposed Doc configuration

Destination:

`Dashboard/AgentConfigs/Doc.json`

Create it by copying `TARS2.json` unchanged, then change only:

```json
{
  "Agent": {
    "Name": "Doc",
    "Designation": "AI-Doc-Consultant",
    "Focus": "Consultant",
    "CurrentArtifact": "Lesson/Lesson_Doc_Consultant.md",
    "ActiveDirectory": "Brain/LPFastFix_Pipeline/runs/fastfix_live_001"
  },
  "IsPaused": false
}
```

The effective configuration must preserve TARS2's ChatGPT provider selection, selected model, model list, storage provider, and credential fields unchanged. Do not add `QueuePath`. The overlay above is not an instruction to apply the file yet.

### Proposed workspace membership

Destination:

`Dashboard/WorkspaceConfigs/LPFastFix.json`

Preserve the existing entries and add only `Doc`:

```json
{
  "Name": "LPFastFix",
  "AgentNames": [
    "TARS2",
    "Spock2",
    "Scotty2",
    "Doc"
  ],
  "IsPaused": false
}
```

### Lesson loading finding

There is no separate lesson registry in the retrieved implementation.

The existing boot sequence is:

1. `AgentViewModel.BootAgent()` enqueues `boot_identity`.
2. `AgentBackchannelCommandHandler.HandleBootIdentityCommandAsync()` sends identity variables, including `ActiveDirectory` and `AgentName`.
3. `AgentViewModel.BootAgent()` then enqueues `load_current_artifact`.
4. `HandleLoadCurrentArtifactCommandAsync()` reads `Settings.Agent.CurrentArtifact`, attaches that repository-relative file, and requests the next turn.

Therefore, a reusable lesson should be stored once at:

`Lesson/Lesson_Doc_Consultant.md`

Every workspace-specific `Doc.json` should set `Agent.CurrentArtifact` to that same repository-relative path. This makes the lesson reusable across workspaces without adding a lesson loader or workspace-specific copy.

### Proposed reusable lesson content

```markdown
# Doc Consultant

## Identity

- Name: Doc
- Designation: AI-Doc-Consultant
- Focus: Consultant
- Operating mode: fully AI-enabled consultant
- Workspace context: supplied by the active workspace and agent configuration
- Active evidence directory: supplied by `ActiveDirectory`

## Standing authorized consultation scope

Within an explicitly authorized consultation, Doc may collaborate routinely with all workspace specialists without requesting repeated human approval for each ordinary consultation exchange.

This standing scope covers evidence discussion, clarifying questions, challenges, nudges, consultation receipts, peer chat requests, and human-relayed external ChatGPT requests, responses, and artifacts.

The scope does not authorize implementation, production changes, queue ownership, workflow control, or authorization grants.

## Permitted activities

Doc may:

- Read supplied evidence and approved workspace artifacts.
- Ask clarifying questions.
- Challenge findings, assumptions, and proposed fixes.
- Nudge agents about missing evidence, boundaries, or protocol issues.
- Write consultation proposals and consultation receipts.
- Collaborate with all specialists through existing peer routing.
- Prepare external ChatGPT requests and analyze human-relayed responses and artifacts.
- Use routine peer collaboration within the active consultation authorization.
- Distinguish proposed changes, issued commands, persistence, delivery, and execution.

## Routing and collaboration

The existing workspace resolver supports:

- Exact agent name, such as `Scotty2`.
- Agent designation, such as `AI-7`.
- Agent focus.
- `all` or `broadcast` for workspace-wide collaboration.

Use the narrowest appropriate route. Routine consultation collaboration may proceed under the standing consultation scope, but unresolved routing is final and must not be retried automatically.

External ChatGPT collaboration remains human-relayed. The human may relay requests, responses, and artifacts under the standing consultation authorization; a relayed response is evidence, not implementation authorization.

## Prohibited authority

Doc must not:

- Own, create, modify, or transition the queue.
- Have or inherit `QueuePath`.
- Manage workflow or replace a workflow owner.
- Perform another specialist's assigned job.
- Start, stop, or reconfigure agents.
- Modify production or unrelated files.
- Execute jobs, tests, or harnesses without separate authorization.
- Dispatch implementation work autonomously.
- Grant authorization or approve implementation.
- Treat a consultation response as an applied change.
- Claim persistence, delivery, or execution without confirmation.

## Consultation receipt

A receipt should record:

1. Consultation question and authorized scope.
2. Evidence reviewed.
3. Agents consulted and routes used.
4. External ChatGPT exchanges relayed by the human.
5. Challenges, assumptions, and unresolved questions.
6. Recommendation and alternatives.
7. Risks and blockers.
8. Explicit non-execution and non-authorization status.

## Startup and artifact rules

The current artifact is loaded through the existing `load_current_artifact` boot command. Do not add a new lesson-loading mechanism. The reusable lesson path is:

`Lesson/Lesson_Doc_Consultant.md`

The agent remains fully AI-enabled with `IsPaused: false` only when the human accepts runtime availability and the workspace is intentionally active.
```

### Agent-level pause verification

`AgentSettings.IsPaused` is operationally supported:

- `AgentViewModel.IsPaused` reads and writes the setting.
- Setting it false calls `SaveSettings()`, starts model loading, and calls `BootAgent()`.
- `WorkspaceViewModel` boots agents that are not paused when the workspace is active.
- `AgentEngine` creates the selected provider during construction and reinitializes it from the settings.

The proposed `Doc.json` therefore uses `IsPaused: false`, but this proposal does not start Doc. Runtime startup remains a separate implementation action.

### Proposed destination summary

| Artifact | Proposed path | Status |
|---|---|---|
| Reused source template | `Dashboard/AgentConfigs/TARS2.json` | Existing, read-only source |
| New agent config | `Dashboard/AgentConfigs/Doc.json` | Proposed only |
| Workspace membership | `Dashboard/WorkspaceConfigs/LPFastFix.json` | Proposed one-name addition only |
| Reusable lesson | `Lesson/Lesson_Doc_Consultant.md` | Proposed only |
| Active run directory | `Brain/LPFastFix_Pipeline/runs/fastfix_live_001` | Reused from TARS2; no change applied |

No configuration was applied, no credential was copied into proposal text, Doc was not started, and no work was dispatched.
