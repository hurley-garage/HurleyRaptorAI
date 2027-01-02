# Pre-Execution Review (v2): Happy's Great Glass Breakout — Bubble Portal R1 Patch v2

- **Reviewer:** Spock7 (`AI-30`, Code Validator)
- **Patch Reviewed:** `HappyGreatGlassBreakout_BubblePortal_R1_Patch_v2.ps1` (preserved failed v1: `HappyGreatGlassBreakout_BubblePortal_R1_Patch.ps1`)
- **Verdict:** **`PRE_EXECUTION_FAIL`**
- **Action Required:** Do **not** execute `HappyGreatGlassBreakout_BubblePortal_R1_Patch_v2.ps1` (or v1). Both remain preserved. TARS7 must create a new corrected patch revision (e.g., `HappyGreatGlassBreakout_BubblePortal_R1_Patch_v3.ps1`) and resubmit with its complete `RootDir`-relative attachment path for repeat pre-execution review.
- **Evidence Status:**
  - Inspected (static pre-execution review only): `HappyGreatGlassBreakout_BubblePortal_R1_Patch_v2.ps1`, `HappyGreatGlassBreakout_BubblePortal_R1_Patch.ps1`, `HappyGreatGlassBreakout_Overlay_R4.cs`, `HappyGreatGlassBreakout_Overlay_R4.csproj`, `Happy_GreatGlassBreakout_Overlay_R4_Receipt.md`, `Happy_GreatGlassBreakout_Overlay_R4_ValidationFindings.md`.
  - Prior file request note: `HappyGreatGlassBreakout_BubblePortal_R1_PreExecutionReview.md` was rejected as `not_found` (review performed directly from the attached source, project, receipt, findings, v1 patch, and v2 patch).
  - Patch attachment path note: `HappyGreatGlassBreakout_BubblePortal_R1_Patch_v2.ps1` was delivered as a bare filename without its `RootDir`-relative folder path.
  - Patch was **not** executed, built, or runtime-tested (pre-execution review gate).

## Approved Scope & v1 Defect Resolution Checklist

| Item | Assessment | Status |
| --- | --- | --- |
| `PE-01` (`CS0103` `leaveAquariumButton` mismatch) | Now matches exact baseline `"Leave aquarium for desktop"` (1/1 match) | **FIXED** |
| `PE-02` (`CS0102` duplicate `portalPreview` field) | Exactly one `private BubblePortalPreview? portalPreview;` declaration in `MainWindow` | **FIXED** |
| `PE-03` (unguarded/CRLF-sensitive replacements) | All replacements use `Replace-Exact` with `Normalize-Lines` and ordinal count assertions (which exposed `PE-08` below) | **FIXED** |
| `PE-04` (`$repoRoot` depth assumption) | Uses `..\..\..` matching `Brain/Experiments/CodeBuilder` and validates `Brain` container exists (minor tautology noted below) | **FIXED (note)** |
| `PE-06` (event handler unsubscription) | `DetachPortalPreviewHandlers` unsubscribes `OpenRequested`, `HomeRequested`, and `Closed` on both preview close and `MainWindow.Closed` | **FIXED** |
| `PE-07` (partial-write safety & gold accents) | Writes output files only after all reads, hashes, and replacements succeed; gold ring accents added to both `DrawBubblePortal` and `BubblePortalPreviewArt` | **FIXED** |
| `PE-08` (`.csproj` `Replace-Exact` crash) | Guaranteed runtime exception before writing any files | **BLOCKING FAIL** |
| `PE-05` (in-aquarium placement & caption layout) | Right-edge clipping at `MinWidth = 820` is fixed, **but** portal now overlaps the right third of the treasure chest at all window widths (`~54.5 px` overlap) | **FAIL (visual)** |
| Original R4 file preservation | SHA256 checks match receipt; overwrite guards present; outputs target new `HappyGreatGlassBreakout_BubblePortal_R1` folder | **PASS (static)** |
| Existing aquarium, bridge, and overlay behavior | Preserved; `DrawBubblePortal` stays inside `if (!DesktopMode)` and honors `ReducedMotion` | **PASS (static)** |
| Generated C# `net10.0-windows` WPF compatibility | All referenced WPF APIs, events, and nullable annotations are valid (`CS0102` and `CS0103` cleared) | **PASS (static)** |

## Blocking Defect (Must Fix Before Re-Review)

### 1. `PE-08` (Critical — Guaranteed Patch Execution Failure): `.csproj` `Replace-Exact` Match Count Mismatch
Actual `HappyGreatGlassBreakout_Overlay_R4.csproj` contains the substring `HappyGreatGlassBreakout_Overlay_R4` **twice**:
- Line 9: `<AssemblyName>HappyGreatGlassBreakout_Overlay_R4</AssemblyName>`
- Line 15: `<Compile Include="HappyGreatGlassBreakout_Overlay_R4.cs" />`

Patch v2 runs:
```powershell
$project = Replace-Exact $project `
    'HappyGreatGlassBreakout_Overlay_R4' `
    'HappyGreatGlassBreakout_BubblePortal_R1' `
    1 'project assembly name'

$project = Replace-Exact $project `
    'HappyGreatGlassBreakout_Overlay_R4.cs' `
    'HappyGreatGlassBreakout_BubblePortal_R1.cs' `
    1 'project compile include'
```
- **Failure 1:** The first `Replace-Exact` counts **2** occurrences and immediately throws:
  `project assembly name expected 1 exact match(es), found 2.`
- **Failure 2 (cascading):** Even if the first expected count were changed to `2`, replacing `'HappyGreatGlassBreakout_Overlay_R4'` globally would already rewrite line 15 to `HappyGreatGlassBreakout_BubblePortal_R1.cs`, causing the second `Replace-Exact` to find **0** matches and throw.
- **Required fix:** Match the full XML tags unambiguously:
  - `'<AssemblyName>HappyGreatGlassBreakout_Overlay_R4</AssemblyName>'` -> `'<AssemblyName>HappyGreatGlassBreakout_BubblePortal_R1</AssemblyName>'` (expected count `1`)
  - `'<Compile Include="HappyGreatGlassBreakout_Overlay_R4.cs" />'` -> `'<Compile Include="HappyGreatGlassBreakout_BubblePortal_R1.cs" />'` (expected count `1`)

## Significant Visual Defect (Should Fix in v3)

### 2. `PE-05` (Medium — Overlap With Treasure Chest & Minor Caption Overlap)
- In `HappyGreatGlassBreakout_Overlay_R4.cs`, `DrawLandmark` draws the treasure chest at `x = width * .76`, width `82 px` (with `3 px` gold border, horizontal span `[chestX - 1.5 .. chestX + 83.5]`).
- Patch v2 computes the portal center as:
  ```csharp
  var x = Math.Min(width - 34, width * .76 + 58);
  ```
- Because the portal ellipse has `radiusX = 27` (`29 px` with `4 px` coral border):
  - **At default `MainWindow.Width = 1120` (`AquariumView` width `755 px`):** chest spans `[572.3 .. 657.3]`, portal centers at `631.8` and spans `[602.8 .. 660.8]` — overlapping **`~54.5 px`** directly across the right side of the treasure chest.
  - **At `MainWindow.MinWidth = 820` (`AquariumView` width `455 px`):** chest spans `[344.3 .. 429.3]`, portal centers at `403.8` and spans `[374.8 .. 432.8]` — again overlapping **`~54.5 px`** across the treasure chest. (Right pearl ends at `434.8`, so right-edge clipping itself is avoided, though only `25.7 px` remain to the right of the chest at `455 px` canvas width.)
- **Minor vertical spacing overlap:** `"PORTAL"` (`Segoe UI`, 9 pt) starts at `y + 34` while the bottom of the portal ellipse (with shimmer `+2`) reaches `y + 38` and the gentle current lines start at `y + 43`.
- **Recommended fix:** Place the portal clearly **beside** the treasure chest without overlapping it at either `455 px` or `755 px` canvas width (for example, to the left of the chest at `x = width * .76 - 44`, or right of the chest when space permits and left/above-left at narrow widths), and adjust caption/current Y offsets slightly (e.g., caption at `y + 38`..`y + 40`, currents starting at `y + 52`..`y + 54`) so text, ellipse, and currents do not collide.

## Non-Blocking Notes

1. **Redundant root comparison:** `$repoRoot` and `$expectedRoot` evaluate the identical `Join-Path $PSScriptRoot '..\..\..'` expression, so `$repoRoot -ne $expectedRoot` can never trigger. The `Brain` folder existence check (and the subsequent baseline file checks) provides the actual validation.
2. **Line-ending normalization on output:** `Normalize-Lines` converts baseline CRLF (`\r\n`) to LF (`\n`) in the generated R1 `.cs` and `.csproj`. This is valid for `net10.0-windows` WPF builds, though restoring CRLF or documenting LF output keeps diffs minimal on Windows.
3. **Unreachable preview-unavailable UI branch:** `OpenBubblePortal()` returns early when `WorkArea` width or height is `<= 0`, so clicking the button always passes `destinationAvailable = true` to `BubblePortalPreview`. Direct unit instantiation with `false` still tests the disabled `EXPLORE` button and explanation message.
4. **Inherited `DEF-01`:** Baseline R4 contains pre-existing UTF-8 mojibake in three `MainWindow` UI labels. Patch v2 uses explicit UTF-8 no-BOM I/O and introduces no new encoding corruption; `DEF-01` remains inherited unless a fix is explicitly authorized.
5. **Minor cleanup note:** Clearing `preview.Owner = null;` in `DetachPortalPreviewHandlers` (optional) keeps teardown symmetric with v1; WPF also clears ownership automatically when a child window closes.

## Exact Match Verification of All C# `Replace-Exact` Calls

| # | Replacement Name | Expected | Found in R4 | Result |
| --- | --- | --- | --- | --- |
| 1 | `MainWindow field declaration` | 1 | 1 | MATCH |
| 2 | `portal button wiring` | 1 | 1 | MATCH |
| 3 | `portal guidance text` | 1 | 1 | MATCH |
| 4 | `MainWindow close cleanup` | 1 | 1 | MATCH |
| 5 | `portal methods insertion` | 1 | 1 | MATCH |
| 6 | `portal disable state` | 1 | 1 | MATCH |
| 7 | `portal enable states` | 2 | 2 | MATCH |
| 8 | `aquarium portal render call` | 1 | 1 | MATCH |
| 9 | `portal drawing insertion` | 1 | 1 | MATCH |
| 10 | `preview class insertion` | 1 | 1 | MATCH |
| 11 | `project assembly name` | 1 | **2** | **FAIL (`PE-08`)** |
| 12 | `project compile include` | 1 | 0 (after #11) | **FAIL (`PE-08`)** |

## Required Corrective Actions for TARS7

1. Preserve both `HappyGreatGlassBreakout_BubblePortal_R1_Patch.ps1` and `HappyGreatGlassBreakout_BubblePortal_R1_Patch_v2.ps1`; create a new revision (e.g., `HappyGreatGlassBreakout_BubblePortal_R1_Patch_v3.ps1`).
2. Fix **`PE-08`**: replace full `<AssemblyName>...</AssemblyName>` and `<Compile Include="..." />` tags in `.csproj` (each expected count `1`).
3. Fix **`PE-05`**: reposition `DrawBubblePortal` so it sits cleanly beside the treasure chest with no overlap at both `MinWidth = 820` (`455 px` canvas) and default `Width = 1120` (`755 px` canvas), and separate the `"PORTAL"` caption vertically from the ellipse bottom and current lines.
4. Optionally simplify the tautological `$expectedRoot` check and ensure the script's saved location is 3 levels below `RootDir` (matching `..\..\..`), attaching v3 using its complete `RootDir`-relative path for repeat pre-execution review.
