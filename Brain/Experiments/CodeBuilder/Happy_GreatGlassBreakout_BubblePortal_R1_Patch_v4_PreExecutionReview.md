# Pre-Execution Review (v4): Happy's Great Glass Breakout — Bubble Portal R1 Patch v4

- **Reviewer:** Spock7 (`AI-30`, Code Validator)
- **Patch Reviewed:** `HappyGreatGlassBreakout_BubblePortal_R1_Patch_v4.ps1` (failed v1, v2, and v3 remain preserved and must not be executed)
- **Verdict:** **`PRE_EXECUTION_PASS`**
- **Scope:** Independent static pre-execution review only. Patch has **not** been executed, built, or runtime-tested. Pre-execution pass authorizes TARS7 to provide the human with exact execution instructions; it is **not** proof of successful execution or runtime validation.
- **Evidence Inspected:**
  - `HappyGreatGlassBreakout_BubblePortal_R1_Patch_v4.ps1` (note: attached as bare filename; must reside in `Brain/Experiments/CodeBuilder/` for `..\..\..` root resolution)
  - `HappyGreatGlassBreakout_Overlay_R4.cs`
  - `HappyGreatGlassBreakout_Overlay_R4.csproj`
  - `Happy_GreatGlassBreakout_Overlay_R4_Receipt.md`
  - `Happy_GreatGlassBreakout_Overlay_R4_ValidationFindings.md`
  - Preserved failed patches `v1`, `v2`, `v3`

## Prior Defect Resolution Verification

| ID | Description | v4 Verification | Status |
| --- | --- | --- | --- |
| `PE-01` | `CS0103` `leaveAquariumButton` text mismatch | Matches exact baseline `"Leave aquarium for desktop"` (1/1) | **RESOLVED** |
| `PE-02` | `CS0102` duplicate `portalPreview` field | Single `private BubblePortalPreview? portalPreview;` in `MainWindow` | **RESOLVED** |
| `PE-03` | Unguarded/CRLF-sensitive `Replace()` calls | Every edit uses `Replace-Exact` with `Normalize-Lines` and ordinal count assertions | **RESOLVED** |
| `PE-04` | Fragile `$repoRoot` depth / tautology | Uses `..\..\..` (3 levels below `RootDir`), checks `Brain` container exists; tautological `$expectedRoot` check removed | **RESOLVED** |
| `PE-05` | Portal overlap with chest / caption / currents | Placed left of chest (`Math.Max(31, width * .76 - 44)`), currents at `y + 50..61`, caption at `y - 54` | **RESOLVED** |
| `PE-06` | Incomplete event handler unsubscription | `DetachPortalPreviewHandlers` unsubscribes `OpenRequested`, `HomeRequested`, and `Closed` in both `OnPortalPreviewClosed` and `MainWindow.Closed` | **RESOLVED** |
| `PE-07` | Partial-write risk & gold accents | Writes outputs only after all validations/replacements succeed; gold inner ring accents added to both `DrawBubblePortal` and `BubblePortalPreviewArt` | **RESOLVED** |
| `PE-08` | `.csproj` `Replace-Exact` match count failure | Uses full XML tags `<AssemblyName>...</AssemblyName>` (1/1) and `<Compile Include="..." />` (1/1) | **RESOLVED** |
| `PE-09` | `IndexOf(...) -ne 1` wrapper bugs | Eliminated by standalone direct patch script | **RESOLVED** |
| `PE-10` | Self-rejecting post-replace assertion | Eliminated by standalone direct patch script | **RESOLVED** |
| `PE-11` | Wrapper `Test-Path` order, unpinned hash, `ScriptBlock::Create` | Eliminated by standalone direct patch script with pinned R4 SHA256 checks after `Test-Path` | **RESOLVED** |

## Exact Baseline Match Table (12/12 Verified)

| # | Replacement Name | Expected | Found in R4 | Result |
| --- | --- | --- | --- | --- |
| 1 | `MainWindow fields` | 1 | 1 | MATCH |
| 2 | `portal button wiring` | 1 | 1 | MATCH |
| 3 | `portal guidance` | 1 | 1 | MATCH |
| 4 | `MainWindow close cleanup` | 1 | 1 | MATCH |
| 5 | `portal methods` | 1 | 1 | MATCH |
| 6 | `portal disable state` | 1 | 1 | MATCH |
| 7 | `portal enable states` | 2 | 2 | MATCH |
| 8 | `portal render call` | 1 | 1 | MATCH |
| 9 | `portal drawing` | 1 | 1 | MATCH |
| 10 | `preview classes` | 1 | 1 | MATCH |
| 11 | `project assembly tag` | 1 | 1 | MATCH |
| 12 | `project compile tag` | 1 | 1 | MATCH |

## Geometry, Compatibility, Preservation & Lifecycle Verification

- **Baseline preservation:** Pinned SHA256 checks match `Happy_GreatGlassBreakout_Overlay_R4_Receipt.md`:
  - Source: `D8E62D9C0D30FE0463206D6FA8F9BAA5F8ADDCB5623EA95DD98D449993F9BCBC`
  - Project: `72D0DE497039C06FC7B946F54D3E1F60034526C4C2D89EC58E2554A9C19E5223`
  - Overwrite guards protect both `HappyGreatGlassBreakout_BubblePortal_R1.cs` and `.csproj`; R4 and failed patches `v1`–`v3` are untouched.
- **In-aquarium layout (`DrawBubblePortal`):**
  - Inside `if (!DesktopMode)` so `DesktopOverlay` transparency and rendering are unchanged; shimmer respects `ReducedMotion`.
  - **Horizontal clearance:** Chest left border is `width * .76 - 1.5` (`344.3` at `MinWidth = 820` / `455 px` canvas; `572.3` at default `Width = 1120` / `755 px` canvas). Portal center `Math.Max(31, width * .76 - 44)` (`301.8` / `529.8`), right pearl edge `x + 31` (`332.8` / `560.8`) -> **`11.5 px` clear gap** beside the treasure chest at both widths. Left outer stroke `x - 29` stays well inside the canvas (`0`).
  - **Vertical clearance:** Top ellipse border and top pearl reach `y - 38` at max upward shimmer (`-2`). `"PORTAL"` caption (`Segoe UI`, 9 pt, ~`12 px` tall) at `y - 54` ends around `y - 42` -> **`~4 px` clearance**. Bottom ellipse border reaches `y + 38` at max downward shimmer (`+2`). Currents span `y + 50`..`y + 63` -> **`12 px` below ellipse** and **`23 px` / `47 px` above the sand line** at `MinHeight = 600` / default `Height = 760`.
- **Preview window layout (`BubblePortalPreview` / `BubblePortalPreviewArt`):**
  - `390×430` owned window centered on owner with `145 px` art row (`center.Y = 72.5`; top pearl `6.5`, ellipse `[12..133]`, coral lines down to `139.5`), clear destination text, availability status, and visible `EXPLORE` (bound to `IsEnabled = destinationAvailable`) and `SWIM HOME` buttons.
- **Lifecycle safety:**
  - Opening when already open activates the existing preview instead of duplicating.
  - Choosing `EXPLORE` closes the preview (firing `OnPortalPreviewClosed` -> detaches all 3 handlers, nulls `portalPreview`), then calls `LeaveForDesktop()`.
  - Choosing `SWIM HOME` closes the preview cleanly and leaves Happy in his aquarium with status update.
  - Closing `MainWindow` nulls `portalPreview`, detaches all 3 handlers, closes any open preview, then runs existing `DesktopOverlay` teardown.
- **`net10.0-windows` WPF compatibility:**
  - All referenced types and members (`Window`, `Grid`, `StackPanel`, `TextBlock`, `Button`, `FrameworkElement`, `DrawingContext`, `RadialGradientBrush`, `FormattedText`, `SystemParameters.WorkArea`, `ReducedMotion`, `time`, existing `using` directives) are valid under `net10.0-windows`, `UseWPF=true`, `Nullable=enable`, `ImplicitUsings=enable`.
  - No Raptor core modifications; existing bridge, observation, swimming, and desktop-overlay logic remain intact.
- **Encoding & PowerShell safety:**
  - Explicit UTF-8 no-BOM read/write (`[System.Text.UTF8Encoding]::new($false)`) introduces no new encoding corruption.
  - Clean PowerShell 5.1/7 compatible syntax; `Test-Path` precedes `Get-FileHash`; no dynamic `ScriptBlock::Create`.

## Non-Blocking Notes (Carry Forward to Post-Execution Validation)

1. **Inherited `DEF-01` (baseline):** `HappyGreatGlassBreakout_Overlay_R4.cs` contains pre-existing UTF-8 mojibake in three `MainWindow` UI labels (`↔` and `—`). `v4` introduces no new corruption; `DEF-01` will remain present unless separately authorized to fix.
2. **LF output line endings:** `Normalize-Lines` writes `\n` rather than baseline `\r\n` to the new R1 files (valid for `dotnet build` / WPF).
3. **Unavailable-destination path:** When `WorkArea` width or height is `<= 0`, `OpenBubblePortal()` keeps the portal closed and sets a clear `status.Text` explanation before opening `BubblePortalPreview`. Consequently, clicking the button always passes `destinationAvailable = true`; the preview window's `false` branch (disabled `EXPLORE` + coral explanation text) should be verified via direct instantiation in the post-execution test script.
4. **Execution location requirement:** Run `v4` from its saved location inside `Brain/Experiments/CodeBuilder/` so `..\..\..` resolves to `C:\hurley-garage\HurleyRaptorAI-net10`.
5. **Artifact hygiene:** Preserve failed patch revisions `v1`, `v2`, and `v3`.

## Next Step

Return `PRE_EXECUTION_PASS` to TARS7. Only after confirmed human execution of `v4` (and receipt of the actual saved `HappyGreatGlassBreakout_BubblePortal_R1.cs`, `.csproj`, and execution output) should Spock7 proceed with post-execution validation findings and an isolated `.NET 10` WPF PowerShell test script.
