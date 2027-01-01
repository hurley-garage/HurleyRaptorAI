# Pre-Execution Review: Happy's Great Glass Breakout — Overlay R2

- **Reviewer:** Spock7 (`AI-30`, Code Validator)
- **Verdict:** `PRE_EXECUTION_FAIL`
- **Review Type:** Static pre-execution review (patch NOT executed; `dotnet build` NOT run)
- **Reviewed Artifacts:**
  - `Happy_GreatGlassBreakout_Overlay_R2_Patch.ps1`
  - `Happy_GreatGlassBreakout_Overlay_R1_PreExecutionReview.md`
  - `Happy_GreatGlassBreakout_Overlay_R1_Patch.ps1`
  - `HappyAquariumBridgeMilestone2_BodyRestoration_v3.cs`
  - `HappyAquariumBridgeMilestone2_BodyRestoration_v3.csproj`
  - `Happy_LP_Iteration3_Receipt.md`
  - `Happy_Experience_Principles.md`

## Status of Prior Overlay R1 Findings

- **B-1 (`AquariumView` timer leak on overlay close):** **RESOLVED** — `AquariumView.StopAnimation()` stops `timer`, and `DesktopOverlay.Closed` calls both `movementTimer.Stop()` and `fish.StopAnimation()`.
- **B-2 (fish sprite clipping & `RETURN HOME` overlap):** **RESOLVED** — inside `300×280` overlay, `FishPosition` holds center at `x ∈ [138, 162]`, `y ∈ [95, 105]`:
  - Facing right (`+1`): tail left `12`, glow right `270`.
  - Facing left (`-1`): glow left `30`, tail right `288`.
  - Vertical: glow top `7`, glow/fin bottom `193–195`.
  - `RETURN HOME` (`Height = 36`, bottom margin `22`) occupies `y ∈ [222, 244]`, leaving `27–29 px` clearance above the button (more than its `18 px` gold `DropShadowEffect` blur) and `22 px` clearance below.
- **B-3 (anonymous lambda unsubscribe):** **RESOLVED** — uses named methods `OnDesktopHomeRequested` and `OnDesktopClosed` for both `+=` and `-=`.
- **H-1 (`movementTimer` started before `Loaded`):** **RESOLVED** — `movementTimer.Start()` runs inside `Loaded` after `PositionAtSafeDesktopPoint()` and `SetNextTarget()`.
- **H-2 (fish always faced right when moving left):** **RESOLVED** — `FacingDirection` is updated in `MoveGently()` (`dx < 0 ? -1 : 1`) and honored by `DrawFish`.
- **M-1 (`RETURN HOME` glow halo clearance):** **RESOLVED** — `Margin = new Thickness(0, 0, 0, 22)` gives full bottom clearance for `BlurRadius = 18`.
- **M-2 (show-before-hide & `MainWindow.Closed` cleanup):** **PARTIALLY RESOLVED** — `desktopOverlay.Show(); Hide();` is fixed, **but** `MainWindow.Closed` triggers `Show()`/`Activate()` on the closed window via `OnDesktopClosed` (see **B-5** below).
- **M-3 (propagate `ReducedMotion`):** **RESOLVED** (for fish animation) — `aquarium.ReducedMotion` is passed into `DesktopOverlay` and applied to `fish.ReducedMotion`. (Note: `movementTimer` window glide still runs when `ReducedMotion` is true; optional to gate.)
- **M-4 (dead `if (!closing)` check):** **RESOLVED** — removed.
- **M-5 (`MainWindow` side panel `ScrollViewer`):** **RESOLVED** — wraps `panel` in `ScrollViewer` with `VerticalScrollBarVisibility = ScrollBarVisibility.Auto`.

## Blocking Findings (Require New Patch Overlay R3 + Repeat Review)

### B-4: Missing `if (!DesktopMode)` guard in `AquariumView.OnRender` (regression from Overlay R1)
`Happy_GreatGlassBreakout_Overlay_R2_Patch.ps1` **dropped** the `'transparent desktop rendering'` `Replace-Exact` block that was present in Overlay R1. In R2, `DesktopMode` is checked only in `FishPosition()`, never in `OnRender()`.

As a result, even though `DesktopOverlay` sets `AllowsTransparency = true` and `Background = Brushes.Transparent`, `fish.OnRender()` will still paint:
- The opaque `300×280` blue water gradient rectangle,
- The opaque brown sand bar across the bottom (`height * 0.88`), and
- The treasure chest landmark (`x = 228, y = 204.4`, overflowing the overlay edges).

This completely breaks the transparent floating-fish overlay requirement.

**Minimal fix:** Restore the Overlay R1 `Replace-Exact` block in `OnRender` wrapping the water rectangle, sand rectangle, and `DrawLandmark(dc, width, height);` inside `if (!DesktopMode) { ... }`. Also restore/add post-patch assertions checking `if (!DesktopMode)`, `AllowsTransparency = true`, `Topmost = true`, and `DesktopMode = true`.

### B-5: `MainWindow.Closed` triggers `Show()` / `Activate()` on an already-closed window
In `MainWindow`:
```csharp
Closed += (_, _) => desktopOverlay?.Close();
```
If the user closes `MainWindow` while `desktopOverlay` is open and `MainWindow` is hidden (for example, via taskbar close or `Alt+F4`):
1. `MainWindow.Closed` runs `desktopOverlay?.Close();`.
2. That fires `OnDesktopClosed(sender, e)` while `ReferenceEquals(sender, desktopOverlay)` is still `true`.
3. `OnDesktopClosed` calls `Show();` and `Activate();` on the **already-closed** `MainWindow`.
4. WPF throws `InvalidOperationException` (`Cannot set Visibility to Visible or call Show... after a Window has closed.`).

**Minimal fix:** Clear `desktopOverlay` and detach `OnDesktopHomeRequested` / `OnDesktopClosed` before calling `overlay.Close()` in `MainWindow.Closed` (mirroring `ReturnHomeFromDesktop`):
```csharp
Closed += (_, _) =>
{
    var overlay = desktopOverlay;
    desktopOverlay = null;
    if (overlay is not null)
    {
        overlay.HomeRequested -= OnDesktopHomeRequested;
        overlay.Closed -= OnDesktopClosed;
        overlay.Close();
    }
};
```

## Non-Blocking / Informational Notes

- `movementTimer` continues gliding `DesktopOverlay` across the work area even if `ReducedMotion` is `true` (internal tail/fin/bobbing animation pauses). Optionally consider whether `ReducedMotion` should also hold or slow window motion.
- In `MoveGently()`, when `distance < 8`, `FacingDirection` updates for the just-reached target for one `45 ms` tick before updating for the next target on the following tick (harmless).
- `SetNextTarget()` uses `Math.Max(1, maxLeft - workArea.Left - margin)`, which could exceed `workArea` by at most `1 px` only on pathologically tiny displays narrower than `324 px`.
- Notice that `water` `LinearGradientBrush` in `OnRender` can be placed inside `if (!DesktopMode)` when restoring **B-4**.

## Passed Checks

- **PowerShell syntax & here-string structure:** Clean, flat `@' ... '@` blocks at column 0; no trailing prose; valid `Write-Host` ending.
- **Newline normalization & exact matching:** `Replace-Exact` normalizes `$Expected` and `$Replacement` to LF and asserts match count `== 1` for all 9 source replacements and 2 project replacements; verified against exact baseline source and project files.
- **Baseline hash verification:** Matches `Happy_LP_Iteration3_Receipt.md` hashes (`F44E92F14BAB63080DC7A7D991C861DAC5F9B6DE6A7B0AEA6A4ACFAEC47606B7` and `68A205F923E3290AFDB3162304E363A2C91E52C04AFA5A017322015E3EAC8ACB`).
- **In-memory edits & preservation:** Writes only to new `Brain/Experiments/Pet/HappyGreatGlassBreakout_Overlay_R2` after assertions pass, with overwrite guard. Baseline and prior revisions remain untouched.
- **Target runtime & project compatibility:** `net10.0-windows`, `UseWPF=true`, `Nullable=enable`, `ImplicitUsings=enable`, `EnableDefaultCompileItems=false`, `<RootNamespace>HappyAquariumBridgeMilestone2</RootNamespace>`; updates `<Compile Include>` and `<AssemblyName>` to `HappyGreatGlassBreakout_Overlay_R2`.
- **Bridge & scope compliance:** Existing bridge, observation, action validation, and aquarium features are preserved; no games, surprises, unrelated edits, or Raptor core changes.
- **Deferred items (unchanged):** `RT-03`, `RT-04`, naive timestamp portability, remaining aquarium scenery, and full release acceptance.

## Required Next Step

Preserve `Happy_GreatGlassBreakout_Overlay_R1_Patch.ps1` and `Happy_GreatGlassBreakout_Overlay_R2_Patch.ps1` as evidence. Do **not** execute Overlay R2. TARS7 should produce a standalone `Happy_GreatGlassBreakout_Overlay_R3_Patch.ps1` targeting a new directory (`Brain/Experiments/Pet/HappyGreatGlassBreakout_Overlay_R3`) fixing **B-4** and **B-5** (and preserving all resolved R1 fixes), then resubmit to Spock7 for repeat pre-execution review.
