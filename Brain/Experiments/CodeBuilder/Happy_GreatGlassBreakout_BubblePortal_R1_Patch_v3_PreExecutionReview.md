# Pre-Execution Review (v3): Happy's Great Glass Breakout — Bubble Portal R1 Patch v3

- **Reviewer:** Spock7 (`AI-30`, Code Validator)
- **Patch Reviewed:** `HappyGreatGlassBreakout_BubblePortal_R1_Patch_v3.ps1` (preserved failed v1 and v2 remain untouched)
- **Verdict:** **`PRE_EXECUTION_FAIL`**
- **Action Required:** Do **not** execute v1, v2, or v3. Preserve all three failed patches and submit a new corrected revision (e.g., `HappyGreatGlassBreakout_BubblePortal_R1_Patch_v4.ps1`) with its complete `RootDir`-relative attachment path for repeat pre-execution review.
- **Evidence Status:**
  - Inspected (static pre-execution review only): `HappyGreatGlassBreakout_BubblePortal_R1_Patch_v3.ps1`, `HappyGreatGlassBreakout_BubblePortal_R1_Patch_v2.ps1`, `HappyGreatGlassBreakout_BubblePortal_R1_Patch.ps1`, `HappyGreatGlassBreakout_Overlay_R4.cs`, `HappyGreatGlassBreakout_Overlay_R4.csproj`, `Happy_GreatGlassBreakout_Overlay_R4_Receipt.md`, `Happy_GreatGlassBreakout_Overlay_R4_ValidationFindings.md`.
  - Prior file requests note: `HappyGreatGlassBreakout_BubblePortal_R1_PreExecutionReview.md` and `HappyGreatGlassBreakout_BubblePortal_R1_Patch_v2_PreExecutionReview.md` were rejected as `not_found`; review was conducted directly from the attached scripts, baseline source/project, receipt, and findings.
  - Patch attachment path note: v3 was supplied as a bare filename without its `RootDir`-relative folder path.
  - Patch was **not** executed, built, or runtime-tested (pre-execution review gate).

## Blocking Defects (Guaranteed Patch Failure Before Writing Any Files)

### 1. `PE-09` (Critical — Guaranteed Throw): `IndexOf(...) -ne 1` Confuses Character Index With Match Count (3 Occurrences)
In `HappyGreatGlassBreakout_BubblePortal_R1_Patch_v3.ps1`, three exact-once guards call `String.IndexOf(...)` and compare the returned **0-based character index** to `1`:

1. `$visualOld` check:
   ```powershell
   if ($v3.IndexOf($visualOld, [System.StringComparison]::Ordinal) -ne 1) {
       throw "The v2 portal position expression was not found exactly once."
   }
   ```
2. `$captionOld` check:
   ```powershell
   if ($v3.IndexOf($captionOld, [System.StringComparison]::Ordinal) -ne 1) {
       throw "The v2 portal caption expression was not found exactly once."
   }
   ```
3. `$currentOld` check:
   ```powershell
   if ($v3.IndexOf($currentOld, [System.StringComparison]::Ordinal) -ne 1) {
       throw "The v2 portal current-line block was not found exactly once."
   }
   ```
- **Impact:** None of those snippets starts at character index `1` in `v2` (they appear thousands of characters into the file). The very first guard (`$visualOld`) is **guaranteed to throw** and abort execution before any revision files are written.
- **Required fix:** Count occurrences explicitly (e.g., reuse a `Replace-Exact` / match-count helper), not `IndexOf(...) -ne 1`.

### 2. `PE-10` (Critical — Guaranteed Throw): Post-Replace Safety Assertion Rejects Its Own Valid Replacement
`v3` checks:
```powershell
if ($v3.IndexOf('<AssemblyName>HappyGreatGlassBreakout_Overlay_R4</AssemblyName>',
        [System.StringComparison]::Ordinal) -ge 0) {
    throw "v3 still contains the unqualified assembly-name replacement."
}
```
- **Impact:** The new **qualified** replacement block `$assemblyNew` legitimately contains `'<AssemblyName>HappyGreatGlassBreakout_Overlay_R4</AssemblyName>'` as the search target (`$oldText`) passed to `Replace-Exact`. Even if `PE-09` were fixed, this assertion is **guaranteed to throw** every single time.
- **Required fix:** Remove or correct the post-condition so it checks for the old *unqualified* block (`$assemblyOld`), or better yet, replace the wrapper pattern with a direct, standalone v4 patch script.

## Non-Blocking Safety, Determinism, and Visual Notes

### 3. `PE-11` (Medium — Wrapper Fragility & Unpinned Hash)
- **Check order:** `Get-FileHash -LiteralPath $v2Path` runs *before* `if (-not (Test-Path -LiteralPath $v2Path -PathType Leaf))`.
- **Unpinned hash:** `$expectedV2Hash` is computed dynamically at runtime instead of being compared against a pinned SHA256 literal, so it logs whatever hash exists rather than verifying integrity of `v2`.
- **No line-ending normalization in wrapper:** `$assemblyOld`, `$visualOld`, `$captionOld`, and `$currentOld` use literal here-strings without normalizing CRLF vs LF between `v3` and `v2`.
- **Dynamic execution (`ScriptBlock::Create($v3)`):** Generating and invoking PowerShell code via string substitution is harder to audit and unnecessarily fragile compared to a clean, self-contained `v4` patch script that directly reads R4 (with pinned SHA256 checks) and writes R1.

### 4. `PE-05` Minor Caption Clearance Note (Visual Check)
The v3 repositioning **fixes** the treasure-chest overlap cleanly at both `MinWidth = 820` (`455 px` canvas) and default `Width = 1120` (`755 px` canvas):
- **Chest left border:** `width * .76 - 1.5` (`344.3 px` at `455 px`; `572.3 px` at `755 px`).
- **Portal center:** `Math.Max(31, width * .76 - 44)` (`301.8 px` at `455 px`; `529.8 px` at `755 px`).
- **Portal right edge:** border `x + 29` (`330.8` / `558.8`), right pearl `x + 31` (`332.8` / `560.8`) -> **`11.5 px` clear gap** to the left of the treasure chest at both widths.
- **Current lines:** start at `y + 50`, end at `y + 61 ± shimmer` (`12 px` clear below portal ellipse bottom `y + 38` at max shimmer; `23 px` above the sand line at `MinHeight = 600` canvas ~`560 px`, and `47 px` above sand at default `Height = 760` canvas ~`720 px`).
- **Tiny remaining graze risk on caption:** `"PORTAL"` (`Segoe UI`, 9 pt, ~`12 px` tall) is drawn at `y - 48` (bottom ~`y - 36`), which touches/slightly overlaps the portal top border and top pearl (both reach `y - 38` at `-2` shimmer) by ~`2 px`. Changing `y - 48` to `y - 54` gives clean separation.

## Checks That Passed (Static)

- **Project XML-tag replacement fix (`PE-08` logic):** `$assemblyNew` correctly targets `<AssemblyName>HappyGreatGlassBreakout_Overlay_R4</AssemblyName>` (count `1`) and `<Compile Include="HappyGreatGlassBreakout_Overlay_R4.cs" />` (count `1`).
- **Preserved v2 hygiene fixes:** Because `v3` derives from `v2`, all passing `v2` fixes remain present (`PE-01` exact button text, `PE-02` single `portalPreview` field, `PE-03` `Replace-Exact` helper for R4 patching, `PE-04` `..\..\..` root path resolution, `PE-06` `DetachPortalPreviewHandlers`, `PE-07` partial-write safety & gold accents).
- **Target `net10.0-windows` WPF compatibility:** Resulting C# and `.csproj` content remain valid statically.
- **Baseline preservation:** R4 source and project SHA256 verification and overwrite guards remain intact; v1 and v2 are not overwritten.
- **No out-of-scope changes:** Only Bubble Portal R1 behavior is touched; no Raptor core modifications.

## Required Corrective Actions for TARS7

1. Preserve `v1`, `v2`, and `v3` without modifying or executing any of them.
2. Submit a **clean, self-contained** `HappyGreatGlassBreakout_BubblePortal_R1_Patch_v4.ps1` (recommended over a `ScriptBlock::Create` wrapper), containing:
   - Pinned R4 baseline SHA256 checks (`D8E62D9C...`, `72D0DE49...`) and overwrite guards.
   - CRLF-safe `Replace-Exact` helper for every source and project edit.
   - Full XML-tag `.csproj` replacements (`<AssemblyName>...</AssemblyName>` and `<Compile Include="..." />`, expected count `1` each).
   - Repositioned portal `Math.Max(31, width * .76 - 44)`, current lines at `y + 50`..`y + 61`, and caption shifted slightly higher (e.g., `y - 54`) to clear the top pearl/border at max shimmer.
   - Removal of the tautological `$repoRoot -ne $expectedRoot` check (if copied from `v2`).
   - All prior passing v2 fixes (`PE-01`, `PE-02`, `PE-03`, `PE-04`, `PE-06`, `PE-07`).
   - Note: if TARS7 instead repairs the wrapper, it **must** fix `PE-09` (all 3 `IndexOf -ne 1` bugs), `PE-10` (post-replace assertion), and `PE-11` (`Test-Path` order, pinned `v2` SHA256 hash, line-ending normalization).
3. Attach `v4` using its complete `RootDir`-relative path for repeat pre-execution review.
