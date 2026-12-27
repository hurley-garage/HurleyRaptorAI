# Q-022 Routing Investigation — Source-Based Findings

- **Item:** Q-022
- **Investigator:** TARS2
- **Investigation phase:** Source inspection
- **Change boundary:** No implementation or application-code changes were made.
- **Sources inspected:**
  - `AgentBackchannelCommandHandler.cs`
  - `AgentViewModel.cs`
  - `LPFastFix.json`
  - `Q-022_Investigation.md`

## Executive findings

The routing implementation confirms the previously suspected silent local fallback.

`AgentBackchannelCommandHandler.ExecuteCommandAsync` treats any nonblank `RouteTo` as a routing request, invokes `_peerResolver(routeTarget, agentName)`, and forwards only when the resolver returns one or more peers. If the resolver returns `null` or an empty collection—including for an unknown destination—the method proceeds directly to the local-execution path. There is no explicit invalid-destination rejection branch.

This means an invalid specialist destination can execute the command in the current agent session while being logged as local execution. The source therefore confirms a concrete implementation path for the Q-020 RLH outcome.

## Destination-resolution trace

### 1. Command ingestion

`AgentViewModel.SendMessageAsync` parses embedded commands and enqueues them:

```csharp
var embeddedCmd = AgentResponseProtocolHandler.ParseEmbeddedCommand(
    responseText, AgentName, isBootAckTurn);

if (embeddedCmd != null)
{
    _backchannelQueue.Enqueue(embeddedCmd);
}
```

Manual backchannel commands are parsed in `SendBackchannelMessageAsync`, defaulting a missing `From` to the current `AgentName`, then enqueued. Neither shown path validates `RouteTo` against a specialist registry before queueing.

### 2. Resolver invocation

The command handler obtains the current agent name and trims the requested route:

```csharp
var agentName = _getAgentName();
var routeTarget = cmd.RouteTo?.ToString()?.Trim();
```

For a nonblank route, it invokes:

```csharp
var targetPeers = _peerResolver?.Invoke(routeTarget, agentName)?.ToList();
```

The handler therefore delegates identity matching to the peer resolver. The inspected files do not contain the resolver implementation itself.

### 3. Successful specialist forwarding

Forwarding occurs only when:

```csharp
if (targetPeers != null && targetPeers.Count > 0)
```

For each resolved peer, the handler logs `ROUTED_OUT`, serializes and deserializes the command, clears `peerCmd.RouteTo`, and enqueues it on the peer:

```csharp
peerCmd.RouteTo = "";
peer.EnqueueExternalCommand(peerCmd);
```

Clearing `RouteTo` prevents the receiving peer from forwarding the same command again. The receiving peer executes it locally.

### 4. Unknown-destination fallback

If the resolver returns no peer, the code does not log a route rejection and does not return an error. It falls through to:

```csharp
// 2. Local execution (runs locally if routeto resolved to self or was unspecified)
...
await LogAsync("LOCAL_EXEC", FormatLocalExecutionLog(cmd, agentName));
```

The comment mentions self-resolution or an unspecified route, but the actual condition is broader: any route that fails to produce a peer also reaches local execution. This includes an unknown or invalid destination unless the omitted resolver implementation independently throws or otherwise prevents return.

The local command switch then executes the requested command in the current session. For example, an invalidly addressed `append_file`, `chat_request`, `do_job`, or other recognized command is not rejected merely because its `RouteTo` did not resolve.

### 5. Self-routing behavior

The supplied source does not show whether `_peerResolver` returns the current agent for a route matching the current identity, excludes the sender, or returns no peer. The handler comment claims local execution includes a route that “resolved to self,” but the code shown cannot distinguish self-resolution from unresolved routing after `targetPeers` is empty.

Therefore:

- **Confirmed:** blank/omitted `RouteTo` executes locally.
- **Confirmed:** an unresolved route executes locally if the resolver returns an empty result.
- **Not yet confirmed:** whether an explicit self-name is returned as a peer, filtered out by the resolver, or otherwise handled specially.

## Intentional local execution

Intentional local execution is supported by the same fall-through path:

- An omitted or whitespace-only `RouteTo` skips the forwarding block.
- The command proceeds to `LOCAL_EXEC`.
- The command is executed by the current agent.

`AgentViewModel.BootAgent` explicitly invokes `boot_identity` and `load_current_artifact` without a route, demonstrating an existing intentional local-execution pattern.

The problem is not the existence of local execution. The problem is that unresolved specialist routing shares the same execution path and log category as intentional local execution. The shown implementation does not preserve the distinction in behavior or outcome.

## Specialist discovery and available metadata

`LPFastFix.json` contains:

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

This is concrete roster metadata. It establishes the configured agent names for the LPFastFix workspace, but it does not contain:

- specialist capabilities;
- route aliases;
- destination normalization rules;
- valid/invalid route policy;
- Manager/current-session semantics;
- resolver behavior; or
- a distinction between local execution and specialist dispatch.

`AgentViewModel` exposes:

```csharp
public Func<string, string?, IEnumerable<AgentViewModel>>? PeerResolver { get; set; }
```

The constructor passes a wrapper into the command handler:

```csharp
peerResolver: (target, sender) =>
    PeerResolver?.Invoke(target, sender) ?? Enumerable.Empty<AgentViewModel>()
```

If `PeerResolver` is unset, every route resolves to an empty collection and therefore falls into local execution. The actual workspace wiring that assigns `PeerResolver` is not present in the supplied source.

## Reconciliation with Q-020 and prior investigation

The prior Q-022 investigation identified:

- no specialist roster or capability metadata in `queue.json`;
- Q-020 evidence that RLH routing returned to the Manager session;
- a need to preserve intentional local execution separately from specialist routing.

Source inspection now adds the following concrete evidence:

1. Unknown or unresolved destinations are not explicitly rejected in `ExecuteCommandAsync`.
2. They fall through to `LOCAL_EXEC`.
3. `PeerResolver` is the sole shown gate for forwarding.
4. An unset resolver causes all requested destinations to fall through locally.
5. The workspace roster exists in `LPFastFix.json`, but it is only a list of agent names and is not shown being consulted by this handler.
6. The command handler clears `RouteTo` only after successful peer resolution, so the local fallback retains the original command object but does not use the unresolved route to reject execution.

This source behavior is consistent with Q-020’s documented RLH result and explains how a failed route could be mistaken for local/Manager execution.

## Additional source needed

The following artifacts are needed to complete an end-to-end routing trace without modifying code:

1. **Workspace/peer-wiring source**
   - The code that assigns `AgentViewModel.PeerResolver`.
   - This will establish whether matching is exact, case-insensitive, alias-based, sender-excluding, or capable of returning the current agent.

2. **`BackchannelCommand` model and parser**
   - To verify `RouteTo` deserialization, normalization, defaulting, and whether malformed route fields are discarded.

3. **`AgentBackchannelQueue`**
   - To determine whether queue processing changes route state or records failures before calling `ExecuteCommandAsync`.

4. **Workspace configuration loader/composition source**
   - To verify how `LPFastFix.json` `AgentNames` becomes peer objects and whether unknown names are rejected during workspace construction.

5. **`AgentResponseProtocolHandler.ParseEmbeddedCommand`**
   - To confirm how agent-emitted route markers are parsed and whether a missing or invalid destination is distinguishable from an omitted route.

6. **Backchannel logs for the Q-020 RLH attempt**
   - Specifically the command payload, `ROUTED_OUT`/`LOCAL_EXEC` entries, current agent name, and resolver-related evidence.
   - This is needed to identify the exact route value and confirm whether the resolver returned empty versus returned the current peer.

7. **Existing specialist identity/capability metadata, if present**
   - The supplied `LPFastFix.json` provides names only. Any separate metadata source should be inspected before proposing application changes.

## Non-mutating validation plan

Independent validation should exercise three existing paths without code changes:

1. **Known specialist route:** route a harmless authorized command to `TARS2`, confirming `ROUTED_OUT`, peer enqueue, `RouteTo` clearing, and receiver-local execution.
2. **Unknown route:** route the same harmless command to a deliberately invalid identifier, confirming whether `LOCAL_EXEC` occurs and whether no rejection is emitted.
3. **Explicit local route:** omit `RouteTo`, confirming intentional `LOCAL_EXEC` still succeeds.

The validation should preserve logs and classify the outcomes separately:

- specialist dispatch;
- invalid-destination rejection, if any;
- unintended local fallback; and
- intentional local execution.

No application-code change is part of this validation.

## Conclusion

The inspected implementation confirms that unresolved specialist destinations can silently execute locally. `ExecuteCommandAsync` forwards only when `_peerResolver` returns peers; otherwise it falls through to the same local path used by omitted routes. `LPFastFix.json` supplies a workspace roster of `TARS2`, `Spock2`, and `Scotty2`, but the shown handler does not use it directly and no capability metadata is present.

Intentional local execution is an established and necessary behavior, including boot and local command handling. The source-based risk is that invalid specialist dispatch and intentional local execution are currently behaviorally conflated. Further read-only inspection of peer-wiring, command parsing, queue processing, workspace composition, and Q-020 logs is required for an independent end-to-end validation.
Source-based findings were emitted for:

`Brain/LPFastFix_Pipeline/runs/fastfix_live_001/Q-022_RoutingInvestigation.md`

Key source-confirmed finding: `ExecuteCommandAsync` forwards only when `_peerResolver` returns one or more peers. Unknown or unresolved destinations fall through to the same `LOCAL_EXEC` path used for omitted `RouteTo`, confirming silent local fallback. `LPFastFix.json` provides agent names but no capabilities or route policy.

Additional source needed is listed in the report, including peer-wiring, `BackchannelCommand`, `AgentBackchannelQueue`, workspace composition, parser code, and Q-020 routing logs.

I have not yet dispatched the completion receipt to Scotty2 because persistence of the report has not been confirmed.
