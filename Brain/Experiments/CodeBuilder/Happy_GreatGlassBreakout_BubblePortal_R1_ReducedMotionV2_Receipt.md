# Happy's Great Glass Breakout — Bubble Portal R1 Reduced-Motion Validation Receipt (v2)

- **Validator:** Spock7 (`AI-30`, Code Validator)
- **ActiveRole:** `AI-30` (`Code Validator`)
- **Scope:** Scoped reduced-motion re-verification only (`Test_HappyGreatGlassBreakout_BubblePortal_R1_v2.ps1`). No application code changes; original v1 test script and prior receipts preserved.
- **Result:** **`REDUCED-MOTION RE-TEST PASSED (11/11 HARNESS PASS, 5/5 PS PASS, EXIT CODE 0)`**
- **Full Release Acceptance:** `NOT GRANTED` (manual checklist items 1–13 remain unverified and inherited `DEF-01` remains open)

## Artifact Integrity

| Artifact | Path | SHA256 | Status |
| --- | --- | --- | --- |
| Bubble Portal R1 source | `Brain/Experiments/Pet/HappyGreatGlassBreakout_BubblePortal_R1/HappyGreatGlassBreakout_BubblePortal_R1.cs` | `7C57635E485ABDBAA704E53B59E229F3346802EEA43689A70D3F441EE8FBA51F` | UNCHANGED / BUILT / TESTED |
| Bubble Portal R1 project | `Brain/Experiments/Pet/HappyGreatGlassBreakout_BubblePortal_R1/HappyGreatGlassBreakout_BubblePortal_R1.csproj` | `2B46D27B93A7B3AE832A05D302939920F39F16101CC046FCA952A60DA6D130BB` | UNCHANGED / MATCHED |
| Preserved v1 test script | `Brain/Experiments/CodeBuilder/Test_HappyGreatGlassBreakout_BubblePortal_R1.ps1` | `FA096D8792E34A46DCC9A164456FAE45AE3DE71F0B925AD872544C72547F0898` | PRESERVED |
| Scoped v2 test script | `Brain/Experiments/CodeBuilder/Test_HappyGreatGlassBreakout_BubblePortal_R1_v2.ps1` | (executed from repo) | SAVED / EXECUTED |

## Execution Evidence (Human-Run Output)

- **Command:** `powershell -NoProfile -ExecutionPolicy Bypass -File ".\Test_HappyGreatGlassBreakout_BubblePortal_R1_v2.ps1"`
- **.NET SDK version:** `10.0.405`
- **Isolated temp project:** `C:\Users\Charlie Hurley\AppData\Local\Temp\HappyBubblePortalR1ReducedMotionV2_3225de74bb714bfab9a43cc3863ccf35` (cleaned up after run)
- **Build (`net10.0-windows` WPF):** `Restore complete (0.5s)`, `HappyBubblePortalR1ReducedMotionV2 net10.0-windows succeeded (0.9s)`, `Build succeeded in 1.9s`
- **PowerShell-level summary:** `5 PASS, 0 FAIL, 2 INFO`
- **Harness summary:** `11 PASS, 0 FAIL, 1 INFO` (exit code `0`)

### Individual Harness Checks

| Check | Result | Evidence |
| --- | --- | --- |
| `Portal.DirectDrawReducedMotionFrozen_MinWidth820` | **PASS** | `diffPlus=0, diffMinus=0` |
| `Portal.DirectDrawActiveShimmerMoves_MinWidth820` | **PASS** | `diffPixels=1724` |
| `Portal.CroppedOnRenderReducedMotionFrozen_MinWidth820` | **PASS** | Region `[268..336,367..473]`, `diffPixels=0` |
| `Portal.CroppedOnRenderActiveShimmerMoves_MinWidth820` | **PASS** | Region `[268..336,367..473]`, `diffPixels=1724` |
| `Portal.DirectDrawReducedMotionFrozen_Default1120` | **PASS** | `diffPlus=0, diffMinus=0` |
| `Portal.DirectDrawActiveShimmerMoves_Default1120` | **PASS** | `diffPixels=1720` |
| `Portal.CroppedOnRenderReducedMotionFrozen_Default1120` | **PASS** | Region `[496..564,484..590]`, `diffPixels=0` |
| `Portal.CroppedOnRenderActiveShimmerMoves_Default1120` | **PASS** | Region `[496..564,484..590]`, `diffPixels=1720` |
| `Aquarium.TimerTickFreezesTimeWhenReducedMotion` | **PASS** | `time` remained `0.000000` after 20 ticks |
| `Aquarium.TimerTickAdvancesTimeWhenActive` | **PASS** | `time` advanced to `0.700000` (expected `0.700000`) after 20 ticks |
| `Overlay.ReducedMotionFreezesFishTime` | **PASS** | `fish.ReducedMotion=True, time=0.000000` after 20 ticks |
| `Overlay.GlidePolicyDeferred` | **INFO** | Window-level `movementTimer` glide under `ReducedMotion` remains deferred |

### PowerShell-Level Checks

- **PASS (5):** `Artifact.OriginalTestScriptPreserved`, `Artifact.R1SourceMatch`, `Artifact.R1ProjectMatch`, `Build.IsolatedTempProject`, `Harness.ExitCode`
- **INFO (2):** `Scope.Notice`, `Environment.DotNetVersion` (`10.0.405`)

## Combined Bubble Portal R1 Status (v1 + v2 Automated Evidence)

- **Closed false positive:** The v1 `Portal.ReducedMotionFreezesShimmer` failure is conclusively resolved as a test-harness full-frame comparison false positive; `DrawBubblePortal`, cropped `OnRender`, and `DispatcherTimer` tick behavior all properly freeze when `ReducedMotion = true`.
- **Remaining open defect:** Inherited **`DEF-01`** (double-encoded UTF-8 mojibake in 3 baseline `MainWindow` UI labels from Overlay R4). No new Bubble Portal R1 defects found in automated testing.
- **Unverified:** Manual visual and interaction checklist items 1–13 (`dotnet run --project "Brain/Experiments/Pet/HappyGreatGlassBreakout_BubblePortal_R1/HappyGreatGlassBreakout_BubblePortal_R1.csproj"`).
- **Deferred (not failed):** Window-level `ReducedMotion` overlay glide policy, remaining aquarium scenery/original swimming behavior, `RT-03`, `RT-04`, naive timestamp portability, external-`X` status text update, tiny-display `SetNextTarget()` edge case, `water` brush allocation before `if (!DesktopMode)`, and full release acceptance.

No Raptor core modifications.
