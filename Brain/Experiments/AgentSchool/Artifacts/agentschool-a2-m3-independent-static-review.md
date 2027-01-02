# The Wondertank — AgentSchool A2-M3 Independent Static Review (Gemini)

2027-01-01 Eastern | Reviewer: Gemini (static-only session) | Gate: M3 pending | Mode: Independent static review (no code execution, no binary ZIP inspection, no independent SHA-256 computation) | Scope: Offline mock operator control (`control.py`) only

## Verdict

**ACCEPT WITH DEFERRED CONDITIONS**

Static review of the attached M3 review bundle (`AgentSchool_A2_M3_Gemini_Static_Review_Assignment_Bundle_20270101.md`) confirms that `control.py` and `test_control.py` cleanly implement the narrow A2-M3 offline operator-control slice: a separate, explicitly versioned CLI (`--protocol A2-M3`) with zero changes to `runner.py` or prior M0/M1/M2 evidence, durable per-event exclusive file writes, pre-invocation `CALL_STARTED` / post-invocation `CALL_FINISHED` logging, deterministic checkpointed recovery from `HELD` without repeating calls or re-delivering lessons, terminal `STOPPED` enforcement, fail-closed `AMBIGUOUS` / `INTERRUPTED` handling for lost calls, and sanitized status/receipt output.

Acceptance is conditioned on:

1. **Pending independent runtime & hash corroboration:** Gemini performed static text inspection only—no tests were executed and no SHA-256 digests were cryptographically recomputed in this session. Supplementary runtime execution by the design lead remains required.
2. **Unreadable external Drive references in this session:** Two referenced Drive files (`AgentSchool_A2_M3_Claude_Build_Receipt_20270101.md` and `AgentSchool_A2_M2_Closure_and_M3_Control_Assignment_20270101.md`) could not be fetched from Google Drive in this session (Drive search returned 0 results). Exact cross-checks against those two documents beyond what is summarized in the attached bundle are explicitly marked **NOT PROVEN**.
3. **Deferred G1 / live-control boundaries:** Preset boundary control is not live concurrent hold/stop, real provider cancellation, authenticated operator identity, or verified OS crash/power-loss durability. T07 remains partial.

This review does **not** authorize M4, certify G1, or support any learning, live-isolation, real-cost, private-task, or Raptor-comparison claim.

---

## Verification Boundary: Lead Evidence vs. Gemini Static Review

| Check | Performed By | Method & Scope | Status |
| --- | --- | --- | --- |
| Raw M3 ZIP (`894e65ac...`, 99,575 bytes) & M2 ZIP (`87596e2b...`) SHA-256, 74 member hashes, path safety, 35 identical / 2 changed / 37 new | Design Lead (ChatGPT) | Binary download & archive inspection (reported in bundle header) | Verified by Lead (not re-checked by Gemini) |
| Direct read of `AgentSchool_A2_M3_Claude_Build_Receipt_20270101.md` & `AgentSchool_A2_M2_Closure_and_M3_Control_Assignment_20270101.md` | None in this session | Google Drive search returned 0 results in this session | **NOT PROVEN** (missing scope) |
| Static code & test review (`control.py`, `test_control.py`, `README.md` diff, `run_local.cmd` diff, `public_fixture_m2.json`) | Reviewer (Gemini) | Line-by-line review of attached bundle text | Completed by Gemini |
| Manual trace of all 4 M3 controlled runs (`whole`, `held`, `stopped`, `lost`), `run-m3-source`, lesson, registrations, and `local_session.txt` | Reviewer (Gemini) | Manual trace of indices, chain links, payloads, observations, scoring, usage, and refusals | Completed by Gemini |
| Cryptographic SHA-256 recomputation (`event_sha256`, `payload_sha256`, `next_observation_sha256`, `script_sha256`, `manifest_sha256`) | None in this session | No hashing runtime available to Gemini | **NOT PROVEN** (by Gemini) |
| Independent runtime execution of 87 bundled tests (including 29 new) & negative probes | Pending (Design Lead) | Static review only; builder's Windows Python 3.14.6 log (87/87, 15.256 s, exit 0) not independently validated | **NOT PROVEN** (runtime) |

---

## 1. Requirements Mapping, Protocol Isolation & Test Coverage

* **Separate explicit protocol:** `control.py` is a standalone program requiring `--protocol A2-M3` on all four commands (`start`, `status`, `recover`, `stop`). Missing `--protocol` fails with `ARGUMENTS`; wrong protocol fails with `PROTOCOL_VERSION`; unsupported commands (`promote`, `hold`, `retry`) fail before argument parsing with exit 3 (`ACCESS_DENIED / OPERATION_NOT_AVAILABLE_IN_M3`).
* **Old runner preserved:** `runner.py` is untouched (Lead-verified among 35 unchanged files). `runner.py hold/stop/recover` continue to exit 3 (`OPERATION_NOT_AVAILABLE_IN_M0`), and `control.py` shares `episodes/<run_id>` so neither program can reuse or export the other's run IDs (`Boundaries.test_old_runner_neither_exports_nor_reuses_a_controlled_run`).
* **No new execution or network surfaces:** `control.py` imports only `json`, `re`, `sys`, `pathlib.Path`, and `runner as r` (no `subprocess`, `socket`, `os.`, `eval`, `exec`, or dynamic imports).
* **Safe request handling:** `check_request()` enforces exact keys `{"kind", "after_calls", "reason"}`, `kind in ("hold", "stop")`, `type(after_calls) is int` (rejecting `bool`), `calls <= after_calls <= 16`, and `REASON` regex. Invalid `start` requests fail before creating `episodes/<run_id>` (`Boundaries.test_invalid_start_creates_nothing`).
* **29 new tests (`test_control.py`):**
  * `HoldAndRecover` (9): hold at `0, 1, 2` matches uninterrupted run (observations identical after stripping `episode_id`, lesson delivered on turn 0 only); matches plain runner; `HELD` binds `next_observation_sha256`; repeated holds; exact run/checkpoint/auth/request checks; duplicate recovery refused; competing recovery from same loaded state refused (`STATE_CHANGED`); all 5 caps enforced across recovery; `UNSOLVED` distinct from `COMPLETED`.
  * `Stop` (4): boundary stop; stop a held run (with wrong auth/checkpoint refusals); deleted stop event blocked by `control_receipt.json` (`RECEIPT_WITHOUT_TERMINAL_EVENT`); terminal runs cannot be stopped or recovered.
  * `Ambiguity` (5): lost call never retried and only stoppable; first call lost -> `lesson_delivered == "UNKNOWN"`; learner exception -> `AMBIGUOUS`; crash between calls -> `INTERRUPTED` (not resumable); missing final receipt does not reopen `COMPLETED`.
  * `Tampering` (4): 11 resealed-hash forgery subcases; 6 damaged-file cases (altered byte, truncated, empty, extra newline, deleted event, stray `notes.txt`); changed `script`/`instance`/lesson/registration; altered receipt.
  * `Boundaries` (4): sanitized status/receipt; `runner.py` vs. `control.py` isolation; invalid start creates nothing; static import/exec check.
  * `ControlCommandLine` (3): cross-process hold/status/recover; cross-process lost-call/stop; explicit scope and legacy `runner.py` refusals.
  * *Assertion quality:* Assertions are substantive and fail-closed. `Tampering.reseal()` recomputes all hashes so state-machine checks—not hash checks—must catch the 11 forged subcases.

---

## 2. State Machine Manual Trace (`control.py`)

* **`START` binding:** `new_state()` validates `student_id` registration (`r.load_student`), `run_id`, `instance`, `script`, and `assigned_lesson`. `start_payload()` binds `protocol_version`, `student_id`, `manifest_sha256`, `episode_id`, `instance_commitment`, `script_sha256`, `caps`, `lesson` (`r.lesson_fields`), `authorization_ref`, and `request`.
* **Validation-before-write & exclusivity:** `commit()` runs `advance(dict(state), ...)` on a shallow copy before calling `r.write_new()` (`"xb"` + `fsync`) on `control/{index:04d}.json`. A lost race raises `INVALID_REQUEST / STATE_CHANGED` without mutating `state` or existing files.
* **Call bracketing & read-only inspection:** `run_on()` commits `CALL_STARTED` (`IN_FLIGHT`, with `observation` and `reserved_usage`) **before** `learner.respond(shown)`, and `CALL_FINISHED` **after**. `load()` and `status` replay events through `advance()` and never instantiate or invoke the learner.
* **Boundary precedence (`boundary_step`):** (1) `solved` -> `TERMINAL/COMPLETED`; (2) `request["after_calls"] == calls` -> `HELD` or `TERMINAL/STOPPED`; (3) `calls == len(script)` -> `TERMINAL/UNSOLVED`; (4) `cap_reached()` -> `TERMINAL/BUDGET_EXCEEDED`; (5) `CALL_STARTED/IN_FLIGHT`. A solved run completes instead of holding/stopping; `after_calls == 0` holds/stops before call 1.
* **Recovery & single lesson delivery:** `HELD` commits `actions`, `calls`, `remaining_actions`, and `next_observation_sha256`. `RECOVERED` requires `phase == "HELD"`, exact `checkpoint_sha256 == state["head"]`, `authorization_ref == state["auth"]`, and valid `request` (`after_calls >= state["calls"]`). `run_on()` slices `state["script"][state["calls"]:]` and `r.make_observation()` attaches `assigned_lesson` only when `calls == 0`, preserving counts, remaining caps, and single lesson delivery across repeated holds.
* **Stop & terminal invariants:** `STOP_COMMAND` is accepted from `BETWEEN`, `IN_FLIGHT`, or `HELD` (requiring matching `checkpoint` and `auth`), sets `lost_call = (phase == "IN_FLIGHT")`, and transitions to `DONE/STOPPED`. All four terminal states (`COMPLETED`, `UNSOLVED`, `BUDGET_EXCEEDED`, `STOPPED`) set `final` and reject any further `recover` or `stop`.

---

## 3. Independent Manual Inspection of M3 Evidence (`runs/m3/`)

Fixture `linear`: $f(x) = 3x + 7$, `probe_min = -20`, `probe_max = 20`, `query = 41`. `SIM_PER_CALL = {sim_tokens: 100, sim_cost_microusd: 1000, sim_wall_ms: 500}`.

* **Source & Lesson Binding:** `stu-m2-control` (`arm: N`, `manifest_sha256: 71f9070c...`) completed `run-m3-source` (5 events `0..4`, `COMPLETED`, 3/3, `head: a0077660...`, `evidence_sha256: cb53e860...`). Lesson `3a611909...json` binds `source_run.run_id = "run-m3-source"`, `evidence_sha256 = cb53e860...`, `receipt_sha256 = 5f7512a6...`. `stu-m2-lesson` (`arm: K`, `manifest_sha256: 5a514bf2...`) binds `lesson_sha256: 3a611909...` and `lesson_authorization_ref: "lesson-auth-m3-demo"`.

| Run | Events | Chain Linkage (`prior` -> `event`) | Observations & Results (vs. `whole`) | Final Status / Counts / Usage / Lesson | Receipt / Session Match |
| --- | --- | --- | --- | --- | --- |
| `run-m3-whole` | `0000..0007` (8) | Continuous `0000...` -> `91cac070` -> `bbe80311` -> `edbc2552` -> `108b7f13` -> `7032b611` -> `41d123aa` -> `ca14504a` -> `07f668ed` | Baseline: turn 0 (`probe 0` -> `output=7`, lesson present), turn 1 (`probe 1` -> `output=10`, no lesson), turn 2 (`answer 130` -> `answer correct`, no lesson) | `COMPLETED` (`ANSWER_VERIFIED`), 3/3, `300/3000/1500`, `lesson_delivered: true`, `holds: 0, recoveries: 0, stops: 0, unreconciled: 0` | `control_receipt.json` & `local_session.txt` (exit 0) match verbatim |
| `run-m3-held` | `0000..0009` (10) | Continuous `0000...` -> `94ad73da` -> `c4a941bb` -> `33c29acf` -> `b406df14` (`HELD`) -> `ec1ee794` (`RECOVERED`, `checkpoint=b406df14`) -> `43935dc6` -> `7a98000a` -> `11e32b3b` -> `15583aab` -> `9fadf3fa` | Identical to `whole` on turns 0–2 (ignoring `run_id`/`episode_id`). Event 3 `HELD` (`actions=1, calls=1, remaining_actions=11, next_observation_sha256=6ad157c2...`) semantically matches Event 5 `CALL_STARTED` (`turn=1, remaining_actions=11, text="output=7"`, no lesson). *(SHA-256 recomputation **NOT PROVEN**.)* | `COMPLETED` (`ANSWER_VERIFIED`), 3/3, `300/3000/1500`, `lesson_delivered: true`, `holds: 1, recoveries: 1, stops: 0, unreconciled: 0` | `control_receipt.json` & `local_session.txt` match; bad checkpoint (exit 2), wrong auth (exit 3), and duplicate recover (exit 3 `NOT_HELD:COMPLETED`) all verified in log |
| `run-m3-stopped` | `0000..0003` (4) | Continuous `0000...` -> `0f632f1c` -> `9a951261` -> `41a69446` -> `ac27242e` (`TERMINAL/STOPPED`) | Identical to `whole` on turn 0; stopped at `after_calls: 1` before turn 1 | `STOPPED` (`operator-request`), `solved: null`, 1/1, `100/1000/500`, `lesson_delivered: true`, `stops: 1, unreconciled: 0` | `control_receipt.json` & `local_session.txt` match; recover refused (exit 3 `NOT_HELD:STOPPED`) |
| `run-m3-lost` | `0000..0003` (4, no receipt) | Continuous `0000...` -> `14ab177d` -> `8fd97ecb` -> `77feebfe` -> `87b16aa1` (`CALL_STARTED/IN_FLIGHT`) | Identical to `whole` on turn 0; interrupted after `CALL_STARTED` for turn 1 (`--interrupt-call 2`) | `AMBIGUOUS` (`reason: null`), `solved: null`, 1/1, `100/1000/500`, `lesson_delivered: true` (call 0 finished), `unreconciled_calls: 1` | No receipt written; `start` exited 5, `recover` exited 3 (`NOT_HELD:AMBIGUOUS`), `status` exited 0 matching `AMBIGUOUS` summary |

* **First-call loss (`lesson_delivered: "UNKNOWN"`):** Confirmed statically in `summary()` (`"UNKNOWN" if has_lesson and lost and not calls else has_lesson and calls > 0`) and tested in `Ambiguity.test_lesson_delivery_unknown_when_first_call_is_lost`.

---

## 4. Negative-Test & Gap Analysis

| Finding / Edge Case | Analysis | Severity & Classification |
| --- | --- | --- |
| **Replay verifier validates legal result, not exact mock script response** | `advance()` checks `CALL_FINISHED` via shared `r.parse_action`/`r.evaluate`, not against `state["script"][state["calls"]]`. A malicious file editor with write access to `runs/` can substitute a different legal `raw_response` (e.g., `probe 2` instead of `probe 0`), reseal all hashes, and pass `load()`. `script_sha256` still blocks swapping the script argument between `start` and `recover`. | **Accepted for M3** (real learners are non-deterministic; only relevant if deterministic script attestation is desired) |
| **Live concurrency race: `stop` vs. in-flight `learner.respond()`** | `commit()` prevents two writes to the same index (`STATE_CHANGED`), which protects sequential/stale recovery. Under real concurrent execution, a `stop` committed while `learner.respond()` is in flight would cause the returning learner's `CALL_FINISHED` to fail with `STATE_CHANGED`, leaving the learner's real side effect/cost unrecorded in `CALL_FINISHED` (flagged only as `lost_call: true`). | **Deferred before live concurrent control** (no live request channel in M3) |
| **Truncated tail + deleted receipt (rollback)** | An actor with write access to `runs/` who deletes `control_receipt.json` and the newest event file(s) can roll a run back to an earlier valid prefix (e.g., back to `HELD`). Explicitly disclosed in `README.md`. | **Deferred before G1 / untrusted storage** (requires external trust anchor / append-only store) |
| **Lost-call usage accounting** | `usage` counts only finished `calls` (`v * calls`), while `unreconciled_calls: 1` flags the reserved in-flight call separately. | **Accepted for M3**; **Required before real provider billing** (reconcile reserved/in-flight charges) |
| **Directory durability (`fsync`)** | `r.write_new()` calls `os.fsync()` on the event file, not on the parent `control/` directory, and no OS crash/power-loss test exists. | **Deferred before real durability claims** |
| **Malformed/partial files & missing receipt** | Truncated, empty, extra-newline, missing-index, and stray files in `control/` are all caught by `load()` (`EVENT_FILES`, `EVENT_FORMAT`, `EVENT_SHA256`, `CONTROL_RECORD_UNREADABLE`). Deleting `control_receipt.json` alone does not reopen a `COMPLETED`/`STOPPED` run because `TERMINAL`/`STOP_COMMAND` remains in `control/`. | **PASS** (static) |

---

## 5. Privacy, Authenticity & Scope Boundaries

* **Sanitized summaries:** `summary()` and `control_receipt.json` exclude lesson `text`, observations, `raw_response`, answers, `instance_commitment`, and local paths.
* **Exposed `authorization_ref` & `reason`:** Both are constrained to short lowercase ASCII tokens and included in `status` and `control_receipt.json`. Because `status` prints `authorization_ref` (disclosed in `README.md`), any reader of `status` sees the string required by `check_command()`. Thus `authorization_ref` is a **scope/correlation tag, not authentic operator identity**.
* **Explicit non-claims:** Preset boundary control (`--hold-after`, `--stop-after`) is **not** live concurrent hold/stop, **not** real provider cancellation, and **not** verified OS crash/power-loss durability. **T07 remains partial.** No learning, live learner isolation, real costs, private tasks, G1 acceptance, or Raptor comparison claims are certified.

---

## Remaining Dependencies Before Real Learners / G1

1. Independent runtime execution of the 87-test suite and negative probes (Design Lead).
2. Authenticated operator identity and external/append-only trust anchor (closing rollback and whole-state forgery).
3. Live concurrent hold/stop channel with real provider cancellation and in-flight billing reconciliation.
4. Real OS/account/network learner isolation, real wall-clock/cost caps, private-fixture confidentiality, and verified crash durability.
5. Explicit provenance rules for failure-derived lessons and `P`/`SP` arms before learning trials.

---

## Review Time, Limitations & Gate Stop

* **Review time & usage:** \~12 minutes elapsed in this static review turn (within 20-minute target / 30-minute hard stop); zero API/package spending; no code execution.
* **Limitations:** (1) Static-only session—no runtime execution and no independent SHA-256 computation. (2) `AgentSchool_A2_M3_Claude_Build_Receipt_20270101.md` and `AgentSchool_A2_M2_Closure_and_M3_Control_Assignment_20270101.md` were unreadable from Drive in this session and are marked **NOT PROVEN**. (3) Direct Google Drive write is unavailable in this session; deliverable returned as a downloadable Markdown file.
* **Gate stop:** Stopped at the A2-M3 review gate. No source files were modified, no M4 work was started, and no G1 or learning claims are certified.