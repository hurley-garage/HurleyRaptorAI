# Pre-Execution Review: Happy's Great Glass Breakout — Overlay R1

- **Reviewer:** Spock7 (`AI-30`, Code Validator)
- **Verdict:** `PRE_EXECUTION_FAIL`
- **Review Type:** Static pre-execution review (patch NOT executed; `dotnet build` NOT run)
- **Reviewed Artifacts:**
  - `Happy_GreatGlassBreakout_Overlay_R1_Patch.ps1`
  - `HappyAquariumBridgeMilestone2_BodyRestoration_v3.cs`
  - `HappyAquariumBridgeMilestone2_BodyRestoration_v3.csproj`
  - `Happy_LP_Iteration3_Receipt.md`
  - `Happy_GreatGlassBreakout_R4_PreExecutionReview.md`
  - `Happy_Experience_Principles.md`

## Approved Scope Checked

- Preserve validated aquarium appearance, bridge, observation, action validation, and existing functionality.
- Hide the aquarium window while Happy explores.
- Display the existing fish renderer in a small transparent, nonintrusive, topmost WPF overlay over the actual Windows work area.
- Move the overlay gently to randomized safe desktop targets.
- Provide a clear glowing `RETURN HOME` control.
- Restore the aquarium safely and immediately.
- Add no games or surprises.

## Blocking Findings (Require New Patch Overlay R2 + Repeat Review)

### B-1: Permanent `DispatcherTimer` / `DesktopOverlay` leak on every Leave/Return cycle
`DesktopOverlay` constructs a new `AquariumView`:
```csharp
fish = new AquariumView
{
    DesktopMode = true,
    IsHitTestVisible = false
};
```
`AquariumView`'s constructor starts a 33 ms `DispatcherTimer` (`timer.Start()`), and the patch adds no way to stop it. `DesktopOverlay.Closed` stops `movementTimer`, **but never stops `fish`'s internal timer**. Each Leave/Return cycle therefore leaves a closed `AquariumView` (and its active 30 FPS `DispatcherTimer` tick callback) rooted on the WPF `Dispatcher` thread indefinitely.

**Minimal fix:** Add a `StopAnimation()` / `Stop()` method (or start/stop on `Loaded`/`Unloaded`) on `AquariumView` and call it when `DesktopOverlay` closes.

### B-2: Fish sprite is severely clipped and overlaps `RETURN HOME` inside the `300×230` overlay
In `DrawFish`, relative to Happy's center:
- Tail tip extends to `x = -126` (plus wiggle).
- Glow ellipse extends from `x = -116` to `+108` (`224 px` wide) and `y = -88` to `+88` (`176 px` tall).
- Body/snout extends to `x = +80`; dorsal/ventral fins extend to `y = ±87`.

Inside `DesktopOverlay` (`Width = 300`, `Height = 230`), `AquariumView.FishPosition` still sweeps `x = width * (0.50 + sin * 0.24) ∈ [78, 222]` and `y = height * (0.43 + sin * 0.055) ∈ [86.25, 111.55]`:
- **Left clip:** At `x = 78`, tail tip is at `x = -48` (48 px clipped outside the transparent window); glow left edge is at `-38`.
- **Right clip:** At `x = 222`, glow right edge is at `x = 330` (30 px clipped); snout edge is at `x = 302`.
- **Vertical clip & overlap:** At `y = 86.25`, top glow hits `-1.75`. At `y = 111.55`, bottom glow/fin reaches `199.55`, colliding with the `RETURN HOME` button (`Height = 34`, bottom margin `8`, occupying `y ∈ [188, 222]`).

**Minimal fix:** In `DesktopMode`, keep Happy centered horizontally (or use a small gentle bob/drift so tail + glow stay inside `[0, Width]`), place Happy clearly above `RETURN HOME` (e.g., increase overlay height slightly and/or adjust `y` center or apply a `ScaleTransform` to `fish`), and ensure bottom margin on `RETURN HOME` accommodates its `DropShadowEffect` glow (see **M-1**).

### B-3: Broken delegate unsubscribe using anonymous lambda
In `ReturnHomeFromDesktop()`:
```csharp
desktopOverlay.HomeRequested += (_, _) => ReturnHomeFromDesktop();
...
overlay.HomeRequested -= (_, _) => ReturnHomeFromDesktop();
```
In C#, each lambda creates a distinct delegate instance; `-=` never removes the subscribed handler. Replace with a named handler method (e.g., `private void OnDesktopHomeRequested(object? sender, EventArgs e)`), or remove the redundant ineffective unsubscribe if `Closed` cleanup handles it properly.

## High-Priority Findings (Address in Overlay R2)

### H-1: `movementTimer` starts before `Loaded` initializes `Left`, `Top`, and `target`
`DesktopOverlay` calls `movementTimer.Start()` in its constructor, while `SetNextTarget()` and `PositionAtSafeDesktopPoint()` only run in `Loaded`. In WPF, `Window.Left` and `Window.Top` default to `double.NaN` before being set. If a timer tick runs before `Loaded`, `MoveGently()` computes `NaN` deltas (`distance < 8` evaluates `false`) and adds `NaN` to `Left`/`Top`.

**Minimal fix:** Start `movementTimer` inside `Loaded` immediately after `PositionAtSafeDesktopPoint()` and `SetNextTarget()`.

### H-2: Fish always faces right when overlay swims left
Because `swimTarget` is `null` in `DesktopMode`, `DrawFish` always evaluates `direction = 1` (facing right), even when `MoveGently()` moves the overlay leftward across the desktop.

**Minimal fix:** Add an optional facing override property (e.g., `public int? FacingDirection { get; set; }`) set from `dx < 0 ? -1 : 1` in `MoveGently()` so Happy faces his direction of travel.

## Medium Findings

### M-1: `RETURN HOME` glow halo clipped at window edge
With `BlurRadius = 18` and bottom `Margin = new Thickness(0, 0, 0, 8)`, the lower portion of the gold `DropShadowEffect` halo clips at the bottom border of the transparent overlay window. Increase the bottom margin to at least `18–20` (and size the window height accordingly) so the glow remains soft and unclipped.

### M-2: Hide/show ordering and `MainWindow.Closed` cleanup
- Call `desktopOverlay.Show();` before `Hide();` to avoid any transient moment with zero visible windows.
- If `MainWindow` is closed while hidden (e.g., via taskbar close), close any active `desktopOverlay` inside `MainWindow.Closed` (note: do **not** set `desktopOverlay.Owner = this`, because hiding an owner window in WPF also hides owned windows).

### M-3: Propagate `ReducedMotion` to overlay `AquariumView`
When creating `DesktopOverlay`, pass `aquarium.ReducedMotion` to the overlay's `fish` renderer (and consider whether `ReducedMotion` should pause or calm `movementTimer` too).

### M-4: Dead `if (!closing)` check in `DesktopOverlay.Closed`
`DesktopOverlay.OnClosing` always sets `closing = true` before `Closed` runs, making `if (!closing) HomeRequested?.Invoke(...)` unreachable during normal WPF close paths. (`MainWindow`'s `Closed` handler already safely restores the aquarium when the overlay is closed externally.)

### M-5: `MainWindow` side panel height at `MinHeight = 600`
Adding `Leave aquarium for desktop` to the un-scrolled `StackPanel` may crowd controls at `MinHeight = 600`. Consider wrapping `panel` in a `ScrollViewer` with `VerticalScrollBarVisibility = ScrollBarVisibility.Auto` (as done in R4).

## Passed Checks

- **PowerShell syntax & here-string structure:** Clean, flat `@' ... '@` blocks at column 0; no trailing prose; no nested here-strings; valid `Write-Host` ending.
- **Newline normalization & deterministic matching:** `Replace-Exact` normalizes `$Expected` and `$Replacement` to LF and asserts match count `== 1` for all 6 source replacements and 2 project replacements.
- **Baseline hash verification:** Checks both baseline `.cs` (`F44E92F14BAB63080DC7A7D991C861DAC5F9B6DE6A7B0AEA6A4ACFAEC47606B7`) and `.csproj` (`68A205F923E3290AFDB3162304E363A2C91E52C04AFA5A017322015E3EAC8ACB`), matching `Happy_LP_Iteration3_Receipt.md`.
- **In-memory edits & original/prior preservation:** All edits and assertions complete in memory before writing to the new directory `Brain/Experiments/Pet/HappyGreatGlassBreakout_Overlay_R1` (with overwrite guard). Baseline and R1–R4 remain untouched.
- **Target runtime & API compatibility:** Retains `net10.0-windows`, `UseWPF=true`, `Nullable=enable`, `ImplicitUsings=enable`, `EnableDefaultCompileItems=false`, `<RootNamespace>HappyAquariumBridgeMilestone2</RootNamespace>`; updates `<Compile Include>` and `<AssemblyName>` to `HappyGreatGlassBreakout_Overlay_R1`. All referenced WPF APIs (`WindowStyle.None`, `AllowsTransparency`, `ShowInTaskbar`, `Topmost`, `ResizeMode.NoResize`, `ShowActivated`, `IsHitTestVisible`, `SystemParameters.WorkArea`, `DropShadowEffect`, `CancelEventArgs`) are valid on .NET 10 Windows WPF.
- **Preservation of existing bridge & aquarium:** `BridgeContract`, `BridgeFileStore`, `GenerateObservation`, `ApplyAction`, `SaveEvent`, `LoadAction`, `Copy`, `Paste`, `Pause/Resume`, `Stop`, `DrawLandmark`, `DrawFish`, and `DrawSpeech` are preserved.
- **Scope compliance:** Bounded transparent desktop overlay milestone only; no games, surprises, unrelated edits, or Raptor core changes.
- **Deferred items (unchanged):** `RT-03`, `RT-04`, naive timestamp portability, remaining aquarium scenery, and full release acceptance.

## Required Next Step

Preserve `Happy_GreatGlassBreakout_Overlay_R1_Patch.ps1` as evidence. Do **not** execute Overlay R1. TARS7 should produce a corrected standalone `Happy_GreatGlassBreakout_Overlay_R2_Patch.ps1` targeting a new directory (`Brain/Experiments/Pet/HappyGreatGlassBreakout_Overlay_R2`) resolving **B-1**, **B-2**, and **B-3**, and addressing **H-1**, **H-2**, and **M-1** through **M-5** as appropriate within scope, then resubmit to Spock7 for repeat pre-execution review.
