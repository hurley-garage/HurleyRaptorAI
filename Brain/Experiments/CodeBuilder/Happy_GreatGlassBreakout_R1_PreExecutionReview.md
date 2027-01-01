# Pre-Execution Review: Happy's Great Glass Breakout — R1

- **Reviewer:** Spock7 (`AI-30`, Code Validator)
- **Verdict:** `PRE_EXECUTION_FAIL`
- **Review Type:** Static pre-execution review (patch NOT executed; `dotnet build` NOT run)
- **Reviewed Artifacts:**
  - `Happy_GreatGlassBreakout_R1_Patch.ps1`
  - `HappyAquariumBridgeMilestone2_BodyRestoration_v3.cs`
  - `HappyAquariumBridgeMilestone2_BodyRestoration_v3.csproj`
  - `Happy_LP_Iteration3_Receipt.md`
  - `Happy_Experience_Principles.md`

## Approved Scope Checked

- Create a task-specific revision from the validated Happy aquarium baseline.
- Add a simple `Leave Aquarium` action displaying Happy on a calm open-desktop scene.
- Provide a clear glowing `RETURN HOME` control that immediately restores the aquarium view.
- Preserve existing bridge, observation, action validation, and aquarium behavior.
- Retain gentle movement and enforce a safe fish boundary.
- Add no games, surprises, or unrelated changes.

## Blocking Findings (Require New Patch R2 + Repeat Review)

### B-1: PowerShell parse failure from trailing uncommented text
At the end of `Happy_GreatGlassBreakout_R1_Patch.ps1`:
```text
Write-Host "Original baseline preserved."
Don't execute this patch until Spock7 returns PRE_EXECUTION_PASS.
```
The final line is uncommented prose containing an unmatched single quote (`Don't`). PowerShell cannot parse or execute the script as saved.

### B-2: Guaranteed self-failing verification check
`DrawDesktop` inserts:
```csharp
dc.DrawRectangle(new SolidColorBrush(Color.FromRgb(244, 248, 255)), new Pen(ColorBrush(Color.FromRgb(130, 154, 184)), 2), new Rect(width * .12, height * .12, width * .76, height * .50));
```
A later replacement performs a no-op identity replace on the same substring, and then the script asserts:
```powershell
if ($source -match 'new SolidColorBrush\(Color.FromRgb\(244, 248, 255\)\), new Pen') {
    throw 'Patch verification failed: malformed desktop drawing expression remains.'
}
```
This regex unconditionally matches the exact valid line inserted by `DrawDesktop`, so the patch always throws before writing the modified source or project file (leaving unmodified copied baseline files in `Brain/Experiments/Pet/HappyGreatGlassBreakout_R1`).

### B-3: Safe boundary rectangle drawn inside fish transform (`DrawFish`)
The patch inserts the boundary `dc.DrawRoundedRectangle(...)` immediately after `dc.DrawEllipse(glow, null, new Point(-4, 0), 112, 88);` inside `DrawFish`. At that point, `DrawingContext` has active `TranslateTransform(position.X, position.Y)` and `ScaleTransform(direction, 1)` transforms. The boundary box will therefore move with Happy and mirror horizontally when facing left instead of remaining aligned with the viewport. It must be drawn in `OnRender` outside `DrawFish`'s transforms.

### B-4: Existing swimming arrival regression under unconditional `ClampToBounds`
`ClampToBounds` (`horizontalMargin = 130`, `verticalMargin = 95`) is applied unconditionally in `FishPosition` and the swim tick even when Happy is inside the aquarium (`!outsideAquarium`).
- At `MinWidth = 820` (sidebar `365`, canvas width ~`455`), `maxX = 455 - 130 = 325`.
- `plants` landmark target: `455 * 0.18 = 81.9` (`< 130`).
- `treasure chest` landmark target: `455 * 0.76 + 40 = 385.8` (`> 325`).
- Happy gets clamped away from the target so `distance < 5` can never occur, breaking validated swimming arrival and creating an infinite swimming loop at narrower supported window sizes.

### B-5: Gentle positional movement frozen on the open desktop
`LeaveAquarium()` sets `manualFishPosition = new Point(ActualWidth * .50, ActualHeight * .55)` and `swimTarget = null`. Because `FishPosition()` always returns the static clamped `manualFishPosition` whenever it is non-null, Happy stops drifting/swimming gently while on the open desktop (only tail/fin animation remains). This conflicts with the approved requirement to "retain gentle movement" on the open-desktop scene.

## High-Priority Patch Hygiene / Determinism Findings

### H-1: Missing baseline project hash verification
The patch verifies the baseline `.cs` SHA256 (`F44E92F14BAB63080DC7A7D991C861DAC5F9B6DE6A7B0AEA6A4ACFAEC47606B7`), which matches `Happy_LP_Iteration3_Receipt.md`, but does not verify the baseline `.csproj` SHA256 (`68A205F923E3290AFDB3162304E363A2C91E52C04AFA5A017322015E3EAC8ACB`).

### H-2: Missing deterministic match-count checks and newline handling
- None of the `.Replace(...)` calls verify that the expected target string matched exactly once.
- Multiline search strings depend on `[Environment]::NewLine` without normalizing or verifying line endings.
- `.csproj` string replacements are not asserted after replacement.
- Ten identity no-op `.Replace(X, X)` calls remain in the script and should be removed.

### H-3: Partial artifact writes on failure and overwrite behavior
The patch creates `Brain/Experiments/Pet/HappyGreatGlassBreakout_R1` and copies baseline files before completing in-memory patching and validation. A failed run leaves behind unpatched copies. Prefer transforming and verifying in memory before writing to the new revision directory, and guard against overwriting an existing revision folder/version.

## Medium Findings (State & Experience Alignment)

### M-1: Bridge / observation interactions while outside the aquarium
- When `outsideAquarium == true`, `GenerateObservation()` still announces `"Look! The treasure chest is glowing!"` even though the chest is hidden on the open desktop.
- When `outsideAquarium == true`, `Perform("swim")` still sets `swimTarget` to hidden aquarium landmark coordinates and reports arrival on the desktop.
- `LeaveAquarium()` clears `swimTarget` but does not clear `swimLandmark`.
Define explicit, clean behavior (e.g., guard or return home / explain gently when outside) while preserving normal aquarium behavior when home.

### M-2: `RETURN HOME` visual prominence ("glowing")
`returnHomeButton` is styled bold dark blue on yellow (`Color.FromRgb(255, 239, 112)`), without a glow effect (e.g., `DropShadowEffect`, illuminated border/halo). Confirm that it reads clearly as a calm, glowing `RETURN HOME` control, especially alongside `ReducedMotion`.

### M-3: Side panel height at `MinHeight = 600`
Adding two buttons (`Leave aquarium`, `RETURN HOME`) to the fixed `StackPanel` (no `ScrollViewer`) may crowd or clip controls at `MinHeight = 600`. Consider wrapping the panel or verifying fit visually.

### M-4: In-window desktop representation
`DrawDesktop` renders a stylized static panel labeled `OPEN DESKTOP` inside the aquarium canvas rather than a transparent/floating desktop window. That is safe and nonintrusive for a bounded First Step, but should be explicitly confirmed as matching Happy's intended open-desktop first step.

## Passed Checks / Observations

- **Original file preservation:** Patch targets a new directory (`Brain/Experiments/Pet/HappyGreatGlassBreakout_R1`) and does not modify `HappyAquariumBridgeMilestone2_R2_BodyRestoration_v3`.
- **Target runtime & project compatibility:** Baseline `.csproj` targets `net10.0-windows`, `UseWPF=true`, `Nullable=enable`, `ImplicitUsings=enable`, `EnableDefaultCompileItems=false`. Updating `<Compile Include>` and `<AssemblyName>` while keeping `<RootNamespace>` as `HappyAquariumBridgeMilestone2` is compatible with the C# namespace and .NET 10 WPF.
- **Referenced C# members & types:** Added members (`leaveAquariumButton`, `returnHomeButton`, `outsideAquarium`, `IsOutsideAquarium`, `LeaveAquarium`, `ReturnHome`, `DrawDesktop`, `ColorBrush`, `ClampToBounds`) and WPF APIs (`FontWeights`, `Brushes`, `SolidColorBrush`, `Color.FromRgb`, `Color.FromArgb`, `Pen`, `FormattedText`, `CultureInfo.InvariantCulture`, `FlowDirection`, `Typeface`, `Math.Clamp`, `Math.Max`) are valid in the baseline file's imported namespaces.
- **No out-of-scope additions:** No games, surprises, or Raptor core changes were introduced.
- **Startup status message change (Low):** Baseline `"Generate one observation to begin."` changes to `"Generate one observation to begin. Happy is safely inside the aquarium."` (acceptable, note for regression checks).
- **Pre-first-layout call (Low):** Calling `LeaveAquarium()` when `ActualWidth`/`ActualHeight` are `0` sets `manualFishPosition` to `(0, 0)`, safely clamped to `(130, 95)` by `ClampToBounds`.
- **Deferred items (unchanged from receipt):** `RT-03`, `RT-04`, naive timestamp portability, remaining aquarium scenery, and full release acceptance remain deferred and are not failed here.

## Required Next Step

Preserve `Happy_GreatGlassBreakout_R1_Patch.ps1` as evidence. TARS7 should produce a new corrected patch (e.g., `Happy_GreatGlassBreakout_R2_Patch.ps1`) resolving `B-1` through `B-5` and addressing `H-1` through `H-3` (plus `M-1` through `M-3` as appropriate within scope), then resubmit to Spock7 for repeat pre-execution review. Do **not** execute R1.
