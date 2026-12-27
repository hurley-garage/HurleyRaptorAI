# Q-022 Code-Patch Proposal Validation Receipt

- **Item:** Q-022
- **Validator:** Spock2
- **Mode:** Independent, read-only source review
- **Change boundary:** No application source, routing behavior, queue state, or lesson was modified.

## 1. Validation status

**Conditionally supported; not implementation-ready.**

The supplied source supports the proposed rejection boundary and confirms that `WorkspaceViewModel` is the existing live peer-discovery/wiring point. The proposal also preserves the intended separation between nonblank routing and blank/omitted-route local execution at the handler control-flow level.

However, two material claims remain unproven or potentially misleading:

1. The attached evidence does not establish the claimed Scotty/Scotty2/Scotty3/Scotty4 `Focus = "Manager"` metadata.
2. The proposed `_sendMessage` acknowledgment is not demonstrably terminal. In `AgentViewModel`, `_sendMessage` invokes `SendMessageAsync`, whose response is parsed for embedded commands and enqueued. A model response to the acknowledgment could therefore initiate additional work unless an existing contract prevents it.

## 2. Supported findings

### Unresolved nonblank routes

`ExecuteCommandAsync` currently enters the routing block only for a trimmed, nonblank `RouteTo`. It forwards only when the resolver returns at least one peer; otherwise it falls through to `LOCAL_EXEC`.

The proposed insertion before the local branch would prevent an unresolved nonblank route from reaching the local command switch, assuming the resolver returns null or an empty sequence. This supports rejection of `RLH` and other unresolved selectors without changing successful forwarding.

The claim should remain conditional on resolver output: the handler does not itself determine whether a selector is semantically unknown.

### `ROUTE_REJECTED` visibility

Using `LogAsync("ROUTE_REJECTED", ...)` would call both:

- `_agentEngine.AppendBackchannelLog(...)`; and
- `_notifyUi(...)`.

The supplied handler therefore supports the proposal’s intended backchannel-log and UI-notification path.

This does not independently prove log persistence, queue classification, or exception behavior because `AgentBackchannelQueue` and the logging implementation are not attached.

### Blank and omitted routes

The proposal preserves blank, null, and whitespace-only `RouteTo` behavior: those values skip the nonblank routing block and continue to `LOCAL_EXEC`.

`AgentViewModel.BootAgent()` directly invokes `boot_identity` and `load_current_artifact` without a route, supporting preservation of intentional local boot execution.

### Valid selectors and self-routing

`WorkspaceViewModel.WireBackchannelPeers()` visibly supports:

- case-insensitive agent name;
- designation;
- focus;
- `all`;
- `broadcast`; and
- the pre-existing `Jobs/RoleMapping.json` lookup.

An explicit current-agent name is not sender-excluded. If it resolves to the current `AgentViewModel`, the existing handler treats it as a nonempty peer result, clones the command, clears `RouteTo`, and enqueues it on that peer. The proposed rejection branch would not alter that behavior.

This is preservation of existing explicit self-routing behavior, but it is not equivalent to direct same-call local execution. The receiver performs the subsequent local execution after the route is cleared.

### No new RoleMapping dependency

The proposal does not add a new role-mapping file, entry, or lookup mechanism. It leaves the existing resolver unchanged. The source does show that the existing resolver already attempts `Jobs/RoleMapping.json` for every non-special selector, so the proposal does not eliminate that existing dependency; it merely avoids introducing another one.

The claim that the file is specifically “historical Tic-Tac-Toe demo metadata” is not independently established by the attached source.

### Workspace-metadata roster discovery

`WorkspaceViewModel.LoadAgents(config.AgentNames)` loads only listed, readable agent configuration files. `WireBackchannelPeers()` resolves against the live `Agents` collection. This supports retaining workspace metadata as the roster source and avoiding a second hard-coded roster in the command handler.

`LPFastFix.json` supplies the configured names `TARS2`, `Spock2`, and `Scotty2`. The attached files do not include the `WorkspaceConfig` model or the workspace-loading path, so complete authority/provenance of that file remains unverified.

### Q-021 replace-file boundary

The proposed route helper is separate from:

- `TryLogReplaceFeedbackAsync`;
- `TrySendReplaceAcknowledgmentAsync`; and
- `ReportReplaceFailureAsync`.

No generalized feedback framework is proposed, and the shown replace-file implementation is not modified. A valid blank-route `replace_file` would continue into the existing replace feedback path. An unresolved nonblank route would be rejected before any replace operation, which is consistent with the proposed routing boundary.

Actual preservation cannot be runtime-proven without tests or execution evidence.

## 3. Discrepancies and unsupported assumptions

### A. Manager focus evidence is absent

The proposal relies on “CMH-confirmed metadata” stating that `Scotty`, `Scotty2`, `Scotty3`, and `Scotty4` have `Focus = "Manager"` in respective workspaces. That metadata is not among the attached files.

The supplied `LPFastFix.json` lists only `TARS2`, `Spock2`, and `Scotty2`; it does not contain focus values. Agent configuration files are also absent.

Therefore, the Manager-focus claim is not independently validated here.

### B. Focus-based Manager resolution may not mean central Manager routing

If `Scotty2` itself has `Focus = "Manager"` and is in the active `Agents` collection, then routing `Manager` from Scotty2 can resolve back to Scotty2. Because the resolver uses `FirstOrDefault` over the live collection, the result can be:

- self-routing;
- a different Manager-focused agent;
- a named agent; or
- no match.

The proposal correctly avoids a hard-coded Manager exception, but it overstates the compatibility value of focus-based resolution without proving which agent should receive a Manager return. A focus label alone does not establish a unique Manager endpoint.

### C. “Terminal agent-facing acknowledgment” is not guaranteed

The proposed helper calls:

```csharp
await _sendMessage(message, false);
```

In `AgentViewModel`, that callback invokes `SendMessageAsync`. After the model response returns, `SendMessageAsync` parses embedded commands and enqueues any parsed command. Thus:

- the rejected original command is not automatically retried by the helper;
- but the acknowledgment is not necessarily terminal at the agent/pipeline level;
- the receiving model could emit a new command, which the normal parser would enqueue.

The proposal needs either an existing verified no-command feedback contract or an explicit test demonstrating that this acknowledgment cannot cause an unintended follow-up. The attached source does not provide that guarantee.

### D. No-automatic-retry claim is only local to the helper

The illustrative helper does not call `ExecuteCommandAsync` again, which supports “no direct retry.” It does not control retries in `AgentBackchannelQueue`, model-generated follow-up commands, or external orchestration. Those components were not supplied.

### E. Best-effort logging can reduce rejection observability

The proposed helper catches logging exceptions and proceeds to acknowledgment. That preserves rejection finality, but if both logging and acknowledgment fail, there may be no persisted or visible evidence. This is acceptable only if the requirement is “must not execute,” not if it requires guaranteed durable rejection evidence.

### F. Resolver exceptions are not addressed

The proposal handles an empty/null resolver result but does not specify behavior if `_peerResolver.Invoke(...)` throws. The existing handler would exit before local execution, but whether that is recorded as a route rejection depends on the surrounding queue and exception handling. This is an evidence and failure-classification gap.

### G. “No RoleMapping dependency” needs narrower wording

No new dependency is introduced, but valid role selectors still depend on the existing optional `RoleMapping.json` lookup. The proposal should say **“no new RoleMapping dependency”**, not imply that role mapping is irrelevant to routing.

## 4. Evidence gaps

- Actual Scotty-family agent configuration files containing `Designation` and `Focus`.
- Confirmation of which workspace contains which Scotty variant.
- Proof that `Manager` resolves uniquely and to the intended endpoint.
- `WorkspaceConfig` model and workspace-loading path.
- `BackchannelCommand` model/parser for null, blank, and malformed `RouteTo`.
- `AgentBackchannelQueue` retry and exception behavior.
- `AgentResponseProtocolHandler.ParseEmbeddedCommand`.
- `_sendMessage`/`SendMessageAsync` feedback contract proving whether acknowledgment responses can emit commands.
- Existing Q-020/RLH logs and raw dispatch payload.
- Actual `Jobs/RoleMapping.json`, if present.
- Tests or harnesses for valid selectors, self-routing, Manager routing, rejection, and blank local execution.
- Runtime evidence that Q-021 replace feedback remains unchanged.

## 5. Additional read-only source needed

Inspect, without modification:

1. `WorkspaceConfig` and workspace composition/loading code.
2. Active `Dashboard/AgentConfigs/*.json` for Scotty variants and Manager-related focus values.
3. `AgentBackchannelQueue.cs`.
4. `BackchannelCommand` and parser code.
5. `AgentResponseProtocolHandler.ParseEmbeddedCommand`.
6. Active `Jobs/RoleMapping.json`.
7. Q-020/RLH backchannel logs.
8. Existing routing and replace-feedback tests.

The minimum validation matrix should include:

- valid agent, designation, focus, role, `all`, and `broadcast`;
- explicit current-agent selector;
- unresolved `RLH`;
- blank, null, and whitespace route;
- Manager return from each relevant Scotty workspace;
- acknowledgment-send failure;
- resolver exception;
- valid and invalid `replace_file` commands with no route.

## Conclusion

The proposal’s core control-flow correction is compatible with the inspected source: reject an unresolved nonblank route before `LOCAL_EXEC`, use the existing `LogAsync` path for `ROUTE_REJECTED`, preserve the resolver and blank-route path, and keep replace-file feedback helpers unchanged.

The proposal is not fully validated because Manager focus metadata and unique Manager endpoint semantics are absent, and `_sendMessage` does not by itself prove a terminal acknowledgment with no possible model-generated follow-up. The correct status is **conditionally supported; implementation authorization should wait for the identified metadata, queue, parser, feedback-loop, and Manager-routing evidence**.

No application source, routing behavior, queue state, or lesson was modified.
The validation receipt append command was emitted for:

`Brain/LPFastFix_Pipeline/runs/fastfix_live_001/Q-022_CodePatch_Validation.md`

Persistence is not yet confirmed. I have not dispatched the receipt to Scotty2; I will wait for save confirmation before issuing the separate `chat_request`.
