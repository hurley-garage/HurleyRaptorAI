# Pre-Execution Review: Happy's Great Glass Breakout — Bubble Portal R1 Patch

- **Reviewer:** Spock7 (`AI-30`, Code Validator)
- **Verdict:** **`PRE_EXECUTION_FAIL`**
- **Action Required:** Do **not** execute `HappyGreatGlassBreakout_BubblePortal_R1_Patch.ps1`. TARS7 must produce a new corrected revision (preserving this failed patch) and resubmit for repeat pre-execution review.
- **Evidence Status:**
  - Inspected (static pre-execution review only): `HappyGreatGlassBreakout_BubblePortal_R1_Patch.ps1`, `HappyGreatGlassBreakout_Overlay_R4.cs`, `HappyGreatGlassBreakout_Overlay_R4.csproj`, `Happy_GreatGlassBreakout_Overlay_R4_Receipt.md`, `Happy_GreatGlassBreakout_Overlay_R4_ValidationFindings.md`.
  - Not executed, not built, not runtime-tested (pre-execution review gate).
  - Note on attachment metadata: incoming patch file path was supplied as bare filename `HappyGreatGlassBreakout_BubblePortal_R1_Patch.ps1` without its `RootDir`-relative folder.

## Approved Scope Checklist

| Scope Requirement | Static Assessment | Status |
| --- | --- | --- |
| Preserve existing aquarium, bridge, and desktop overlay behavior | `BridgeContract`, `BridgeFileStore`, `AquariumView` swimming/observation, and `DesktopOverlay` logic remain intact; `DrawBubblePortal` is guarded by `if (!DesktopMode)` | **PASS (static)** |
| Preserve original R4 files and create new R1 revision | Checks SHA256 hashes, refuses to overwrite existing R1 files, writes to new `HappyGreatGlassBreakout_BubblePortal_R1` folder | **PASS (static)** |
| Add deliberate bubble-portal preview beside the treasure chest | Fails to wire `portalButton` (`CS0103`), fails to compile (`CS0102`), and clips off-canvas at `MinWidth = 820` | **FAIL** |
| Show clear destination preview | `BubblePortalPreview` displays destination text and availability status | **PASS (static)** |
| Visible `EXPLORE` and `SWIM HOME` choices | Present in `BubblePortalPreview` (`EXPLORE` bound to `IsEnabled = destinationAvailable`, `SWIM HOME` always enabled) | **PASS (static)** |
| Pearlescent bubbles, gentle currents, coral-like framing, treasure-chest accents | Pearlescent bubbles, gentle currents, and coral framing present; treasure-chest/gold accents are limited to the `SWIM HOME` button background (no gold accents in portal/preview art) | **PARTIAL / NOTE** |
| Avoid automatic travel or sudden movement | Portal preview only calls `Show()`; travel occurs only on explicit `EXPLORE` click; `DrawBubblePortal` respects `ReducedMotion` | **PASS (static)** |
| Keep portal closed with clear explanation when destination unavailable | Returns early with `status.Text` explanation when `WorkArea` width/height `<= 0` (note: preview's `destinationAvailable == false` branch is unreachable through normal UI click) | **PASS (static / note)** |
| `net10.0-windows` WPF compatibility | Fails compilation due to `CS0102` and `CS0103` | **FAIL** |
| Deterministic, guarded baseline matching | Only 2 of 11 replacements check for anchor existence; CRLF/LF sensitive; `$repoRoot` relative path mismatch risk | **FAIL** |

## Blocking Defects (Must Fix Before Re-Review)

### 1. `PE-01` (Critical — Compile Blocker `CS0103`): Exact Baseline String Mismatch on `leaveAquariumButton`
- **Patch searches for:**
  ```csharp
        leaveAquariumButton = Button("Leave for desktop", (_, _) => LeaveForDesktop());
        panel.Children.Add(leaveAquariumButton);
  ```
- **Actual `HappyGreatGlassBreakout_Overlay_R4.cs`:**
  ```csharp
        leaveAquariumButton = Button("Leave aquarium for desktop", (_, _) => LeaveForDesktop());
        panel.Children.Add(leaveAquariumButton);
  ```
- **Impact:** Because this `Replace()` call has no existence check, it silently does nothing. The earlier `Replace()` renames the field declaration to `portalButton` and later calls rename `IsEnabled` assignments to `portalButton`, leaving the unmatched `leaveAquariumButton = Button(...)` call referencing an undeclared identifier (`CS0103`). `portalButton` is never instantiated or added to `panel.Children`.

### 2. `PE-02` (Critical — Compile Blocker `CS0102`): Duplicate `portalPreview` Field Declaration
- **First insertion** (via `LeaveForDesktop` anchor replacement):
  ```csharp
    private BubblePortalPreview? portalPreview;

    private void OpenBubblePortal()
  ```
- **Second insertion** (near bottom of patch):
  ```powershell
  $source = $source.Replace(
  '    private readonly Button portalButton;',
  '    private readonly Button portalButton;
      private BubblePortalPreview? portalPreview;')
  ```
- **Impact:** `MainWindow` ends up with two `private BubblePortalPreview? portalPreview;` fields, causing guaranteed compile error `CS0102`.

### 3. `PE-03` (High — Determinism & Line-Ending Fragility): Unguarded Replacements & CRLF Mismatch Risk
- `HappyGreatGlassBreakout_Overlay_R4.cs` uses **CRLF (`\r\n`)** line endings.
- Only 2 of 11 `$source.Replace(...)` calls (`DrawFish` and `DesktopOverlay`) assert anchor presence. The other 9 silently no-op if text or line endings (`CRLF` vs `LF`) do not match — which directly masked `PE-01`.
- **Required fix:** Use a deterministic replacement helper that asserts the exact expected match count (`1` for unique anchors; `2` for `leaveAquariumButton.IsEnabled = true;`) and explicitly handles CRLF line endings.

### 4. `PE-04` (High — Path Resolution): Fragile `$repoRoot` Depth Assumption
- Patch computes:
  ```powershell
  $repoRoot = [System.IO.Path]::GetFullPath((Join-Path $PSScriptRoot '..\..'))
  ```
- From `Brain/Experiments/CodeBuilder` (3 levels below `RootDir`), `'..\..'` resolves to `<RootDir>\Brain` instead of `<RootDir>`, causing immediate baseline-not-found failure.
- **Required fix:** Match the actual saved script location (e.g., `'..\..\..'` if placed in `Brain/Experiments/CodeBuilder`) or validate that `$repoRoot` contains the expected repo path before resolving baseline files.

## Non-Blocking Defects & Findings

### 5. `PE-05` (Medium — Visual Layout): Portal Clipped Off-Canvas at `MinWidth = 820` and Caption Overlap
- At `MainWindow.MinWidth = 820` with the `365 px` side panel, `AquariumView.ActualWidth` is `455 px`.
- `DrawBubblePortal` centers at `x = width * .76 + 122 = 467.8 px`, which is **12.8 px past the right edge of the canvas** (portal ellipse spans `433.8..501.8`, right pearl at `504.8`). At default `Width = 1120` (`AquariumView` width `755 px`), the portal fits (`x = 695.8`, right pearl `732.8`), so it clips only at narrower window sizes.
- The `"BUBBLE PORTAL"` caption (`Segoe UI`, 10 pt) is drawn at `y + 48`, overlapping the gentle current lines drawn from `y + 54..55` to `y + 68..69`.

### 6. `PE-06` (Medium — Lifecycle Hygiene): Incomplete Event Unsubscription
- `OpenBubblePortal()` subscribes to `OpenRequested`, `HomeRequested`, and `Closed`.
- `OnPortalPreviewClosed()` unsubscribes only `Closed`, leaving `OpenRequested` and `HomeRequested` attached.
- `MainWindow.Closed` closes `portalPreview` without first detaching handlers (unlike the clean R4 `DesktopOverlay` teardown pattern).

### 7. `PE-07` (Low — Minor Cleanliness & Scope Observations)
- **Redundant `.csproj` replacement:** Replacing `'HappyGreatGlassBreakout_Overlay_R4'` with `'HappyGreatGlassBreakout_BubblePortal_R1'` already updates the `.cs` filename inside `<Compile Include="..."/>`, making the second `.Replace` for `.cs` a no-op. Resulting `.csproj` is valid `net10.0-windows` WPF. Also consider asserting that replacements occurred.
- **Unreachable preview-unavailable UI branch:** `OpenBubblePortal()` returns early when `WorkArea` width or height is `<= 0`, so the `destinationAvailable` expression passed to `new BubblePortalPreview(...)` is always `true` during normal UI flow (direct unit instantiation with `false` still exercises the disabled button and explanation).
- **Treasure-chest accents:** `BubblePortalPreview` uses a warm gold `SWIM HOME` button (`Rgb(255, 225, 143)`), while `DrawBubblePortal` and `BubblePortalPreviewArt` have no gold/treasure-chest accents. Consider adding subtle gold accents for stronger visual alignment with the scope.
- **Inherited `DEF-01` (baseline):** `HappyGreatGlassBreakout_Overlay_R4.cs` contains pre-existing double-encoded UTF-8 mojibake in 3 `MainWindow` UI labels. The patch correctly uses explicit UTF-8 no-BOM I/O (`[System.Text.UTF8Encoding]::new($false)`), so it introduces no new encoding corruption, but it carries `DEF-01` forward as expected unless fixing it is explicitly authorized.
- **Partial-write safety:** Creating `$revisionDirectory` and writing `$revisionSourcePath` before reading/validating `$projectPath` could leave a partial revision folder if project reading fails. (Low risk since hash check runs first.)

## Checks That Passed (Static)

- Baseline SHA256 checks match `Happy_GreatGlassBreakout_Overlay_R4_Receipt.md`:
  - Source: `D8E62D9C0D30FE0463206D6FA8F9BAA5F8ADDCB5623EA95DD98D449993F9BCBC`
  - Project: `72D0DE497039C06FC7B946F54D3E1F60034526C4C2D89EC58E2554A9C19E5223`
- Overwrite protection exists for both revision output files; original R4 files are untouched.
- Explicit UTF-8 no-BOM read/write avoids Windows PowerShell 5.1 default ANSI mojibake.
- `AquariumView.DrawBubblePortal` is inside `if (!DesktopMode)` and respects `ReducedMotion`.
- Double-clicking `Open bubble portal` activates the existing preview instead of spawning duplicates.
- Referenced WPF APIs (`Window`, `Grid`, `StackPanel`, `TextBlock`, `Button`, `FrameworkElement`, `RadialGradientBrush`, `FormattedText`, `SystemParameters.WorkArea`) are compatible with `net10.0-windows` (`UseWPF=true`, `Nullable=enable`, `ImplicitUsings=enable`).
- No Raptor core modifications.

## Required Corrective Actions for TARS7

1. Create a new patch revision (e.g., `HappyGreatGlassBreakout_BubblePortal_R1_Patch_v2.ps1`); preserve `HappyGreatGlassBreakout_BubblePortal_R1_Patch.ps1`.
2. Fix `PE-01`: match exact baseline string `"Leave aquarium for desktop"`.
3. Fix `PE-02`: keep exactly one `private BubblePortalPreview? portalPreview;` field in `MainWindow`.
4. Fix `PE-03`: add a deterministic replace helper that handles CRLF line endings and throws if any expected replacement does not match its exact expected count.
5. Fix `PE-04`: fix `$repoRoot` relative path resolution for the script's actual folder and verify resolved paths.
6. Fix `PE-05` & `PE-06` (recommended in same revision): keep the in-aquarium portal and caption inside `AquariumView` at `MinWidth = 820` without caption/current overlap, and unsubscribe `OpenRequested`, `HomeRequested`, and `Closed` on preview close and `MainWindow.Closed`.
7. Optionally consider subtle gold/treasure-chest accents in `DrawBubblePortal` / `BubblePortalPreviewArt` (`PE-07`).
8. Re-submit the new patch revision with its complete `RootDir`-relative attachment path to Spock7 for repeat pre-execution review.
