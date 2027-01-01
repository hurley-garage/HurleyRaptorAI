# Pre-Execution Review: Happy's Great Glass Breakout — Overlay R3

- **Reviewer:** Spock7 (`AI-30`, Code Validator)
- **Verdict:** `PRE_EXECUTION_FAIL`
- **Review Type:** Static pre-execution review (patch NOT executed; `dotnet build` NOT run)
- **Reviewed Artifacts:**
  - `Happy_GreatGlassBreakout_Overlay_R3_Patch.ps1`
  - `Happy_GreatGlassBreakout_Overlay_R2_PreExecutionReview.md`
  - `Happy_GreatGlassBreakout_Overlay_R2_Patch.ps1`
  - `Happy_GreatGlassBreakout_Overlay_R1_PreExecutionReview.md`
  - `Happy_GreatGlassBreakout_Overlay_R1_Patch.ps1`
  - `HappyAquariumBridgeMilestone2_BodyRestoration_v3.cs`
  - `HappyAquariumBridgeMilestone2_BodyRestoration_v3.csproj`
  - `Happy_LP_Iteration3_Receipt.md`
  - `Happy_Experience_Principles.md`

## Status of Prior Overlay R1 & R2 Findings

- **R1 findings (`B-1`, `B-2`, `B-3`, `H-1`, `H-2`, `M-1`, `M-3`, `M-4`, `M-5`):** **ALL RESOLVED** and preserved in R3.
- **B-4 (`if (!DesktopMode)` guard in `AquariumView.OnRender`):** **RESOLVED** — water rectangle, sand rectangle, and `DrawLandmark(dc, width, height);` are wrapped inside `if (!DesktopMode) { ... }`, while `DrawFish(dc, width, height);` remains outside. Post-patch assertions for `AllowsTransparency = true`, `Topmost = true`, `DesktopMode = true`, and `if (!DesktopMode)` are all present and match the generated source.
- **B-5 (`MainWindow.Closed` unsafe close logic):** **C# LOGIC RESOLVED, PATCH ASSERTION BROKEN** — the inserted `MainWindow.Closed` handler properly captures `overlay`, clears `desktopOverlay = null`, unsubscribes `OnDesktopHomeRequested` and `OnDesktopClosed`, and then calls `overlay.Close()` (which still runs `DesktopOverlay`'s own `Closed` handler to stop `movementTimer` and `fish` animation). However, the new PowerShell verification regex for this block always fails (see **B-6** below).

## Blocking Finding (Requires Overlay R4 + Repeat Review)

### B-6: Guaranteed self-failing verification regex for `MainWindow.Closed` cleanup (missing semicolons)
In `Happy_GreatGlassBreakout_Overlay_R3_Patch.ps1`:
```powershell
if ($source -notmatch 'desktopOverlay = null;\s*if \(overlay is not null\)\s*\{\s*overlay\.HomeRequested -= OnDesktopHomeRequested\s*overlay\.Closed -= OnDesktopClosed\s*overlay\.Close\(\)') {
    throw 'Source verification failed: MainWindow close cleanup is unsafe.'
}
```
In the generated C# source, both unsubscribe statements end with semicolons (`;`):
```csharp
            var overlay = desktopOverlay;
            desktopOverlay = null;

            if (overlay is not null)
            {
                overlay.HomeRequested -= OnDesktopHomeRequested;
                overlay.Closed -= OnDesktopClosed;
                overlay.Close();
            }
```
Because `\s*` does **not** match `;`, the `-notmatch` check unconditionally evaluates to `true` and throws `'Source verification failed: MainWindow close cleanup is unsafe.'` before writing the revision directory or files.

**Minimal fix in Overlay R4:** Add the missing escaped semicolons (or literal `;`) to the regex:
```powershell
if ($source -notmatch 'desktopOverlay = null;\s*if \(overlay is not null\)\s*\{\s*overlay\.HomeRequested -= OnDesktopHomeRequested;\s*overlay\.Closed -= OnDesktopClosed;\s*overlay\.Close\(\);') {
    throw 'Source verification failed: MainWindow close cleanup is unsafe.'
}
```

## Non-Blocking / Informational Notes

- Every other replacement and post-patch assertion in R3 was verified line-by-line against the baseline `.cs` and `.csproj` and passes statically (10 source replacements + 2 project replacements, each matching exactly once; 15 of 16 post-patch regex assertions pass).
- Minor regex hygiene: `'fish.StopAnimation\(\)'` uses an unescaped `.` (harmless; `fish\.StopAnimation\(\)` is stricter).
- `water` `LinearGradientBrush` in `OnRender` is still constructed before `if (!DesktopMode)` (harmless).
- `movementTimer` continues gliding the overlay when `ReducedMotion` is `true` while internal fish animation pauses (unchanged from R2).
- Deferred items remain unchanged (`RT-03`, `RT-04`, naive timestamp portability, remaining aquarium scenery, and full release acceptance).

## Passed Checks

- **PowerShell syntax & here-string structure:** Clean, flat `@' ... '@` blocks at column 0; valid trailing `Write-Host`.
- **Baseline hash verification:** Matches `Happy_LP_Iteration3_Receipt.md` hashes (`F44E92F14BAB63080DC7A7D991C861DAC5F9B6DE6A7B0AEA6A4ACFAEC47606B7` and `68A205F923E3290AFDB3162304E363A2C91E52C04AFA5A017322015E3EAC8ACB`).
- **In-memory edits & preservation:** Writes only to new `Brain/Experiments/Pet/HappyGreatGlassBreakout_Overlay_R3` with overwrite guard; baseline, R1, and R2 remain untouched.
- **Target runtime & project compatibility:** `net10.0-windows`, `UseWPF=true`, `Nullable=enable`, `ImplicitUsings=enable`, `EnableDefaultCompileItems=false`, `<RootNamespace>HappyAquariumBridgeMilestone2</RootNamespace>`; updates `<Compile Include>` and `<AssemblyName>` to `HappyGreatGlassBreakout_Overlay_R3`.
- **Scope compliance:** Bounded transparent desktop overlay milestone only; no games, surprises, unrelated edits, or Raptor core changes.

## Required Next Step

Preserve `Overlay R1`, `Overlay R2`, and `Overlay R3` patches as evidence. Do **not** execute Overlay R3. TARS7 should produce a standalone `Happy_GreatGlassBreakout_Overlay_R4_Patch.ps1` targeting a new directory (`Brain/Experiments/Pet/HappyGreatGlassBreakout_Overlay_R4`) that is identical to R3 except for fixing the two missing semicolons in the `MainWindow.Closed` verification regex (**B-6**) and updating the `Overlay_R3` identifiers to `Overlay_R4`, then resubmit to Spock7 for quick repeat pre-execution review.
