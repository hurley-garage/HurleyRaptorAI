# AgentSchool — Independent Design Review (Gemini, R02)

**Date:** 2027-01-01  
**Review Assignment:** `AgentSchool_R01_Disposition_and_R02_Assignment_20270101.md`  
**Target Document:** `AgentSchool_Research_Development_Master_Plan_v0.2_20270101.md`  
**Status:** DESIGN REVIEW ONLY — No implementation, spending, or queueing authorized.

---

## 1. Reviewer Identity, Inputs & Exposure Disclosure

* **Reviewer:** Gemini (Google AI collaborator; exact runtime model build/snapshot string not exposed in tool environment — marked as unknown).
* **Reviewed Input Files & Read Status:**
  1. `AgentSchool_R01_Disposition_and_R02_Assignment_20270101.md` — **Read in full** via Google Drive API.
  2. `AgentSchool_Research_Development_Master_Plan_v0.2_20270101.md` — **Read in full** via Google Drive API.
     * *Assignment-listed SHA-256:* `d6078f317af770a52215813ec9ca5ed8517f8b666aecec0677ea8241213ee72b` (**Unverified by reviewer** — Drive API returns text content rather than raw byte stream for local hashing).
  3. `AgentSchool_Design_Review_Gemini_R01.md` — Own R01 review (retained in conversation context).
* **Prior Exposure & Independence Disclosure:**
  * I authored `AgentSchool_Design_Review_Gemini_R01.md` and read v0.1 and the Band Brainstorm during R01.
  * I did **not** read `AgentSchool_Design_Review_Claude_R01.md` or `AgentSchool_Design_Review_Grok_R01.md` directly (only their summaries in the R01 Disposition document).
  * No other R02 review files were present in the `Artifacts` folder at inspection time, and none were read.

---

## 2. Verdict & Execution Readiness (Explicitly Separated)

* **Design Verdict:** **`ACCEPT WITH SPECIFIC CHANGES`**
* **Execution Readiness:** **`NOT READY FOR EXECUTION`** — Design approval does not constitute implementation, spending, or queueing authorization. Even after the 5 targeted design conditions below are patched into v0.2.1/v0.3, execution remains gated behind Charlie's explicit G0/G1 approvals, the half-day compatibility spike, A2 calibration/adversarial safety tests, and (for Experiment B) the B2 Raptor capability audit.

**Rationale:** Master Plan v0.2 is a major leap in scientific and engineering rigor over v0.1. It cleanly decouples Experiments A and B, strips the pilot down to 4 CLI/JSON primitives, replaces premature inference on small pilots with an honest instrument-calibration phase, separates static/inherited strategy testing from true longitudinal meta-learning (Lineage D), upgrades human approval from a bare hash to an externally verified approval record, and adds an explicit Attribution & Confound Matrix plus a mandatory Raptor capability audit. It does **not** require architectural rework—only **5 surgical pre-approval fixes** (`R02-01` through `R02-05`) to close concrete gaps in task-block structure, positive-control coverage, budget arithmetic, authoring isolation, and solo-operator hidden-test custody.

---

## 3. Verification of Gemini R01 Findings (F-01 – F-09)

*Note: `RESOLVED_IN_DESIGN` means the design text adequately addresses the defect; it is **never** evidence that a proposed test, audit, or control has passed in execution.*

| R01 ID | Severity | R02 Status | v0.2 Section(s) | Verification Assessment & Concrete Deficiency (if any) | Minimal Proposed Change | Remaining Execution Gate(s) |
|---|---|---|---|---|---|---|
| **F-01** | BLOCKER | **`RESOLVED_IN_DESIGN`** | §§1, 4.1–4.3 | Properly decouples A and B so A uses a neutral harness independent of B, and B does not require A to succeed (an improvement over my R01 gating suggestion). Reframes greenfield as a bounded micro-case study (not superiority proof), introduces counterbalanced maintenance tickets (B1/B4), 5-cell contrasts, and an explicit Attribution & Confound Matrix. | None for F-01 itself (see new finding **R02-05** on solo-operator hidden-test custody in B). | G1 neutral spec/commit freeze; B2 capability audit; B3/B4 execution & accounting verification. |
| **F-02** | BLOCKER | **`PARTIALLY_RESOLVED`** | §§3.1–3.3 | Operationalizes all 6 constructs, adds N/P/K/M/S/O controls, avoids underpowered inferential verdicts in the pilot, and cleanly separates Instrument Pilot (A1), Confirmatory A, and Longitudinal Lineage D. **Deficiencies:** (1) §3.2 does not specify whether the 8 far + 4 near tasks are *disjoint* per author block or *shared* across all 6 authors (breaks clustering/power math and risks redundant N/P/S runs); (2) 6 total N/O pairs is too small and unassigned across Near vs. Far; (3) K and M authoring from the same experience lacks explicit context-branching isolation. | Apply **R02-01** (specify disjoint tasks per author block), **R02-02** (expand & assign N/O positive control to both Far and Near), and **R02-04** (branched fresh-context authoring for K vs. M). | G1 protocol/threshold freeze; A2 calibration; A3 instrument verdict; A4 power calculation from measured variance. |
| **F-03** | BLOCKER | **`RESOLVED_IN_DESIGN`** | §§2, 6, 7 | Strips pilot to 4 CLI/JSON primitives + offline analysis script; defers all rooms, UI, dashboards, and neural training; adds half-day compatibility spike for reuse candidates (e.g., Inspect AI). | None. | Half-day compatibility spike; A2 reference harness build passing frozen acceptance suite. |
| **F-04** | MAJOR | **`RESOLVED_IN_DESIGN`** | §§2.1, 3.2, 5 | Bans predictable seed ranges, mandates independent secret seeds with hash commitments, excludes hidden exams from shared Drive/repos, requires deny-access marker tests from every relevant account, retires used holdout instances, and avoids claiming procedural generation eliminates pretraining contamination. | None for A (see **R02-05** for human-operator test-leakage risk in B). | G1 OS isolation & secret-seed commitment; A2/B2 planted-marker `ACCESS_DENIED` verification. |
| **F-05** | MAJOR | **`RESOLVED_IN_DESIGN`** | §4.4 | Mandates read-only inventory + isolated-copy executable Raptor capability audit covering all 8 checks (billing reconciliation within 5%, fresh-session reset, isolation, R0 LP boundary, test relay, backchannel failure/retry logging, stop/hold/recovery, hash replay) and explicitly refuses to treat Claude's public code inspection (`c9155b4`) as runtime proof. | None. | B2 Raptor capability audit executed with signed receipts before any B3 work. |
| **F-06** | MAJOR | **`RESOLVED_IN_DESIGN`** | §§2.1, 2.2, 5 | Enforces allowlisted task actions via trusted runner, fail-closed OS isolation, credentials outside student access, untrusted-data treatment for lessons, 6-state lesson lifecycle, rollback preservation, and authenticated approval record outside student control (a strong upgrade over bare-hash approval). | Clarify whether A3 exercises live promotion-ablation checks or keeps them as A2 acceptance tests (see **R02-03**). | G1 exact Windows isolation choice; A2 adversarial tests (escape, budget overshoot, fake approval, malicious lesson). |
| **F-07** | MAJOR | **`PARTIALLY_RESOLVED`** | §§3.2, 6 | Adds staged spend/time ceilings ($150 / 20 hrs for A; $100 / 10 hrs for B2/B3), pre-run cost projection after A2 calibration, and hard stop-loss triggers. **Deficiencies:** (1) A3's $110 cap vs. $104.50 gross worst-case for 418 episodes leaves only $5.50 for uncosted "separately budgeted validation checks" and shared-outage reruns; (2) 4 Charlie hours for G0–G1 is unrealistic if Charlie acts as solo test custodian and approves S/P/schemas. | Apply **R02-03** (reconcile A3 validation/rerun budget) and **R02-06** (adjust G0–G1 Charlie-hour envelope to 6–10 hrs or split G0/G1). | Charlie's G0 approval of actual USD/hour ceilings; A2 post-calibration cost projection gate. |
| **F-08** | MINOR | **`DEFERRED_ACCEPTABLY`** | §§3.1, 7 | Exploration/play explicitly deferred post-pilot with shuffled options, chance comparison, and no subjective curiosity claims. | None. | Future post-pilot scope & safety gate. |
| **F-09** | MINOR | **`RESOLVED_IN_DESIGN`** | §1 | Chronology, R01 verdicts, blindness disclosures, and Claude's brainstorm self-attribution accurately documented without altering archived files. | None. | None (documentation resolved). |

---

## 4. Targeted Critique of v0.2 Design Elements

### 4.1 Experiment A: Instrument Pilot, Controls (N/P/K/M/S/O), Clustering & Meta-Learning Scope
* **Arm Selection (`N/P/K/M/S/O`) is Strong:** Pairing `M` (agent-authored methods) against `P` (length-matched irrelevant placebo) and `S` (competent human static meta-prompt) cleanly separates *token-length/placebo effects* from *generic good prompting* from *experience-derived method value*. Keeping `O` (known-rules oracle) as a positive control ensures the task family is actually solvable and discriminating.
* **Meta-Learning Scope is Now Honest:** v0.2 correctly resists calling an inherited prompt "meta-learning" and defers true longitudinal strategy-revision (`Lineage D`) to a separate, equal-lifecycle-budget experiment across ≥3 novel families.
* **Critical Clustering & Workload Ambiguity (see `R02-01`):** §3.2 schedules `6 authors × 8 far tasks × 5 arms = 240` and `6 authors × 4 near tasks × 5 arms = 120`, but never states whether the 8 far / 4 near tasks are **disjoint per author** (72 unique tasks) or **shared across all 6 authors** (12 unique tasks). Because `N`, `P`, and `S` are author-invariant, sharing the same 8 far tasks across 6 authors wastes 120+ episodes on duplicate `N/P/S` runs and collapses task-level degrees of freedom to 8. Disjoint tasks per author block must be explicitly mandated.
* **Positive Control (`O/N`) Coverage Too Thin (see `R02-02`):** Running only 6 `O/N` pairs total (12 trials) with a strict *"without lower solve rate"* rule is statistically brittle and does not guarantee positive-control calibration on **Far Transfer**, which is the primary target of the experiment.
* **Authoring Contamination Between `K` and `M` (see `R02-04`):** Producing `K` and `M` from the same experience is economical, but if written sequentially in one session, `K` (task facts) will bleed into `M` (general methods). They must be produced via two independent, fresh-context calls branched from the same frozen training transcript.

### 4.2 Confirmatory A & B: Falsifiability, Constraints & Independence
* **Confirmatory A (§3.3) is Falsifiable:** Pre-specifying a ≥20% practical action reduction target, requiring CI exclusion of zero *and* non-inferiority on success rate (≤5 pp margin), adding a raw-trajectory arm to test whether compression beats raw retention, and requiring replication on a second structurally distinct far family makes the confirmatory design genuinely falsifiable.
* **Confirmatory B (§4.2) is Well-Structured but Operationally Heavy:** The 5-cell factorial (`S0, S1, B0, R0, R1`) cleanly names what each contrast can and cannot prove, and rightly refuses to run `R0` if stripping LP compromises safety. Shadow-pricing Charlie's minutes ($0/$30/$60 sensitivity) and censoring unsolved-at-cap runs prevents "failing cheaply" from gaming cost-to-quality.
* **Honest Realism Check on Confirmatory B:** Running 5 cells × ≥20 sequential tickets = ≥100 maintenance runs (plus independent project/lineage replication and a second operator) will likely exceed personal-project time/budget limits. v0.2's explicit statement in §6 (*"stronger designs may be unaffordable and that is a legitimate stop outcome"*) is scientifically mature and should be preserved verbatim.

### 4.3 Safety, Leakage & Approval Enforcement
* **Approval Boundary is Solid:** Moving from a bare hash to an externally verified approval record (identity, scope, candidate hash, one-use/expiry) outside student control fixes a subtle authorization loophole.
* **Fail-Closed Isolation:** Requiring OS-level isolation (not merely a working directory) and fail-closed behavior if unavailable is the right bar. The exact Windows mechanism (Docker/WSL2 vs. restricted Windows user/ACL subprocess) can safely remain a **G1 gate** rather than a G0 blocker, provided G1 requires passing the planted-marker `ACCESS_DENIED` test before any paid trials run.
* **Solo-Operator Hidden-Test Custody Paradox in B (see `R02-05`):** In Experiment B, if Charlie is both the human operator answering clarifications for `S0/B0/R1` *and* the sole human custodian who wrote/inspected the hidden acceptance tests, hidden-test knowledge leaks through Charlie's clarifications. This needs an explicit blind-custody safeguard in v0.2.

### 4.4 Design-Now Fixes vs. Safe Execution Gates
* **Must be fixed in Master Plan NOW (before Charlie's G0 approval):**
  1. Disjoint vs. shared task-instance structure across the 6 author blocks (`R02-01`).
  2. Positive-control `O/N` sample size, Far-family coverage, and non-brittle solve-rate rule (`R02-02`).
  3. Reconciliation of A3 validation-check/rerun budget arithmetic (`R02-03`).
  4. Branched fresh-context authoring isolation between `K` and `M` (`R02-04`).
  5. Blind hidden-test custody safeguard for Experiment B when Charlie is the solo human (`R02-05`).
* **Can safely remain explicit G1 / A2 / B2 Gates (do NOT over-specify in Master Plan):**
  * Exact pinned model ID/snapshot and provider selection (G1).
  * Choice between Inspect AI vs. minimal custom runner (half-day compatibility spike at G1/A2).
  * Exact Windows OS isolation implementation (G1, verified at A2).
  * Concrete JSON schemas, CLI flag names, and exact numeric promotion false-pass thresholds (G1 freeze).
  * Confirmatory A/B sample sizes and power calculations (A4/B4, computed from measured pilot variance).

---

## 5. New Substantive Findings (R02)

| ID | Severity | v0.2 Section | Issue / Evidence | Minimal Proposed Change | Verification / Gate |
|---|---|---|---|---|---|
| **R02-01** | **MAJOR** | §3.2 | **Unspecified Task-Instance Structure Across Author Blocks.** §3.2 schedules `6 authors × 8 far × 5 arms = 240` and `6 × 4 near × 5 = 120` without stating whether tasks are disjoint per author (72 unique tasks) or shared across authors (12 unique tasks). Sharing wastes 120+ episodes on duplicate `N/P/S` runs and collapses task-level degrees of freedom. | Explicitly specify **disjoint task instances per author block** (48 unique far + 24 unique near) so every author block is a clean paired unit across all 5 arms—or, if sharing tasks, run `N/P/S` once per task and reallocate saved episodes to more unique far tasks. | Stated unambiguously in Master Plan v0.2.1 and reflected in G1 seed-generation script & analysis code. |
| **R02-02** | **MAJOR** | §3.2 | **Underpowered & Unassigned Positive Control (`O/N`).** 6 total `O/N` pairs (12 trials) with a strict *"without lower solve rate"* PASS condition is brittle to 1 noisy episode and does not guarantee positive-control calibration on **Far Transfer**. | Expand `O/N` calibration to **10 pairs (20 trials): 6 pairs on Far Transfer + 4 pairs on Near Transfer** (adjusting total scheduled episodes to 426), and require O to use ≥50% fewer capped actions than N with O solve rate ≥ N solve rate and ≥ 90% (preventing a 1-trial fluke from invalidating a working oracle while still catching broken tasks). | Updated in §3.2 table and Instrument PASS/FAIL rule before G0 approval. |
| **R02-03** | **MAJOR** | §§2.2, 3.2, 6 | **A3 Worst-Case Budget Arithmetic Leaves No Room for Validation Checks or Reruns.** §6 prices 418 episodes at $0.25 worst-case = $104.50 against a $110 A3 cap, leaving $5.50 for §3.2's *"separately budgeted validation checks"* and shared-outage reruns. Also ambiguous whether A3 runs live candidate promotion checks when §2.2 says pilot lessons are frozen experimental inputs. | Explicitly clarify that **A3 does NOT run live candidate-promotion ablations** (promotion/ablation mechanics are tested on small synthetic fixtures during A2 acceptance tests), and reserve a **15% rerun/outage buffer** inside A3's post-calibration cost projection before launching A3. | Budget table in §6 reconciled with §3.2 episode count (426 episodes) and explicit A2 vs. A3 validation boundary. |
| **R02-04** | **MAJOR** | §3.2 | **Context Contamination Between `K` and `M` Authoring.** Generating `K` (task facts) and `M` (general methods) sequentially in the same author session risks anchoring/bleed between the two artifacts. | Specify **branched authoring**: freeze each author's 3-family experience transcript, then run two independent fresh-context distillation calls from that identical transcript—one for `K` and one for `M`—under identical token/size caps. | Documented in §3.2 and enforced in G1 runner contract. |
| **R02-05** | **MAJOR** | §§2.1, 4.1, 5 | **Solo-Operator Hidden-Test Custody Paradox in Experiment B.** If Charlie is both the human operator answering clarifications for competing arms (`S0/B0/R1`) and the sole human who reads/writes hidden acceptance tests, hidden test specifics can leak into clarifications. | For Experiment B, require **blind test custody**: an independent non-competing agent generates the hidden acceptance suite from the frozen spec, validates it automatically against correct/broken mocks, and stores it in the locked evaluator account so **even Charlie does not inspect hidden test cases** until after B3 submissions are sealed. | Added to §4.1 and §5 custody rules before B2 starts. |
| **R02-06** | **MINOR** | §6 | **G0–G1 Human-Hour Estimate Unrealistically Tight (4 hrs).** Freezing the CLI contract, JSON schemas, acceptance suite, fixtures, secret seeds, model/isolation choices, and static controls (`S`, `P`) in 4 Charlie hours risks rushing the highest-leverage gate in the project. | Revise G0–G1 proposed human effort to **6–10 Charlie hours** (or split G0 approval [2 hrs] from G1 protocol/contract freeze [4–8 hrs]) and update total A pilot human-hour envelope accordingly (22–26 hrs). | Updated in §6 Resource Envelope table. |

---

## 6. Exact Conditions for Design Approval

Design Verdict is **`ACCEPT WITH SPECIFIC CHANGES`**. Master Plan v0.2 is ready to advance to Charlie's G0 Human Design Approval package once the Design Lead applies these **5 mandatory targeted edits** (no architectural changes, no R03 review needed unless a condition is rejected):

1. **Resolve `R02-01`:** State explicitly in §3.2 that the 8 far + 4 near tasks per author are **disjoint across the 6 author blocks** (or remove duplicate `N/P/S` runs if shared).
2. **Resolve `R02-02`:** Specify positive-control `O/N` coverage explicitly on **both Far (6 pairs) and Near (4 pairs)** and tighten the solve-rate check against 1-trial noise.
3. **Resolve `R02-03`:** Reconcile A3's episode count and $110 budget ceiling by moving promotion-ablation tests to A2 synthetic fixtures and adding a 15% outage-rerun buffer in the A2→A3 cost projection gate.
4. **Resolve `R02-04`:** Specify **branched fresh-context authoring** from each author's frozen training transcript so `K` and `M` cannot cross-contaminate.
5. **Resolve `R02-05`:** Add the **blind hidden-test custody rule** for Experiment B so Charlie does not inspect hidden test cases prior to sealed B3 submissions.
*(Recommended minor edit: apply `R02-06` to adjust G0–G1 Charlie hours from 4 to 6–10 hrs.)*

---

## 7. Prioritized List of Decisions Charlie Must Make (G0 / G1 Approval Package)

**Priority 1 — G0 Scope, Order & Hard Ceilings (Required to Approve Design):**
1. **Approve Pilot Order:** Confirm running **Experiment A Pilot first** (recommended to protect time and validate the core harness), with Experiment B separately gated and independent of A's outcome.
2. **Set Actual Hard Spending & Time Ceilings:** Approve or revise the proposed envelopes (Master Plan proposes **$150 / 20–26 hrs** for A0–A3, and **$100 / 10 hrs** separately for B2–B3). *Note: If Charlie prefers a lower cash ceiling (e.g., $50–$75 total for Pilot A), A3's author/task count must be scaled down **before** G1 freeze, not mid-run.*
3. **Experiment B Optional Micro-Greenfield Decision:** Decide whether to **include** or **omit** the optional tiny greenfield task-adapter case study in B3 (keeping in mind it tests feasibility/overhead only, not superiority, and consumes part of B's 10-hour / $100 budget).

**Priority 2 — G1 Technical & Governance Locks (Required Before Any Code or Spend):**
4. **Select Pinned Pilot Model & Provider:** Choose one affordable, version-pinned API model with verifiable token/billing reconciliation within 5% for Pilot A.
5. **Select Windows Isolation Mechanism:** Confirm which OS-level isolation is available on Charlie's Windows machine (e.g., Docker/WSL2 container vs. restricted Windows local user/ACL account) to satisfy the fail-closed boundary.
6. **Confirm Role Owners & Hidden-Test Custody:** Name the neutral harness builder (non-competing in B) and confirm whether Charlie will use the blind-custody script workflow (`R02-05`) or designate a second human custodian.
7. **Approve Practical Thresholds & Shadow Rate:** Confirm or adjust the provisional **≥20% action-reduction** target for Confirmatory A, the **≤5 pp** success non-inferiority margin, and the **$30/hr ($0/$30/$60 sensitivity)** human-time shadow rate for Experiment B.
