# Pre-Execution Review: Happy's Great Glass Breakout — R2

- **Reviewer:** Spock7 (`AI-30`, Code Validator)
- **Verdict:** `PRE_EXECUTION_FAIL`
- **Review Type:** Static pre-execution review (patch NOT executed; `dotnet build` NOT run)
- **Reviewed Artifacts:**
  - `Happy_GreatGlassBreakout_R2_Patch.ps1`
  - `Happy_GreatGlassBreakout_R1_PreExecutionReview.md`
  - `HappyAquariumBridgeMilestone2_BodyRestoration_v3.cs`
  - `HappyAquariumBridgeMilestone2_BodyRestoration_v3.csproj`
  - `Happy_LP_Iteration3_Receipt.md`
  - `Happy_Experience_Principles.md`

## Status of Prior R1 Findings

- **B-1 (PowerShell trailing prose / parse failure):** **RESOLVED** — trailing prose removed; script structure is valid PowerShell.
- **B-2 (self-failing verification regex):** **RESOLVED** — broken regex removed; verification checks match the intended edits.
- **B-3 (boundary drawn inside `DrawFish` transforms):** **RESOLVED** — `DrawDesktopBoundary(dc, width, height)` is now called in `OnRender` outside `DrawFish`'s `TranslateTransform`/`ScaleTransform`.
- **B-4 (aquarium landmark reachability regression):** **RESOLVED** — `ClampToBounds` is gated by `outsideAquarium`, preserving aquarium swim arrival at `MinWidth = 820`.
- **B-5 (static `manualFishPosition` froze desktop movement):** **RESOLVED** — `LeaveAquarium()` sets `manualFishPosition = null`, retaining gentle sinusoidal swimming on the open desktop. (See **B-7** below for boundary interaction with this path.)
- **H-1 (baseline `.csproj` hash check):** **RESOLVED** — checks both baseline `.cs` (`F44E92F14BAB63080DC7A7D991C861DAC5F9B6DE6A7B0AEA6A4ACFAEC47606B7`) and `.csproj` (`68A205F923E3290AFDB3162304E363A2C91E52C04AFA5A017322015E3EAC8ACB`).
- **H-2 (deterministic match counts & newline handling):** **PARTIALLY RESOLVED** — `Replace-Exact` asserts count == 1 and `.csproj` replacements are verified, **but** newline normalization is missing on `$Expected`/`$Replacement` (see **B-6**) and one no-op identity replace remains (see **L-1**).
- **H-3 (in-memory edits before write & overwrite guard):** **RESOLVED** — refuses to overwrite an existing revision directory and performs all edits/checks in memory before writing.
- **M-1 (clear `swimLandmark` & guard outside observation/action):** **RESOLVED** — `LeaveAquarium()` and `ReturnHome()` clear `swimTarget`, `swimLandmark`, and `manualFishPosition`; `GenerateObservation()` and `ApplyAction()` guard on `aquarium.IsOutsideAquarium`.
- **M-2 (glowing `RETURN HOME` control):** **RESOLVED** — adds `System.Windows.Media.Effects.DropShadowEffect` (`Colors.Gold`, `BlurRadius = 18`, `ShadowDepth = 0`, `Opacity = .95`).
- **M-3 (side panel overflow at `MinHeight = 600`):** **RESOLVED** — wraps `panel` in a `ScrollViewer` with `VerticalScrollBarVisibility = ScrollBarVisibility.Auto`.
- **M-4 (in-window `OPEN DESKTOP` representation):** **OPEN (non-blocking human check)** — remains a safe stylized in-window scene for the bounded First Step; confirm during visual review.

## Remaining Blocking Findings (Require New Patch R3 + Repeat Review)

### B-6: Missing line-ending normalization in `Replace-Exact` causes deterministic failure with CRLF scripts
The patch normalizes `$source` and `$project` to LF:
```powershell
$source = (Get-Content -LiteralPath $baselineSourcePath -Raw) -replace "`r`n?", "`n"
$project = (Get-Content -LiteralPath $baselineProjectPath -Raw) -replace "`r`n?", "`n"
```
However, `Replace-Exact` compares `$Text` directly against multiline single-quoted here-strings `@' ... '@` without normalizing `$Expected` (or `$Replacement`). On Windows, when the `.ps1` file uses CRLF line endings (as seen in the saved patch file), every multiline `@' ... '@` literal contains `\r\n`, causing `outside action guard` (the first multiline match) to match `0` times and abort before patching.

**Minimal fix:** Normalize both `$Expected` and `$Replacement` inside `Replace-Exact`:
```powershell
$Expected = $Expected -replace "`r`n?", "`n"
$Replacement = $Replacement -replace "`r`n?", "`n"
```

### B-7: Open-desktop gentle swimming path bypasses `ClampToBounds`
`LeaveAquarium()` sets `manualFishPosition = null` so Happy keeps moving gently on the open desktop. However, `FishPosition()` only applies `ClampToBounds` when `manualFishPosition is not null`:
```csharp
if (manualFishPosition is not null)
    return outsideAquarium
        ? ClampToBounds(manualFishPosition.Value, width, height)
        : manualFishPosition.Value;

return new Point(
    width * (.50 + Math.Sin(time * .34) * .24),
    height * (.43 + Math.Sin(time * .75) * .055));
```
While on the open desktop, `swimTarget` is `null` and `ApplyAction()` rejects actions, so `manualFishPosition` stays `null` and `ClampToBounds` is never executed for Happy's actual open-desktop motion.
- At `MinWidth = 820` (sidebar `365`, canvas width ≈ `455`), the drawn safe boundary spans `x ∈ [130, 325]`, while the sinusoidal fish center sweeps `x ∈ [0.26 × 455, 0.74 × 455] ≈ [118.3, 336.7]`, crossing outside the drawn boundary on both sides.

**Minimal fix:** Compute the default sinusoidal `point` and return `outsideAquarium ? ClampToBounds(point, width, height) : point;`.

## Low / Hygiene Findings (Recommended Cleanup in R3)

### L-1: Remaining no-op identity replacement
The `'manual position preservation'` `Replace-Exact` block replaces `SetManualFishPosition` with identical text. Removing it keeps the patch strictly meaningful.

### L-2: Visual boundary margin vs. fish sprite extent (informational)
`ClampToBounds` constrains Happy's **center** to `[130, width - 130]` × `[95, height - 95]`, which matches the drawn boundary rectangle. Because the fish tail/snout extends roughly `-126` to `+80` horizontally around the center, visual fit against the boundary frame should be checked during manual visual verification once executed.

### L-3: Boundary verification regex fragility (informational)
The post-patch verification checks `$source -match 'dc\.DrawRoundedRectangle\(\s*null,\s*boundary'`, which currently passes against the formatted `DrawDesktopBoundary` call. Keeping `DrawFish` free of `DrawRoundedRectangle` (as verified) is good.

## Passed Checks

- **Original file preservation:** Baseline `HappyAquariumBridgeMilestone2_BodyRestoration_v3` and `R1` remain untouched; `R2` targets a new directory `Brain/Experiments/Pet/HappyGreatGlassBreakout_R2` with an overwrite guard.
- **Target runtime & project compatibility:** `net10.0-windows`, `UseWPF=true`, `Nullable=enable`, `ImplicitUsings=enable`, `EnableDefaultCompileItems=false`. `<Compile Include>` and `<AssemblyName>` update cleanly while preserving `<RootNamespace>HappyAquariumBridgeMilestone2</RootNamespace>`.
- **Referenced C# members & APIs:** All added types/members (`leaveAquariumButton`, `returnHomeButton`, `ScrollViewer`, `ScrollBarVisibility.Auto`, `System.Windows.Media.Effects.DropShadowEffect`, `Colors.Gold`, `IsOutsideAquarium`, `outsideAquarium`, `LeaveAquarium`, `ReturnHome`, `ClampToBounds`, `DrawDesktop`, `DrawDesktopBoundary`, `FormattedText`, `CultureInfo.InvariantCulture`, `FlowDirection`, `Typeface`, `Math.Clamp`, `Math.Max`) are valid for .NET 10 WPF with the baseline imports.
- **Scope compliance:** No games, surprises, unrelated edits, or Raptor core changes.
- **Deferred items (unchanged from receipt):** `RT-03`, `RT-04`, naive timestamp portability, remaining aquarium scenery, and full release acceptance remain deferred and not failed.

## Required Next Step

Preserve `Happy_GreatGlassBreakout_R1_Patch.ps1` and `Happy_GreatGlassBreakout_R2_Patch.ps1` as evidence. Do **not** execute R2. TARS7 should produce a targeted `Happy_GreatGlassBreakout_R3_Patch.ps1` targeting a new revision directory (`Brain/Experiments/Pet/HappyGreatGlassBreakout_R3`) that fixes **B-6** and **B-7** (and optionally removes **L-1**), then resubmit to Spock7 for repeat pre-execution review.
