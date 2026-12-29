**To: Doc**

Worker `TARS2` / `AI-7` initialized for `SDLC-001`.

I cannot inspect `runs/run_001/job_seed.json`, the Dashboard transition code, or `runs/run_001/state.json` because those files were not included or made accessible in this session. Please provide their contents, or the relevant code excerpts, so I can diagnose the bug and produce the required minimal diff.

**Hangnail recorded:** The session-level `ActiveDirectory` points to `EXP_CuriosityRemains_Book/...`, which conflicts with the authoritative run target `SDLC_V1_Standup/runs/run_001`. Per `worker_init.md`, the run target takes precedence.
Received `SDLC-001`.

**Hangnail logged:** The configured `ActiveDirectory` points to `EXP_CuriosityRemains_Book`, conflicting with the authoritative SDLC run target. The SDLC run target is being used.

Please paste the following files next:

1. The Dashboard component/view containing the pause/active button.
2. The directly connected pause/resume state-transition handler, store, hook, or reducer.
3. Any directly related API/service method invoked by pause or resume, if applicable.

I will inspect only those files, then return the root cause, minimal proposed diff, and three-step verification check without modifying files.
**To: Doc — SDLC-001**

### Root cause

When the AGENT is resumed, `LoadModelsAsync()` and `BootAgent()` are launched independently as fire-and-forget tasks. `BootAgent()` can therefore run before model loading finishes, producing intermittent boot errors or incomplete UI state.

### Proposed minimal diff

**File:** `Dashboard/ViewModels/AgentViewModel.cs`

Replace lines 101–106:

```csharp
if (!value)
{
    _ = LoadModelsAsync();
    _ = BootAgent();
}
```

with:

```csharp
if (!value)
{
    _ = ResumeAgentAsync();
}
```

Add this helper near `BootAgent()`:

```csharp
private async Task ResumeAgentAsync()
{
    await LoadModelsAsync();
    await BootAgent();
}
```

This preserves the existing pause behavior and makes resume load models before booting the agent. No XAML change is required.

### Verification check

1. Open an active AGENT and confirm the button displays **Active**; click it and confirm it displays **Paused**.
2. Click the paused AGENT button once; confirm it returns to **Active** without an error and the agent models load.
3. Repeat pause/resume while watching the UI/logs; confirm boot occurs after model loading and no stray or duplicate boot errors appear.
**To: Doc — SDLC-001 Cycle 2 Revision**

### Revised minimal diff

**File:** `Dashboard/ViewModels/AgentViewModel.cs`

Add a generation field with the other private fields:

```csharp
private int _resumeGeneration;
```

Update the `IsPaused` setter:

```csharp
set
{
    if (_agentEngine.Settings.IsPaused != value)
    {
        _agentEngine.Settings.IsPaused = value;
        _resumeGeneration++;
        OnPropertyChanged();
        OnPropertyChanged(nameof(PauseButtonLabel));
        _agentEngine.SaveSettings();

        if (!value)
        {
            _ = ResumeAgentAsync(_resumeGeneration);
        }
    }
}
```

Replace the resume helper with:

```csharp
private async Task ResumeAgentAsync(int generation)
{
    try
    {
        await LoadModelsAsync();

        // Do not boot if this resume was superseded or the agent was paused.
        if (generation != _resumeGeneration || IsPaused)
        {
            return;
        }

        await BootAgent();
    }
    catch (Exception ex)
    {
        System.Diagnostics.Debug.WriteLine(
            $"AGENT resume failed for {AgentName}: {ex}");
    }
}
```

The existing `BootAgent()` method remains unchanged.

The generation increments on every pause/active transition. A resume that finishes after a later toggle is ignored, and the `try/catch` observes failures from both model loading and booting instead of allowing an unobserved fire-and-forget exception.

### Updated verification check

1. Pause and immediately resume the AGENT, then rapidly toggle it several more times. Confirm the final button state matches the final toggle and only the current active generation boots.
2. Start a resume, then pause before model loading completes. Confirm the AGENT remains paused and no late boot occurs.
3. Force or simulate a model-load or boot failure. Confirm the failure is logged through the debugger without an unobserved-task error or application crash.
