# Happy Living Process - Iteration 3: Independent Spock7 Pre-Execution Review (Patch v2)

## Review metadata

- **Validator:** Spock7 (AI-30 — Code Validator)
- **Review type:** Independent pre-execution patch review (no execution performed)
- **Verdict:** PRE_EXECUTION_FAIL
- **Patch reviewed:** `Brain/Experiments/CodeBuilder/Happy_LP_Iteration2_BodyRestoration_Patch_v2.ps1`
- **Approved scope:**
  - `Brain/Experiments/CodeBuilder/Happy_LP_Iteration3_Assignment.md`
  - `Brain/Experiments/CodeBuilder/Happy_LP_Iteration2_Assignment.md`
- **Visual baseline reviewed:** `Brain/Experiments/Pet/Happy/HappyAquariumPrototypeV2.cs`
- **Body requirements reviewed:** `Brain/Experiments/Pet/Happy/Happy_Body_Requirements.md`
- **Baseline validation reviewed:** `Brain/Experiments/CodeBuilder/HappyAquariumPrototypeV2_Spock7_ValidationFindings.md`
- **Current implementation reviewed:**
  - `Brain/Experiments/Pet/HappyAquariumBridgeMilestone2_R2/HappyAquariumBridgeMilestone2.cs`
  - `Brain/Experiments/Pet/HappyAquariumBridgeMilestone2_R2/HappyAquariumBridgeMilestone2.csproj`
- **Current validation reviewed:** `Brain/Experiments/CodeBuilder/Happy_Bridge_Milestone2_R2_Spock7_Validation.md`
- **Previous receipt reviewed:** `Brain/Experiments/CodeBuilder/Happy_LP_Iteration2_Receipt.md`
- **Existing non-independent review noted (preserved unchanged):** `Brain/Experiments/CodeBuilder/Happy_LP_Iteration3_PreExecution_Review.md` (lists `Reviewer: TARS7`)
- **Execution status:** Patch NOT executed. Build NOT executed. Runtime/visual tests NOT executed. Normal PowerShell validation script NOT generated (gated on accepted execution).

## Verdict summary

**PRE_EXECUTION_FAIL**

The patch is well-structured, deterministic in file creation, fixes the v1 PowerShell `String.Contains` compatibility error, references only valid baseline C# members, produces a valid `net10.0-windows` WPF project, and preserves the original source and project files. However, independent inspection found **two blocking defects** that must be resolved in a new preserved patch revision (v3) and re-reviewed before human execution:

1. **Runtime encoding compatibility / silent UI text corruption risk (Windows PowerShell 5.1):** `Get-Content -LiteralPath $sourcePath -Raw` omits `-Encoding UTF8`. `HappyAquariumBridgeMilestone2.cs` contains non-ASCII UTF-8 characters (`↔`, `—`) in `MainWindow`. Under Windows PowerShell 5.1 (the runtime documented in `Happy_LP_Iteration2_Receipt.md`), reading a UTF-8 file without BOM decodes bytes using the system ANSI codepage, so writing back with `Set-Content -Encoding UTF8` can silently corrupt those UI strings into mojibake.
2. **Incomplete and altered V2 body restoration (visual baseline fidelity):** Compared against `HappyAquariumPrototypeV2.cs`'s `DrawFish`, the patch omits Happy's V2 mouth (`StreamGeometry` Bezier smile) and alters three baseline visual/animation parameters without documenting or justifying the deviation: glow start alpha (`82` vs V2 `100`), fin flutter frequency (`4.5` vs V2 `2.2`), and tail coordinates (R2 `-65/-125/-112` vs V2 `-68/-126/-113`).

## Individual check results

### 1. Scope and approved body visuals — FAIL

Approved scope requires: "Restore Happy's V2 body appearance and fins in the R2 bridge implementation. Restore only visual details present in the original baseline. Preserve existing swimming behavior and bridge functionality. All other visual restoration and known unrelated defects are deferred. No new features or Raptor core changes."

**In-scope and aligned with V2 baseline (`HappyAquariumPrototypeV2.cs` `DrawFish`):**
- Retains R2 `FishPosition(width, height)` and `swimTarget`-based `direction`.
- Restores radial gradient body (`Rgb(255, 207, 74)` to `Rgb(218, 108, 22)`, `Center = (.35, .32)`, `GradientOrigin = (.30, .25)`, `RadiusX = .75`, `RadiusY = .75`), pen (`Rgb(185, 85, 20), 2`), ellipse `(0, 0), 80, 54`.
- Restores cream belly (`Argb(190, 255, 234, 150)`, `(18, 25), 47, 24`).
- Restores translucent pectoral/dorsal fins (`Argb(190, 255, 174, 77)`, `(-2, -52 + ...), 17, 35` and `(-5, 52 - ...), 17, 35`).
- Restores tail brush (`Rgb(242, 145, 35)`), tail outline pen (`Rgb(203, 104, 25), 2`), and idle tail wiggle (`Math.Sin(time * 10) * 7`, gated by `ReducedMotion`).
- Restores white eye highlight (`Point(49, -21), 4, 5`).
- Restores two scale sparkles (`Rgb(255, 245, 167)`, `(-28, -25), 4, 4` and `(-11, -37), 3, 3`).
- Adds no bridge actions, persistence, Raptor core changes, or new interactive features.

**Defects / undocumented deviations from V2 `DrawFish`:**
- **Missing mouth (FAIL):** V2 `DrawFish` renders Happy's cheerful mouth:
  - `context.BeginFigure(new Point(44, 18), false, false);`
  - `context.BezierTo(new Point(53, 27), new Point(61, 27), new Point(67, 18), true, false);`
  - `new Pen(new SolidColorBrush(Color.FromRgb(121, 48, 48)), 3)`
  - `Happy_Body_Requirements.md` explicitly lists a small, cheerful mouth as part of Happy's appearance. The patch omits it completely without recording it as deferred.
- **Altered glow opacity (FAIL — undocumented deviation):** V2 uses `Color.FromArgb(100, 255, 244, 142)`. The patch uses `Color.FromArgb(82, 255, 244, 142)`.
- **Altered fin flutter speed (FAIL — undocumented deviation):** V2 uses `calm = ReducedMotion ? 0 : Math.Sin(time * 2.2)` multiplied by `3`. The patch uses `Math.Sin(time * 4.5) * 3` (more than 2x faster than the V2 baseline).
- **Tail coordinate delta (OBSERVATION / MINOR):** V2 uses `(-68, 0)`, `(-126, -60 + tailWiggle)`, `(-113, 0)`, `(-126, 60 + tailWiggle)`. The patch keeps R2's `(-65, 0)`, `(-125, -60 + tailWiggle)`, `(-112, 0)`, `(-125, 60 + tailWiggle)`. Small (1–3 px), likely unintended or should be aligned to V2.

**Appropriately omitted / deferred (NOT failed):**
- Greeting-only extra tail wiggle (`greetingTime > 0 ? Math.Sin(time * 20) * 10 : 0`): R2 has no `greetingTime` state; omitting it preserves R2 scope.
- V2 responsive fish scale clamping (`width / 850` clamped to `0.72..1.15`): R2 uses unscaled `DrawFish` coordinates aligned with bridge movement; preserving R2 scale is reasonable if documented.
- Aquarium scenery (`DrawPlants`, `DrawCastle`, `DrawNameSign`, `DrawBubbles`, `DrawLightBeams`, `DrawHeart`, floor pebbles): Deferred by approved scope.
- Known R2 defects (`"name sign"` coordinate fallback to `castle`, `manualFishPosition` lock after arrival): Deferred by approved scope.

### 2. Target runtime compatibility (PowerShell) — FAIL

**Resolved from v1 (PASS):**
- The v1 defect (`String.Contains(string, StringComparison)` unsupported in Windows PowerShell 5.1) is fixed.
- `$originalSource.IndexOf($oldDrawFish, [StringComparison]::Ordinal)` and `$originalSource.Replace($oldDrawFish, $newDrawFish)` are supported in both Windows PowerShell 5.1 (.NET Framework) and PowerShell 7+ (.NET).
- `Join-Path` (2-arg), `Test-Path -LiteralPath`, `New-Item -ItemType Directory`, `Remove-Item -Recurse -Force`, and `$ErrorActionPreference = 'Stop'` are all compatible with Windows PowerShell 5.1 and PowerShell 7+.

**New blocking defect (FAIL):**
- `$originalSource = Get-Content -LiteralPath $sourcePath -Raw` does NOT specify `-Encoding UTF8`.
- `HappyAquariumBridgeMilestone2.cs` (`MainWindow`) contains non-ASCII UTF-8 characters:
  - `"Manual aquarium ↔ Happy round trip"` (U+2194)
  - `"EVENT JSON — give this to Happy"` (U+2014)
  - `"ACTION JSON — paste Happy's answer"` (U+2014)
- In Windows PowerShell 5.1, `Get-Content` defaults to the system ANSI codepage (e.g., Windows-1252) when reading a UTF-8 file without a BOM. Re-saving that mis-decoded string with `Set-Content -Encoding UTF8` will silently corrupt those UI labels into mojibake in the new revision file.
- Fix requirement: read with explicit UTF-8 (e.g., `[System.IO.File]::ReadAllText($sourcePath, [System.Text.Encoding]::UTF8)` or `Get-Content -LiteralPath $sourcePath -Raw -Encoding UTF8`) and write with explicit UTF-8 (note whether BOM is written; `[System.IO.File]::WriteAllText(..., [System.Text.UTF8Encoding]::new($false))` matches typical no-BOM `.cs` files cleanly across both PS 5.1 and PS 7+).

### 3. Exact source matching — PASS (with hardening recommendations)

Evidence:
- Source path matches the actual repository location: `Brain/Experiments/Pet/HappyAquariumBridgeMilestone2_R2/HappyAquariumBridgeMilestone2.cs`.
- Character-by-character comparison confirms `$oldDrawFish` matches `AquariumView.DrawFish` in the supplied R2 source (including indentation, blank lines, coordinates, brushes, and transform calls).
- Throws before creating any directory or file if `$oldDrawFish` is not found.

Hardening recommendations (non-blocking if fixed alongside blocking items):
- Verify that `$oldDrawFish` occurs **exactly once** (not merely `>= 1`) before calling `.Replace(...)`, or perform a single-occurrence substring splice using the matched index and length.
- Note line-ending sensitivity: the here-string uses the `.ps1` file's line endings; if the `.cs` file on disk uses LF while `.ps1` uses CRLF (or vice versa), exact ordinal matching will fail safely (no files created). Consider explicitly matching the file's actual newline style or documenting CRLF/LF preconditions.

### 4. Referenced members and WPF API compatibility — PASS

Evidence:
- Method signature `private void DrawFish(DrawingContext dc, double width, double height)` matches `OnRender`'s call `DrawFish(dc, width, height);`.
- Existing `AquariumView` members referenced in `$newDrawFish`:
  - `FishPosition(width, height)` — exists (`private Point FishPosition(double width, double height)`).
  - `swimTarget` — exists (`private Point? swimTarget;`).
  - `ReducedMotion` — exists (`public bool ReducedMotion { get; set; }`).
  - `time` — exists (`private double time;`).
- All types and APIs used (`DrawingContext`, `Point`, `TranslateTransform`, `ScaleTransform`, `RadialGradientBrush`, `Color.FromArgb`, `Color.FromRgb`, `SolidColorBrush`, `Pen`, `StreamGeometry`, `Brushes.White`, `Math.Sin`) are already in scope via existing `using System;` and `using System.Windows.Media;` directives and are valid in `net10.0-windows` WPF.
- `dc.PushTransform` / `dc.Pop` calls are balanced (2 pushes, 2 pops).
- `StreamGeometryContext` is properly disposed via `using`.

### 5. Project compatibility — PASS

Evidence:
- Generated project file `HappyAquariumBridgeMilestone2_BodyRestoration.csproj` specifies:
  - `OutputType`: `WinExe`
  - `TargetFramework`: `net10.0-windows`
  - `UseWPF`: `true`
  - `Nullable`: `enable`
  - `ImplicitUsings`: `enable`
  - `AssemblyName`: `HappyAquariumBridgeMilestone2_BodyRestoration`
  - `RootNamespace`: `HappyAquariumBridgeMilestone2` (matches `namespace HappyAquariumBridgeMilestone2;` in source)
  - `EnableDefaultCompileItems`: `false`
  - `<Compile Include="HappyAquariumBridgeMilestone2_BodyRestoration.cs" />` (exact match after `$sourceName` expansion; no stray `$` variables in the expandable here-string)
- No extra package or Raptor core references introduced.

### 6. Deterministic revision creation and preservation of original files — PASS

Evidence:
- Verifies both baseline source and baseline project exist as files (`-PathType Leaf`).
- Refuses to proceed if `Brain/Experiments/Pet/HappyAquariumBridgeMilestone2_R2_BodyRestoration` already exists.
- Never writes to, renames, or deletes the original R2 source or project.
- Creates the new revision directory only after all preconditions and source matching succeed.
- Removes the incomplete new revision directory in `catch` if writing either new file fails.
- Explicitly states no build or runtime test was executed by the patch script.

### 7. Behavior preservation (static inspection) — PASS (pending runtime verification after execution)

Evidence:
- No edits occur outside `DrawFish` (subject to fixing the UTF-8 read defect above).
- `FishPosition`, `LandmarkPosition`, `DispatcherTimer`, `Perform`, `ShowObservation`, `BridgeContract`, `BridgeFileStore`, and `MainWindow` controls are unchanged.
- `ReducedMotion` continues to suppress animation time advancement and additionally freezes `finFlutter` and `tailWiggle`.

### 8. Process compliance / independence finding (INFO / DEFECT NOTED)

- Repository file `Brain/Experiments/CodeBuilder/Happy_LP_Iteration3_PreExecution_Review.md` already exists and records `Reviewer: TARS7`, `Review type: Independent pre-execution patch review`, and `PRE_EXECUTION_PASS`.
- Under the CodeBuilder lesson, pre-execution review must be performed **independently by Spock7**, not by the builder (TARS7). That file must NOT be treated as satisfying the independent pre-execution review gate.
- Per preservation rules, the existing file was left untouched and this review was saved under a new task-specific filename.

## Required corrections before re-review (for Patch v3)

Preserve `Happy_LP_Iteration2_BodyRestoration_Patch_v2.ps1` unchanged and save a new task-specific patch script (e.g., `Happy_LP_Iteration2_BodyRestoration_Patch_v3.ps1`) that:

1. **Reads and writes UTF-8 explicitly** (safe in both Windows PowerShell 5.1 and PowerShell 7+ without BOM assumptions) so non-ASCII characters (`↔`, `—`) in `HappyAquariumBridgeMilestone2.cs` cannot be corrupted.
2. **Restores Happy's V2 mouth** from `HappyAquariumPrototypeV2.cs` (`StreamGeometry` Bezier `(44,18) -> (53,27),(61,27),(67,18)` with `Rgb(121,48,48)` pen width `3`), OR explicitly excludes it only if approved by scope change.
3. **Matches V2 baseline values** for glow start alpha (`100` instead of `82`), fin flutter frequency (`2.2` instead of `4.5`), and tail anchor/tip coordinates (`(-68,0)`, `(-126,-60+tailWiggle)`, `(-113,0)`, `(-126,60+tailWiggle)`), OR explicitly documents why any delta is required.
4. **Hardens single-match replacement** by verifying exactly one occurrence of `$oldDrawFish` before replacing (or replacing only that matched span).
5. **Re-submits Patch v3** (plus approved scope and source evidence) to Spock7 for repeat independent pre-execution review.

## Evidence boundary

- **Saved:** This independent review (`Happy_LP_Iteration3_Patch_v2_Spock7_PreExecution_Review.md`).
- **Built:** Not executed.
- **Tested:** Not executed.
- **Observed:** Source inspection only across supplied files.
- **Failed:** Pre-execution review of Patch v2 (`PRE_EXECUTION_FAIL` due to UTF-8 read compatibility risk and undocumented V2 visual deviations including missing mouth).
- **Deferred:** Scenery restoration, greeting-only tail boost, responsive fish scaling, `"name sign"` landmark coordinate defect, and post-arrival manual-position lock defect.
- **Unverified:** Actual disk byte encoding (BOM vs no-BOM) and line endings (CRLF vs LF) of `HappyAquariumBridgeMilestone2.cs`, since files were reviewed via prompt text rather than raw byte inspection.

**Do NOT execute Patch v2.**
