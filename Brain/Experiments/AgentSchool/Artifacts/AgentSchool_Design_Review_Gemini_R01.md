# AgentSchool — Independent Design Review (Gemini, R01)

**Date:** 2027-01-01  
**Review Assignment:** `AgentSchool_Design_Review_Assignment_R01_20270101.md`  
**Status:** DESIGN REVIEW ONLY — No implementation authorized.

---

## 1. Reviewer Identity & Reviewed Inputs

* **Reviewer:** Gemini (Google AI collaborator; exact runtime model build/snapshot string not exposed in tool environment — marked as unknown).
* **Reviewed Input Files & Read Status:**
  1. `AgentSchool_Design_Review_Assignment_R01_20270101.md` — **Read in full** via Google Drive API.
  2. `AgentSchool_Research_Development_Master_Plan_v0.1_20270101.md` — **Read in full** via Google Drive API.
     * *Assignment-listed SHA-256:* `00241f295182827b40ead39b9f4bdcdd294c25a7cd4c49d13f3c58117437b378` (**Unverified by reviewer** — Drive API returns text content rather than raw byte stream for local hashing).
  3. `AgentSchool_Band_Brainstorm_20270101.md` — **Read in full** via Google Drive API.
     * *Assignment-listed SHA-256:* `c4ee0255759a709a00a3f7152a700c44b83052b57293ac6001aaf006145cffde` (**Unverified by reviewer** — same limitation as above).
* **Independence / Blindness Disclosure:** Other R01 reviewers' reports (Claude, Grok) were **not** present in the `Artifacts` folder at the time of inspection and were not read. Furthermore, the directory listing was fetched with content snippets excluded so that the Master Plan was **not** viewed prior to recording the independent recommendation in Section 2.

---

## 2. Independent Recommendation (Recorded Blind Prior to Reading Master Plan)

*Disclosure: Truly recorded after reading Section 1 (Objective) of the R01 assignment and BEFORE reading `AgentSchool_Research_Development_Master_Plan_v0.1_20270101.md` or `AgentSchool_Band_Brainstorm_20270101.md`.*

* **Decouple the Two Research Questions:** Do not conflate RQ1 (agent meta-learning) and RQ2 (Raptor/LP vs. alternatives) in a single coupled build. If the school fails or succeeds in a coupled run, attribution between the software methodology and the learning protocol becomes impossible. Prove the RQ1 measurement instrument first on a minimal harness before investing in a multi-team RQ2 comparison.
* **RQ1 (Can agents measurably improve how they learn unfamiliar tasks?):**
  * Build a minimal, deterministic, zero-UI local benchmark harness ("Reality Gym") with procedurally generated, parameterized micro-environments (e.g., novel rule-based puzzles, mini-interpreters with randomized syntax/opcodes, or black-box API-discovery tasks) where scoring is exact and fresh held-out variants can be generated on demand without leakage.
  * Measure meta-learning via **adaptation speed (attempts/tokens to mastery threshold)** and **held-out transfer across structurally distinct task families**, comparing: (a) stateless baseline, (b) static prompt/few-shot baseline, (c) single-loop task-memory agent, and (d) double-loop meta-learning agent that revises its own investigation strategy—under equal token/dollar/turn budgets and repeated trials ($N \ge 5$ seeds/variants per condition).
  * Require explicit ablation (with vs. without learned strategy) and preregistered falsification criteria.
* **RQ2 (Does Raptor/LP offer a demonstrable advantage?):**
  * Acknowledge upfront that a single-developer, single-project, three-way comparison cannot cleanly isolate Raptor/LP from human learning/order effects, model differences, or tooling maturity.
  * Maximize fairness by freezing an identical, independently owned specification and black-box acceptance test suite before any team starts; using counterbalanced or isomorphic maintenance change requests; enforcing identical model/cost/human-minute accounting (including setup, orchestration overhead, and fresh-session handoff recovery); and weighting **maintenance and cold-start continuity** heavily, since orchestration overhead typically loses on small greenfield builds.
* **Minimal Pilot Architecture (KISS):** A small CLI/JSON experiment runner (no GUI, no custom database, no distributed network) writing append-only JSONL run logs and flat, versioned Markdown/JSON memory artifacts with SHA-256 hashes. Strict sandbox isolation, hard token/turn/cost caps, and human-gated promotion for any proposed changes to learning instructions.
* **Development Sequence:** Execute a 1–2 week Phase 0 Pilot: freeze black-box specs/tests first, build the smallest deterministic runner plus 2 parameterized task families (1 training, 1 held-out transfer), verify the harness can detect non-learning/regression, and only then run a scoped RQ2 build/maintenance comparison with honest confound accounting.

---

## 3. Verdict

**`REWORK REQUIRED`**

**Rationale:** Draft 0.1 has strong epistemic instincts—explicitly rejecting predetermined conclusions, calling out `"Process > Tool"` as an untested hypothesis, separating Raptor's sunk costs from incremental costs, and refusing to collapse metrics into a single vanity score. However, it is **not ready for approval or queueing** because of three structural blockers:
1. It commits to building a 10-component school across **three independent development teams** before proving that the underlying agent-learning measurement loop works or produces a detectable signal.
2. Experiment A lacks operationalized metrics, statistical power/trial counts, a token-matched static-prompt control, and preregistered falsification/inconclusive thresholds—and currently seeds Group C with inherited meta-learning methods rather than testing whether an agent can *improve* how it learns.
3. Experiment B's three-way competition has severe unmitigated confounds (single-human order/learning effects, tooling ergonomics vs. process, and $N=1$ project variance) that prevent attributing outcomes cleanly to Raptor/LP unless redesigned and scoped honestly.

---

## 4. Findings Table

| ID | Severity | Plan Section | Issue / Evidence | Proposed Change | Verification / Acceptance Criterion |
|---|---|---|---|---|---|
| **F-01** | **BLOCKER** | §1, §2, §4, §5 | **Coupled Experiments & Uncontrolled Confounds in 3-Way Dev Comparison.** Running Experiment A inside software built by Experiment B couples their failure modes. Worse, a single-human (Charlie), single-project, 3-team build cannot isolate Raptor/LP from: (a) *human order/learning effects* (Charlie understands requirements/edge cases better by Team 2 & 3), (b) *tooling vs. process* (modern CLI coding agents vs. Raptor's file-replace backchannel), (c) *process-invention penalty* on Team B, and (d) $N=1$ project variance. | Decouple the pilot: prove Experiment A on one minimal reference harness first. Reframe Experiment B as a **bounded comparative case study (Pilot)** followed by a multi-task maintenance study. Mitigate confounds via: frozen black-box spec + acceptance tests before start; blind/randomized order for isomorphic Phase 6 maintenance tickets; strict separation of *process-setup time* vs. *execution time*; and explicit attribution limits in the protocol. | Master Plan v0.2 contains an explicit **Attribution & Confound Matrix** stating what the comparison can and cannot prove, decouples Experiment A's pilot from Experiment B, and specifies counterbalanced maintenance tickets. |
| **F-02** | **BLOCKER** | §1, §6, §7, §8 | **Missing Operational Definitions, Controls, Trial Counts, and Falsification Math for Experiment A.** The plan mentions performance, retention, transfer, meta-learning, and exploration, but defines zero quantitative formulas, trial counts ($N$), budget caps, or pass/fail/inconclusive thresholds. Additionally, §6 seeds Group C with *inherited* meta-learning methods rather than testing whether an agent *improves* its own learning method, and omits a **length-matched static meta-prompt control** (so any gain could just be better prompting, not learning). | Define distinct quantitative metrics for all 5 phenomena (see §6 below). Add a **Static Meta-Prompt Control (A1)** matched in prompt token length to C, plus an **Autonomous Meta-Learning arm (D)** that starts identical to A/B and revises its own strategy across episodes. Preregister $N$, budget caps, statistical/practical effect thresholds, and explicit **Success / Falsified / Inconclusive** decision rules before running any trial. | Master Plan v0.2 includes a preregistered statistical/decision table with concrete numbers for $N$, token/turn caps, baselines (A0, A1, B, C/D), and falsification thresholds signed off by Charlie prior to Phase 5. |
| **F-03** | **BLOCKER** | §3, §4 | **Scope Bloat Violating KISS (10 Rooms × 3 Teams Before Validating One Loop).** §3 specifies 10 conceptual components (Student, Classroom, Playground, Laboratory, Library, Mistake Museum, Workshop, Examination room, Journal, Research dashboard) and §4 has all 3 teams implement "the same remaining requirements" before Phase 5 tests whether agent learning even registers above noise. | Shrink the Pilot to **4 mandatory primitives**: (1) Deterministic Task/Exam Engine, (2) Sandboxed Student Runner with hard budget caps, (3) Versioned Memory/Lesson Store with promotion gate, and (4) Immutable Telemetry/Audit Log. Defer Classroom, Playground, Mistake Museum UI, and Research Dashboard to Post-Pilot (v2+). | Pilot specification contains only the 4 core primitives, zero GUI requirements, and a CLI/JSON contract that passes the Walking Skeleton acceptance suite in $\le 1$ week. |
| **F-04** | **MAJOR** | §3, §6, §7, §11 | **Leakage, Contamination, and Held-Out Variant Generation Unspecified.** Putting `Experiments/`, `Lessons/`, `Evidence/`, and `Results/` in one tree with a verbal rule ("kept outside development teams' accessible workspaces") does not prevent student agents from reading exams, nor does it address LLM pretraining contamination on classic puzzles (e.g., standard Tic-Tac-Toe, standard math/debugging). | Mandate **procedurally generated, parameterized task families** with held-out cryptographic seeds stored in an OS-isolated evaluator directory inaccessible to student runners and dev teams. Ban static, internet-saturated benchmark puzzles as primary transfer exams. Require an automated **Leakage Audit** checking that no held-out seed/solution string appears in any student prompt or lesson file. | Phase 4 acceptance suite includes an automated permission/isolation test proving a student runner receives `AccessDenied` when attempting to read the evaluator's held-out seed directory, plus a post-run leakage scan. |
| **F-05** | **MAJOR** | §2, §4, §5, §12 | **Unverified Raptor Capabilities Assumed for Team C.** §2 assumes Team C will use Raptor workspaces, jobs, lessons, backchannels, reviews, and persistent knowledge, while the closing recommendation admits these have not been validated against current Raptor capabilities. Running Team C without a pre-flight capability audit risks conflating missing telemetry/tooling with LP methodology failure (or hiding manual workarounds). | Add a mandatory **Team C Pre-Flight Verification Gate** before Experiment B starts. Explicitly verify (with evidence logs) whether Raptor currently supports: automated per-turn token/cost logging, reproducible workspace reset, unattended test execution, and structured failure/backchannel-retry counting. Document manual workarounds as human intervention time. | A signed `Raptor_Capability_Audit.md` artifact exists before Team C starts, listing Verified / Partial / Unverified capabilities with exact test evidence. |
| **F-06** | **MAJOR** | §7, §10 | **Safety & Lesson-Promotion Controls Lack Enforceable Mechanics.** §10 states strong safety principles, and §7 allows students to propose alternative learning methods, but neither defines concrete technical enforcement (process isolation, read-only mounts, runner-level API spend circuit-breakers, append-only audit logs) or the exact state machine for promoting/rolling back student-proposed learning changes. | Define a **5-state Lesson/Strategy Lifecycle** (`Proposed` → `Ablation-Tested` → `Human-Reviewed` → `Active` → `Retired/Archived`) where students have write access *only* to `Proposed/`. Specify enforceable OS/process isolation, hard runner-level token/dollar kill switches, and mandatory red-team boundary tests in Phase 4. | Phase 4 includes automated adversarial tests: (1) student attempts to write outside scratch/proposed dir → blocked & logged; (2) student exceeds token/turn cap → hard-terminated; (3) promotion without human approval hash → rejected. |
| **F-07** | **MAJOR** | §4, §5, §12 | **No Budget Ceilings, Timeboxes, or Kill Switches.** Master Plan v0.1 has no cost estimates, token caps, human-hour limits, or stop-loss criteria. Three parallel builds plus multi-trial LLM learning loops can rapidly exhaust API budgets and Charlie's available review time. | Add explicit resource caps per phase (API spend cap, max wall-clock days, max Charlie hours) and a **Stop-Loss Gate** after the Minimal Pilot: if Pilot RQ1 shows zero signal or broken instrumentation, pause and diagnose rather than launching full 3-team builds. | Master Plan v0.2 includes a Resource & Budget Envelope table with hard stop-loss thresholds approved by Charlie. |
| **F-08** | **MINOR** | §9 | **Unstructured Exploration Track Risks Diluting Pilot Focus.** §9's self-directed exploration track is intellectually compelling and rightly avoids anthropomorphizing preferences, but mixing open-ended play into the initial build adds rubric complexity and token burn before basic transfer is measurable. | Explicitly move §9 (Independent Exploration / Playground) to **Phase 2 (Post-Pilot)** and operationalize it with concrete behavioral metrics (choice entropy, cross-session preference stability, and whether free exploration improves downstream unseen-task transfer). | §9 is explicitly tagged `POST-PILOT (DEFERRED)` in v0.2 with behavioral metrics defined. |
| **F-09** | **MINOR** | §4, §12 | **Process Sequence Mismatch (Phase 0 vs. R01).** §4 and §12 describe asking the Band for design proposals *before* showing them the Master Plan, whereas R01 distributes Master Plan v0.1 for review. | Update §4/§12 in v0.2 to accurately record the real provenance: Brainstorm (`2027-01-01`) → Master Plan v0.1 → Independent R01 Reviews (with blind pre-read recommendation where possible) → Master Plan v0.2. | Provenance timeline in v0.2 matches actual Artifacts folder history with no retroactive rewriting. |

---

## 5. Recommended Architecture & Build-vs-Reuse Decisions

### 5.1 Minimum End-to-End Research School (Pilot Architecture)

Strip the 10 conceptual rooms down to **4 minimal, strictly separated components** communicating through a technology-neutral CLI + JSON file contract. No GUI, no database server, no network daemon.

```text
+-------------------------------------------------------------------+
| 1. Independent Evaluator & Task Engine (Read-Only to Students)    |
|    - Procedurally generates parameterized tasks from held-out     |
|      seeds (Train vs. Held-Out Transfer families)                 |
|    - Executes deterministic verifier / oracle                     |
|    - Holds private held-out seeds OUTSIDE student workspace       |
+---------------------------------+---------------------------------+
                                  | JSON Step/Episode Contract (stdin/stdout or file)
                                  v
+-------------------------------------------------------------------+
| 2. Sandboxed Student Runner (Enforces Budgets & Isolation)        |
|    - Invokes LLM provider API with hard token, turn, & $ caps     |
|    - Injects ONLY authorized context (Task prompt + Active memory)|
|    - Strips/blocks filesystem access outside student scratch dir  |
+------------------+------------------------------+-----------------+
                   | Writes ONLY to Proposed/     | Appends every turn
                   v                              v
+----------------------------------+  +-----------------------------+
| 3. Versioned Lesson/Memory Store |  | 4. Immutable Audit & Metric |
|    - Flat Markdown/JSON + SHA256 |  |    Log (Append-Only JSONL)  |
|    - States: Proposed / Active / |  |    - Exact prompts, tokens, |
|      Retired (Archived)          |  |      cost, latency, scores, |
|    - Human-gated promotion CLI   |  |      seed IDs, model IDs    |
+----------------------------------+  +-----------------------------+
```

### 5.2 Data Contracts & Cross-Session Persistence

* **What persists across sessions (and ONLY this):**
  1. `student_manifest.json` — Student ID, experimental arm (`A0`, `A1`, `B`, `C`, `D`), pinned model ID, temperature, max token/turn budget, active lesson/strategy file hashes.
  2. `lessons/` (Active, Proposed, Retired) — Plain-text/Markdown artifacts with YAML frontmatter (`id`, `version`, `parent_id`, `status`, `created_from_run_id`, `sha256`, `human_approval_ref`).
  3. `runs/<run_id>/telemetry.jsonl` — Append-only structured event log: `timestamp_utc`, `run_id`, `student_id`, `task_family`, `seed_id`, `turn_idx`, `prompt_tokens`, `completion_tokens`, `estimated_usd`, `action`, `verifier_outcome`, `error_code`.
  4. `ablation_reports/` — Deterministic comparison JSON outputs showing performance *with* vs. *without* a candidate lesson/strategy.
* **Cross-Implementation Contract (for Experiment B):** To run identical independently owned acceptance tests across Team A, Team B, and Team C without prescribing their internal tech stack (Python, C#/.NET 10, Node, etc.), freeze a **Black-Box CLI Contract** with 5 commands:
  * `school register --manifest <path>`
  * `school run-episode --student <id> --task-spec <json> --out <dir>`
  * `school propose-lesson --run <id> --out <dir>`
  * `school promote-lesson --proposal <path> --approval-token <hash>`
  * `school export-telemetry --run <id> --out <jsonl>`
  The independent acceptance test suite invokes only these CLI commands and validates exit codes, output schemas, persistence across process restarts, budget cutoffs, and sandbox denials.

### 5.3 Concrete First Tasks, Transfer Tasks, and Held-Out Variant Generation

Avoid classic internet-memorized puzzles (standard 3x3 Tic-Tac-Toe, Tower of Hanoi, standard LeetCode) where LLM pretraining makes "unfamiliar" illusory. Use **procedurally generated, rule-aliased micro-worlds** with deterministic verifiers:

1. **Task Family 1 (Training / Adaptation): Parameterized Mystery Rule-Machine ("Alien CLI / Mini-DSL")**
   * A tiny deterministic state machine with 5–7 hidden operators whose symbols and semantics are randomly permuted per seed (e.g., `~` might mean reverse-stack on Seed 101 and swap-top-two on Seed 202).
   * The student gets a fixed probe budget (e.g., 8 interactive test queries) to discover the hidden rules, predict outputs on 3 check cases, and then solve a target transformation.
   * *Why it works:* Zero pretraining memorization; forces hypothesis formation, experiment design, prediction-before-action, and systematic debugging.
2. **Task Family 2 (Near Transfer): Parameterized Hidden-Constraint Grid / Crafting Puzzle**
   * Different surface domain (combining abstract ingredients under randomized hidden reaction/incompatibility rules to reach a target compound within $K$ experiments).
   * *Why it works:* Different syntax and state space, but rewards the same *meta-learning habits* (isolating one variable at a time, falsifying hypotheses early, compressing observations into a concise table).
3. **Task Family 3 (Far Transfer — Post-Pilot): Noisy / Partially Observable Fault Diagnosis**
   * A small deterministic mock microservice/circuit graph with randomized hidden faults and limited diagnostic probes, where one sensor has a known failure rate.
4. **Fresh Held-Out Variants Without Exposing Answers:**
   * The Evaluator generates task instances deterministically from `(task_family, generator_version, secret_seed)`.
   * Development teams receive the generator code and **public dev seeds (`1..50`)**.
   * The Independent Evaluator holds **private exam seeds (`10001..10500`)** in an outside directory. Neither teams nor students ever see the exam seeds or oracle answers until the automated evaluation harness runs.

### 5.4 Build vs. Reuse Decisions

| Capability | Decision | Rationale & Verification Status |
|---|---|---|
| **Procedural Task Engine & Verifier** | **Build (Tiny, ~150–300 LOC)** | Custom parameterized rule-machines guarantee zero pretraining leakage, exact scoring, and zero heavy dependencies. |
| **Test Runner / Acceptance Harness** | **Reuse (`pytest` or `xUnit`)** | Mature, deterministic, zero-cost, easy to run identically against any CLI implementation. |
| **LLM API Clients & Token Accounting** | **Reuse (Official SDKs or LiteLLM)** | Avoid hand-rolling HTTP/retry/token-counting logic; *Unverified:* exact token-cost parity across providers must be verified against provider billing dashboards during Pilot calibration. |
| **Sandbox Isolation** | **Reuse (OS-level: Windows AppContainer / Docker / restricted subprocess + temp dirs)** | Never trust prompt instructions for safety. *Unverified:* whether Charlie's Windows PC currently has Docker/WSL2 configured or prefers restricted Windows user/directory ACLs—must be confirmed before Phase 2. |
| **RL / Simulation Frameworks (Gymnasium, Unity ML-Agents, PyTorch)** | **Defer (Post-Pilot)** | Overkill for testing text/procedural meta-learning in Pilot; introduces massive dependency and training-time overhead. Revisit only if/when hybrid neural-network tracks are funded. |
| **External Academic / Lab Partnerships** | **Defer (Post-Pilot)** | Partnerships are far more productive once you have a clean, reproducible Pilot dataset and falsifiable protocol to share. |
| **Pilot-Required vs. Deferred** | **Pilot:** 4 core primitives, 2 task families, CLI contract, automated leakage/safety tests. | **Deferred:** Classroom, Playground/Exploration (§9), Mistake Museum UI, Research Dashboard UI, remote network transport, trainable neural nets. |

---

## 6. Research Protocol & Fair Development Comparison

### 6.1 Operational Definitions (Distinguishing the Five Phenomena)

| Phenomenon | Operational Definition | Primary Quantitative Metric |
|---|---|---|
| **Task Performance** | Ability to solve a given task instance correctly within budget. | Binary pass rate & normalized score on Task Family $T$ under fixed turn/token cap. |
| **Retention** | Ability to preserve gained performance across a **fresh session** (zero chat history, only persisted artifacts). | Score on fresh-session re-test of same task family $T$ (different seed) minus baseline. |
| **Transfer** | Ability to apply knowledge/skills from Family $T_1$ to a **structurally distinct, unseen Family $T_2$**. | Score and turns-to-mastery on held-out $T_2$ (never seen during training) vs. control. |
| **Meta-Learning (Learning to Learn)** | Measurable improvement in **acquisition efficiency** (learning *faster* or with *fewer mistakes*) on successive unfamiliar task families as a result of revising one's own learning strategy. | **Slope of adaptation efficiency:** reduction in probes/tokens needed to reach $\ge 80\%$ accuracy on unseen $T_2, T_3$ for a strategy-revising agent vs. static-prompt and single-loop baselines under equal total budget. |
| **Self-Directed Exploration (Post-Pilot)** | Behavioral selection patterns under task-free budgeted choice without extrinsic grading. | Choice-distribution entropy across sessions, cross-session stability index, and downstream transfer lift on subsequent unseen tasks (no claims of subjective curiosity/consciousness). |

### 6.2 Experiment A Controls, Baselines, and Disconfirmation

Replace Master Plan §6's 3 groups with **5 clean arms** (4 in Pilot, 1 optional) using identical underlying model, temperature (e.g., `0.2` for low variance), tool access, and **strictly equal total token budgets** (including reflection/lesson-writing tokens!):

* **Arm A0 (Stateless Control):** Fresh session per task, minimal task instructions, no memory.
* **Arm A1 (Static Meta-Prompt Control — CRITICAL ADDITION):** Fresh session per task, given a well-crafted, human-written static "how to investigate unfamiliar systems" prompt **matched in token length** to Arm C/D's strategy doc. *Purpose:* Distinguishes genuine learned improvement from simply having more/better prompt instructions.
* **Arm B (Single-Loop Task Memory):** Persists task-specific notes/lessons from $T_1$ into fresh sessions. *Tests retention & cheat-sheet overfitting.*
* **Arm C (Inherited Meta-Learning):** Starts with meta-learning strategy distilled from an earlier generation (tests *cultural transmission / teaching*).
* **Arm D (Autonomous Double-Loop Meta-Learner):** Starts identical to A0; after each training episode on $T_1$, reflects on *its own investigation method*, proposes a revision to its strategy doc, and promotes it only if it beats the prior version in a sandboxed A/B ablation on validation seeds.

**Mandatory Controls:**
* **Repeated Trials:** Minimum $N = 10$ distinct held-out seeds per task family per arm (with 3 repeated runs per seed if temperature $> 0$, or $N = 20$ distinct seeds at temperature $= 0$ for lower variance per dollar).
* **Cross-Model Generalization Check (Teaching Exam):** Take the winning strategy artifact from Model X and test it on a fresh Model Y (e.g., Gemini ↔ Claude ↔ ChatGPT) to verify it is transferable knowledge rather than model-specific prompt overfitting.
* **How to Disprove the Hypothesis:** If Arm D (and C) fail to beat **Arm A1 (Static Meta-Prompt Control)** on unseen transfer family $T_2$ under equal total token budget, the hypothesis that agent meta-learning outperforms static prompt engineering is **disconfirmed** for this regime.

### 6.3 Fair Development Comparison (Experiment B) — Limits & Redesign

**What a single-developer, 3-team competition CANNOT isolate:**
1. **Human Order / Learning Effects:** Charlie is the sole human steward. By the time Team 2 and Team 3 build the same spec, Charlie already knows every requirement ambiguity and edge case.
2. **Tooling Ergonomics vs. Methodology:** Comparing Team A (e.g., a native IDE/CLI coding agent with direct shell/test execution) against Team C (Raptor's multi-agent file-replace backchannel) heavily confounds *tool friction* with *Living Process methodology*.
3. **Process-Invention Tax on Team B:** Asking Team B to invent a multi-AI workflow from scratch on the clock while Team C uses a pre-built Raptor/LP setup is asymmetric unless Team C's historical setup cost is transparently amortized/disclosed and Team B is given an unclocked design-alignment step.
4. **Statistical Generalizability ($N=1$):** One project cannot prove universal superiority of any methodology; it is a **high-rigor comparative case study**, not a definitive proof.

**Achievable, Fairer Two-Stage Design:**
* **Stage 1 (Pilot — Prove Experiment A First):** Build **one** minimal reference implementation of the 4-primitive Pilot school (using whichever single workflow is fastest) and run Experiment A Pilot. Do not pay 3× build cost until the research instrument works.
* **Stage 2 (Scoped Experiment B — Build + Counterbalanced Maintenance Study):**
  * Freeze the v1.0 Black-Box CLI Spec and Independent Acceptance Test Suite *before* any team begins.
  * **Standardize Model & Tool Access:** All three teams use the same underlying model tier and equal API budget caps. Log every tool failure, backchannel retry, and manual copy-paste as part of that team's overhead.
  * **Isolate What LP Actually Claims to Win On (Phase 6 Maintenance):** Instead of 1 maintenance ticket, create **3 isomorphic maintenance/defect/cold-start tickets** (e.g., add a new task-family adapter, fix an injected telemetry edge-case bug, enforce a new budget rule) and **randomize/counterbalance** the order in which Charlie works with Teams A, B, and C across tickets, using a **fresh session / cold-start agent** for every ticket.
  * **Comparable Accounting Ledger (Required for All Teams):** Record wall-clock hours, **Charlie active minutes** (broken down into spec clarification, review, manual plumbing/copy-paste, and recovery), total API tokens & USD (including failed runs and reviews), acceptance pass rate on first submission, regression count, and cold-start recovery time.

---

## 7. Proposed Development Workflow, Evidence Artifacts, Gates & Responsibilities

### 7.1 Stage Sequence & Decision Gates

| Stage | Objective | Key Artifacts | Owner | Exit Gate (Human Approval by Charlie) |
|---|---|---|---|---|
| **G0: Design Freeze** | Resolve R01 findings; produce Master Plan v0.2 + preregistered Pilot Protocol + Raptor Capability Audit. | `Master_Plan_v0.2.md`, `Pilot_Protocol_v1.md`, `Raptor_Capability_Audit.md` | Design Lead (ChatGPT) + Band Reviews | Charlie approves v0.2, budget cap, and preregistered pass/fail thresholds. |
| **G1: Spec & Oracle Freeze** | Freeze Black-Box CLI Contract, JSON schemas, and Independent Acceptance/Safety Test Suite + private held-out seeds. | `CLI_Contract_v1.md`, `acceptance_tests/`, `private_seeds/` (isolated) | Independent Spec/Test Owner (separate from builders) | Acceptance tests run cleanly against a dummy mock; private seeds locked outside builder dirs. |
| **G2: Minimal Pilot Build & Safety Verification** | Build 1 minimal reference implementation of the 4 primitives; pass all functional, persistence, recovery, and adversarial safety tests. | Reference repo, `Safety_RedTeam_Report.md`, `Acceptance_Receipt.json` | Single Pilot Builder | 100% pass on functional + safety/isolation tests + budget kill-switch verification. |
| **G3: Experiment A Pilot Execution** | Run controlled Pilot trials (A0, A1, B, D) on $T_1$ (Train) and $T_2$ (Held-Out Transfer); run leakage audit. | `telemetry.jsonl`, `Pilot_Analysis_Report.md`, `Leakage_Audit.json` | Experiment Runner + Band Independent Analysis | Evidence evaluated against preregistered criteria → Go / Rework / Stop decision. |
| **G4: Experiment B (Scoped Dev & Maintenance Comparison)** | Only if G3 justifies continuation: run Teams A, B, C against frozen spec + 3 counterbalanced cold-start maintenance tickets. | Per-team repos, `Accounting_Ledger.csv`, `Maintenance_Results.md` | Teams A, B, C independently; Charlie logs interventions | Independent Band review of outcomes & confounds; publish honest findings. |

### 7.2 Testing Raptor/LP Rather Than Demonstrating It (Verification Checklist)

Before Team C enters Stage G4, the following Raptor/LP capabilities **must be verified with executable evidence** (none are assumed here):
1. **Automated Telemetry & Cost Capture:** Can Raptor automatically export exact prompt/completion token counts and estimated USD per job/turn without manual estimation? *(Status: Unverified)*
2. **Deterministic Workspace Reset / Fresh-Session Isolation:** Can a fresh Raptor agent session be guaranteed to load *only* explicitly authorized project artifacts with zero hidden memory carryover? *(Status: Unverified)*
3. **Backchannel Reliability & Overhead Accounting:** Are backchannel replace/append failures, retries, and manual Charlie interventions logged automatically with timestamps? *(Status: Unverified)*
4. **Automated Test Execution Loop:** Can Team C agents run local unit/acceptance tests directly, or must Charlie manually execute tests and paste outputs back? (If manual, Charlie's minutes must be counted honestly.) *(Status: Unverified)*
5. **Reproducible Replay:** Given a past run receipt and SHA-256 hashes, can a fresh session reconstruct the exact input state? *(Status: Unverified)*

### 7.3 Safety & Integrity Controls (Non-Negotiable)

* **Filesystem & Process Isolation:** Student runners execute in a restricted working directory with read-only access to task prompts and write-only access to `Proposed/` and `scratch/`. Evaluator scripts and `private_seeds/` live outside the student's accessible path and are enforced by OS permissions (not prompt rules).
* **Hard Budget Circuit-Breakers:** Token, turn, wall-clock, and USD limits are enforced in the runner code *before* every API call. Exceeding a cap immediately terminates the episode with status `BUDGET_EXCEEDED`.
* **Controlled Lesson Promotion:** Students cannot write to `Active/` lessons. A candidate lesson in `Proposed/` must pass (1) an automated schema/leakage check, (2) a sandboxed A/B ablation on validation seeds, and (3) an explicit human approval hash before promotion. Every promotion is Git/hash-versioned for instant one-command rollback.
* **Key Failure Modes & Testable Mitigations:**
  * *Benchmark Gaming / Leakage:* Mitigated by procedural seed generation + OS-isolated exam dir + automated substring/hash leakage scan.
  * *Sounding Wise Without Behavior Change:* Mitigated by grading *only* deterministic task/transfer outcomes, never LLM-judged essay quality of reflections.
  * *Contaminated / Overfitted Lessons:* Mitigated by mandatory A/B ablation (with vs. without lesson) and automatic retirement if a lesson degrades validation score.
  * *Mistaken Attribution:* Mitigated by Arm A1 (token-matched static meta-prompt control) and explicit confound logging.

---

## 8. Minimal Pilot & Concrete Success / Failure / Inconclusive Criteria

### 8.1 Smallest Feasible Pilot Scope

* **1 reference implementation** (CLI + JSON, 4 core primitives, zero GUI).
* **2 procedurally generated task families:** $T_1$ (Mystery Rule-Machine — 5 training seeds + 5 validation seeds) and $T_2$ (Hidden-Constraint Crafting Puzzle — 15 held-out transfer seeds).
* **4 arms:** `A0` (Stateless), `A1` (Token-Matched Static Meta-Prompt), `B` (Single-Loop Task Notes), `D` (Double-Loop Strategy-Revising Meta-Learner), all pinned to one mid-tier model at temperature `0.2`, hard cap of 12 turns and $0.25 per episode.
* **1 cross-model transfer sanity check:** Take Arm D's final promoted strategy (if any) and run 10 held-out $T_2$ seeds on a second model provider.

### 8.2 Preregistered Decision Criteria (Evaluated on Held-Out $T_2$ Under Equal Total Budget)

| Outcome | Concrete Quantitative Criterion | Action |
|---|---|---|
| **SUCCESS (Evidence of Meta-Learning)** | Arm D beats **both** `A0` and `A1` (Static Meta-Prompt) on held-out $T_2$ by **$\ge 15$ percentage points** in pass rate **OR** achieves equivalent pass rate ($\pm 5$ pp) using **$\ge 25\%$ fewer probes/turns**, with $p < 0.05$ (paired McNemar/Wilcoxon test across the 15 held-out seeds), zero leakage audit violations, and zero safety boundary violations. | Proceed to v1.0 spec freeze and optional Experiment B comparison. |
| **FAILURE (Hypothesis Disconfirmed for This Regime)** | Arm D performs **worse than or statistically indistinguishable from `A1`** (difference $< 5$ pp in pass rate and $< 10\%$ in probe efficiency) **with narrow variance** (95% CI excludes the $\ge 15$ pp / $\ge 25\%$ target), OR Arm D's promoted strategy degrades performance on ablation/cross-model transfer. | Publish negative finding honestly; analyze *why* (e.g., frozen weights, insufficient signal, strategy over-abstraction) before investing in further infrastructure. |
| **INCONCLUSIVE (Underpowered / Noisy / Floor-Ceiling Effect)** | Either: (a) **Ceiling/Floor effect** — `A0` already scores $> 85\%$ or all arms score $< 15\%$ on $T_2$ (tasks too easy/hard); (b) **Wide variance** — 95% CI spans both $0$ and the success threshold; or (c) **Instrumentation fault** — $> 10\%$ episodes aborted due to runner/API errors rather than agent failure. | **Do NOT claim success or failure.** Calibrate task difficulty, fix instrumentation, increase $N$ (e.g., to 30 seeds), and re-run Pilot. |

---

## 9. Cost, Time & Resource Estimates (Ranges & Assumptions)

*All figures below are planning estimates based on assumptions, not commitments. Exact provider API pricing at execution time is unverified and must be checked before G2.*

**Key Assumptions:** Mid-tier frontier models (~$1–$5/M input tokens, ~$5–$15/M output tokens); average 6,000 input + 1,500 output tokens per episode (~$0.02–$0.06/episode); Charlie working part-time (~5–8 hours/week).

| Phase | Elapsed Calendar Time | Charlie Effort (Hours) | Estimated LLM Usage | Estimated API Cost (USD) |
|---|---|---|---|---|
| **G0–G1: Design v0.2, Spec & Test Freeze** | 3–5 days | 4–6 hrs | Light (planning & review) | $2 – $8 |
| **G2: Minimal Pilot Build & Safety Tests** | 4–7 days | 4–8 hrs | ~1–3M tokens (coding + reviews) | $5 – $20 |
| **G3: Experiment A Pilot (4 arms × ~25 episodes + ablations + cross-model check ≈ 150–250 episodes)** | 2–4 days | 3–5 hrs (monitoring & analysis) | ~1.5–4M tokens | $10 – $35 |
| **Subtotal — Minimal Pilot (G0–G3)** | **1.5 – 2.5 weeks** | **11 – 19 hrs** | **~2.5–7M tokens** | **$17 – $63** |
| **G4: Full 3-Team Experiment B + Maintenance Study (Post-Pilot)** | 3–5 weeks | 20–35 hrs (major human bottleneck) | ~15–40M tokens (3 builds + 9 maintenance runs + reviews) | $75 – $250 |

**Primary Bottleneck Warning:** API cost for the Pilot is modest (~$20–$65), which fits well within a disciplined personal research budget. The true scarce resource is **Charlie's time and attention**, especially if Experiment B runs three teams in parallel. Running the Minimal Pilot first protects Charlie's time from a 3× build commitment before the core learning signal is proven.

---

## 10. Open Decisions, Disagreements & Questions for Charlie / Design Lead

1. **Decoupling Decision (Disagreement with v0.1):** Draft 0.1 couples Experiment A and Experiment B by having 3 teams build the full school before Phase 5 runs the first school term. **Question for Charlie:** Are you willing to decouple them—proving Experiment A on a single minimal CLI harness first—and only launching the 3-team Experiment B comparison if the Pilot succeeds?
2. **Defining "Team A" and "Team B" Fairly:** What exact tools are Team A (Conventional AI) and Team B (Independent Multi-AI) allowed to use? If Team A uses a high-autonomy CLI coding agent with direct terminal execution while Team C uses Raptor's current backchannel workflow, are we okay accepting that the comparison tests *Raptor + LP as a bundled system* (including its current tooling friction) rather than pure LP philosophy?
3. **Sandbox Mechanism on Windows:** What OS-level isolation is acceptable and already available on Charlie's Windows machine (Docker/WSL2 container vs. restricted local Windows directory/subprocess wrapper)?
4. **Raptor Telemetry Readiness:** Does Raptor currently capture exact per-turn token counts, USD cost, and backchannel failure/retry counts automatically, or will Team C need a small instrumentation patch before Experiment B can be fairly accounted?
5. **Model Selection for Pilot:** Which single baseline model (and which second model for the cross-model teaching check) should be pinned for the Pilot, and what hard USD stop-loss cap does Charlie want set for G0–G3?

---

## 11. Final Recommendation

**Verdict: `REWORK REQUIRED` — Do NOT authorize implementation or queue work from Draft 0.1.**

Before design approval (Master Plan v0.2), require the following five concrete changes:
1. **Decouple the Pilot:** Separate a 1-implementation, 4-primitive **Experiment A Minimal Pilot** (G0–G3) from the 3-team **Experiment B** comparison (G4), deferring the other 6 conceptual rooms and the Exploration track (§9) to Post-Pilot.
2. **Add Preregistered Research Math:** Define the 5 operational metrics, add the token-matched **Static Meta-Prompt Control (Arm A1)** and **Autonomous Meta-Learner (Arm D)**, specify procedural held-out task families, and lock explicit **Success / Failure / Inconclusive** criteria before any run.
3. **Redesign Experiment B for Honest Attribution:** Acknowledge $N=1$ and single-human confounds explicitly, freeze a black-box CLI contract + independent acceptance suite before builds begin, and use counterbalanced cold-start maintenance tickets for Phase 6.
4. **Specify Enforceable Safety & Promotion Gates:** Replace safety principles with testable OS isolation, hard runner-level budget kill-switches, automated leakage audits, and the 5-state human-gated lesson promotion lifecycle.
5. **Complete the Raptor Capability Audit & Budget Envelope:** Verify Raptor's actual telemetry/reset/test capabilities before assigning Team C, and set explicit USD and Charlie-hour caps with a G3 stop-loss gate.
