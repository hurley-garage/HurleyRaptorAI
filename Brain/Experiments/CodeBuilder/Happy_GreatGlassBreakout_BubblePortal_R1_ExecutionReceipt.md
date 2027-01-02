# Happy's Great Glass Breakout — Bubble Portal R1 Validation Receipt

- **Validator:** Spock7 (`AI-30`, Code Validator)
- **ActiveRole:** `AI-30` (`Code Validator`)
- **Result:** `AUTOMATED VALIDATION COMPLETE — PENDING MANUAL CHECKS & HARNESS RE-SCOPE`
- **Full Release Acceptance:** `NOT GRANTED` (manual checklist items 1–13 not yet reported, inherited `DEF-01` open, and `Portal.ReducedMotionFreezesShimmer` test-harness check requires re-scoping if clean exit verification is desired)
- **Fixes Applied:** None (validation and evidence recording only)

## Artifact Inventory & Integrity

| Artifact | Path | SHA256 | Status |
| --- | --- | --- | --- |
| Bubble Portal R1 source | `Brain/Experiments/Pet/HappyGreatGlassBreakout_BubblePortal_R1/HappyGreatGlassBreakout_BubblePortal_R1.cs` | `7C57635E485ABDBAA704E53B59E229F3346802EEA43689A70D3F441EE8FBA51F` | SAVED / BUILT / TESTED |
| Bubble Portal R1 project | `Brain/Experiments/Pet/HappyGreatGlassBreakout_BubblePortal_R1/HappyGreatGlassBreakout_BubblePortal_R1.csproj` | `2B46D27B93A7B3AE832A05D302939920F39F16101CC046FCA952A60DA6D130BB` | SAVED / CONFIG VERIFIED |
| Baseline R4 source | `Brain/Experiments/Pet/HappyGreatGlassBreakout_Overlay_R4/HappyGreatGlassBreakout_Overlay_R4.cs` | `D8E62D9C0D30FE0463206D6FA8F9BAA5F8ADDCB5623EA95DD98D449993F9BCBC` | PRESERVED (exact match) |
| Baseline R4 project | `Brain/Experiments/Pet/HappyGreatGlassBreakout_Overlay_R4/HappyGreatGlassBreakout_Overlay_R4.csproj` | `72D0DE497039C06FC7B946F54D3E1F60034526C4C2D89EC58E2554A9C19E5223` | PRESERVED (exact match) |

Preserved patch artifacts confirmed present:
- `Brain/Experiments/CodeBuilder/HappyGreatGlassBreakout_BubblePortal_R1_Patch.ps1` (failed v1 — preserved, not executed)
- `Brain/Experiments/CodeBuilder/HappyGreatGlassBreakout_BubblePortal_R1_Patch_v2.ps1` (failed v2 — preserved, not executed)
- `Brain/Experiments/CodeBuilder/HappyGreatGlassBreakout_BubblePortal_R1_Patch_v3.ps1` (failed v3 — preserved, not executed)
- `Brain/Experiments/CodeBuilder/HappyGreatGlassBreakout_BubblePortal_R1_Patch_v4.ps1` (`PRE_EXECUTION_PASS` — executed by human)

## Automated Execution Evidence (Human-Run Output)

- **Patch command:** `powershell -NoProfile -ExecutionPolicy Bypass -File ".\HappyGreatGlassBreakout_BubblePortal_R1_Patch_v4.ps1"` (succeeded; created R1 `.cs`/`.csproj`, preserved R4)
- **Test command:** `powershell -NoProfile -ExecutionPolicy Bypass -File ".\Test_HappyGreatGlassBreakout_BubblePortal_R1.ps1"`
- **.NET SDK version:** `10.0.405`
- **Isolated temp project:** `C:\Users\Charlie Hurley\AppData\Local\Temp\HappyBubblePortalR1Validation_d89231031d9644dfa83d969a2f0587cc` (cleaned up after run)
- **Restore & build (`net10.0-windows` WPF):** `Restore complete (0.5s)`, `HappyBubblePortalR1TestHarness net10.0-windows succeeded (2.6s)`, `Build succeeded in 3.7s`
- **PowerShell-level summary:** `6 PASS, 2 FAIL, 5 INFO`
- **Harness summary:** `104 PASS, 2 FAIL, 1 INFO` (exit code `2`)

### PowerShell-Level Results

- **PASS (6):** `Artifact.TargetSourceExists`, `Artifact.TargetProjectExists`, `Baseline.R4SourcePreserved`, `Baseline.R4ProjectPreserved`, `Project.Configuration`, `Build.IsolatedTempProject`
- **FAIL (2):**
  - `Encoding.UiLabelsDEF01` — inherited `DEF-01` mojibake (`arrow=True, emDash=True`)
  - `Harness.ExitCode` — exit code `2` (caused by `Portal.ReducedMotionFreezesShimmer` and `MainWindow.UiLabelEncodingDEF01`)
- **INFO (5):** `Environment.DotNetVersion` (`10.0.405`) and 4 preserved patch checks (`v1`–`v4`)

### Test Harness Results (Compiled Actual Saved `HappyGreatGlassBreakout_BubblePortal_R1.cs`)

- **Bridge contract & file store (38/38 PASS):** event fields/routing/UTC timestamp, all 11 valid action cases, all 21 invalid/boundary rejections, `BridgeFileStore` round-trip.
- **Aquarium regression (3/3 PASS):** `ShowObservation`, `SwimArrivalAtMinWidth` (45 ticks), `StopAnimation`.
- **Desktop overlay regression (17/17 PASS):** window attributes, `DesktopMode`, `IsHitTestVisible=false`, `ReducedMotion` propagation, `RETURN HOME` button and gold `DropShadowEffect`, timer stopped before `Loaded`, initial work-area position `(810.0, 400.0)`, `200/200` targets within `12 px` safe margin, facing `-1`/`1`.
- **Render & portal geometry (14/15 PASS, 1 FAIL — see diagnosis below):**
  - `Render.DesktopModeTransparentAndNoPortal` (`corner=0, bottom=0, portalArea=0`)
  - `Render.DesktopModeFishVisible` (`center alpha=255`)
  - `MinWidth820` (`455×560`): opaque water, `portalCenter=301.8`, `rightPearl=332.8`, `chestLeft=344.3`, **`gap=11.5 px`**, clean water gap column `x=339`, palette `coral=True, gold=True, pearl=True`, currents `[457..470]` clear above sand `493`.
  - `Default1120` (`755×720`): opaque water, `portalCenter=529.8`, `rightPearl=560.8`, `chestLeft=572.3`, **`gap=11.5 px`**, clean water gap column `x=567`, palette `coral=True, gold=True, pearl=True`, currents `[574..587]` clear above sand `634`.
  - `Portal.ActiveShimmerMovesGently` — PASS.
  - **`Portal.ReducedMotionFreezesShimmer` — FAIL (test-harness false positive; diagnosed below).**
- **BubblePortalPreview checks (14/14 PASS):** title, size `390×430`, destination text, explicit deliberate-choice text, `EXPLORE`/`SWIM HOME` enabled states and click events, `BubblePortalPreviewArt` (`nonTransparent=11247, coral=True, gold=True, pearl=True`), unavailable mode (`EXPLORE` disabled, `SWIM HOME` enabled, clear closed/unavailable message), boundary destinations (`Empty`, `Whitespace`, `Long200`).
- **MainWindow portal & lifecycle checks (18/18 PASS, 1 INFO):** scrollable side panel, `"Open bubble portal"` initial state, no automatic travel, duplicate-preview activation guard, `SWIM HOME` stays in aquarium + status + detaches handlers, external preview `X` close safe + detaches handlers (`INFO`: status remains `'Bubble portal preview opened. Choose explore or swim home.'`), `EXPLORE` launches overlay + detaches preview handlers, `Lifecycle.OverlayMovesLive` (`8.94 px` from `(816.0,403.0)` to `(824.0,407.0)`), `RETURN HOME` restores aquarium and stops both timers, external overlay close restores and stops timers, `MainWindow.Closed` cleans up both open preview and active hidden-window overlay without exception.
- **UI label encoding check (0/1 PASS, 1 FAIL):** `MainWindow.UiLabelEncodingDEF01` — inherited `DEF-01` mojibake in 3 baseline labels.

## Root-Cause Diagnosis of Failures

### 1. `Portal.ReducedMotionFreezesShimmer` — Test-Harness False Positive (Not a Portal Shimmer Defect)
- **Observation:** Failed with `Pixels changed despite ReducedMotion=true.`
- **Root cause:** The test harness artificially mutated the private field `time` (`0.0` → `Math.PI / (2.0 * 1.7)`) and compared the **entire** `455×560` rendered frame (`offT0.SequenceEqual(offT1)`).
  - In `HappyGreatGlassBreakout_BubblePortal_R1.cs`, `DrawBubblePortal` **does** freeze shimmer: `var shimmer = ReducedMotion ? 0 : Math.Sin(time * 1.7) * 2;`.
  - In normal runtime, `AquariumView`'s `timer.Tick` skips incrementing `time` whenever `ReducedMotion == true` (`if (animationEnabled && !ReducedMotion) time += .035;`), so nothing advances.
  - However, `FishPosition(width, height)` computes Happy's tank swim coordinates from `time` (`Math.Sin(time * .34)`, `Math.Sin(time * .75)`) without independently checking `ReducedMotion`. When the harness manually overwrote `time`, the **fish** moved, causing the full-frame pixel comparison to fail even though the portal pixels themselves stayed frozen.
- **Correct test fix (not applied here):** Crop the comparison to the portal region (or invoke `DrawBubblePortal` directly into a `DrawingVisual`), and separately assert that live `timer.Tick` does not advance `time` when `ReducedMotion = true`.

### 2. `Encoding.UiLabelsDEF01` / `MainWindow.UiLabelEncodingDEF01` — Inherited Open Defect (`DEF-01`)
- Pre-existing double-encoded UTF-8 mojibake (`↔` and `—`) inherited from `HappyGreatGlassBreakout_Overlay_R4.cs`. Patch v4 used explicit UTF-8 no-BOM I/O and introduced no new encoding regressions.

## Deferred Items & Limitations (Not Failed)

- Manual visual and interaction checklist items 1–13 (`UNVERIFIED` — awaiting human execution of `dotnet run --project "Brain/Experiments/Pet/HappyGreatGlassBreakout_BubblePortal_R1/HappyGreatGlassBreakout_BubblePortal_R1.csproj"`).
- `Portal.ReducedMotionFreezesShimmer` isolated region re-test (currently unverified by a portal-scoped pixel diff because the v1 test script compared the full canvas).
- `MainWindow.PreviewExternalCloseStatus`: closing the preview via window `X` cleans up safely without traveling, but leaves `status.Text` unchanged at `"Bubble portal preview opened. Choose explore or swim home."`.
- Remaining aquarium scenery, original swimming behavior, `RT-03`, `RT-04`, naive timestamp portability, `ReducedMotion` overlay window glide policy, tiny-display `SetNextTarget()` edge case, `water` brush allocation before `if (!DesktopMode)`, and full release acceptance.

## Evidence Classification Summary

| Category | Status |
| --- | --- |
| Saved | Verified (R1 `.cs`/`.csproj`, preserved R4 baseline, patches `v1`–`v4`, reviews, findings, test script) |
| Built | Verified (`dotnet build`, `net10.0-windows`, `3.7s`, .NET `10.0.405`) |
| Automated Tests | `104 PASS, 2 FAIL, 1 INFO` harness; `6 PASS, 2 FAIL, 5 INFO` PowerShell-level |
| Observed (Human Manual Checklist 1–13) | **UNVERIFIED** (not yet executed/reported) |
| Failed | `DEF-01` (inherited baseline mojibake); `Portal.ReducedMotionFreezesShimmer` (test-harness full-frame comparison false positive) |
| Deferred | Scenery/original swimming, `RT-03`, `RT-04`, naive timestamp portability, `ReducedMotion` overlay glide policy, external-`X` status text update, full release acceptance |

No Raptor core modifications.
