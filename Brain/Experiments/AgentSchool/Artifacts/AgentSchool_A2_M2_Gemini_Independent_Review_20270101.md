# AgentSchool — A2-M2 Independent Static Review (Gemini)

2027-01-01 | Reviewer: Gemini (same M0/M1 static review session) | Mode: Static review only (no code execution, no independent binary hashing) | Scope: Offline public mock M2 lesson delivery plumbing only (not real learning, not G1 acceptance)

## Verdict

**ACCEPT WITH DEFERRED CONDITIONS**

Static review of the M2 delta bundle (`AgentSchool_A2_M2_Gemini_Static_Review_Assignment_Bundle_20270101.md`), the controlling M2 assignment (`AgentSchool_A2_M1_Closure_and_M2_Lesson_Assignment_20270101.md`), and Claude's build receipt (`AgentSchool_A2_M2_Claude_Build_Receipt_20270101.md`) confirms that the implementation satisfies the narrow A2-M2 offline lesson-handoff contract with no M2 blockers, no regressions to M0/M1 behavior, and no scope drift. All 35 prior tests (`test_runner.py`), `public_fixture.json`, and all 18 prior M0/M1 run files are preserved unchanged, and the 23 new tests (`test_lessons.py`) meaningfully exercise proposal immutability, provenance binding, arm/authorization gating, exactly-once delivery, hostile-text inertness, replay forgery, and M0/M1 backward compatibility.

Acceptance is conditioned on:
1. **Pending independent runtime corroboration:** Gemini performed static text inspection only—no code was executed and no SHA-256 digests were cryptographically recomputed in this session. Independent runtime verification by the design lead (running the 58-test suite and negative probes outside the builder's environment) remains required to close runtime verification.
2. **Deferred G1 / pre-learning-trial boundaries:** Successful-source-only provenance, P/SP arm provenance rules, unauthenticated authorization/author metadata, hash-only post-proposal source checks, and all previously deferred items (D3, D4, timestamps, external trust anchor, private-fixture confidentiality, OS/network isolation, real models/billing/elapsed-time caps, promote/hold/stop/recover) remain unproven and require explicit design/approval before relevant learning trials or G1 freeze.

This review does **not** authorize M3, certify G1, or support any learning, transfer, or Raptor-comparison claim.

---

## Verification Boundary: Lead Checks vs. Gemini Static Review

| Check | Performed By | Method & Scope | Status |
|---|---|---|---|
| Original M2 ZIP archive SHA-256 (`87596e2b...`, 59,319 bytes) & path safety | Design Lead (ChatGPT) | Binary download & archive inspection (no code executed) | Verified by Lead (not re-hashed by Gemini) |
| All 37 member byte counts & SHA-256 hashes vs. M2 receipt; 20 unchanged files vs. M1 ZIP | Design Lead (ChatGPT) | Binary member hashing; Gemini cross-checked inventory table against receipt | Verified by Lead; 37/37 table parity confirmed by Gemini |
| Static diff & new-file review (`runner.py`, `test_lessons.py`, `public_fixture_m2.json`, `run_local.cmd`, `README.md`) | Reviewer (Gemini) | Line-by-line review against M1 baseline and M2 assignment | Completed by Gemini |
| Independent manual trace of M2 run evidence (`run-m2-source`, `run-m2-lesson`, `run-m2-control`, lesson artifact, refusals, Windows log) | Reviewer (Gemini) | Manual trace of counts, caps, observations, hash linkage, scoring, exports, and log parity | Completed by Gemini |
| Cryptographic SHA-256 recomputation of internal hashes | None in this session | No hashing runtime available to Gemini | **NOT PROVEN** (by Gemini) |
| Independent runtime execution of 58 bundled tests & negative probes | Pending (Design Lead) | Static review only; no Windows or Linux execution claimed by Gemini | **NOT PROVEN** (runtime) |

---

## Independent Static Assessment of M2 Changes

### 1. Version Compatibility & Backward Preservation (`runner.py`)
* **Explicit protocol versioning:** `PROTOCOL_M2 = "A2-M2"` is distinct from `PROTOCOL = "A2-M0"`. `check_manifest()` requires `lesson_authorization_ref` on `A2-M2` manifests and forbids it on `A2-M0` manifests (`MANIFEST_KEYS`).
* **M0/M1 record parity:** `lesson_fields()` and `delivery_field()` return `{}` for `A2-M0` manifests, and `export_telemetry()` appends `EXPORT_LESSON_KEYS` only when `"protocol_version" in receipt`. Existing M0/M1 logs, receipts, and exports verify and regenerate without schema drift.
* **Legacy CLI behavior preserved:** `propose-lesson` without `--protocol` still exits 3 (`ACCESS_DENIED / OPERATION_NOT_AVAILABLE_IN_M0`), preserving the original M0 test (`test_unsupported_operations_change_nothing`). Invalid `--protocol` values fail closed (`INVALID_REQUEST / PROTOCOL_VERSION`).
* **M1 undelivered-lesson closure:** `verify_evidence()` now calls `assigned_lesson(runs, manifest)`, closing the M1 observation by rejecting any forged run bound to an `A2-M0` manifest with a non-null `lesson_sha256` (`INTEGRITY_FAILURE / ASSIGNED_LESSON:LESSON_DELIVERY_NOT_IMPLEMENTED`).

### 2. Content-Addressed Proposal & Provenance (`propose_lesson`, `load_lesson`, `check_lesson_text`)
* **Immutable content addressing:** `propose_lesson()` serializes canonical ASCII JSON containing `schema_version`, `protocol_version`, `artifact_type: "LESSON"`, `text`, `author_id`, `author_digest`, `parent_sha256`, and `source_run` (`run_id`, `receipt_sha256`, `evidence_sha256`), hashes the exact bytes, and writes exclusively (`write_new` / `"xb"` + `fsync`) to `lessons/<sha256>.json`.
* **Idempotency without silent repair:** Identical proposals hit `FileExistsError`, re-verify the existing file via `load_lesson(runs, digest)`, and return `ALREADY_PROPOSED` without modifying the file. If the file on disk was tampered with, `load_lesson()` raises `INTEGRITY_FAILURE / LESSON_ALTERED` instead of overwriting or repairing it.
* **Text & metadata bounds:** `check_lesson_text()` enforces 1–4,096 UTF-8 bytes, non-blank content, valid UTF-8 (catches lone surrogates), and rejects ASCII control characters except `\n`, `\r`, `\t`. `author_id` (`author-...`) and `author_digest` (64-char hex) are strictly validated.
* **Source run & lineage validation:** `propose_lesson()` runs full `verify_evidence(runs, source_run_id, instance)` and requires `receipt["status"] == "COMPLETED"`. Optional `parent_sha256` is validated through `load_lesson()`, enforcing `MAX_LINEAGE = 16` (16 lessons in a chain allowed; 17th refused with `LESSON_LINEAGE_TOO_LONG`). `runs/lessons/` is not created if any validation fails.
* **Cross-root isolation:** `load_lesson()` verifies that `episodes/<source_run_id>/receipt.json` and `events.jsonl` exist in the **same** `runs` root and match the lesson's recorded hashes (`LESSON_SOURCE_MISMATCH` if moved or altered).

### 3. Registration Authorization, Arm Controls & Delivery (`register`, `run_episode`, `make_observation`, `verify_evidence`, `export_telemetry`)
* **Proposal vs. authorization separation:** `propose_lesson()` returns `"authorized": false` and touches no student registrations. Assigning a lesson requires an explicit new `A2-M2` registration naming the exact `lesson_sha256` and a format-valid `lesson_authorization_ref` (`lesson-auth-...`). There is no "latest lesson" lookup or auto-assignment.
* **Arm restrictions:** In `A2-M2`, only `N` (must have `lesson_sha256: null` and `lesson_authorization_ref: null`) and `P`, `K`, `M`, `SP` (must have both) are enabled. `O`, `AUTHOR_K`, and `AUTHOR_M` are refused (`ARM_NOT_ENABLED_IN_M2`). `promote` remains refused (exit 3 `ACCESS_DENIED`).
* **Exactly-once initial observation delivery:** `make_observation()` attaches `"assigned_lesson": {"sha256": ..., "text": ...}` **only** when `lesson is not None and calls == 0`. Subsequent turns (`calls > 0`) and control (`N`) runs never receive `"assigned_lesson"`. If a cap blocks call 0, `receipt["lesson_delivered"]` is `false`.
* **Hostile lesson text inertness:** Lesson text is never parsed as JSON, executed, interpolated into paths, or used to modify caps or allowed actions. `runner.py` adds zero new imports (remains stdlib-only with `os.fsync` only).
* **Replay integrity & sanitized export:** `verify_evidence()` re-checks `load_lesson()`, binds `START` and `receipt` lesson fields to the registered manifest, replays `make_observation()` on every turn (catching removed, altered, repeated, or control-leaked lessons even when hashes are resealed), and checks `lesson_delivered`. `export_telemetry()` outputs `protocol_version`, `lesson_sha256`, `lesson_authorization_ref`, and `lesson_delivered`, while excluding lesson `text`, `assigned_lesson`, observations, and raw responses.

### 4. Test Suite & Scope Discipline (`test_runner.py`, `test_lessons.py`, `run_local.cmd`)
* `test_runner.py` (35 tests) and `public_fixture.json` are byte-identical to M1.
* `test_lessons.py` adds 23 targeted tests across `Proposals` (9), `Registration` (2), `Delivery` (6), `Forgery` (2, including 12 resealed forgery subcases), `Compatibility` (2), and `LessonCommandLine` (2).
* `run_local.cmd` remains the single local script, writes exclusively to `runs\m2`, refuses to run if `runs\m2` exists, and leaves all 18 M0/M1 run files untouched.

---

## Independent Manual Trace of M2 Evidence (`runs/m2/`)

Public fixture (`public_fixture_m2.json`, `instances.linear`): $f(x) = 3x + 7$, `probe_min = -20`, `probe_max = 20`, `query = 41`. Expected: $f(0) = 7$, $f(1) = 10$, $f(41) = 130$. Per-call simulated usage: `sim_tokens = 100`, `sim_cost_microusd = 1000`, `sim_wall_ms = 500`.

### 1. Source Run (`run-m2-source`, `stu-m2-control`, arm `N`)
* **Registration (`stu-m2-control.json`):** `protocol_version = "A2-M2"`, `arm = "N"`, `lesson_sha256 = null`, `lesson_authorization_ref = null`, `manifest_sha256 = 71f9070c...`, caps `actions=12, calls=16, sim_tokens=2000, sim_cost_microusd=250000, sim_wall_ms=300000`.
* **Events (`events.jsonl`, indices `0..4`):** Sequential indices, continuous `prior_sha256` -> `event_sha256` chain (`0000...` -> `09db2f27...` -> `dd9ebf36...` -> `9ba52cec...` -> `127dc70d...` -> `b673a1c4...`). Turn 0 (`probe "0"` -> `output=7`), Turn 1 (`probe "1"` -> `output=10`), Turn 2 (`answer "130"` -> `answer correct`), `TERMINAL` / `COMPLETED` (`actions=3`, `calls=3`, `reason="ANSWER_VERIFIED"`). No `assigned_lesson` on any turn.
* **Receipt (`receipt.json`):** Matches chain head (`b673a1c4...`), inventory `events.jsonl` hash (`95bda067...`), `solved=true`, `lesson_delivered=false`, simulated usage (`300 / 3000 / 1500`), all within caps.

### 2. Lesson Artifact (`lessons/0ee87244b8287f4083efb3f913d10e51bd21179301997e8263e95ec65963aea2.json`)
* **Identity & provenance:** Filename matches inventory SHA-256 (`0ee87244...`). `parent_sha256 = null`, `author_id = "author-public-mock"`, `author_digest = "f7b94fb8..."`.
* **Source binding:** `source_run.run_id = "run-m2-source"`, `source_run.evidence_sha256 = 95bda067...` (matches `run-m2-source/events.jsonl` inventory hash), `source_run.receipt_sha256 = d4b6b953...` (matches `run-m2-source/receipt.json` inventory hash).
* **Text:** Exact match to `public_fixture_m2.json` `lessons.basic.text`.

### 3. Lesson Run (`run-m2-lesson`, `stu-m2-lesson`, arm `K`) vs. Fresh Control (`run-m2-control`, `stu-m2-control`, arm `N`)
* **`stu-m2-lesson.json`:** `arm = "K"`, `lesson_sha256 = 0ee87244...`, `lesson_authorization_ref = "lesson-auth-m2-demo"`, `manifest_sha256 = 9ff6b93c...`.
* **`run-m2-lesson/events.jsonl` (indices `0..4`):**
  * Chain links continuous (`0000...` -> `be90baf4...` -> `47697456...` -> `866ab0f3...` -> `eee77b82...` -> `95b35dbd...`).
  * Turn 0 (`index=1`) observation includes `"assigned_lesson": {"sha256": "0ee87244...", "text": "Probe 0 and 1 first..."}`.
  * Turns 1–2 (`index=2, 3`) have **no** `assigned_lesson` key.
  * Scores `COMPLETED` (`actions=3`, `calls=3`, `solved=true`, `lesson_delivered=true`, usage `300 / 3000 / 1500`). `head_event_sha256` (`95b35dbd...`) and `evidence_sha256` (`c6aedefd...`) match chain and inventory.
  * `export.json` contains allow-listed 21-key receipt and 5 event stubs; **zero lesson text, observations, or raw responses**.
* **`run-m2-control/events.jsonl` (indices `0..4`):**
  * Chain links continuous (`0000...` -> `e2e41787...` -> `c19c0703...` -> `c33f6ebc...` -> `63aea322...` -> `7b2fe6f6...`).
  * **No `assigned_lesson` key** on Turn 0 or any later turn; observations otherwise match `run-m2-lesson` apart from `episode_id`.
  * Scores `COMPLETED` (`actions=3`, `calls=3`, `solved=true`, `lesson_delivered=false`, usage `300 / 3000 / 1500`). `head_event_sha256` (`7b2fe6f6...`) and `evidence_sha256` (`09f5ecc7...`) match chain and inventory. `export.json` is sanitized.
* **No learning claim:** Identical 3-action `COMPLETED` scores occur solely because both runs execute the fixed `solve` mock script; this is plumbing verification, not evidence of learning or transfer.

### 4. Refusals & Windows Session Log (`runs/m2/local_session.txt`)
* Builder-reported Windows Python 3.14.6 session logs 58/58 `unittest` passes (8.463 s, exit 0), idempotent repeat `propose-lesson` (exit 0, `ALREADY_PROPOSED`), unknown lesson registration refused (exit 2, `LESSON_UNKNOWN`), missing authorization ref refused (exit 2, `LESSON_AUTHORIZATION_REF`), unregistered `stu-m2-denied` run refused (exit 2, `STUDENT_NOT_REGISTERED`), and `promote --lesson-sha256 ...` refused (exit 3, `ACCESS_DENIED / OPERATION_NOT_AVAILABLE_IN_M0`). All JSON outputs match archived M2 files verbatim. *(Not independently executed by Gemini.)*

---

## M2 Contract Check Matrix

| M2 Requirement | Status | Evidence / Reference | Notes |
|---|---|---|---|
| Explicit version compatibility; M0/M1 records & exports unchanged | **PASS** (static) | `runner.py` (`PROTOCOL_M2`, `lesson_fields`, `delivery_field`, `export_telemetry`); `test_lessons.py` (`Compatibility`) | M0 records omit M2 keys; M0/M1 exports unchanged |
| Immutable content-addressed lesson artifact & bounds | **PASS** (static) | `runner.py` (`propose_lesson`, `check_lesson_text`, `write_new`); `test_lessons.py` (`Proposals`) | Exclusive `"xb"` write; repeat returns `ALREADY_PROPOSED`; altered file refused, not repaired |
| Source receipt & evidence hash binding + same-root protection | **PASS** (static) | `runner.py` (`propose_lesson`, `load_lesson`); `runs/m2/lessons/0ee87244...json` | Full replay at proposal; file-hash binding in same root thereafter |
| Parent/lineage validation & depth cap | **PASS** (static) | `runner.py` (`load_lesson`, `propose_lesson`, `MAX_LINEAGE=16`); `test_lessons.py` (`test_parent_must_exist_and_be_intact`, `test_lineage_limit`) | Missing/altered ancestor or depth > 16 refused |
| Explicit registration authorization reference (format/binding, not auth) | **PASS** (static) | `runner.py` (`check_manifest`, `with_lesson`); `runs/m2/local_session.txt` | Missing or malformed `lesson_authorization_ref` refused with no files written |
| Enabled arms (`N`, `P`, `K`, `M`, `SP`); no auto-assignment or promotion | **PASS** (static) | `runner.py` (`check_manifest`, `main`); `test_lessons.py` (`Registration`, `LessonCommandLine`) | `O`, `AUTHOR_K`, `AUTHOR_M` refused; `promote` exit 3 |
| Exactly-once initial observation delivery & fresh control | **PASS** (static) | `runner.py` (`make_observation`, `delivery_field`); `run-m2-lesson` & `run-m2-control` `events.jsonl` | `assigned_lesson` on turn 0 only; absent on turns 1+ and on control |
| Hostile lesson text inert (data-only, caps/actions unchanged) | **PASS** (static) | `runner.py` (no new imports, data-only handling); `test_lessons.py` (`test_hostile_lesson_text_is_inert`) | Audit-hook test monitors runner writes only; caps unchanged |
| Replay integrity & forgery detection (incl. legacy M0 lesson arm) | **PASS** (static) | `runner.py` (`verify_evidence`, `assigned_lesson`); `test_lessons.py` (`Forgery`) | 12 resealed forgery subcases + legacy M0 lesson-arm refusal |
| Sanitized export (lesson metadata only, no lesson text) | **PASS** (static) | `runner.py` (`EXPORT_LESSON_KEYS`, `export_telemetry`); `run-m2-lesson/export.json` | No lesson text, `assigned_lesson`, observations, or responses |
| Preservation of 35 prior tests & 18 M0/M1 run files | **PASS** (Lead + static) | Bundle inventory (20 unchanged files); `test_runner.py` & `public_fixture.json` untouched | Lead verified all 20 unchanged hashes |
| Independent runtime execution & cryptographic hash recomputation | **NOT PROVEN** | Static-only review session | Pending Design Lead runtime corroboration |

---

## Adjudication of Claude's Limitations & Scope Deviations

| Limitation / Deviation | Adjudication | Classification |
|---|---|---|
| **Completed-source-only (`status == "COMPLETED"`)** | Acceptable for this narrow M2 mock-plumbing slice (matches strict reading of "completed mock run"). However, learning from mistakes (`UNSOLVED` / `BUDGET_EXCEEDED` runs) is a core learning scenario. | **Accepted for M2**; **Required before relevant learning trials** |
| **Arms `P` and `SP` share `K`/`M` source-run provenance rule** | Acceptable for M2 mock plumbing. Placebo (`P`) and static-prompt (`SP`) arms may require non-episode/operator-authored provenance rather than a prior completed student run. | **Accepted for M2**; **Required before frozen G1 study** |
| **Unauthenticated `lesson_authorization_ref`, `author_id`, `author_digest`, and no external trust anchor** | Format and hash-binding are checked, not cryptographic identity or approval authority; whole-state forgery remains possible by an actor with write access to `runs/`. | **Accepted for M2**; **Required before G1 / contested trials** |
| **Post-proposal source checks verify file hashes only (not full replay)** | `propose_lesson()` performs full `verify_evidence()`, while `load_lesson()` checks only `receipt.json` and `events.jsonl` SHA-256 hashes in the same `runs` root. Good trust-boundary tradeoff for M2 because it blocks file tampering and cross-root copying without coupling `load_lesson()` to the source task `instance` (which will differ in transfer trials). However, post-proposal edits to the source student's registration—or a from-scratch forged lesson pointing at a fake/uncompleted source run—would not be caught by `load_lesson()`. | **Accepted for M2**; **Revisit provenance/trust boundary before G1** |
| **Same-task demo (`linear` -> `linear`) & scripted learner** | Explicitly documented as plumbing only; cannot measure transfer or learning. | **Accepted limitation** (M2) |
| **`propose-lesson` requires `--protocol A2-M2`** | Clean backward-compatibility mechanism keeping M0 plain-command refusal intact. *(Minor CLI quirk: `argv[0] == "propose-lesson" and "--protocol" not in argv` rejects `--protocol=A2-M2` as `ACCESS_DENIED`, failing closed; non-blocking.)* | **Accepted deviation** (minor non-blocking CLI quirk) |
| **Plain-text lesson storage in `lessons/` & `events.jsonl`; shared replay code; deferred D3, D4, timestamps, script-end proof, isolation, real billing/time, promote/hold/stop/recover, real models, private fixtures** | Explicitly out of scope for M2; no scope drift. | **Accepted limitations** (unproven for G1) |

---

## Minor Non-Blocking Observation (Not an M2 Blocker)

* **CLI `--protocol=A2-M2` syntax rejected as `ACCESS_DENIED`:** In `runner.py` (`main()`), `"--protocol" not in argv` checks exact token equality before `argparse` runs, so `runner.py propose-lesson --protocol=A2-M2 ...` fails closed with exit 3 (`OPERATION_NOT_AVAILABLE_IN_M0`) rather than parsing the `=`-joined flag. Not an M2 blocker (fails closed; `README.md` and tests use `--protocol A2-M2`).

---

## Reported Time & Usage

* **Builder (as reported in M2 build receipt):** ~9 minutes elapsed against 30-minute target / 45-minute hard stop; API/package spending: none; Claude subscription usage: unknown; Charlie's intervention: one script run and one reply (time not measured).
* **Reviewer (Gemini):** Static review session only; no API calls, package installs, or code execution; platform usage unknown.

---

## Residual Uncertainty & Gate Stop

* **Residual uncertainty:**
  1. Independent runtime execution of the 58-test suite (`test_runner`, `test_lessons`) and independent negative probes has not yet been performed outside Claude's Windows session and private Linux rehearsal; Design Lead runtime corroboration is pending.
  2. Internal SHA-256 digests (`manifest_sha256`, `instance_commitment`, `payload_sha256`, `event_sha256`, `evidence_sha256`, `receipt_sha256`, `lesson_sha256`) were verified for textual linkage and inventory parity, not cryptographically recomputed by Gemini.
  3. All deferred M0/M1/G1 boundaries remain unproven (external trust anchor, failure-derived lessons, P/SP provenance, private-fixture confidentiality, OS/network isolation, real models/billing/elapsed-time caps, hold/stop/recover, promotion, and calibration).
* **Gate stop:** Stopped at the A2-M2 review gate. No source files were modified, no Drive writes were attempted, and no M3 build or G1 approval is granted.
