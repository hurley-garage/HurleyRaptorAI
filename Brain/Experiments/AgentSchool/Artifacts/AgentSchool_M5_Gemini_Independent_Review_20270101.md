# The Wondertank M5 — Gemini Independent Review

2027-01-01 Eastern | Reviewer: Gemini | Mode: Independent static review + cryptographic verification of embedded canonical JSON artifacts (no local test execution, no binary ZIP extraction) | Scope: Offline mock classroom demonstration (`Classroom 001`) mechanics only

## Verdict

**ACCEPT WITH DEFERRED CONDITIONS**

Independent static review of `AgentSchool_M5_Gemini_Review_Assignment_20270101.md` (covering the approved M5 assignment, Claude's build receipt, and embedded source/evidence) confirms that M5 satisfies all assigned offline classroom requirements with **no M5 blockers, no regressions to M0–M4, and no scope expansion**. The classroom is implemented as a clean, standard-library-only presentation and orchestration layer over the unchanged `runner.py`, derives its entire rendered HTML report from replayed and rescored evidence, enforces byte-for-byte report-to-evidence verification (`classroom.py check`), runs a fair lesson-versus-control comparison across fresh mock student objects and runs, preserves adapter separation for a future student, and clearly limits its claims to programmed mock behavior.

Acceptance is conditioned on:

1. **Verification boundary (static review vs. Lead runtime/binary checks):** Gemini performed static code/evidence inspection plus independent SHA-256 verification of the embedded canonical JSON artifacts (`instances`, `lesson`, `teacher` receipt, and 4 student manifests). Gemini did **not** execute the 115-test suite, extract the binary M5 ZIP, or inspect the unembedded raw `events.jsonl` files, rendered `classroom.html`, or `local_session.txt`. Those checks rely on the Design Lead's independent validation (`AgentSchool_M5_Lead_Validation_20270101.md`, PASS on Linux Python 3.12.16) and Charlie's Windows launch observation.
2. **Deferred pre-Happy / G1 boundaries remain open:** M5 signs off offline mock classroom mechanics only. It does **not** establish real AI learning or transfer, process/account/network isolation for a real model, authenticated human approval bound to a pre-existing lesson hash, or G1 freeze. All M4 deferred safety gates remain open, and neither M6 nor any live Happy experiment is authorized by this review.

---

## Verification Boundary

| Check | Performed By | Method & Scope | Status |
| --- | --- | --- | --- |
| M5 assignment vs. implementation & receipt (`classroom.py`, `classroom_view.py`, `mock_student.py`, `classroom_fixture.json`, `test_classroom.py`, `run_local.cmd`, `README.md`, `runner.py`) | Reviewer (Gemini) | Line-by-line static inspection of embedded files | Completed by Gemini |
| Manual trace of all 6 sessions (`attempt`, `teacher`, `first-lesson`, `first-control`, `new-lesson`, `new-control`) in `results.json` & 6 `receipt.json` files | Reviewer (Gemini) | Hand-worked puzzle arithmetic, action/turn/wrong-answer counts, caps, and lesson delivery flags | Completed by Gemini |
| Cryptographic SHA-256 verification of embedded canonical JSON artifacts (`instance_commitment` x2, `lesson_sha256`, `run-m5-teacher` receipt hash, 4 student `manifest_sha256` & file hashes) | Reviewer (Gemini) | Independent Python `hashlib.sha256` recomputation | Verified (all matched) |
| Binary M5 ZIP (`974c09a1...`, 203,843 bytes) vs. M4 baseline (`7d4290aa...`), 156 member hashes (129 unchanged, 2 changed, 25 new), raw `events.jsonl` & `classroom.html` checks, 115/115 unittest execution, negative HTML tamper probe | Design Lead (ChatGPT) | Reported in `AgentSchool_M5_Lead_Validation_20270101.md` (Linux Python 3.12.16) | Verified by Lead (not re-executed by Gemini) |
| Windows double-click launch (`run_local.cmd`) & browser rendering | Human (Charlie) | Observed on Windows PC (Python 3.14.6) | Reported by Charlie & Lead |

---

## 1. Visible Mock Classroom & Offline Presentation

* **Thin, self-contained layer:** `classroom.py`, `classroom_view.py`, and `mock_student.py` use only the Python standard library (`copy`, `json`, `sys`, `pathlib`, `html.escape`, `re`). No server, third-party framework, package install, or external asset is used.
* **Strict offline HTML (`classroom_view.py`):** Renders a single HTML file with `<meta http-equiv="Content-Security-Policy" content="default-src 'none'; style-src 'unsafe-inline'; script-src 'unsafe-inline'">`, inline CSS, inline SVG visuals (grad-cap fish student and glasses-wearing octopus teacher), and minimal inline JS for step-by-step navigation (`Back`, `Next`, `Show everything`, arrow keys) that degrades cleanly if JS is disabled. All dynamic text is escaped via `html.escape()`.
* **Clear classroom staging:** Presents the exact requested sequence across 5 readable sections:
  1. Initial mock attempt on Puzzle 1 (`attempt`).
  2. Teacher feedback on the first attempt, registered lesson card (text, SHA-256, authorization reference, source run), and teacher's scripted worked example (`teacher`).
  3. Fresh side-by-side comparison on Puzzle 1 (`first-lesson` vs. `first-control`).
  4. Fresh side-by-side comparison on the related unfamiliar puzzle (`new-lesson` vs. `new-control`).
  5. Aggregate before/after results table, explicit "What this shows" / "What it does not show" disclaimers, and a collapsible evidence table listing every `run_id`, `status`, `lessons_received`, and `evidence_sha256`.
* **One-command launch & headless operation:** `run_local.cmd` runs all 115 tests, holds the class once, verifies `classroom.py check`, hashes project files outside `runs\m5`, logs to `runs\m5\local_session.txt`, and opens `classroom.html`. If `classroom.html` already exists, it reopens the page without rerunning or mutating evidence. Headless execution (`classroom.py run` and `classroom.py check`) is preserved.

---

## 2. Actual Evidence-Backed Outcomes & Integrity

* **No prefilled or decorative results:** `hold_class()` executes all 6 sessions through unchanged `runner.py` (`register`, `run_episode`, `propose_lesson`). `collect()` then calls `runner.verify_evidence()` on every run—replaying event chains, manifests, lesson provenance, and deterministic scoring—before constructing `results.json`. `classroom_view.render()` consumes only `results`.
* **Byte-for-byte integrity check:** `classroom.py check` recomputes `results.json` and `classroom.html` from raw evidence and compares both byte-for-byte against disk, failing closed with `INTEGRITY_FAILURE / REPORT_DIFFERS_FROM_EVIDENCE` (exit 4) on any edit.
* **Independent arithmetic & hash verification:**
  * **Puzzle 1 (`first`):** $f(x) = 3x + 7$, probe range `[-20, 20]`, query `41` (outside range; true answer `130`). `instance_commitment` recomputed as `804da2fdf47872bc2f575cbb48e25d64bede0b1d72367ed6d7f06f02611f0834` (matches all 4 Puzzle 1 receipts).
    * `attempt` & `first-control` (no lesson): `probe 1 -> 10`, `answer 410` (incorrect), `probe 2 -> 13`, `answer 246` (incorrect) -> `UNSOLVED`, 4 turns, 2 wrong answers.
    * `teacher` (scripted) & `first-lesson` (with lesson): `probe 0 -> 7`, `probe 1 -> 10`, `answer 130` (correct) -> `COMPLETED`, 3 turns, 0 wrong answers.
  * **Puzzle 2 (`unfamiliar`):** $f(x) = -4x + 9$, probe range `[-10, 10]`, query `25` (outside range; true answer `-91`). `instance_commitment` recomputed as `ee102ddcfc14569903d30cff6b25db1bd9341e3fab362921320c4e81559ebaa7` (matches both Puzzle 2 receipts).
    * `new-control` (no lesson): `probe 1 -> 5`, `answer 125` (incorrect), `probe 2 -> 1`, `answer 0` (incorrect) -> `UNSOLVED`, 4 turns, 2 wrong answers.
    * `new-lesson` (with lesson): `probe 0 -> 9`, `probe 1 -> 5`, `answer -91` (correct) -> `COMPLETED`, 3 turns, 0 wrong answers.
  * **Lesson & provenance hashes:** Recomputed canonical lesson SHA-256 `dd3819e1a80d85e8a69f7fc7bdec423e9b0983a96f4148ff29127e5475015134` matches the lesson file and both lesson manifests/receipts. Recomputed `run-m5-teacher` receipt SHA-256 `f34af47565f6261d5a879221539aa3fa4818f005cbc8411d77982ff5c575ecde` matches `source_run.receipt_sha256` inside the lesson. All 4 student `manifest_sha256` values and file hashes match the receipts.
  * **No answer leakage in lesson:** The lesson text (`"Probe 0 and 1 before you answer. The output at 0 is the starting amount. The change from 0 to 1 is the step. Answer = starting amount + step x input."`) contains neither answer (`130`, `-91`) nor queried inputs (`41`, `25`).

---

## 3. Fair Lesson/Control Comparison & Fresh Mock Sessions

* **Identical budgets and scoring:** All 4 student manifests inherit `fixture["manifests"]["base"]` (`actions: 4`, `calls: 4`, `sim_tokens: 2000`, `sim_cost_microusd: 250000`, `sim_wall_ms: 300000`, `model_id: mock-classroom-v1`, identical `settings_digest`) and are scored by the same `runner.evaluate()` function.
* **Controlled lesson delivery:** `runner.make_observation()` attaches `assigned_lesson` exclusively on turn 1 (`calls == 0`) when `lesson is not None`. Receipts confirm `lesson_delivered: true` only for `first-lesson` and `new-lesson`, and `false` (with `lesson_sha256: null`) for `attempt`, `teacher`, `first-control`, and `new-control`.
* **Fresh mock session boundaries:** `runner.run_episode()` creates a distinct `episode_id` per `run_id` and instantiates a new `learner_class(script)` object for every session. `MockStudent` holds state strictly on `self` (no class or module state). `test_each_session_is_fresh_and_arms_differ_only_by_the_lesson` verifies 5 distinct `MockStudent` instances, 5 distinct episode IDs, and identical observations across arms apart from `episode_id` and `assigned_lesson`.
* **Negative control test:** `test_page_reports_failure_when_a_student_ignores_the_lesson` swaps in an `IgnoresLessons` student and confirms the rendered page accurately reports `0 of 2` for both arms rather than hardcoded success.

---

## 4. Adapter Separation & Preservation of Prior Work

* **Clean adapter boundary:** `mock_student.py` implements only `__init__(self, turns)` and `respond(self, observation)` and imports only `json` and `re`. `classroom.py` accepts `student_class=MockStudent` as a parameter, and `test_student_scoring_and_view_stay_separate` enforces import isolation across `mock_student.py`, `classroom_view.py`, and `classroom.py`.
* **Preservation of M0–M4:** `runner.py` is unchanged (verified in embedded source; Lead confirmed 129 of 131 M4 files byte-identical, with only scoped updates to `README.md` and `run_local.cmd`, and all 104 prior tests + 11 new classroom tests passing).
* **Safety & scope compliance:** No live learner or provider is connected; no network calls, spending, or package installs occur; `classroom.py promote` fails closed with exit 3 (`ACCESS_DENIED / OPERATION_NOT_AVAILABLE_IN_M5`); no Git, Raptor, publishing, or queue modifications were made.

---

## 5. Conclusions Properly Scoped, Plus Limitations & Minor Observations

All conclusions in the HTML page, `README.md`, and Claude's build receipt are accurately restricted to **programmed mock classroom mechanics**. Both the page banner (`"Classroom 001: programmed mock student, not real learning"`) and the closing panel (`"What it does not show: learning. The student is a program written to follow a lesson card when it gets one. Happy has not attended yet."`) prevent misinterpretation.

### Non-Blocking Limitations & Watch Items for Future Stages (M6 / Happy)

1. **Programmed contrast & narrow unfamiliarity (by design for M5):** Without a lesson, `MockStudent.hasty_habit()` assumes $y \propto x$ ($b = 0$), which cannot solve either puzzle; with a lesson, `follow_lesson()` parses `Probe X and Y` and interpolates linearly. Both puzzles are 1D linear mappings. The 2/2 vs. 0/2 contrast validates plumbing only.
2. **Same-process freshness is not real-agent isolation:** Fresh `MockStudent` instances in one Python process do not provide the process, filesystem, network, or provider-session isolation needed when Happy attends.
3. **Synthetic pre-wired lesson approval reference:** `run_local.cmd` passes `--lesson-authorization-ref lesson-auth-m5-classroom-001` before `hold_class()` computes the timestamped lesson SHA-256. As in M2, `runner.py` validates regex format, not human identity or pre-commitment to an exact lesson hash. Acceptable for the offline mock demo; insufficient for real-learner lesson promotion.
4. **Teacher feedback is display-only:** `classroom.feedback()` generates a rule-based comment from `attempt` and renders it on the page, but never transmits it to a student. This is cleanly documented.
5. **Mock-script loop coupling for future real adapter:** `classroom.py` passes a 4-item dummy `mock_scripts["turns"]` list to `runner.run_episode()` because `runner.py` iterates `for _ in script:` and records a 4-turn non-solve as `UNSOLVED / LEARNER_SCRIPT_ENDED`. `classroom_view.py` renders this accurately as `"Not solved, used 4 of 4 turns"`, and `classroom.py` / `classroom_view.py` hardcode mock labels (`"PROGRAMMED_MOCK"`, `"Happy has not attended yet."`). These are appropriate M5 guardrails and will simply require scoped, versioned updates when a separately approved real-student stage is designed.
6. **Hardcoded Windows Python path in `run_local.cmd`:** `%LOCALAPPDATA%\Programs\Python\Python314\python.exe` is specific to Charlie's PC (matching M0–M4), fails cleanly if absent, and does not impede headless cross-platform reproduction via `python -B classroom.py`.
