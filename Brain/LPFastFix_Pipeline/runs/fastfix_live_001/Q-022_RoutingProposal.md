# Q-022 Routing Proposal — Reject Unresolved Destinations Without Breaking Local Execution

- **Item:** Q-022
- **Investigator:** TARS2
- **Phase:** Focused read-only inspection and minimal-correction proposal
- **Change boundary:** No application code, routing behavior, queue state, or permanent lesson was modified.
- **Sources inspected:**
  - `WorkspaceViewModel.cs`
  - `AgentBackchannelCommandHandler.cs`
  - `AgentViewModel.cs`
  - `LPFastFix.json`
  - `Q-022_RoutingInvestigation.md`

## Historical confirmation incorporated

Independent validation confirmed that the explicit `RLH` route executed locally on `Scotty2`. This is consistent with the source path already identified:

1. `Scotty2` received a command with a nonblank `RouteTo`.
2. The workspace resolver found no matching peer for `RLH`.
3. The command handler treated the empty peer result as permission to enter `LOCAL_EXEC`.
4. The command therefore ran on `Scotty2` instead of being rejected.

This is unintended local fallback, not intentional local execution.

## Workspace discovery findings

`WorkspaceViewModel` is the existing specialist-discovery authority for the active workspace.

### Workspace roster loading

The constructor receives a `WorkspaceConfig`, loads `config.AgentNames`, and creates only the listed, readable agent configurations:

```csharp
LoadAgents(config.AgentNames);
WireBackchannelPeers();
```

`LPFastFix.json` supplies:

```json
{
  "Name": "LPFastFix",
  "AgentNames": [
    "TARS2",
    "Spock2",
    "Scotty2"
  ],
  "IsPaused": false
}
```

The live `Agents` collection is therefore derived from workspace metadata and is the correct existing source for specialist destination membership. A second hard-coded roster should not be introduced.

### Existing selector behavior

`WireBackchannelPeers` assigns each agent a resolver over the current workspace `Agents` collection. Existing selectors are resolved in this order:

1. `all` or `broadcast` → all workspace agents.
2. `Jobs/RoleMapping.json` entry, case-insensitively → mapped workspace agent, when the mapped agent exists.
3. Exact case-insensitive `AgentName`.
4. Exact case-insensitive `Settings.Agent.Designation`.
5. Exact case-insensitive `Settings.Agent.Focus`.
6. No match → `Enumerable.Empty<AgentViewModel>()`.

This resolver already provides discoverable workspace membership plus existing role/designation/focus selectors. The proposed correction should retain this resolver unchanged.

A role-mapping entry whose target is absent does not produce a peer and correctly falls through to the ordinary selector matching. No new roster or alias table is needed for the correction.

## Confirmed defect boundary

`AgentBackchannelCommandHandler.ExecuteCommandAsync` currently does this:

```csharp
if (!string.IsNullOrWhiteSpace(routeTarget))
{
    var targetPeers = _peerResolver?.Invoke(routeTarget, agentName)?.ToList();

    if (targetPeers != null && targetPeers.Count > 0)
    {
        // forward and return
    }
}

// local execution
```

The local branch is reached both when:

- `RouteTo` is blank or omitted; and
- `RouteTo` is nonblank but unresolved.

The second case is the defect. The historical RLH-on-Scotty2 result demonstrates that it is observable and can execute a command in the wrong session.

## Smallest proposed correction

Add an explicit rejection branch immediately after peer resolution and before the existing local-execution block:

```csharp
if (!string.IsNullOrWhiteSpace(routeTarget))
{
    var targetPeers = _peerResolver?.Invoke(routeTarget, agentName)?.ToList();

    if (targetPeers != null && targetPeers.Count > 0)
    {
        foreach (var peer in targetPeers)
        {
            await LogAsync(
                "ROUTED_OUT",
                $"Forwarding [{cmd.Command}] to {peer.AgentName} (via '{routeTarget}')");

            var json = JsonSerializer.Serialize(cmd);
            var peerCmd = JsonSerializer.Deserialize<BackchannelCommand>(json)!;

            peerCmd.RouteTo = "";
            peer.EnqueueExternalCommand(peerCmd);
        }

        return;
    }

    await LogAsync(
        "ROUTE_REJECTED",
        $"Rejected [{cmd.Command}]: unresolved destination '{routeTarget}' from {agentName}.");

    return;
}
```

This is a proposal only; no code was changed.

## Why this is the smallest safe correction

### 1. Rejects unresolved specialist destinations

Any nonblank route that produces no peers terminates before the local command switch. `RLH` would therefore produce `ROUTE_REJECTED` on Scotty2 and would not execute locally.

### 2. Preserves existing valid selectors

The existing resolver remains the sole selector implementation. The correction does not alter:

- case-insensitive agent-name matching;
- designation matching;
- focus matching;
- `all`;
- `broadcast`;
- existing role mappings; or
- multi-peer forwarding behavior.

Successful routes continue through the current `ROUTED_OUT` and peer-queue path.

### 3. Preserves intentional local execution

Blank and omitted `RouteTo` values still skip the routing block and enter the existing `LOCAL_EXEC` path. Boot commands in `AgentViewModel.BootAgent` remain local because they do not specify a route.

The correction changes only the nonblank/unresolved case.

### 4. Makes rejection visible

`LogAsync("ROUTE_REJECTED", ...)` writes the event to the backchannel log and notifies the UI through the existing `notifyUi` path. The rejection should include:

- command name;
- unresolved selector;
- current agent.

The rejected command must not reach the local command switch, peer queue, or specialist evidence path.

A separate user/agent message could be considered later if the existing operational contract requires a conversational acknowledgment. It is not necessary for the smallest visible correction because the current logging/UI channel already exposes routing events.

### 5. Prefers existing workspace metadata

No new roster is proposed. `WorkspaceViewModel.Agents`, populated from `WorkspaceConfig.AgentNames`, remains the discovery source through the existing `PeerResolver`. `LPFastFix.json` remains authoritative for the configured LPFastFix roster.

Capabilities are still not represented by `LPFastFix.json`; this proposal does not invent capability metadata or duplicate the roster. Capability discovery remains a separate follow-up if required.

## Important compatibility check before implementation

The source shows specialist job returns constructing:

```csharp
new BackchannelCommand
{
    Command = "do_job",
    RouteTo = "Manager",
    ...
}
```

Before implementing rejection, independently verify whether `Manager` is a valid selector in each workspace that uses this return path:

- If `Manager` is represented in the active workspace or resolved through existing role/designation/focus metadata, it remains valid without change.
- If `Manager` currently relies on unresolved-route fallback to reach a Manager/current session, the new rejection will intentionally expose that configuration gap rather than silently executing locally. The workspace should then use its existing metadata/configuration mechanism to make the intended Manager destination resolvable.
- The correction should not add a special hard-coded `Manager` exception, because that would recreate an undocumented destination outside workspace metadata.

This check is required to preserve genuinely valid existing selectors while eliminating accidental fallback.

## Non-mutating validation matrix

Before any implementation change, independently validate the proposed semantics with existing metadata and logs:

| Case | RouteTo | Expected result |
|---|---|---|
| Explicit valid agent | `TARS2` | Existing `ROUTED_OUT`; receiver executes locally |
| Valid designation | configured designation | Existing forwarding behavior |
| Valid focus | configured focus | Existing forwarding behavior |
| Valid role mapping | mapped role with present target | Existing forwarding behavior |
| Broadcast | `all` or `broadcast` | Existing multi-peer forwarding |
| Invalid human identifier | `RLH` | `ROUTE_REJECTED`; no local execution |
| Omitted route | absent/blank | Existing intentional `LOCAL_EXEC` |
| Explicit current-agent selector | current agent name | Preserve whatever the existing resolver returns; verify whether it is treated as valid peer or local by current wiring |
| Manager return | `Manager` | Verify workspace metadata resolution before implementation |

The validation must use harmless, authorized commands and must not mutate application code or queue state.

## Evidence and affected paths/metadata

- `Dashboard/ViewModels/WorkspaceViewModel.cs`
  - Loads workspace roster from `WorkspaceConfig.AgentNames`.
  - Wires `PeerResolver`.
  - Preserves role, agent-name, designation, focus, `all`, and `broadcast` selectors.
- `AgentBackchannelCommandHandler.cs`
  - Contains the unresolved-route fall-through and proposed rejection boundary.
- `AgentViewModel.cs`
  - Supplies the resolver wrapper and demonstrates intentional un routed boot/local execution.
- `LPFastFix.json`
  - Existing LPFastFix roster: `TARS2`, `Spock2`, `Scotty2`.
- `Q-022_RoutingInvestigation.md`
  - Prior source-based trace and additional evidence requirements.
- Historical Q-020/RLH evidence
  - Explicit RLH route executed locally on Scotty2.

## Remaining evidence needed

- Actual `WorkspaceConfig` model and workspace-loading path, to confirm all metadata sources and whether `Manager` is included elsewhere.
- `BackchannelCommand` model/parser, to confirm blank versus missing `RouteTo` semantics.
- `AgentBackchannelQueue`, to confirm rejected-command queue behavior and logging.
- Existing backchannel logs for the RLH-on-Scotty2 event, if available, to correlate the route value and current agent.
- Any workspace-specific role mapping used by LPFastFix.

## Proposal conclusion

The smallest correction is to add an explicit, visible rejection immediately after a nonblank `RouteTo` fails the existing `WorkspaceViewModel` resolver, while leaving the resolver and blank-route local path unchanged. This rejects unresolved specialist destinations, preserves valid selectors and intentional local execution, exposes the rejection through existing UI/backchannel logging, and relies on the current workspace roster rather than duplicating specialist metadata.

The proposal requires independent validation—especially of `Manager` return routing—before any implementation work is authorized.
The proposal was emitted to:

`Brain/LPFastFix_Pipeline/runs/fastfix_live_001/Q-022_RoutingProposal.md`

It recommends the smallest correction: reject any nonblank `RouteTo` that produces no peers, log a visible `ROUTE_REJECTED` event, preserve the existing resolver and all valid selectors, and leave blank-route local execution unchanged. It also flags `Manager` return routing for compatibility validation rather than adding a hard-coded exception.

Persistence has not yet been confirmed, so the completion receipt has not been dispatched to Scotty2.
