# Validation Findings: Happy's Great Glass Breakout — Overlay R4

- **Validator:** Spock7 (`AI-30`, Code Validator)
- **Validation Scope:** Independent validation of saved `HappyGreatGlassBreakout_Overlay_R4` against approved bounded overlay scope, baseline preservation, and `Happy_Experience_Principles.md`. Validation only — no fixes applied, no features added.
- **Evidence Status Summary:**
  - **SAVED (attached and inspected):**
    - `Brain/Experiments/Pet/HappyGreatGlassBreakout_Overlay_R4/HappyGreatGlassBreakout_Overlay_R4.cs`
    - `Brain/Experiments/Pet/HappyGreatGlassBreakout_Overlay_R4/HappyGreatGlassBreakout_Overlay_R4.csproj`
  - **BUILT:** `UNVERIFIED` (no `dotnet build` log attached)
  - **TESTED:** `UNVERIFIED` (automated isolated .NET 10 WPF validation test script to be generated next)
  - **OBSERVED (human desktop launch, movement, RETURN HOME):** `UNVERIFIED` (no execution log, screenshot, or human observation report attached)
- **Overall Validation Status:** `UNVERIFIED — STATIC DEFECT FOUND (DEF-01)` (cannot confirm launch, desktop movement, or RETURN HOME restoration without execution/observation evidence)

## Requested Confirmations Status

| Requirement | Static Code Check | Build / Automated Test | Human Runtime Observation | Status |
| --- | --- | --- | --- | --- |
| Application launched over actual Windows desktop | PASS (transparent, topmost, borderless `DesktopOverlay` implemented) | UNVERIFIED | UNVERIFIED | **UNVERIFIED** |
| Happy appeared visibly on desktop (no opaque tank/sand/chest) | PASS (`if (!DesktopMode)` hides water, sand, chest; `FishPosition` centered in `300×280`) | UNVERIFIED | UNVERIFIED | **UNVERIFIED** |
| Happy moved gently within safe work-area bounds and reversed facing | PASS (`Loaded` starts `movementTimer`; `SetNextTarget` uses `SystemParameters.WorkArea` with `margin = 12`; `FacingDirection = dx < 0 ? -1 : 1`) | UNVERIFIED | UNVERIFIED | **UNVERIFIED** |
| Glowing `RETURN HOME` control safely and immediately restored aquarium | PASS (`DropShadowEffect` gold glow, bottom margin `22`, named handlers, `Close()` + `Show()`/`Activate()` + re-enable button) | UNVERIFIED | UNVERIFIED | **UNVERIFIED** |
| Closing hidden `MainWindow` closes overlay safely without exception | PASS (`MainWindow.Closed` clears `desktopOverlay`, detaches both handlers, then calls `overlay.Close()`) | UNVERIFIED | UNVERIFIED | **UNVERIFIED** |
| Overlay timer/renderer cleanup on close | PASS (`DesktopOverlay.Closed` stops `movementTimer` and calls `fish.StopAnimation()`) | UNVERIFIED | UNVERIFIED | **UNVERIFIED** |
| Baseline bridge, observation, action validation, and `DrawFish` preserved | PASS (logic intact) | UNVERIFIED | UNVERIFIED | **UNVERIFIED** |
| Baseline UI label text fidelity | **FAIL (`DEF-01`)** — mojibake in 3 UI labels | UNVERIFIED | UNVERIFIED | **FAIL** |

## Static Defect Found (No Fix Applied — Validation Only)

### DEF-01 (Regression — UI String Encoding Corruption / Mojibake)
Three UI label strings in the actual saved `HappyGreatGlassBreakout_Overlay_R4.cs` contain double-encoded UTF-8 (Windows-1252 mojibake) instead of the baseline Unicode characters:

| Location | Baseline (`BodyRestoration_v3.cs`) | Saved `Overlay_R4.cs` |
| --- | --- | --- |
| `MainWindow` subtitle | `"Manual aquarium ↔ Happy round trip"` | `"Manual aquarium â†” Happy round trip"` |
| `MainWindow` event header | `"EVENT JSON — give this to Happy"` | `"EVENT JSON â€” give this to Happy"` |
| `MainWindow` action header | `"ACTION JSON — paste Happy's answer"` | `"ACTION JSON â€” paste Happy's answer"` |

- **Likely root cause:** Windows PowerShell 5.1 `Get-Content -Raw` reads UTF-8 files without BOM as Windows-1252/ANSI, and `Set-Content -Encoding utf8` then writes the corrupted characters out as UTF-8.
- **Impact:** Functional behavior is unaffected, but user-visible labels regress from the accepted Iteration 3 baseline readability. (Note: `Happy_Experience_Principles.md` emphasizes preserving previously accepted experiences.)
- **Action:** Recorded as a defect. Not fixed here per validation-only mandate.

## Static Requirements & Code Audit

- **Project configuration (`HappyGreatGlassBreakout_Overlay_R4.csproj`):** Targets `net10.0-windows`, `UseWPF=true`, `Nullable=enable`, `ImplicitUsings=enable`, `AssemblyName=HappyGreatGlassBreakout_Overlay_R4`, `RootNamespace=HappyAquariumBridgeMilestone2`, `EnableDefaultCompileItems=false`, `<Compile Include="HappyGreatGlassBreakout_Overlay_R4.cs" />`.
- **Overlay window attributes:** `Width = 300`, `Height = 280`, `WindowStyle.None`, `AllowsTransparency = true`, `Background = Brushes.Transparent`, `ShowInTaskbar = false`, `Topmost = true`, `ResizeMode.NoResize`, `ShowActivated = false`, `fish.IsHitTestVisible = false`.
- **Sprite fit geometry (`300×280`):**
  - `FishPosition` in `DesktopMode`: `x ∈ [138, 162]`, `y ∈ [95, 105]`.
  - Horizontal extents: tail/glow stay within `x ∈ [12, 288]`.
  - Vertical extents: glow/fins stay within `y ∈ [7, 195]`, leaving `≥ 27 px` above `RETURN HOME` (`y ∈ [222, 244]`) and `22 px` below for the `18 px` gold `DropShadowEffect`.
- **Lifecycle safety:** Named handlers (`OnDesktopHomeRequested`, `OnDesktopClosed`) are subscribed and unsubscribed consistently; `desktopOverlay.Show()` runs before `Hide()`; `MainWindow.Closed` detaches handlers and nulls `desktopOverlay` before calling `overlay.Close()`; `DesktopOverlay.Closed` stops `movementTimer` and calls `fish.StopAnimation()`.
- **Scrollable side panel:** `panel` is wrapped in a `ScrollViewer` with `VerticalScrollBarVisibility = ScrollBarVisibility.Auto`.
- **Bridge preservation:** `BridgeEvent`, `BridgeAction`, `ValidationResult`, `BridgeContract`, and `BridgeFileStore` match the baseline logic unchanged.
- **No out-of-scope additions:** No games, surprises, unrelated edits, or Raptor core changes.

## Remaining Limitations (Recorded)

1. **Unverified execution & visual observation:** No `dotnet build` log, automated test output, or human desktop screenshot/report for Overlay R4 was supplied. Claiming launch, visible movement, or `RETURN HOME` restoration is not permitted without evidence.
2. **UTF-8 mojibake in 3 UI labels (`DEF-01`):** Visible text regression introduced during PowerShell file round-trip.
3. **`ReducedMotion` scope:** Setting `aquarium.ReducedMotion = true` freezes fish tail/fin/bobbing animation in the overlay, while `DesktopOverlay`'s `movementTimer` continues gliding the overlay window across the desktop.
4. **Extreme tiny-display edge case:** `SetNextTarget()` uses `Math.Max(1, maxLeft - workArea.Left - margin)`, which could allow up to `1 px` overflow only on displays where work-area width `< 324 px` or height `< 304 px`.
5. **Minor allocation note:** In `AquariumView.OnRender`, the `water` `LinearGradientBrush` is constructed before checking `if (!DesktopMode)` (harmless).
6. **PowerShell/evidence note:** Pre-execution review of `Happy_GreatGlassBreakout_Overlay_R4_Patch.ps1` passed static checks but did not catch Windows PowerShell 5.1 default ANSI read encoding on UTF-8 without BOM; future patch scripts should read with `[System.IO.File]::ReadAllText($path, [System.Text.Encoding]::UTF8)` (or `Get-Content -Encoding UTF8`).

## Deferred Items (Not Failed)

- `RT-03` and `RT-04` (pre-existing defects recorded in Iteration 3 receipt)
- Naive timestamp portability
- Remaining aquarium scenery and original swimming behavior
- Full release acceptance

## Next Step

After save confirmation of this validation findings file, generate a task-specific PowerShell validation script (`Test_HappyGreatGlassBreakout_Overlay_R4.ps1`) using an isolated temporary .NET 10 WPF project that compiles the actual saved `HappyGreatGlassBreakout_Overlay_R4.cs`, tests bridge contract/boundaries/invalid inputs, overlay configuration/lifecycle/cleanup/bounds/facing, encoding fidelity (`DEF-01`), and prints manual visual and interaction checks for the human to run and confirm on Windows.
