# SDLC-002 — Workspace Toggle Review

**Scope inspected:** `Dashboard/ViewModels/WorkspaceViewModel.cs`  
**Focus:** `IsPaused` setter and agent boot behavior on workspace resume  
**C# edits:** None

## Observed Resume Logic

```csharp
if (!value)
{
    foreach (var agent in Agents)
    {
        if (!agent.IsPaused)
        {
            _ = agent.BootAgent();
        }
    }
}
```

## Findings

### 1. TOCTOU race — flagged

The code checks `agent.IsPaused` and then separately invokes `BootAgent()`. Agent state can change between those operations, allowing an agent to boot despite no longer satisfying the eligibility check.

### 2. Duplicate-boot race — flagged

The resume path does not establish an atomic “boot in progress” or “already booted” transition. Multiple workspace-resume calls, concurrent state changes, or overlapping callers could invoke `BootAgent()` more than once for the same agent unless `BootAgent()` internally provides idempotency or synchronization.

The setter’s `_config.IsPaused != value` check does not by itself guarantee protection against concurrent callers because the check and assignment are not an atomic operation.

### 3. Unobserved task exceptions — flagged

`_ = agent.BootAgent();` explicitly discards the returned task. Exceptions that escape `BootAgent()` may become unobserved, and the workspace resume operation receives no indication that boot failed.

### 4. Resume operation has no completion/error contract

The setter performs asynchronous boot initiation from a synchronous property setter. There is no awaitable completion path, aggregate failure reporting, cancellation handling, or logging visible in the inspected code.

## Verdict

The implementation is not safe to approve for the workspace-toggle contract without confirming that `BootAgent()` is fully idempotent, internally synchronized, and exception-contained. Even with such protections, the discarded task remains an observability concern.

**FAIL — TOCTOU/duplicate-boot races and unobserved task exceptions are present or insufficiently guarded in the inspected resume path.**
