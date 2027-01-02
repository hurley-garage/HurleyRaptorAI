# Validation Findings: Happy's Great Glass Breakout — Bubble Portal R1

- **Validator:** Spock7 (`AI-30`, Code Validator)
- **Target Artifacts:**
  - `Brain/Experiments/Pet/HappyGreatGlassBreakout_BubblePortal_R1/HappyGreatGlassBreakout_BubblePortal_R1.cs`
  - `Brain/Experiments/Pet/HappyGreatGlassBreakout_BubblePortal_R1/HappyGreatGlassBreakout_BubblePortal_R1.csproj`
- **Approved Baseline:** `HappyGreatGlassBreakout_Overlay_R4` (preserved via pinned SHA256 verification inside `HappyGreatGlassBreakout_BubblePortal_R1_Patch_v4.ps1`; failed patches `v1`–`v3` preserved and unexecuted)
- **Validation Scope:** Static post-execution validation of the actual saved Bubble Portal R1 implementation against the approved Bubble Portal R1 scope and Overlay R4 regression baseline. Validation only — no fixes applied, no features added.

## Evidence Classification Summary

| Category | Status | Detail |
| --- | --- | --- |
| Saved | **VERIFIED** | Actual saved `HappyGreatGlassBreakout_BubblePortal_R1.cs` and `.csproj` attached and inspected |
| Patch Execution | **CONFIRMED (reported)** | Human execution output for `HappyGreatGlassBreakout_BubblePortal_R1_Patch_v4.ps1` reported both R1 files created and baseline R4 preserved |
| Built (`net10.0-windows` WPF) | **UNVERIFIED** | No `dotnet build` log supplied; Spock7 does not execute .NET 10 Windows builds in this session |
| Automated Tests | **UNVERIFIED** | Isolated temporary `.NET 10` WPF PowerShell test script to be generated next for human execution |
| Observed (Human Visual / Interaction) | **UNVERIFIED** | No runtime screenshots or manual checklist confirmations attached |
| Failed (Static) | **1 inherited (`DEF-01`)** | Pre-existing UTF-8 mojibake in 3 baseline `MainWindow` UI labels (no new encoding regressions introduced) |
| Deferred (Not Failed) | Listed below | Future scenery/behavior items, `RT-03`, `RT-04`, naive timestamp portability, `ReducedMotion` glide policy, full release acceptance |

- **Overall Validation Verdict:** **`UNVERIFIED PENDING BUILD & RUNTIME TEST — INHERITED DEF-01 PRESENT`** (all Bubble Portal R1 static checks pass; build, automated tests, and visual/interaction checks require human execution of the test script to be generated after save confirmation).

## Approved Bubble Portal R1 Requirements Assessment (Static)

| Requirement | Static Code Evidence | Static Result | Runtime / Visual |
| --- | --- | --- | --- |
| Preserve existing aquarium, bridge, and desktop-overlay behavior | `BridgeEvent`, `BridgeAction`, `ValidationResult`, `BridgeContract`, `BridgeFileStore`, `AquariumView` swimming/observation/speech, `DrawFish`, and `DesktopOverlay` logic are unchanged; `DrawBubblePortal` runs inside `if (!DesktopMode)` | **PASS (static)** | UNVERIFIED |
| Preserve original R4 files and create new R1 revision | Separate `HappyGreatGlassBreakout_BubblePortal_R1` folder, `AssemblyName`, and `<Compile Include>` | **PASS (static)** | UNVERIFIED (hash re-check in test script) |
| Deliberate bubble portal beside the treasure chest | `DrawBubblePortal` centers at `Math.Max(31, width * .76 - 44)` (left of chest); `OpenBubblePortal()` opens preview from `"Open bubble portal"` button | **PASS (static)** | UNVERIFIED |
| Clear destination preview | `BubblePortalPreview` shows `"Destination preview: {destination}"` and availability explanation | **PASS (static)** | UNVERIFIED |
| Visible `EXPLORE` and `SWIM HOME` choices | Both buttons constructed in horizontal `StackPanel` with bold text, padding `(16,8,16,8)`, distinct soft colors; `EXPLORE` bound to `IsEnabled = destinationAvailable`, `SWIM HOME` always enabled | **PASS (static)** | UNVERIFIED |
| Pearlescent bubbles, gentle currents, coral-like framing, treasure-chest accents | In-aquarium `DrawBubblePortal`: coral ring (`Rgb(255,151,181)`), gold inner accent (`Rgb(255,201,75)`), 3 pearlescent bubbles (`Rgb(242,255,255)`), 2 gentle current lines (`Rgb(192,246,255)`). Preview `BubblePortalPreviewArt`: glow, coral ring/branches, 3 pearlescent bubbles, gold inner ring | **PASS (static)** | UNVERIFIED |
| Avoid automatic travel or sudden movement | Clicking `"Open bubble portal"` only calls `preview.Show()`; travel (`LeaveForDesktop()`) runs only via `OpenRequested` (`EXPLORE`); shimmer is subtle (`±2 px`, `0` when `ReducedMotion = true`) | **PASS (static)** | UNVERIFIED |
| Keep portal closed with clear explanation when destination unavailable | When `SystemParameters.WorkArea` width or height `<= 0`, `OpenBubblePortal()` returns early with `"The bubble portal stays closed: the destination is unavailable."`. When `BubblePortalPreview` is instantiated with `destinationAvailable: false`, `EXPLORE` is disabled and coral text states `"The destination is unavailable, so the portal will stay closed."` | **PASS (static)** | UNVERIFIED |
| Duplicate-preview protection & lifecycle cleanup | Re-clicking activates existing `portalPreview`; `DetachPortalPreviewHandlers` unsubscribes `OpenRequested`, `HomeRequested`, and `Closed` in both `OnPortalPreviewClosed` and `MainWindow.Closed` | **PASS (static)** | UNVERIFIED |
| Project configuration (`net10.0-windows` WPF) | `WinExe`, `net10.0-windows`, `UseWPF=true`, `Nullable=enable`, `ImplicitUsings=enable`, `AssemblyName=HappyGreatGlassBreakout_BubblePortal_R1`, `RootNamespace=HappyAquariumBridgeMilestone2`, `EnableDefaultCompileItems=false`, `<Compile Include="HappyGreatGlassBreakout_BubblePortal_R1.cs" />` | **PASS (static)** | UNVERIFIED |

## Geometry & Minimum-Size Layout Audit (Static)

- **Aquarium canvas widths:** Default `MainWindow.Width = 1120` → `755 px` canvas; `MinWidth = 820` → `455 px` canvas (side panel `365 px`).
- **Treasure chest left outer border (`DrawLandmark`):** `width * .76 - 1.5` (`344.3` at `455 px`; `572.3` at `755 px`).
- **Bubble portal horizontal bounds (`DrawBubblePortal`):**
  - Center: `Math.Max(31, width * .76 - 44)` (`301.8` at `455 px`; `529.8` at `755 px`).
  - Left outer edge (left stroke `x - 29`): `272.8` / `500.8` (well inside canvas `0`).
  - Right outer edge (rightmost pearl `x + 27 + 4 = x + 31`): `332.8` / `560.8`.
  - **Gap to treasure chest:** **`11.5 px` clear** at both `MinWidth = 820` and default `Width = 1120`.
- **Bubble portal vertical bounds:**
  - `y = height * .73 - 2`; `shimmer ∈ [-2, +2]` (`0` when `ReducedMotion`).
  - Top ellipse/pearl outer edge: `min y - 38`.
  - `"PORTAL"` caption (`Segoe UI`, 9 pt, ~`12 px` tall) at `y - 54` → bottom ~`y - 42` (`~4 px` clearance above top border/pearl at max shimmer).
  - Bottom ellipse outer edge: `max y + 38`.
  - Gentle currents: `y + 50` to `y + 61 ± 2` (`12 px` below ellipse; `~23 px` above sand at `MinHeight = 600` and `~47 px` above sand at default `Height = 760`).
- **Preview art (`BubblePortalPreviewArt`):** `145 px` row height (`center.Y = 72.5`); top pearl spans `[6.5..24.5]`, ring spans `[12..133]`, coral lines reach `139.5` (fits inside `145 px` row).

## Defects & Non-Blocking Notes

### Open Defect (Inherited From Overlay R4 — Not Introduced by R1)
- **`DEF-01` (Medium — Visual/Text Regression, Inherited):** Double-encoded UTF-8 mojibake persists in three `MainWindow` UI labels inherited from `HappyGreatGlassBreakout_Overlay_R4.cs`:
  - `"Manual aquarium â†” Happy round trip"` (expected `↔`)
  - `"EVENT JSON â€” give this to Happy"` (expected `—`)
  - `"ACTION JSON â€” paste Happy's answer"` (expected `—`)
  - `v4` used explicit UTF-8 no-BOM I/O and introduced no new encoding corruption.

### Non-Blocking Observations (Record for Testing & Future Consideration)
1. **Unreachable UI preview-unavailable branch:** Because `OpenBubblePortal()` returns early when `WorkArea` width/height `<= 0`, clicking `"Open bubble portal"` always passes `destinationAvailable = true` to `BubblePortalPreview`. Direct instantiation with `false` should be tested in the automated harness to verify disabled `EXPLORE`, enabled `SWIM HOME`, and coral explanation text.
2. **Closing preview via window `X` button:** `OnPortalPreviewClosed` cleans up handlers and resets `portalPreview = null` safely without traveling, but leaves `status.Text` at `"Bubble portal preview opened. Choose explore or swim home."` rather than updating it to note the portal closed.
3. **Side-panel trigger only:** The `"Open bubble portal"` button in the side panel triggers the preview; clicking directly on the rendered in-aquarium portal artwork does not trigger opening.
4. **Preview art currents:** Animated gentle currents are rendered in the in-aquarium `DrawBubblePortal`; `BubblePortalPreviewArt` shows the glow, coral ring/branches, gold inner ring, and pearlescent bubbles without currents.
5. **LF line endings:** The saved R1 `.cs` and `.csproj` use LF (`\n`) line endings rather than R4's CRLF (`\r\n`). Valid for `net10.0-windows` WPF builds.
6. **Destination string boundary:** `BubblePortalPreview` accepts any `string destination` without rejecting null/empty/whitespace (verify behavior in test harness).

## Deferred Items (Not Failed)

- Remaining aquarium scenery and original swimming behavior (future approved iterations)
- `ReducedMotion` overlay window glide policy (`fish.ReducedMotion` stops bobbing/tail/fin/portal shimmer, while `DesktopOverlay.movementTimer` continues gliding)
- `RT-03` and `RT-04` (pre-existing items carried from Iteration 3 receipt)
- Naive timestamp portability (unverified)
- Tiny-display `SetNextTarget()` edge case (`Math.Max(1, ...)` when work area `< 324×304 px`)
- Minor `water` brush allocation before `if (!DesktopMode)` in `AquariumView.OnRender`
- Full release acceptance

## Next Step

After save confirmation of this findings document, generate a task-specific PowerShell validation script (`Test_HappyGreatGlassBreakout_BubblePortal_R1.ps1`) that:
1. Verifies repository artifacts and preserved baseline R4 / failed patch hashes.
2. Builds the actual saved `HappyGreatGlassBreakout_BubblePortal_R1.cs` inside an isolated temporary `.NET 10` WPF project (`net10.0-windows`).
3. Runs automated regression checks (bridge contract/boundaries/invalid inputs, `BridgeFileStore`, aquarium observation/swim/timers, desktop overlay transparency/bounds/facing/lifecycle/`RETURN HOME`/`MainWindow.Closed`).
4. Runs automated Bubble Portal R1 checks (button/hint text, single-preview activation guard, `BubblePortalPreview` available & unavailable states, empty/long destination boundaries, `EXPLORE` vs `SWIM HOME` vs window-`X` close, handler detachment & `MainWindow.Closed` teardown, `ReducedMotion` portal shimmer, `DrawBubblePortal` pixel/bounds clearance at `MinWidth = 820` & default `Width = 1120`, and `DesktopMode` exclusion of portal rendering).
5. Checks `DEF-01` encoding status explicitly.
6. Prints manual visual and interaction checklist items for the human to inspect and confirm, then stops for human execution.
