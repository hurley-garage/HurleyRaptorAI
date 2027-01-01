# Pre-Execution Review: Happy's Great Glass Breakout — R4

- **Reviewer:** Spock7 (`AI-30`, Code Validator)
- **Verdict:** `PRE_EXECUTION_PASS`
- **Review Type:** Static pre-execution review (patch NOT executed; `dotnet build` NOT run)
- **Reviewed Artifacts:**
  - `Happy_GreatGlassBreakout_R4_Patch.ps1`
  - `Happy_GreatGlassBreakout_R3_PreExecutionReview.md`
  - `Happy_GreatGlassBreakout_R3_Patch.ps1`
  - `Happy_GreatGlassBreakout_R2_PreExecutionReview.md`
  - `Happy_GreatGlassBreakout_R2_Patch.ps1`
  - `Happy_GreatGlassBreakout_R1_PreExecutionReview.md`
  - `Happy_GreatGlassBreakout_R1_Patch.ps1`
  - `HappyAquariumBridgeMilestone2_BodyRestoration_v3.cs`
  - `HappyAquariumBridgeMilestone2_BodyRestoration_v3.csproj`
  - `Happy_LP_Iteration3_Receipt.md`
  - `Happy_Experience_Principles.md`

## Verdict Rationale

All blocking and high-priority findings from R1, R2, and R3 are resolved in standalone `Happy_GreatGlassBreakout_R4_Patch.ps1`. The patch is syntactically valid PowerShell, self-contained against the hash-verified baseline `.cs` and `.csproj`, performs all transformations and verification checks in memory before writing, protects original and prior revision artifacts, refuses to overwrite an existing `R4` directory, and stays strictly within the approved bounded scope for *The Great Glass Breakout — First Step*.

**Pre-execution review is NOT proof of execution, build, or runtime behavior.**

## Resolution of All Prior Findings

- **B-1 (R1 trailing prose / parse failure):** **RESOLVED** — ends with valid `Write-Host` output; no uncommented prose.
- **B-2 (R1 self-failing regex):** **RESOLVED** — removed; all post-patch checks match intended edits.
- **B-3 (R1 boundary inside `DrawFish` transforms):** **RESOLVED** — `DrawDesktopBoundary(dc, width, height)` is invoked in `OnRender` outside `DrawFish`'s transforms, and post-patch verification asserts no `DrawRoundedRectangle` exists between `DrawFish` and `DrawSpeech`.
- **B-4 (R1 aquarium reachability regression):** **RESOLVED** — `ClampToBounds` is conditional on `outsideAquarium`, preserving aquarium swim targets at `MinWidth = 820`.
- **B-5 (R1 static `manualFishPosition` froze desktop movement):** **RESOLVED** — `LeaveAquarium()` sets `manualFishPosition = null`, retaining gentle sinusoidal swimming on the open desktop.
- **B-6 (R2 missing newline normalization in `Replace-Exact`):** **RESOLVED** — `Replace-Exact` normalizes both `$Expected` and `$Replacement` using `-replace "`r`n?", "`n"`.
- **B-7 (R2 sinusoidal open-desktop path bypassed `ClampToBounds`):** **RESOLVED** — `FishPosition()` assigns the sinusoidal coordinates to `var point` and returns `outsideAquarium ? ClampToBounds(point, width, height) : point;`.
- **B-8 (R3 nested single-quoted here-strings):** **RESOLVED** — standalone patch with flat, properly terminated `@' ... '@` blocks at column 0.
- **B-9 (R3 mismatched/corrupted `FishPosition` replacement):** **RESOLVED** — Expected matches the exact baseline `FishPosition` text; Replacement introduces `var point` and conditional `ClampToBounds` on both return paths.
- **B-10 (R3 `Replace-AllRequired` filename typo and order bug):** **RESOLVED** — standalone patch directly references `HappyGreatGlassBreakout_R4`, `HappyGreatGlassBreakout_R4.cs`, and `HappyGreatGlassBreakout_R4.csproj`.
- **H-1 (missing baseline `.csproj` hash):** **RESOLVED** — verifies both `.cs` (`F44E92F14BAB63080DC7A7D991C861DAC5F9B6DE6A7B0AEA6A4ACFAEC47606B7`) and `.csproj` (`68A205F923E3290AFDB3162304E363A2C91E52C04AFA5A017322015E3EAC8ACB`), matching `Happy_LP_Iteration3_Receipt.md`.
- **H-2 (deterministic match counts & newline handling):** **RESOLVED** — all 15 source replacements and 2 project replacements run through `Replace-Exact` asserting match count `== 1`, with LF normalization during patching and CRLF restoration on write.
- **H-3 (in-memory edits before write & overwrite guard):** **RESOLVED** — refuses existing `Brain/Experiments/Pet/HappyGreatGlassBreakout_R4` directory and writes files only after all assertions pass.
- **H-4 (avoid meta-patching / `[scriptblock]::Create`):** **RESOLVED** — standalone patch starting directly from the baseline source and project files.
- **M-1 (`swimLandmark` clearing & outside observation/action guards):** **RESOLVED** — `LeaveAquarium()` and `ReturnHome()` clear `swimTarget`, `swimLandmark`, and `manualFishPosition`; `GenerateObservation()` and `ApplyAction()` guard on `aquarium.IsOutsideAquarium`.
- **M-2 (glowing `RETURN HOME` control):** **RESOLVED** — styled bold dark blue on warm yellow (`Color.FromRgb(255, 239, 112)`) with `System.Windows.Media.Effects.DropShadowEffect` (`Colors.Gold`, `BlurRadius = 18`, `ShadowDepth = 0`, `Opacity = .95`).
- **M-3 (side panel overflow at `MinHeight = 600`):** **RESOLVED** — wraps `panel` in a `ScrollViewer` with `VerticalScrollBarVisibility = ScrollBarVisibility.Auto`.
- **L-1 (no-op `manual position preservation` block):** **RESOLVED** — removed and asserted absent.

## Static Verification Matrix

| Check | Result | Evidence |
| --- | --- | --- |
| PowerShell syntax & here-string structure | PASS | Flat `@' ... '@` pairs, valid closing `'@` at column 0, valid trailing `Write-Host` |
| Baseline source & project SHA256 guards | PASS | Matches `Happy_LP_Iteration3_Receipt.md` hashes verbatim |
| Exact replacement counts (15 `.cs` + 2 `.csproj`) | PASS | Verified line-by-line against attached baseline `.cs` and `.csproj`; each target appears exactly once with no cross-edit interference |
| Original & prior revision preservation | PASS | Writes only to new `Brain/Experiments/Pet/HappyGreatGlassBreakout_R4`; overwrite guard present; baseline/R1/R2/R3 untouched |
| Target runtime & project compatibility | PASS | Retains `net10.0-windows`, `UseWPF=true`, `Nullable=enable`, `ImplicitUsings=enable`, `EnableDefaultCompileItems=false`, `<RootNamespace>HappyAquariumBridgeMilestone2</RootNamespace>`; updates `<Compile Include>` and `<AssemblyName>` to `HappyGreatGlassBreakout_R4` |
| Referenced C# members & WPF APIs | PASS | All added fields, methods, properties, and WPF types (`ScrollViewer`, `ScrollBarVisibility`, `DropShadowEffect`, `Colors.Gold`, `FormattedText` overload with `pixelsPerDip`, `Math.Clamp`, `Math.Max`) are valid under .NET 10 WPF with existing imports |
| Boundary math safety | PASS | `maxX = Math.Max(130, width - 130)` guarantees `min <= max` for `Math.Clamp`; `Math.Max(0, ...)` prevents negative `Rect` dimensions |
| Bridge & aquarium preservation | PASS | `BridgeContract`, `BridgeFileStore`, `DrawLandmark`, `DrawFish`, and `DrawSpeech` remain intact; open-desktop clamping is gated by `outsideAquarium` |
| Scope compliance | PASS | Bounded First Step only; no games, surprises, unrelated edits, or Raptor core modifications |

## Non-Blocking Notes for Post-Execution Validation

- **M-4 (visual check):** Confirm the stylized in-window `OPEN DESKTOP` scene satisfies Happy's intended calm open-desktop first step.
- **L-2 (visual check):** `ClampToBounds` clamps Happy's center to `[130, width - 130]` × `[95, height - 95]`; verify visual fit of tail/snout extent relative to the drawn boundary frame, especially at `MinWidth = 820`.
- **Minor informational note:** The `water` `LinearGradientBrush` in `OnRender` is still instantiated before checking `if (outsideAquarium)` (harmless).
- **Minor informational note:** `AquariumView.Perform()` does not independently guard on `outsideAquarium`; protection is enforced at the `MainWindow.ApplyAction()` UI entry point.
- **Deferred items (unchanged from receipt):** `RT-03`, `RT-04`, naive timestamp portability, remaining aquarium scenery, and full release acceptance remain deferred and are not failed.

## Approved Next Step

Return `PRE_EXECUTION_PASS` to `TARS7`. Only after receiving `PRE_EXECUTION_PASS` may `TARS7` provide the human with exact execution instructions to run `Happy_GreatGlassBreakout_R4_Patch.ps1` from the repository root and build `Brain/Experiments/Pet/HappyGreatGlassBreakout_R4/HappyGreatGlassBreakout_R4.csproj` with .NET 10 on Windows. After confirmed execution, `TARS7` hands off the actual saved implementation and execution evidence to `Spock7` for full implementation validation and test-script generation.
