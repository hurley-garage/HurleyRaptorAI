# Q-022 Validation Receipt — Routing Proposal

- **Item:** Q-022
- **Validator:** Spock2
- **Validation mode:** Independent, read-only source review
- **Change boundary:** No application code, routing behavior, queue state, or permanent lesson was modified.

## 1. Validation status

**Partially supported; proposal is directionally sound but not implementation-ready until Manager return routing is resolved.**

The attached `WorkspaceViewModel.cs` confirms that the active workspace derives its live peer collection from `WorkspaceConfig.AgentNames`, and that the existing resolver supports:

- `all` and `broadcast`;
- case-insensitive role mappings from `Jobs/RoleMapping.json`;
- case-insensitive `AgentName`;
- case-insensitive designation;
- case-insensitive focus.

`AgentBackchannelCommandHandler.cs` confirms that a nonblank route with no resolved peers falls through to `LOCAL_EXEC`, while blank or omitted routes also use that local path. The proposed rejection branch would separate those two cases without changing the resolver itself.

## 2. Validated claims

### Manager return routing

The proposal correctly identifies this as a required compatibility check. `HandleDoJobCommandAsync` constructs return commands with:

```csharp
RouteTo = "Manager"
```

However, the supplied `LPFastFix.json` roster contains only:

- `TARS2`
- `Spock2`
- `Scotty2`

`WorkspaceViewModel.WireBackchannelPeers` has no special `Manager` case. `Manager` will resolve only if it matches an existing workspace agent name, designation, focus, or role-mapping entry. The supplied sources do not show that such a match exists.

**Finding:** Manager return routing is not validated as working. The proposal is correct not to add a hard-coded Manager exception. A new rejection branch could expose an existing Manager-routing dependency on fallback behavior.

### Rejection visibility

The proposed `ROUTE_REJECTED` event would use the existing `LogAsync` path, which writes through `AppendBackchannelLog` and notifies the UI. This supports visibility in the existing backchannel log/UI channel.

The proposal should avoid implying that this necessarily provides an agent-facing conversational acknowledgment. The report appropriately treats such an acknowledgment as a separate compatibility decision.

**Finding:** Source-supported for operational log/UI visibility; agent-facing notification remains unproven.

### Preservation of blank/omitted-route local execution

This claim is supported. `ExecuteCommandAsync` trims `RouteTo`, enters the routing block only for a nonblank value, and otherwise proceeds to `LOCAL_EXEC`. `AgentViewModel.BootAgent` directly invokes local commands without a route.

**Finding:** The proposed branch preserves intentional blank/omitted-route local execution, provided it is inserted only after a nonblank route fails resolution.

### Preservation of valid selectors

The proposal leaves `WireBackchannelPeers` unchanged, so the listed valid selector behavior remains unchanged in source:

- exact case-insensitive agent names;
- designation;
- focus;
- role mapping;
- `all`;
- `broadcast`.

Forwarding also retains the existing multi-peer loop and clears `RouteTo` only on the forwarded clone.

**Finding:** Supported at the control-flow level. Runtime confirmation is still needed for actual configured designations, focuses, and role-map contents.

### Reliance on existing workspace metadata

The proposal correctly avoids introducing a second hard-coded roster. `WorkspaceViewModel.LoadAgents` loads only listed, readable agent configurations from `config.AgentNames`, and the resolver operates on the resulting `Agents` collection.

However, calling `LPFastFix.json` definitively “authoritative” requires the omitted workspace-loading path and `WorkspaceConfig` model. The supplied file demonstrates configured membership, but not the complete loading/provenance chain.

**Finding:** Existing workspace metadata is the demonstrated discovery source; authoritative status remains unverified end-to-end.

## 3. Discrepancies and unsupported assumptions

1. **Historical RLH confirmation is asserted but not independently evidenced here.**  
   The proposal says RLH executed locally on Scotty2, but no Q-020 log, command payload, resolver trace, or runtime record is attached. The source proves that this outcome is possible, not that the cited event occurred exactly as described.

2. **“Unknown destination” remains conditional on resolver output.**  
   The handler rejects neither an empty resolver result nor a null result; it falls through locally. The resolver could still throw, alias a value, or return a peer. The proposal should state that the proposed branch rejects destinations that the existing resolver returns as unresolved.

3. **Rejection visibility is not the same as rejection persistence.**  
   `LogAsync` visibly emits the event, but persistence behavior, log location, queue classification, and exception handling require `AgentBackchannelQueue` and logging implementation review.

4. **The proposal’s “all valid selectors” claim is source-based, not runtime-verified.**  
   The role mapping is loaded dynamically and may be absent, malformed, or mapped to an absent agent. The resolver then falls through to ordinary matching as described.

5. **Current-agent selector behavior remains unresolved.**  
   If the resolver returns the current agent, the handler forwards to that peer and clears `RouteTo`; if it returns no peer, the proposed change would reject. The proposal correctly marks this for validation but does not establish the intended contract.

6. **`Manager` may be valid through metadata not supplied here.**  
   The LPFastFix roster alone does not prove Manager is invalid. Manager could match a designation, focus, role mapping, or another workspace configuration.

## 4. Evidence gaps

- `WorkspaceConfig` definition and workspace-loading/composition path.
- The actual LPFastFix `Jobs/RoleMapping.json`, if present.
- Agent configuration files containing designation and focus values.
- `BackchannelCommand` model/parser, especially missing, null, and whitespace `RouteTo`.
- `AgentBackchannelQueue` implementation and failure/log handling.
- Q-020/RLH raw command and backchannel logs.
- Runtime confirmation of the active Scotty2 workspace and resolver result for RLH.
- Runtime or metadata confirmation of whether `Manager` resolves.
- Existing tests or harnesses for valid agent, role, designation, focus, broadcast, invalid, blank, and Manager routes.

## 5. Additional read-only source needed

Before implementation authorization, inspect:

1. `WorkspaceConfig` and workspace-loading code.
2. `Jobs/RoleMapping.json` for the active workspace.
3. `AgentConfigs/*.json` for configured designations/foci.
4. `BackchannelCommand` and parser code.
5. `AgentBackchannelQueue`.
6. Q-020 routing logs and preserved dispatch artifacts.
7. Existing routing tests, if available.

A harmless metadata-only matrix should then verify:

- valid agent route;
- valid designation;
- valid focus;
- valid role mapping;
- `all`/`broadcast`;
- invalid `RLH`;
- blank/omitted route;
- current-agent selector;
- `Manager` return route.

## Conclusion

The proposal’s smallest correction is technically consistent with the inspected handler: reject only a nonblank route whose existing resolver returns no peers, log `ROUTE_REJECTED`, and leave blank-route local execution and resolver logic unchanged.

The principal unresolved risk is `RouteTo = "Manager"`. The supplied LPFastFix roster does not include Manager, and no special Manager resolution exists in the inspected resolver. Manager return routing must therefore be proven through existing workspace metadata before implementation. The proposal should be treated as **conditionally validated and not yet implementation-authorized**.

No application code, routing behavior, queue state, or permanent lesson was modified.
The validation receipt append command was emitted for:

`Brain/LPFastFix_Pipeline/runs/fastfix_live_001/Q-022_Validation.md`

Persistence is not yet confirmed. I have not dispatched it to Scotty2; I will wait for save confirmation before issuing the separate authorized `chat_request`.
