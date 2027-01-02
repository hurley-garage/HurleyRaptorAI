# The Wondertank — M6: Happy's First Class (R01) — Independent Design Review (Gemini)

2027-01-01 Eastern | Reviewer: Gemini | Role: Independent scientific, security, acceptance, and evidence reviewer | Scope: Design review of `AgentSchool_M6_Happy_First_Class_Proposal_20270101.md` (R01) only. No implementation, code changes, hidden task creation, spending, or authorization.

## Verdict (Design Only)

**ACCEPT WITH REQUIRED CHANGES**

**Offline Build Readiness:** **NOT READY FOR OFFLINE BUILD**

R01 is scientifically honest in its framing, appropriately conservative in its claims, and well-structured in its four-step gating sequence (Design Review -> Offline Build -> Pre-Live Verification Gate -> Single Bounded Run). However, **five blocking design gaps** (plus three high/medium pre-build clarifications) must be resolved in R02 before an offline build assignment can be issued cleanly without either breaking M0–M5 preservation rules, creating an uninformative ceiling-effect experiment, or triggering scope explosion / paper compliance on deferred M4/G1 gates.

---

## Controlling Records Reviewed

* `AgentSchool_M6_Happy_First_Class_Proposal_20270101.md` (R01 draft under review)
* `AgentSchool_M5_Closure_20270101.md` (M5 closure, deferred boundaries, process lesson)
* `AgentSchool_G1_Pilot_Protocol_and_Contract_Draft_20270101.md` (G1 freeze candidate, T01–T12 acceptance matrix, role split, resource guards)
* `AgentSchool_A2_M4_Closure_20270101.md` (M4 live local controls and open deferred gates)
* M5 codebase baseline (`runner.py`, `classroom.py`, `classroom_view.py`, `mock_student.py`, `classroom_fixture.json`, `test_classroom.py`, `run_local.cmd`, `README.md`)

*(Claude's independent M6 review was not read or accessed.)*

---

## Summary of Findings

| ID | Severity | Gate Impact | Area | Core Issue |
| --- | --- | --- | --- | --- |
| **F1** | **Blocker** | Pre-Build (Step B) | Architecture & M0–M5 Preservation | M5 `runner.py` / `classroom.py` hardcode mock-only, single-pass, no-hold/no-billing execution and cannot host real Happy without a versioned additive M6 layer and two-phase human approval split. |
| **F2** | **Blocker** | Pre-Build (Step B) | Scientific Validity & Custody | Existing M5 linear task ($ax+b$) risks an immediate ceiling effect for a real LLM, while deferring a new task grammar blocks deterministic offline build/tests or risks exposing private tasks to the builder. |
| **F3** | **Blocker** | Pre-Build (Step B) | Leakage & Lesson Authorship | Teacher mode (scripted vs. live LLM), exact authoring transcript boundary, and pass/fail lesson rejection rules (no silent human rewriting) are unspecified. |
| **F4** | **Blocker** | Pre-Live (Step C) | Identity & Session Isolation | "Real Happy" stateless API constraints, immutable hashed baseline persona, tool disabling, and model-drift handling need concrete enforceable rules. |
| **F5** | **Blocker** | Pre-Build (Step B) & Pre-Live (Step C) | Deferred M4/M5/G1 Gates | Bundling full power-loss durability, cryptographic operator auth, and external anchoring into "smallest M6" risks either scope explosion or paper compliance; must split hard M6 gates from explicitly acknowledged single-operator deferrals. |
| **F6** | **High** | Pre-Build (Step B) & Pre-Live (Step C) | Budgets & Cost Enforcement | $2.00 ceiling cannot be enforced without mandatory per-request `max_output_tokens`/reasoning caps, `max_retries = 0`, worst-case pre-dispatch reservation math, and per-phase cap allocation. |
| **F7** | **Medium** | Pre-Build (Step B) | Confidentiality & Order Control | M5 `classroom.html` / `results.json` expose raw task inputs/outputs/answers; must separate local custodian view from sanitized Drive export (or declare tasks one-time disposable) and precommit episode order. |
| **F8** | **Medium** | Pre-Build (Step B) | Role Separation vs. G1 | M6 uses Claude as builder and Gemini as reviewer (inverted from G1 Draft Section 2); must explicitly assign private task authoring to Charlie/isolated custodian so builder never sees private tasks. |
| **F9** | **Low** | Optional Enhancement | Human Effort & Hygiene | Keep operator workflow to two one-command phase scripts with clear stop prompts and single-ID Drive delivery verification. |

---

## Detailed Findings & Concrete Smallest Corrections

### F1 — Blocker (Pre-Build): M5 `runner.py` / `classroom.py` Cannot Run Real Happy In-Place Without Violating M0–M5 Preservation

* **Problem:** R01 directs M6 to "Use the existing AgentSchool-PilotA Classroom 001 infrastructure" while preserving all 115 prior tests and artifacts, yet Section 4 requires live provider calls, real vs. mock labels, `AUTHOR` execution, hold/stop/in-flight ambiguity tracking, real budget reservations, and a human stop between lesson proposal and evaluation. In the actual M5 codebase:
  * `classroom.py` calls `runner.py` (`A2-M0`/`A2-M2`), **not** `live.py` (`A2-M4`).
  * `runner.py` strictly enforces `provider == "mock"`, `model_id.startswith("mock-")`, `billing == "NONE_MOCK_ONLY"`, fixed simulated per-call usage, a fixed `for _ in script:` loop (recording turn-limit expiry as `UNSOLVED / LEARNER_SCRIPT_ENDED`), no wall-clock/timeout enforcement, no hold/stop/recover, and explicitly forbids `AUTHOR_K` / `AUTHOR_M` arms in `A2-M2`.
  * `classroom.py` runs all 6 sessions in one uninterrupted `hold_class()` call (pre-wiring the approval reference before the lesson hash exists) and hardcodes `"student": "PROGRAMMED_MOCK"` and `"Happy has not attended yet."`.
* **Required Correction (Smallest Solution):**
  1. Freeze `runner.py`, `control.py`, `live.py`, `classroom.py`, `classroom_view.py`, `mock_student.py`, and all 115 existing tests **unchanged**.
  2. Define an **additive, explicitly versioned M6 protocol (e.g., `A2-M6`)** in new files (e.g., `classroom_m6.py`, `happy_adapter.py`, `classroom_m6_view.py`, `test_classroom_m6.py`) that reuses M4's single-writer lock and `CALL_STARTED`/`CALL_FINISHED`/`AMBIGUOUS` durability pattern alongside M5's evidence-derived rendering.
  3. Split M6 execution into **two operator-gated CLI phases**:
     * **Phase 1 (`prepare` / `train-and-author`):** Runs Training (`T0`), Teacher demo (`TEACH`), and Happy lesson authoring (`AUTHOR`), freezes the proposed lesson bytes + SHA-256, and **exits cleanly**.
     * **Phase 2 (`evaluate`):** Requires Charlie's explicit `--lesson-sha256 <exact_64_hex>` + approval record matching Phase 1's frozen artifact, runs fresh `L1`, `N1`, `L2`, `N2` in precommitted order, and writes results/reports.

### F2 — Blocker (Pre-Build): Task Family Ceiling Risk & Public-Grammar vs. Private-Custody Split

* **Problem:** R01 Section 2.1 suggests using the existing M5 task family ($f(x) = ax + b$) "if a non-public, uncontaminated variant is feasible; otherwise choose a small new opaque variant."
  * A capable frontier model will almost certainly solve $f(x) = ax + b$ on its very first attempt from pretraining alone (probe 0, probe 1, extrapolate), creating a **100% ceiling effect** across `T0`, `N1`, and `N2` where lesson extraction and reuse cannot be meaningfully observed.
  * Conversely, leaving the task family undecided until after Step B either blocks Claude from writing deterministic evaluator/parser tests during offline build or forces private task details to be shared with the builder (violating G1 Section 2).
* **Required Correction (Smallest Solution):**
  1. Before Step B, freeze a **public task-interface specification** that keeps the exact bounded `probe`/`answer` JSON envelope from M5/G1 but supports a small, opaque, deterministic rule family where a real LLM does *not* trivially guess the hidden convention without exploration or strategy (e.g., a bounded opaque state/rule machine or parameterized hidden-operator puzzle with a small public mock fixture for Step B tests).
  2. Keep the **public grammar and synthetic public test fixture** in the repo for Step B, while the **actual private M6 task parameters/instances** are created and sealed exclusively by the custodian at Step C with zero exposure to Claude or shared Drive.

### F3 — Blocker (Pre-Build): Unspecified Teacher Mode, Authoring Transcript Bounds, and Lesson Rejection Rules

* **Problem:** R01 Section 2.3 leaves three critical mechanics open:
  1. Whether the Teacher demonstration is a **deterministic scripted walkthrough** (zero API cost, zero variance, zero leakage risk) or a **live LLM call** (extra spend, non-determinism, potential leakage).
  2. Exact bounds on what enters Happy's `AUTHOR` session (training transcript + teacher demo only; no unseen task, no evaluator internals).
  3. What happens if Charlie's review finds answer leakage, permission overrides, or task-specific memorization in Happy's proposed lesson. Silently editing Happy's lesson would invalidate any claim that Happy authored a reusable lesson.
* **Required Correction (Smallest Solution):**
  1. Specify a **deterministic custodian-authored Teacher demonstration** (scripted worked example + concise strategy on the training instance only) so M6 avoids unnecessary live teacher spend and variance.
  2. Log the exact frozen SHA-256 of the training transcript and teacher demonstration supplied to the `AUTHOR` session.
  3. Define a strict **automated + human lesson gate**: automated checks reject exact training/unseen answers, query inputs, control characters, or >4,096 bytes; Charlie reviews for overrides/memorization and either **authorizes the exact unmodified hash** or **rejects and halts (`LESSON_REJECTED`)**. No silent human edits (any human-edited lesson must be explicitly relabeled as human-authored `K`, not self-authored).

### F4 — Blocker (Pre-Live): "Real Happy" Identity, Stateless API Boundary, Persona Freezing, and Model Drift

* **Problem:** R01 Section 4 correctly asks to identify real Happy and preserve baseline persona without contamination, and Section 3 notes "a new label is not freshness." However, without concrete technical constraints, a chat-thread or tool-enabled assistant session would silently leak memory, prior turns, or tool capabilities across arms.
* **Required Correction (Smallest Solution):**
  1. Mandate a **stateless, tool-disabled direct API endpoint** for all M6 calls (`T0`, `AUTHOR`, `L1`, `N1`, `L2`, `N2`): no persistent thread/conversation ID, no `previous_response_id`, no provider memory feature, no built-in tools (web, code, file search), and `store: false` where supported.
  2. Freeze Happy's legitimate baseline persona as an **immutable UTF-8 system-prompt file (`persona_sha256`)** injected identically into every evaluation arm (`L1`, `N1`, `L2`, `N2`), verified by logging the exact outbound request JSON in local custodian-only logs and asserting byte-level parity between `L` and `N` requests except for `episode_id` and turn-1 `assigned_lesson`.
  3. Record the provider-returned `model` / fingerprint on every call; if the returned model identifier changes mid-class, flag `MODEL_DRIFT` in the receipt and block silent aggregation.

### F5 — Blocker (Pre-Build & Pre-Live): Resolve Scope Tension on M4/M5/G1 Deferred Gates (No Scope Explosion, No Paper Compliance)

* **Problem:** R01 Section 4 requires demonstrating operator authentication, exact hash-bound approval, no promotion, trusted external anchor/rollback, interrupted/power-loss recovery, and actual OS/tool/provider isolation with planted markers—all before M6 live calls. Attempting full enterprise cryptographic IAM, hardware power-loss certification, and OS containerization in one "smallest M6" slice will either stall M6 or produce weak local simulations that violate "do not silently waive."
* **Required Correction (Smallest Solution):** Explicitly classify each deferred gate in R02 into **Hard M6 Pre-Live Requirements** vs. **Explicitly Deferred Single-Operator Limitations** (acknowledged in writing by Charlie at Step C):
  * **Hard M6 Pre-Live Requirements (must be genuinely implemented & negatively tested in Step B/C):**
    1. *No-privilege JSON-only boundary (T02/T05):* Happy receives zero OS/shell/file/tool access—only observation JSON over HTTPS to one pinned endpoint. Planted-marker negative tests verify the adapter, prompt builder, and sanitized exporter never include hidden task files, custodian paths, other-arm logs, or API keys.
    2. *Exact hash-bound approval (T04):* Phase 2 refuses to run unless `--lesson-sha256` matches the frozen Phase 1 artifact and an explicit operator approval record (written by Charlie after inspecting Phase 1) binds that exact hash. `promote` remains hard-denied (exit 3).
    3. *In-flight ambiguity & no-auto-retry (T07):* Reuse M4's `CALL_STARTED` -> hard-timeout HTTP call -> `CALL_FINISHED` flow; timeout/crash marks `AMBIGUOUS` (`unreconciled_calls = 1`), permanently reserves worst-case cost, and never auto-retries.
    4. *Lightweight real external anchor:* Record Phase 1 and Phase 2 root evidence SHA-256 digests in an append-only external record outside the local run folder (e.g., Charlie's Drive closure log / timestamped external receipt) to establish post-phase anti-rollback.
    5. *Hard pre-dispatch budget reservation & reconciliation (T03/T09):* See F6.
  * **Explicitly Deferred Beyond M6 (do not fake in M6; document as single-operator scope limits):**
    * Hardware/OS power-loss crash certification (beyond `fsync` + exclusive atomic writes).
    * Multi-user cryptographic operator authentication / PKI (M6 operates under single-steward local PC custody by Charlie).
    * Formal G1 calibration (T10, 36 episodes) and full A3 comparative protocol.

### F6 — High (Pre-Build & Pre-Live): Concrete Budget Reservation Math, `max_output_tokens`, and Retry Policy

* **Problem:** R01 proposes a $2.00 total provisional ceiling with up to 12 actions / 16 calls per evaluation episode across 4 evaluations + training + teacher + authoring. Without hard per-call token bounds in the API request body, a single verbose or high-reasoning call can exceed $0.25 or $2.00 before the response returns. Additionally, automatic HTTP/SDK retries on timeout can cause silent double-billing.
* **Required Correction (Smallest Solution):**
  1. Require `max_retries = 0` in the HTTP/API client; any retry must be an explicit, logged, pre-reserved runner call.
  2. Mandate explicit `max_output_tokens` (and reasoning-effort/budget cap if supported) in every outbound API request.
  3. Compute worst-case pre-dispatch reservation per call from a pinned tariff manifest:
     `reserve_usd = (upper_input_tokens * max_input_rate) + (max_output_tokens * max_output_rate)` (conservatively accounting for reasoning output and cache-write rates). Refuse dispatch before the network call if `spent + reserved + reserve_usd > cap`.
  4. Fail closed on missing/unparseable provider usage (`USAGE_UNKNOWN -> STOP/RECONCILE`), and set realistic M6 per-phase call caps (e.g., 6–8 actions / 8–10 calls per episode, or exact tariff-verified numbers) so the worst-case sum across all phases is provably $\le$ the approved ceiling.

### F7 — Medium (Pre-Build): Private Task Confidentiality in Classroom HTML & Execution-Order Confounding

* **Problem:** M5's `classroom_view.py` embeds the exact puzzle query, probe range, all probe inputs/outputs, and answers directly into `classroom.html` and `results.json`. Uploading M6's full `classroom.html` to shared Drive would expose private tasks (violating R01 Section 3 and G1 T11). Additionally, running `L1` and `N1` back-to-back on the same puzzle can introduce provider-side prompt-caching latency/cost asymmetry.
* **Required Correction (Smallest Solution):**
  1. Either **(a)** keep raw `classroom.html`, `results.json`, and `events.jsonl` strictly in local custodian storage and emit a **sanitized shareable report/export** (scores, turn/wrong-answer counts, usage, cost, hashes, stop reasons; no raw observations/answers/lesson text) for shared Drive and independent review, **or (b)** explicitly declare the M6 task pair **one-time disposable (permanently retired after M6, never reused in G1/A3)**.
  2. Precommit a balanced/interleaved execution order (e.g., `N1, L2, L1, N2` or seeded shuffle recorded in the Step C manifest) before starting Phase 2.

### F8 — Medium (Pre-Build): Reconcile M6 Role Split Against G1 Draft Section 2

* **Problem:** G1 Draft Section 2 assigns Gemini as neutral harness builder and Claude as private task author. M6 R01 assigns Claude as builder and Gemini as independent reviewer (matching M0–M5), but does not explicitly name who authors the private M6 tasks.
* **Required Correction (Smallest Solution):** State explicitly in R02 that M6's role split is M6-specific (does not silently amend G1) and assign **private M6 task authoring exclusively to Charlie (custodian)** or a separate isolated session with zero overlap with Claude (builder) or Gemini (independent reviewer).

### F9 — Low (Optional Enhancement): Operator Ergonomics & Delivery Hygiene

* **Observation:** Consistent with the M5 closure process lesson, keep Charlie's local effort minimal: two clear local launchers (`run_m6_phase1.cmd` and `run_m6_phase2.cmd` with explicit stop/approval prompts), no manual file couriering between chats, and exact file-ID / SHA-256 verification on Drive artifacts.

---

## Gate Status

* **Design Review Verdict:** **ACCEPT WITH REQUIRED CHANGES** (resolve F1–F8 in R02 before offline build authorization).
* **Offline Build:** **NOT READY / NOT AUTHORIZED.**
* **Live Happy Execution / Spending / G1 Freeze / Promotion:** **NOT AUTHORIZED.**
