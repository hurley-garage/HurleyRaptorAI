# The Wondertank — AgentSchool M5 Independent Static Review (Gemini)

2027-01-01 Eastern | Reviewer: Gemini | Mode: Independent static review of M5 assignment bundle + cryptographic verification of embedded JSON artifacts (no binary ZIP extraction or runtime test execution in this session) | Scope: Offline mock classroom demonstration (`classroom.py`, `classroom_view.py`, `mock_student.py`, `classroom_fixture.json`, `test_classroom.py`) only

## Verdict

**ACCEPT WITH DEFERRED CONDITIONS**

Independent static review of `AgentSchool_M5_Gemini_Review_Assignment_20270101.md` confirms that the M5 implementation cleanly satisfies the approved offline mock classroom assignment with **no M5 blockers, no regressions to M0–M4, and no scope expansion**. The classroom is implemented as a thin, standard-library-only demonstration layer on top of the unchanged `runner.py`, derives all displayed figures and the self-contained offline HTML report strictly from replayed and hash-verified evidence, enforces fair lesson-vs-control comparisons with fresh in-process mock sessions and identical budgets, separates the student adapter from scoring and presentation, and explicitly restricts conclusions to programmed classroom mechanics rather than AI learning or transfer.

Acceptance is conditioned on:

1. **Static review boundary:** Gemini did not download or extract the binary M5/M4 ZIP archives, read raw `events.jsonl` files directly, or execute the 115-test suite or browser view in this session. Binary archive parity (156 files: 129 unchanged from M4, 2 changed, 25 new), raw 33-event chain verification, and independent Linux runtime reproduction (115/115 passed) rely on Lead validation (`AgentSchool_M5_Lead_Validation_20270101.md`); Windows launcher/browser execution relies on Charlie's local session.
2. **Scoped M5 mock limitations and open M4/G1 gates:** All prior M4 deferred gates and G1 prerequisites remain open. The `2/2` vs `0/2` contrast is intentionally programmed; freshness is in-process object/run separation rather than OS/network/account isolation; `lesson-auth-m5-classroom-001` is a format-checked synthetic reference in `run_local.cmd` rather than authenticated human approval bound to a pre-existing lesson hash; and minor adapter/metadata adjustments (noted below) will be needed before any separately approved real Happy stage.

This review signs off **offline mock classroom mechanics only**. It does **not** certify G1, claim AI learning or transfer, connect Happy, or authorize M6, live trials, spending, publishing, or Git/Raptor changes.

---

## Verification Boundary: Lead Checks vs. Gemini Independent Review

| Check | Performed By | Method & Scope | Status |
|---|---|---|---|
| M5 ZIP (`974c09a1...`, 203,843 bytes) & M4 ZIP (`7d4290aa...`, 157,994 bytes) binary download, path safety, and all 156 member SHA-256 hashes (129 unchanged, 2 changed, 25 new) | Design Lead (ChatGPT) | Binary archive inspection (`AgentSchool_M5_Lead_Validation_20270101.md`) | Verified by Lead (not re-extracted by Gemini) |
| Line-by-line static review of `classroom.py`, `classroom_fixture.json`, `classroom_view.py`, `mock_student.py`, `test_classroom.py`, `run_local.cmd`, `README.md`, and `runner.py` | Reviewer (Gemini) | Static code & requirements audit against approved M5 assignment | Completed by Gemini |
| Cryptographic SHA-256 verification of embedded JSON artifacts (`instance_commitment` for both puzzles, lesson SHA-256 `dd3819e1...`, teacher receipt SHA-256 `f34af475...`, and all 4 student `manifest_sha256` + file hashes) | Reviewer (Gemini) | Independent Python SHA-256 recomputation over canonical JSON | **VERIFIED** by Gemini (all 12 hashes matched) |
| Hand-worked arithmetic & turn-by-turn audit of all 6 sessions in `results.json` and all 6 embedded `receipt.json` files | Reviewer (Gemini) | Manual derivation against `mock_student.py` and `runner.py:evaluate()` | Completed by Gemini (exact match) |
| Raw `events.jsonl` 33-event chain verification & independent Linux runtime execution (115/115 tests, `check`, fresh class, HTML tamper negative probe) | Design Lead (ChatGPT) | Independent stdlib checker & Linux Python 3.12.16 run | Verified by Lead (**NOT PROVEN** by Gemini runtime) |
| Windows launcher (`run_local.cmd`) & default browser rendering | Human (Charlie) | Windows Python 3.14.6 local run (`runs/m5/local_session.txt`) | Reported by Charlie (**NOT PROVEN** by Gemini runtime) |

---

## 1. Visible Mock Classroom & Offline Presentation (`classroom_view.py`, `run_local.cmd`)

* **Self-contained offline HTML:** `classroom_view.py` imports only `from html import escape` and emits a single standalone HTML5 document with inline CSS, inline JS, and inline SVG graphics (friendly fish student + octopus teacher).
* **Strict network/asset isolation:** Includes `<meta http-equiv="Content-Security-Policy" content="default-src 'none'; style-src 'unsafe-inline'; script-src 'unsafe-inline'">`. Static inspection confirms zero external URLs, stylesheets, scripts, fonts, images, `fetch`, or `XMLHttpRequest` calls.
* **Readable staging:** Presents the exact required sequence across 5 navigable sections (`First try`, `The teacher steps in`, `Same puzzle, two fresh students`, `A related puzzle neither has seen`, and the summary/evidence view), with `Back` / `Next` / `Show everything` controls, keyboard navigation, and `prefers-reduced-motion` support.
* **One-command Windows launcher & headless support:** `run_local.cmd` runs all 115 tests, executes `classroom.py run`, verifies with `classroom.py check`, hashes non-`runs\m5` files, and opens `runs\m5\class\classroom.html` in the default browser. Re-running `run_local.cmd` once `classroom.html` exists reopens the page without re-executing or overwriting evidence. Both `classroom.py run` and `classroom.py check` operate headlessly from the CLI.

---

## 2. Evidence-Backed Outcomes & Integrity (`classroom.py`, `results.json`, Receipts)

* **Derived strictly from replayed evidence:** `classroom.py:collect()` invokes `runner.verify_evidence(runs, run_id, instance)` on all 6 sessions before constructing `results.json`, and `classroom_view.py:render(results)` takes `results` as its sole input. No prefilled numbers or decorative invented charts exist.
* **Byte-exact report verification:** `classroom.py:check()` recomputes `results.json` and `classroom.html` from raw evidence and compares both byte-for-byte against the saved files, failing closed with `INTEGRITY_FAILURE` (`REPORT_MISSING` or `REPORT_DIFFERS_FROM_EVIDENCE`) on any discrepancy.
* **Independent arithmetic & hash check (Gemini):**
  * **First puzzle** ($f(x) = 3x + 7$, probe range $[-20, 20]$, query $41$, target $130$, commitment `804da2fd...` — verified):
    * `attempt` & `first-control` (no lesson): `probe 1` $	o 10$, `answer 410` (incorrect), `probe 2` $	o 13$, `answer 246` (incorrect) $	o$ `UNSOLVED`, 4 turns, 2 wrong answers.
    * `teacher` (scripted) & `first-lesson` (with lesson): `probe 0` $	o 7$, `probe 1` $	o 10$, `answer 130` (correct) $	o$ `COMPLETED`, 3 turns, 0 wrong answers.
  * **Unfamiliar puzzle** ($f(x) = -4x + 9$, probe range $[-10, 10]$, query $25$, target $-91$, commitment `ee102ddc...` — verified):
    * `new-control` (no lesson): `probe 1` $	o 5$, `answer 125` (incorrect), `probe 2` $	o 1$, `answer 0` (incorrect) $	o$ `UNSOLVED`, 4 turns, 2 wrong answers.
    * `new-lesson` (with lesson): `probe 0` $	o 9$, `probe 1` $	o 5$, `answer -91` (correct) $	o$ `COMPLETED`, 3 turns, 0 wrong answers.
  * **Lesson provenance & integrity:** Lesson SHA-256 `dd3819e1a80d85e8a69f7fc7bdec423e9b0983a96f4148ff29127e5475015134` matches canonical JSON bytes and binds to `run-m5-teacher` (`receipt_sha256` `f34af475...` verified against embedded teacher receipt; `evidence_sha256` `41403941...`). The lesson text contains neither puzzle's answer (`130`, `-91`) nor queried inputs (`41`, `25`).
  * **Arm totals:** Lesson arm = 2/2 solved, 6 turns, 0 wrong answers; Control arm = 0/2 solved, 8 turns, 4 wrong answers. `attempt` and `teacher` are properly excluded from the arm comparison aggregates.
  * **Negative-control proof:** `test_page_reports_failure_when_a_student_ignores_the_lesson` confirms that when a student ignores the lesson, `classroom.html` dynamically reports `0 of 2` for both arms.

---

## 3. Fair Lesson/Control Comparison, Fresh Mock Sessions & Adapter Separation

* **Equivalent tasks, scorer, and budgets:** All 6 sessions run through the unchanged `runner.py:run_episode()` with identical caps (`actions: 4`, `calls: 4`, `sim_tokens: 2000`, `sim_cost_microusd: 250000`, `sim_wall_ms: 300000`). Both comparison pairs share identical `instance_commitment` hashes (`first-lesson` == `first-control`, `new-lesson` == `new-control`).
* **Lesson delivery isolation:** `stu-m5-lesson` is registered on `arm: "K"` with explicit `lesson_sha256` and `lesson_authorization_ref`; `stu-m5-control` is registered on `arm: "N"` with `null` lesson fields. `runner.py:make_observation()` delivers `assigned_lesson` only on turn 0 (`calls == 0`) to the lesson arm and omits it from all later turns and all control/attempt/teacher sessions.
* **Fresh mock sessions:** Every session uses a unique `run_id` (and derived `episode_id`), and `runner.py:run_episode()` instantiates a fresh `learner_class(script)` object per episode (`Spy` test confirms 5 distinct `MockStudent` object IDs and 5 distinct `episode_id`s, plus identical plain observations between `attempt` and `first-control`).
* **Clean adapter separation:** `mock_student.py` imports only `json` and `re` (zero imports of `runner`, `classroom`, or `classroom_view`), exposing the minimal `__init__(self, turns)` / `respond(self, observation)` interface. `test_student_scoring_and_view_stay_separate` enforces this import boundary deterministically.

---

## 4. Preservation of Prior Work & Scope Discipline

* **Thin layer on unchanged core:** `runner.py` (embedded in the bundle) is unchanged; `classroom.py` reuses `runner.run_episode()`, `runner.propose_lesson()`, `runner.register()`, and `runner.verify_evidence()` directly.
* **Prior tests and evidence preserved:** Per Lead binary validation, 129 of 131 M4 files are byte-identical (all prior source, 104 tests, fixtures, and M0–M4 run evidence), with changes scoped strictly to `README.md` and `run_local.cmd`, plus 25 new M5 files.
* **Safety & scope bounds upheld:** `classroom.py` refuses unsupported commands such as `promote` with exit 3 (`ACCESS_DENIED / OPERATION_NOT_AVAILABLE_IN_M5`), refuses in-place overwrites (`RUNS_DIR_EXISTS`), requires a valid `lesson-auth-*` reference on `run`, connects no live models or providers, installs no packages, and leaves Git, Raptor, and publishing untouched.

---

## 5. Conclusions Properly Limited to Programmed Behavior

* Both `classroom.py` (`"student": "PROGRAMMED_MOCK"`, `"learning_claim": False`), `classroom_fixture.json`, `mock_student.py`, `README.md`, and `classroom_view.py` explicitly state that the student is a programmed mock and that the demo proves classroom mechanics only—not AI learning or transfer.
* The rendered HTML header badge (`Classroom 001: programmed mock student, not real learning`) and final summary (`What it does not show: learning. The student is a program written to follow a lesson card when it gets one. Happy has not attended yet.`) make the boundary unmistakable to any viewer.

---

## 6. Defects, Limitations & Watch Items

No blocking defects were found for M5. The following non-blocking limitations and future-stage watch items are recorded:

1. **Programmed contrast & regex-driven mock (expected M5 scope):** `MockStudent` deliberately fails without a lesson (`hasty_habit`) and hardcodes the linear extrapolation formula in `follow_lesson()`, parsing only the two probe integers (`Probe (-?\d+) and (-?\d+)`) from the lesson text. This validates delivery and UI mechanics only.
2. **Narrow "unfamiliar" challenge (expected M5 scope):** The second puzzle changes all 5 parameters (`a`, `b`, `probe_min`, `probe_max`, `query`), but remains the same linear function family ($ax + b$).
3. **In-process freshness only:** Fresh sessions mean a new `run_id` and a new `MockStudent` Python object within one process. Real-learner trials (e.g., Happy) will require process/context/network/account isolation and stateless API/session enforcement.
4. **Synthetic authorization reference in `run_local.cmd`:** `lesson-auth-m5-classroom-001` is hardcoded in the launcher and format-checked only (`runner.LESSON_AUTH`). As in M2, there is no cryptographic operator authentication, and the lesson hash is generated during `hold_class()` rather than pre-approved by exact hash before execution.
5. **Turn-limit stop reason (`LEARNER_SCRIPT_ENDED` vs. `BUDGET_EXCEEDED`):** Because `classroom_fixture.json` provides a 4-element dummy `turns` script equal to `caps.calls` (`4`), a student that exhausts all 4 turns exits the `for _ in script:` loop and is recorded by `runner.py` as `UNSOLVED / LEARNER_SCRIPT_ENDED` rather than `BUDGET_EXCEEDED / CAP_CALLS`. The HTML page accurately displays `"Not solved, used 4 of 4 turns"`, but future real-learner integration should ensure turn-cap exhaustion is unambiguously distinguished from early termination.
6. **Hardcoded mock metadata & teacher feedback separation (pre-Happy cleanup):** `classroom.py:collect()` hardcodes `"student": "PROGRAMMED_MOCK"` and `"learning_claim": False`, and `classroom_view.py` hardcodes the mock disclaimer banner; these will need parameterization when a real Happy adapter is introduced under a separate future approval. Teacher feedback (`classroom.py:feedback()`) is a deterministic summary shown on the page and is never passed to the student.
7. **All M4 deferred gates remain open:** Real provider cancellation/billing/elapsed-time caps, authenticated operator identity, external tamper-evident trust anchor, OS crash/power-loss durability (`T07` partial), private-fixture confidentiality, failure-derived lessons, P/SP provenance, D3/D4, and `promote` remain unproven and outside M5 scope.
