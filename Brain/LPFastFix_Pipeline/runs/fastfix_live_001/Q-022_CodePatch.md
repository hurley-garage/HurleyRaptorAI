# Q-022 Minimal Read-Only Implementation Proposal

- **Item:** Q-022
- **Author:** TARS2
- **Status:** Proposal only; not implementation-authorized
- **Change boundary:** No application source, routing behavior, queue state, or permanent lesson was modified.
- **Purpose:** Define the smallest implementation correction for unresolved specialist destinations while preserving existing routing and feedback contracts.

## Confirmed behavior and metadata

`AgentBackchannelCommandHandler.ExecuteCommandAsync` currently forwards a nonblank `RouteTo` only when `_peerResolver` returns one or more peers. If the resolver returns no peers, the command falls through to `LOCAL_EXEC`.

This explains the independently confirmed historical event in which explicit `RLH` routing executed locally on `Scotty2`.

`WorkspaceViewModel.WireBackchannelPeers` is the existing discovery mechanism. It resolves selectors against the live workspace `Agents` collection, which is loaded from `WorkspaceConfig.AgentNames` and each configured agent's identity metadata. It supports:

- case-insensitive agent names;
- case-insensitive designation;
- case-insensitive focus;
- `all`;
- `broadcast`; and
- the existing `Jobs/RoleMapping.json` mapping behavior.

CMH-confirmed metadata adds that `Scotty`, `Scotty2`, `Scotty3`, and `Scotty4` have `Focus` set to `Manager` in their respective workspaces. Therefore, `Manager` already has an existing focus-based resolution path where one of those agents is present. No hard-coded `Manager` exception or duplicate roster is required.

`RoleMapping.json` is treated as historical Tic-Tac-Toe demo metadata. Its current behavior remains intact, but this proposal introduces no new dependency on it.

## Exact affected source locations

### Primary control-flow location

`AgentBackchannelCommandHandler.cs`

- Method: `ExecuteCommandAsync(BackchannelCommand cmd)`
- Existing route extraction:
  ```csharp
  var routeTarget = cmd.RouteTo?.ToString()?.Trim();
  ```
- Existing resolver invocation:
  ```csharp
  var targetPeers = _peerResolver?.Invoke(routeTarget, agentName)?.ToList();
  ```
- Existing successful-forwarding branch:
  ```csharp
  if (targetPeers != null && targetPeers.Count > 0)
  ```
- Required insertion point: after the successful-forwarding branch and before:
  ```csharp
  // 2. Local execution
  ```

### Existing discovery locations to preserve

`WorkspaceViewModel.cs`

- `LoadAgents(config.AgentNames)`
- `WireBackchannelPeers()`
- The existing name/designation/focus/all/broadcast resolver
- Existing best-effort `RoleMapping.json` lookup

`AgentViewModel.cs`

- Constructor wiring:
  ```csharp
  peerResolver: (target, sender) =>
      PeerResolver?.Invoke(target, sender) ?? Enumerable.Empty<AgentViewModel>()
  ```
- `BootAgent()`, which intentionally invokes local commands without `RouteTo`

### Existing feedback locations to preserve

`AgentBackchannelCommandHandler.cs`

- `LogAsync(...)` for backchannel-log and UI visibility
- `TryLogReplaceFeedbackAsync(...)`
- `TrySendReplaceAcknowledgmentAsync(...)`
- `ReportReplaceFailureAsync(...)`

The route-rejection proposal must not turn these replace-specific helpers into a generalized feedback framework or alter Q-021 replacement feedback behavior.

## Minimal control-flow proposal

Keep the existing resolver and successful forwarding branch unchanged. Add only a nonblank-route rejection branch before local execution:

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

    // Proposed rejection boundary: never enter local execution for
    // a nonblank destination that resolved to no peers.
    await ReportRouteRejectionAsync(cmd, agentName, routeTarget);
    return;
}

// Existing intentional local-execution path remains unchanged.
```

The proposal adds one narrowly scoped route-rejection helper, or equivalent inline handling, only if needed to provide failure acknowledgment isolation. It must not alter the existing replace-specific feedback helpers.

## Rejection logging and agent-facing acknowledgment

### Required visible log/UI event

For an unresolved nonblank destination, emit:

```text
ROUTE_REJECTED
Rejected [<command>]: unresolved destination '<routeTarget>' from <agentName>.
```

The event should use the existing `LogAsync` path so it:

1. enters the existing backchannel log through `AppendBackchannelLog`; and
2. appears through the existing `notifyUi` callback.

The rejected command must not:

- enter the local command switch;
- execute a file or job operation;
- enqueue to a peer;
- be treated as specialist evidence; or
- trigger an automatic retry.

### Required agent-facing failure acknowledgment

Send a concise acknowledgment through the existing `_sendMessage` callback:

```text
Routing rejected: destination '<routeTarget>' could not be resolved from <agentName>. No automatic retry was performed.
```

The acknowledgment is feedback only. It grants no authorization and must not enqueue a follow-up command.

### Failure-isolation semantics

To preserve Q-021's feedback intent without introducing a generalized framework:

- Logging and acknowledgment are best-effort feedback after the route has already been rejected.
- A logging failure must not execute the rejected command.
- An acknowledgment-send failure must not retry the command or convert the rejection into local execution.
- Any narrow route-specific catch/log handling should remain local to route rejection and should not modify `TryLogReplaceFeedbackAsync`, `TrySendReplaceAcknowledgmentAsync`, or `ReportReplaceFailureAsync`.
- No generic feedback abstraction, retry policy, or cross-command acknowledgment framework is proposed.

A minimal route-specific helper may therefore follow the existing Q-021 pattern conceptually:

```csharp
private async Task ReportRouteRejectionAsync(
    BackchannelCommand cmd,
    string agentName,
    string routeTarget)
{
    var message =
        $"Routing rejected: destination '{routeTarget}' could not be resolved " +
        $"from {agentName}. No automatic retry was performed.";

    try
    {
        await LogAsync(
            "ROUTE_REJECTED",
            $"Rejected [{cmd.Command}]: unresolved destination '{routeTarget}' from {agentName}.");
    }
    catch
    {
        // Rejection remains final; feedback failure cannot authorize execution.
    }

    try
    {
        await _sendMessage(message, false);
    }
    catch
    {
        // No retry and no local fallback.
    }
}
```

This is illustrative proposal text, not code applied to the workspace.

## Compatibility guarantees

### Existing valid selectors

Do not change `WorkspaceViewModel.WireBackchannelPeers`. Valid selectors continue to use existing workspace metadata:

- agent name;
- designation;
- focus;
- `all`;
- `broadcast`; and
- existing role mapping when its mapped agent is present.

A nonempty peer result continues through the existing forwarding loop, including multi-peer behavior and clearing `RouteTo` only on the forwarded clone.

### Explicit self-routing

An explicit current-agent selector must remain valid. The existing resolver matches `AgentName` against the live workspace `Agents` collection without excluding the sender. Therefore, when the current agent name resolves to that agent, the result is nonempty and the existing forwarding path remains unchanged.

The proposed rejection branch runs only when a nonblank selector resolves to no peers. It must not add sender filtering or reinterpret a valid self-match as an invalid route.

### Intentional blank-route local execution

A missing, null, or whitespace-only `RouteTo` continues to bypass the routing block and enter the current `LOCAL_EXEC` path.

This preserves intentional local operations, including `AgentViewModel.BootAgent()` invoking `boot_identity` and `load_current_artifact` without a route.

### Manager selector

The proposal does not add a hard-coded Manager route. CMH-confirmed metadata establishes an existing valid path: `Focus = "Manager"` for Scotty, Scotty2, Scotty3, and Scotty4 in their respective workspaces. The existing focus resolver therefore preserves Manager selection where those agents are loaded into the workspace.

Any workspace-specific Manager route still depends on its existing loaded `Agents` metadata. If no matching agent is present, the route should be rejected visibly rather than silently executed locally.

### RoleMapping.json

Existing role-mapping behavior remains unchanged. The proposal does not require the file, add entries, or treat it as the specialist roster. Its historical Tic-Tac-Toe behavior is preserved as an optional existing selector path.

## Roster and discovery rule

No roster, capability list, alias table, or Manager exception should be duplicated in `AgentBackchannelCommandHandler`.

Discovery remains:

```text
WorkspaceConfig.AgentNames
    → WorkspaceViewModel.LoadAgents(...)
    → live Agents collection
    → WorkspaceViewModel.WireBackchannelPeers()
    → AgentBackchannelCommandHandler._peerResolver
```

The route handler only consumes the resolver result. It does not independently inspect `LPFastFix.json`, scan `AgentConfigs`, or create a second source of truth.

## Q-021 compatibility boundary

Q-021 established reliable command-result feedback and continuation within existing authorization. This proposal preserves that boundary by:

- acknowledging route rejection explicitly;
- stating that no automatic retry occurred;
- not issuing a follow-up command;
- not granting new authorization;
- leaving replace-file success/failure feedback unchanged; and
- avoiding a generalized feedback framework.

The route acknowledgment is a terminal failure notification, not a continuation nudge.

## Non-mutating validation matrix

Use harmless authorized commands and existing workspace metadata. Capture logs and agent-facing messages without changing source, routing, queue state, or lessons.

| Case | RouteTo / condition | Expected routing | Expected feedback | Must not occur |
|---|---|---|---|---|
| Valid agent selector | `TARS2` | Existing `ROUTED_OUT`; receiver executes locally | Existing route log | Rejection or duplicate retry |
| Valid designation | configured designation | Existing forwarding | Existing route log | Local fallback |
| Valid focus | `Manager` where Scotty/Scotty2/Scotty3/Scotty4 metadata is loaded | Existing focus-based forwarding | Existing route log | Hard-coded special case |
| Valid role mapping | Existing mapped role with present target | Existing role-mapped forwarding | Existing route log | New RoleMapping dependency |
| Broadcast | `all` | Existing multi-peer forwarding | Existing route logs | Rejection |
| Broadcast alias | `broadcast` | Existing multi-peer forwarding | Existing route logs | Rejection |
| Explicit self-routing | current agent name | Existing valid self-peer forwarding behavior | Existing route log | Sender exclusion or local reinterpretation |
| Invalid human identifier | `RLH` | Stop before local execution | `ROUTE_REJECTED` plus agent-facing failure acknowledgment | Local command execution, peer enqueue, retry |
| Unknown nonblank selector | arbitrary unresolved value | Stop before local execution | Visible rejection plus acknowledgment | Silent fallback |
| Blank selector | omitted, null, or whitespace `RouteTo` | Existing intentional `LOCAL_EXEC` | Existing local behavior | Rejection |
| Boot/local command | `boot_identity` or `load_current_artifact` with no route | Existing local execution | Existing boot/load behavior | Routing lookup |
| Manager job return | `RouteTo = "Manager"` | Resolve through existing focus/name/designation metadata where available | Existing forwarding or explicit rejection if absent | Hard-coded Manager exception |
| Rejection acknowledgment failure | invalid destination with send failure | Rejection remains final | Log/send failure may be recorded by existing local handling | Retry or local fallback |
| Q-021 replace feedback | valid/invalid `replace_file` without route | Existing replace behavior | Existing replace feedback unchanged | Generalized feedback changes |

## Acceptance criteria for implementation authorization

Implementation should not be authorized until validation confirms:

1. Nonblank unresolved destinations never reach `LOCAL_EXEC`.
2. `ROUTE_REJECTED` reaches both backchannel persistence and UI notification through existing `LogAsync`.
3. The agent receives a terminal failure acknowledgment stating that no automatic retry occurred.
4. Acknowledgment failure cannot trigger command execution or retry.
5. Valid agent, designation, focus, role-mapping, broadcast, and explicit self selectors preserve current behavior.
6. Blank/omitted routes preserve intentional local execution.
7. Manager resolution works through existing metadata where intended, including CMH-confirmed Manager focus metadata.
8. `RoleMapping.json` behavior is unchanged but is not newly required.
9. Q-021 replace feedback behavior remains unchanged.
10. No roster duplication, generalized feedback framework, queue mutation, or application-code change occurs during validation.

## Completion assessment

This document is a complete minimal implementation proposal only. It identifies the exact source boundary and control-flow insertion, defines visible rejection and terminal acknowledgment semantics, preserves existing selectors and local execution, incorporates CMH-confirmed Manager focus metadata, and limits RoleMapping treatment to existing historical behavior.

No implementation has been performed. Independent validation by Scotty2 is requested before any code change is considered.

The complete read-only implementation proposal was emitted to:

`Brain/LPFastFix_Pipeline/runs/fastfix_live_001/Q-022_CodePatch.md`

It includes:

- Exact source locations and minimal control-flow insertion.
- Rejection before local execution for unresolved nonblank destinations.
- Visible `ROUTE_REJECTED` logging/UI notification.
- Agent-facing terminal acknowledgment with no automatic retry.
- Preservation of valid selectors, explicit self-routing, and blank-route local execution.
- Workspace metadata as the sole roster-discovery source.
- CMH-confirmed `Manager` focus resolution for Scotty variants.
- Historical-only treatment of `RoleMapping.json`.
- Q-021 feedback compatibility without a generalized framework.
- A complete non-mutating validation matrix.

Persistence has not yet been confirmed, so the completion receipt has not been dispatched to Scotty2.
