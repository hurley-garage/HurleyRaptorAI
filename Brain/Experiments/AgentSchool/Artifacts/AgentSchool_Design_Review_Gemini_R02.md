# AgentSchool — Independent Design Review (Gemini, R02)

**Date:** 2027-01-01  
**Review Assignment:** `AgentSchool_R01_Disposition_and_R02_Assignment_20270101.md`  
**Document Under Review:** `AgentSchool_Research_Development_Master_Plan_v0.2_20270101.md`  
**Status:** TARGETED DESIGN REVIEW (R02) ONLY — No implementation, queueing, or spending authorized.

---

## 1. Reviewer Identity, Read Status & Exposure Disclosure

* **Reviewer:** Gemini (Google AI collaborator; exact runtime model snapshot/version string not exposed in tool environment — marked as unknown).
* **Reviewed Input Files & Read Status:**
  1. `AgentSchool_R01_Disposition_and_R02_Assignment_20270101.md` — **Read in full** via Google Drive API.
  2. `AgentSchool_Research_Development_Master_Plan_v0.2_20270101.md` — **Read in full** via Google Drive API.
     * *Assignment-listed SHA-256:* `d6078f317af770a52215813ec9ca5ed8517f8b666aecec0677ea8241213ee72b` (**Unverified by reviewer** — Drive API returns text content rather than raw file bytes).
  3. Prior artifacts retained in session context: `AgentSchool_Design_Review_Gemini_R01.md`, `AgentSchool_Research_Development_Master_Plan_v0.1_20270101.md`, and `AgentSchool_Band_Brainstorm_20270101.md`.
* **Exposure & Independence Disclosure:**
  * I did **not** read any other R02 review outputs (none were present in the `Artifacts` folder at inspection time).
  * I did **not** read Claude's or Grok's full R01 review files directly; my visibility into their R01 findings comes solely from the summary disposition tables in `AgentSchool_R01_Disposition_and_R02_Assignment_20270101.md`.

---

## 2. Verdicts (Design vs. Execution Readiness)

* **Design Review Verdict:** **`ACCEPT WITH SPECIFIC CHANGES`** (for Human Design Approval by Charlie Hurley once the 4 targeted conditions in Section 6 are incorporated into v0.2.1 / the G0 approval package).
* **Execution Readiness Verdict:** **`NOT READY FOR EXECUTION`** — No implementation, code modification, repository work, queueing, or API spending is authorized. Execution remains strictly gated behind Charlie's G0 approval, G1 protocol/contract freeze, A2 harness/calibration pass, and (for Experiment B) B2 Raptor capability audit.

**Summary Assessment:** Master Plan v0.2 is a substantial, disciplined overhaul of v0.1. It cleanly decouples Experiments A and B, strips the pilot down to 4 minimal CLI/JSON primitives, introduces a credible `N/P/K/M/S/O` control design with author-block clustering, separates instrument calibration from confirmatory power, enforces OS-level isolation and authenticated human promotion gates, and adds an honest Attribution & Confound Matrix plus a mandatory Raptor Capability Audit. No structural architecture blockers remain; the remaining issues are targeted arithmetic, experimental-hygiene, and custody-conflict gaps that can be closed cleanly in a minor revision before Charlie's G0 sign-off.

---

## 3. Verification of Gemini R01 Findings (`F-01` – `F-09`)

| R01 ID | R01 Severity | R02 Verification Status | v0.2 Citation | Concrete Deficiency (if any) & Minimal Proposed Change | Remaining Execution Gate (Not Yet Proven) |
|---|---|---|---|---|---|
| **F-01** | BLOCKER | `RESOLVED_IN_DESIGN` | §§1, 4.1–4.3 | A and B are decoupled with independent gates; A runs on a neutral harness; optional micro-greenfield is explicitly scoped as a non-generalizable case study; B1 adds counterbalanced maintenance; §4.3 states explicit attribution limits. *(Note: single-operator hidden-test custody conflict in B is logged separately as new finding `R02-03`.)* | G1 (spec/test freeze), B2 (custody & fixtures), B3 (actual execution & accounting). |
| **F-02** | BLOCKER | `PARTIALLY_RESOLVED` | §§3.1–3.3 | Major upgrade: 5 constructs defined, `N/P/K/M/S/O` arms added, author blocks recognized, and pilot explicitly restricted to instrument validation rather than underpowered inference. **Deficiencies:** (1) `K` and `M` authoring independence is unspecified (`R02-01`); (2) A0 calibration (10 total trials) and `O` vs. `N` positive control (6 pairs) are too small for binomial stability (`R02-02`); (3) A3 episode count (~408–418) leaves almost no margin under the $110 cap (`R02-04`). | G1 (preregistered analysis script & caps), A2 (calibration pass), A3 (instrument pilot), A4 (confirmatory power & lineage study). |
| **F-03** | BLOCKER | `RESOLVED_IN_DESIGN` | §2 | Scope cleanly reduced to 4 CLI/JSON primitives + offline analysis script; no GUI, daemon, or classroom rooms; timeboxed half-day reuse spike added. | G1 (CLI contract freeze), A2 (working reference harness passing acceptance suite). |
| **F-04** | MAJOR | `RESOLVED_IN_DESIGN` | §§2.1, 3.2, 5 | Operator-only inaccessible evaluator storage outside shared Drive/repos, unpredictable secret seeds with hash commitments, retired final instances, deny-access tests, and honest caveat on pretraining contamination. | G1 (seed generation & commitment), A2/B2 (passing automated deny-access & leakage tests). |
| **F-05** | MAJOR | `RESOLVED_IN_DESIGN` | §4.4 | Mandatory evidence-based Raptor capability audit before B, covering billing reconciliation (≤5%), reset isolation, R0 separation, test execution, backchannel retries, and replay. Correctly rejects static code inspection as runtime proof. | B2 (actual execution of read-only inventory + isolated runtime audit with receipts). |
| **F-06** | MAJOR | `RESOLVED_IN_DESIGN` | §§2.1–2.2, 5 | Fail-closed OS isolation, narrow allowlisted action schema, pre-call hard budget reservations with overshoot protection, 6-state lesson lifecycle, authenticated human approval record outside student control, and adversarial acceptance tests. | A2/B2 (passing adversarial escape, overshoot, fake-approval, and malicious-lesson tests). |
| **F-07** | MAJOR | `PARTIALLY_RESOLVED` | §6 | Staged dollar/hour/day caps and explicit stop-loss triggers are now present. **Deficiency:** A3 dollar buffer ($102–$104.50 worst-case vs. $110 cap) and B2/B3 Charlie-hour cap (10 hrs for audit + optional 3-team greenfield + 12 maintenance runs) are tight enough to risk avoidable mid-block `INCONCLUSIVE` halts (`R02-04`). | G0 (Charlie sets actual ceilings), A2/B2 (unit-cost projection checks before scaling). |
| **F-08** | MINOR | `DEFERRED_ACCEPTABLY` | §§3.1, 7 | Unstructured exploration cleanly deferred to post-pilot with shuffled options, behavioral stability metrics, and explicit rejection of subjective curiosity claims. | Post-pilot separate design & safety approval. |
| **F-09** | MINOR | `RESOLVED_IN_DESIGN` | §1 | Provenance timeline (`Brainstorm -> v0.1 -> R01 -> v0.2`) and blindness disclosures are accurately recorded with no retroactive rewriting. | None (documentation closed). |

---

## 4. Targeted Audit of New & Substantive Findings (R02)

### 4.1 New Findings Table

| ID | Severity | v0.2 Section | Issue / Concrete Evidence | Minimal Proposed Change | Design vs. Execution Gate |
|---|---|---|---|---|---|
| **R02-01** | **MAJOR** | §3.2 | **Authoring Coupling Between `K` and `M`.** §3.2 states that each of 6 author runs encounters 3 training families and *"same experience produces one task-knowledge document K and one general method M."* It does not specify whether `K` and `M` are generated sequentially in the same context or in independent fresh calls. Sequential generation gives the second artifact an extra reflection pass and contaminates the `M` vs. `K` contrast. | Specify in §3.2 that for each author block, `K` and `M` are generated in **separate, fresh-session extraction calls** from the exact same frozen raw experience transcript, using identical authoring token/turn caps. | **Fix in Design (v0.2.1)** before G0 approval; verify via run manifests at A3. |
| **R02-02** | **MAJOR** | §3.2 | **Under-Sized Calibration (`A0`) and Positive Control (`O` vs. `N`).** (a) Phase A0 schedules only *10 total trial calls* across `N` and `O` (effectively ~5 `N` trials), where a single stochastic pass/fail shifts solve rate by 20 percentage points—too noisy to calibrate a 20–80% `N` band. (b) Phase A1 schedules only *6 matched `N/O` pairs* (12 trials) while requiring `O` to achieve ≥50% fewer actions *without lower solve rate*; a single stochastic miss by `O` (5/6 vs. 6/6) could falsely trigger a `FAIL` or `INCONCLUSIVE` instrument verdict. | (a) Expand A0 calibration to **16–20 trials** (e.g., 10 `N` + 10 `O` across distinct calibration seeds; still <$5 at $0.25 cap). (b) Expand A1 positive control to **10–12 matched `N/O` pairs** (20–24 trials) and define the `O` solve-rate check as non-inferiority (e.g., `O` solve rate ≥ `N` solve rate and ≥85% overall) rather than zero-miss strictness on 6 pairs. | **Fix in Design (v0.2.1)** before G0 approval; verify at A2/A3. |
| **R02-03** | **MAJOR** | §§4.1, 4.3, 5 | **Single-Operator Hidden-Test Custody Conflict in Experiment B.** §5 allows Charlie to act as hidden-test custodian if no second human is available. For Experiment A, this is acceptable because Charlie does not solve the student tasks. For **Experiment B**, however, if Charlie both authors/views the hidden acceptance tests AND operates Teams S0/B0/R1 (clarifications, manual test relay, debugging interventions), Charlie cannot un-know hidden edge cases—creating an unmitigated leakage channel into human interventions. | Add an explicit mitigation rule in §§4.3 & 5 for single-operator Experiment B: either (a) generate the hidden B test cases via a neutral, isolated test-authoring script/session whose edge-case fixtures are committed and sealed without Charlie inspecting the hidden assertions until after B3 completes, OR (b) explicitly label single-operator B runs as **"agent-blind only, not operator-blind"** and prohibit interpreting operator-assisted passes as blind validation. | **Fix in Design (v0.2.1)** before G0 approval; enforce custody setup at B2. |
| **R02-04** | **MAJOR** | §§3.2, 4.1, 6 | **Budget & Human-Effort Arithmetic Tightness (Risk of Avoidable `INCONCLUSIVE` Halts).** (a) In A3, ~408 scheduled episodes (240 far + 120 near + 12 N/O + 36 authoring) at the $0.25 cap equal **$102.00 worst-case** inside a **$110** A3 ceiling—leaving only $8 for separately budgeted validation checks, expanded N/O pairs (`R02-02`), and allowed shared-outage reruns. (b) In B2/B3, **10 Charlie hours** must cover the Raptor Capability Audit (B2), hidden test/fixture setup, an optional 3-team micro-greenfield build (3 runs), AND 12 maintenance runs (B1)—realistically 18–25+ human hours even if smooth, virtually guaranteeing a mid-block cap stop. | (a) For A3, add an explicit **pre-run scaling rule** executed at the end of A2: compute projected A3 cost using the A2 95th-percentile episode cost; if projected A3 + 20% contingency exceeds the approved A3 cap, reduce near-transfer tasks from 4 to 2 per author (saving 60 episodes) *before* starting A3—never mid-run. (b) Decouple **B2 (Capability Audit)** into its own tiny envelope (e.g., 3–4 Charlie hrs, $10–$15) separate from **B3**, and explicitly exclude the optional 3-team greenfield from B3's 10-hour cap unless Charlie approves additional hours. | **Fix in Design (v0.2.1)** before G0 approval; confirm actual caps with Charlie at G0. |

### 4.2 Targeted Challenge of Key Protocol Areas

* **Selection of `N/P/K/M/S/O` & Scope of Meta-Learning Claims:** Strong and well-calibrated. Separating `P` (length-matched irrelevant placebo) and `S` (human-authored static meta-prompt) from `M` (agent-authored method) directly closes the "better prompt ≠ learning" loophole, and deferring longitudinal `D` (strategy-revising lineage) to confirmatory/post-pilot prevents overclaiming. One small addition for **Confirmatory A (§3.3)**: when testing Arm `D` under equal whole-lifecycle budgets, report **both** (1) inference-only post-learning efficiency and (2) amortized whole-lifecycle efficiency across task counts, so an upfront learning investment that pays off at $K$ tasks is visible rather than hidden.
* **Clustering & Author Replications:** Correctly recognizes that 6 authors × 8 far tasks = 6 author blocks (not 48 independent observations) and wisely refuses to treat Pilot A as an inferential hypothesis verdict. Keep the warning prominent that 6 authors give coarse variance estimates for confirmatory power calculations; plan a sensitivity band (optimistic/conservative variance) when sizing A4.
* **Experiment B Greenfield & Maintenance Fairness:** Keeping B's greenfield case as an optional, bounded micro-adapter case study while moving primary inference to neutral-commit sequential maintenance tickets (and 5 cells `S0/S1/B0/R0/R1` in confirmation) is the right compromise. If `R0` (Raptor without LP) cannot be cleanly separated without breaking Raptor's safety rails, v0.2 correctly instructs omitting `R0` and restricting claims to the `R1` bundle.
* **Confirmatory Falsifiability & Gate Separation:** Confirmatory A (§3.3) and Confirmatory B (§4.2) are genuinely falsifiable—including explicit rules for evidence *against* meaningful benefit (CI excludes target while positive controls work) vs. *inconclusive* (wide CI or floor/ceiling). Detailed choices—exact model snapshot, Windows isolation mechanism (Docker/WSL2 vs. restricted local account), neutral builder/custodian names, exact numeric promotion threshold, and exact fixture repos—are appropriately left as explicit **G1 / B2 gates** rather than hard-coded prematurely in v0.2.

---

## 5. Prioritized Decisions Required from Charlie Hurley (G0 Approval Package)

Before authorizing any G1 specification work or spending, Charlie should decide the following in priority order:

1. **Pilot Execution Order & Scope:** Confirm running **Experiment A (Instrument Pilot)** first (recommended), and decide whether **Experiment B** should include only **B2 (Raptor Capability Audit) + B1 (6-ticket maintenance pilot)** initially or also fund the optional 3-team micro-greenfield case study.
2. **Actual Hard Resource Ceilings (USD, Charlie Hours, Calendar Days):** Approve concrete caps for:
   * G0–G1 (spec/contract & half-day reuse spike)
   * A2 (harness + calibration) and A3 (instrument pilot, with the pre-run scaling rule)
   * B2 (Raptor Capability Audit — separate from B3) and B3 (if/when authorized)
3. **Model & Provider Selection (for Pilot A):** Pick one affordable, pinned API model snapshot with reliable per-call token/cost reporting for A2/A3 (confirming actual pricing before A2).
4. **Windows Isolation Mechanism:** Confirm what OS-level sandbox is available and acceptable on Charlie's Windows PC (e.g., Docker/WSL2 container vs. restricted Windows local user account + ACLs).
5. **Independent Custodian & Role Owners:** Confirm whether a second human is available to hold hidden tests/seeds for Experiment B; if not, choose between the sealed-script test-authoring option or the explicit "agent-blind only" downgrade (`R02-03`), and confirm who acts as neutral harness builder for A.
6. **Practical Effect Thresholds & Shadow Human-Time Rate:** Confirm (or revise) the provisional **≥20%** action/cost reduction target for confirmatory planning and the **$30/hr** shadow rate ($0/$30/$60 sensitivity) for Experiment B accounting.

---

## 6. Exact Conditions for Design Approval

Master Plan v0.2 is **recommended for Human Design Approval (`ACCEPT WITH SPECIFIC CHANGES`)** once these four targeted edits are applied in v0.2.1:

1. **(`R02-01`)** Specify independent, fresh-session extraction of `K` and `M` from the same frozen author transcript under identical authoring caps.
2. **(`R02-02`)** Increase A0 calibration to 16–20 trials and A1 positive-control `O` vs. `N` pairs to 10–12 pairs with a realistic non-inferiority solve-rate criterion.
3. **(`R02-03`)** Add the single-operator hidden-test custody mitigation (sealed script-generated tests or explicit "agent-blind only" scope downgrade) to Experiment B (§§4.3, 5).
4. **(`R02-04`)** Add the pre-run A3 scaling/contingency rule at the A2→A3 boundary, and separate B2 (Capability Audit) and the optional greenfield case study from B3's 10-Charlie-hour cap.

*No implementation, tooling installation, code changes, or API spending are authorized by this review.*
