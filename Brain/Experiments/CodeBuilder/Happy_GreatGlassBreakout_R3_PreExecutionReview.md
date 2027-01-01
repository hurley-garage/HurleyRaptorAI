# Pre-Execution Review: Happy's Great Glass Breakout — R3

- **Reviewer:** Spock7 (`AI-30`, Code Validator)
- **Verdict:** `PRE_EXECUTION_FAIL`
- **Review Type:** Static pre-execution review (patch NOT executed; `dotnet build` NOT run)
- **Reviewed Artifacts:**
  - `Happy_GreatGlassBreakout_R3_Patch.ps1`
  - `Happy_GreatGlassBreakout_R2_PreExecutionReview.md`
  - `Happy_GreatGlassBreakout_R2_Patch.ps1`
  - `Happy_GreatGlassBreakout_R1_PreExecutionReview.md`
  - `Happy_GreatGlassBreakout_R1_Patch.ps1`
  - `HappyAquariumBridgeMilestone2_BodyRestoration_v3.cs`
  - `HappyAquariumBridgeMilestone2_BodyRestoration_v3.csproj`
  - `Happy_LP_Iteration3_Receipt.md`
  - `Happy_Experience_Principles.md`

## Blocking Findings (Require New Patch R4 + Repeat Review)

### B-8: PowerShell parse failure from nested single-quoted here-strings
`Happy_GreatGlassBreakout_R3_Patch.ps1` attempts to wrap R2 by embedding R2's `@' ... '@` blocks inside outer `@' ... '@` blocks for `$oldFishPositionPatch`, `$newFishPositionPatch`, and `$noOpBlock`:
```powershell
$oldFishPositionPatch = @'
$source = Replace-Exact $source @'
        ...
'@ @'
        ...
'@ 'conditional position boundary'
'@
```
In PowerShell, a line beginning with `'@` terminates the enclosing single-quoted here-string (even when followed by whitespace/tokens — which is why R2's own `'@ @'` and `'@ 'name'` syntax works). As a result, PowerShell closes `$oldFishPositionPatch` prematurely at the inner `'@ @'` line and fails to parse the script. The same defect occurs in `$newFishPositionPatch` and `$noOpBlock`.

### B-9: `$oldFishPositionPatch` does not match R2, and `$newFishPositionPatch` corrupts the baseline search string
Even without the parse failure, the `FishPosition` replacement is incorrect on both sides:
1. **Does not match R2:** R2's actual `conditional position boundary` block searches for:
   ```csharp
   if (manualFishPosition is not null)
       return manualFishPosition.Value;

   return new Point(
   ```
   and replaces it with:
   ```csharp
   if (manualFishPosition is not null)
       return outsideAquarium
           ? ClampToBounds(manualFishPosition.Value, width, height)
           : manualFishPosition.Value;

   return new Point(
   ```
   R3's `$oldFishPositionPatch` looks for a completely different block where both Expected and Replacement already contain `outsideAquarium ? ClampToBounds(...)` and the `width * (...)`/`height * (...)` lines, so it would match `0` times against R2.
2. **Invalid replacement text:** R3's `$newFishPositionPatch` puts `var point = new Point(...); return outsideAquarium ? ClampToBounds(point, width, height) : point;` in **both** the Expected and Replacement arguments of `Replace-Exact`. That would fail against the unmodified baseline source file (which does not contain `var point` or `outsideAquarium`).

**Correct replacement for R2's `conditional position boundary` block:**
- **Expected:**
  ```csharp
          if (manualFishPosition is not null)
              return manualFishPosition.Value;

          return new Point(
              width * (.50 + Math.Sin(time * .34) * .24),
              height * (.43 + Math.Sin(time * .75) * .055));
  ```
- **Replacement:**
  ```csharp
          if (manualFishPosition is not null)
              return outsideAquarium
                  ? ClampToBounds(manualFishPosition.Value, width, height)
                  : manualFishPosition.Value;

          var point = new Point(
              width * (.50 + Math.Sin(time * .34) * .24),
              height * (.43 + Math.Sin(time * .75) * .055));

          return outsideAquarium
              ? ClampToBounds(point, width, height)
              : point;
  ```

### B-10: `Replace-AllRequired` filename mismatch and redundant replacement order
R3 calls:
```powershell
$corrected = Replace-AllRequired $corrected 'HappyGreatGlassBreakout_R2' 'HappyGreatGlassBreakout_R3' 'R2 revision identifier'
$corrected = Replace-AllRequired $corrected 'Happy_GreatGlassBreakout_R2.cs' 'Happy_GreatGlassBreakout_R3.cs' 'R2 source filename'
$corrected = Replace-AllRequired $corrected 'Happy_GreatGlassBreakout_R2.csproj' 'Happy_GreatGlassBreakout_R3.csproj' 'R2 project filename'
```
Two defects cause deterministic failure:
1. R2 uses `HappyGreatGlassBreakout_R2.cs` and `HappyGreatGlassBreakout_R2.csproj` (no underscore after `Happy`), not `Happy_GreatGlassBreakout_R2.*`.
2. Even without the underscore typo, the first `Replace-AllRequired` on substring `'HappyGreatGlassBreakout_R2'` already replaces every occurrence including inside the `.cs` and `.csproj` filenames, so the two subsequent `Replace-AllRequired` calls would find `0` matches and throw.

## High-Priority Hygiene Finding

### H-4: Avoid meta-patching R2 via `[scriptblock]::Create(...)`
Wrapping R2 and invoking `[scriptblock]::Create($corrected)` introduced all three blocking bugs (`B-8`, `B-9`, `B-10`) and omits SHA256 verification of the R2 template. **Strongly recommended:** produce `Happy_GreatGlassBreakout_R4_Patch.ps1` as a **standalone, self-contained patch** (like R2, not a wrapper over R2) targeting `Brain/Experiments/Pet/HappyGreatGlassBreakout_R4` directly from the hash-verified baseline `.cs` and `.csproj`, with just the three targeted edits:
1. Add `$Expected = $Expected -replace "`r`n?", "`n"` and `$Replacement = $Replacement -replace "`r`n?", "`n"` inside `Replace-Exact` (**resolves B-6**).
2. Fix the `conditional position boundary` `Replace-Exact` block as shown in **B-9** (**resolves B-7**).
3. Remove the no-op `'manual position preservation'` `Replace-Exact` block (**resolves L-1**).
4. Update `HappyGreatGlassBreakout_R2` → `HappyGreatGlassBreakout_R4` in the directory, source filename, project filename, and assembly name verification.

## Checks Still Passing (Inherited / Verified Against Baseline & R2)

- **Original baseline preservation:** Baseline `HappyAquariumBridgeMilestone2_BodyRestoration_v3` hashes match `Happy_LP_Iteration3_Receipt.md` (`F44E92F14BAB63080DC7A7D991C861DAC5F9B6DE6A7B0AEA6A4ACFAEC47606B7` and `68A205F923E3290AFDB3162304E363A2C91E52C04AFA5A017322015E3EAC8ACB`).
- **Scope compliance:** Approved scope remains the bounded Great Glass Breakout first step; no games, surprises, unrelated edits, or Raptor core changes.
- **Target runtime & API compatibility:** All C# types/members and `.csproj` settings (`net10.0-windows`, `UseWPF=true`, `Nullable=enable`, `ImplicitUsings=enable`, `EnableDefaultCompileItems=false`) remain valid.
- **Prior resolved items (in R2 body):** `B-1` through `B-5`, `H-1`, `H-3`, and `M-1` through `M-3` remain resolved.
- **Open non-blocking post-execution visual checks:** `M-4` (stylized in-window `OPEN DESKTOP` representation) and `L-2` (fish sprite extent vs. center clamp margin).
- **Deferred items (unchanged):** `RT-03`, `RT-04`, naive timestamp portability, remaining aquarium scenery, and full release acceptance.

## Required Next Step

Preserve `R1`, `R2`, and `R3` patches as evidence. Do **not** execute R3. TARS7 should produce a standalone, self-contained `Happy_GreatGlassBreakout_R4_Patch.ps1` targeting a new revision directory (`Brain/Experiments/Pet/HappyGreatGlassBreakout_R4`) that cleanly incorporates **B-6**, **B-7**, and **L-1** without meta-patching, then resubmit to Spock7 for repeat pre-execution review.
