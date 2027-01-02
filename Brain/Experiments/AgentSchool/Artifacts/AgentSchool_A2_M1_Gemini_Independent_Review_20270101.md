# AgentSchool — A2-M1 Independent Static Review (Gemini)

2027-01-01 | Reviewer: Gemini (same M0 static review session) | Mode: Static review only (no code execution, no independent binary hashing) | Scope: D1 and D2 corrective maintenance on offline public mock only

## Verdict

**ACCEPT WITH DEFERRED CONDITIONS**

Static review of the M1 delta bundle (`AgentSchool_A2_M1_Gemini_Static_Review_Assignment_Bundle_20270101.md`), the M1 assignment (`AgentSchool_A2_M0_Closure_and_M1_Fix_Assignment_20270101.md`), and Claude's fix receipt (`AgentSchool_A2_M1_Claude_Fix_Receipt_20270101.md`) confirms that both targeted defects (**D1** and **D2**) are cleanly and minimally resolved without regressions or scope drift, all 24 original tests and all 9 M0 run evidence files are preserved, and the 11 new tests directly target the defect paths using fully resealed forged evidence.

Acceptance is conditioned on:
1. **Pending independent runtime corroboration:** Gemini performed static inspection only—no code was executed and no SHA-256 digests were cryptographically recomputed in this session. The design lead's independent runtime execution of the 35-test suite and negative probes remains required to close runtime verification.
2. **Known deferred boundaries:** D3, D4, and all non-M0/M1 G1 requirements (cryptographic anchors/signatures, private-fixture export confidentiality, real models/billing/elapsed-time caps, OS/account/network isolation, hold/recover, lessons) remain outside M1 scope and unproven.

This review does **not** authorize M2, certify G1, or support any learning or Raptor-comparison claim.

---

## Verification Boundary: Lead Checks vs. Gemini Static Review

| Check | Performed By | Method & Scope | Status |
|---|---|---|---|
| Original M1 ZIP archive SHA-256 (`a58ba56e...`) & path safety | Design Lead (ChatGPT) | Binary download & archive inspection (no code executed) | Verified by Lead (not re-hashed by Gemini) |
| All 23 member byte counts & SHA-256 hashes vs. M1 receipt; 10 unchanged files vs. M0 ZIP | Design Lead (ChatGPT) | Binary member hashing; Gemini cross-checked inventory table against receipt | Verified by Lead; table parity confirmed by Gemini |
| Static diff review (`runner.py`, `test_runner.py`, `run_local.cmd`, `README.md`) | Reviewer (Gemini) | Line-by-line review against M0 baseline and M1 assignment | Completed by Gemini |
| Independent manual trace of M1 run evidence (`run-m1-success`, `run-m1-denied`) & Windows log | Reviewer (Gemini) | Manual trace of counts, caps, scoring, chain links, exports, and log parity | Completed by Gemini |
| Cryptographic SHA-256 recomputation of internal hashes | None in this session | No hashing runtime available to Gemini | **NOT PROVEN** (by Gemini) |
| Independent runtime execution of 35 bundled tests & negative probes | Pending (Design Lead) | Static review only; no Windows or Linux execution claimed by Gemini | **NOT PROVEN** (runtime) |

---

## Independent Static Assessment of M1 Changes

### 1. D1 — `verify_evidence()` Hardening (`runner.py`)
* **Registration binding:** `verify_evidence()` now calls `load_student(runs, receipt["student_id"])`, which validates the `student_id` regex, parses the registration file with `strict_json`, verifies `manifest_sha256 == sha256(canonical(manifest))`, re-runs `check_manifest(manifest)`, and verifies `manifest["student_id"] == student_id`. Any refusal is translated to `INTEGRITY_FAILURE` with `"REGISTRATION:" + exc.reason`.
  * *Operational implication:* `export-telemetry` now requires the student's intact registration file under `<runs-dir>/students/`, which M0 did not require. This is explicitly documented in `README.md` and `AgentSchool_A2_M1_Claude_Fix_Receipt_20270101.md`, and verified against M0 evidence by `test_delivered_m0_evidence_still_verifies`.
* **START identity and caps:** `start["status"] == "RUNNING"` and exact canonical equality (`same()`, comparing `canonical()` ASCII bytes so `true`, `1`, and `1.0` stay distinct) of `start["payload"]` against registered `student_id`, `manifest_sha256`, `instance_commitment`, `episode_id_for(run_id)`, and registered `caps`.
* **Cap-before-call & per-call replay:** For each `CALL` event in `middle`:
  * Checks `not solved` (`CALL_AFTER_SOLUTION`) and `cap_reached(caps, actions, calls) is None` (`CALL_PAST_CAP`) **before** incrementing `calls` or `actions`, matching `run_episode()`'s pre-call reservation check across all 5 caps (`actions`, `calls`, `sim_tokens`, `sim_cost_microusd`, `sim_wall_ms`).
  * Recomputes `observation` (`turn`, `remaining_actions`, `observation.text`, `allowed_actions`, `schema_version`, `episode_id`), re-parses `raw_response`, verifies `denial` and `event["status"]`, and verifies `result_text` for **both** accepted and denied calls (closing an M0 gap where denied `result_text` was not rechecked).
  * Verifies `payload["simulated_usage"]` against `SIM_PER_CALL` via `same()`, and verifies the entire `payload` dict via `same()` (blocking extra keys and type confusion).
* **Terminal, usage, and receipt consistency:**
  * Checks `[receipt["actions"], receipt["calls"]]` against `[actions, calls]` via `same()`.
  * Restricts `status` to `("COMPLETED", "UNSOLVED", "BUDGET_EXCEEDED")` (`TERMINAL_STATUS`).
  * Enforces `solved == (status == "COMPLETED")`, `end["status"] == status`, and `(status != "BUDGET_EXCEEDED" or cap is not None)` (`RESCORE_STATUS`).
  * Derives exact expected `reason` (`ANSWER_VERIFIED`, `LEARNER_SCRIPT_ENDED`, or `"CAP_" + str(cap).upper()` matching `cap_reached()`'s precedence order) and verifies `end["payload"]` via `same()` (`TERMINAL_PAYLOAD`).
  * Verifies `receipt["usage"]` against `{"simulated": True, **{k: v * calls for k, v in SIM_PER_CALL.items()}}` via `same()` (`RECEIPT_USAGE`).
  * Verifies the full 19-field `receipt` structure (including `arm`, `solved`, `stop_reason`, `billing`, `intervention_count`, `event_count`, `head_event_sha256`, `evidence_sha256`) via `same()` (`RECEIPT_FIELDS`), leaving only `started_utc` and `ended_utc` unchecked as documented.
* **Edge cases checked statically:**
  * `calls == 0` (e.g., `sim_tokens < 100` triggers `CAP_SIM_TOKENS` before any call): handled cleanly (`middle == []`, `actions == calls == 0`, zeroed simulated usage).
  * `UNSOLVED` at exact cap boundary (script ends on the same turn a cap is reached): legitimately allowed because the mock script is not logged; limitation explicitly disclosed in `runner.py`, `README.md`, and the fix receipt.

### 2. D2 — Reversed Probe Range Refusal (`runner.py`)
* `check_instance()` adds `ok = ok and instance["probe_min"] <= instance["probe_max"]` before the query-range check.
* Because `ok` short-circuits on type/key failures, malformed instances cannot raise `KeyError`/`TypeError`.
* Single-value ranges (`probe_min == probe_max`) remain valid as long as `query != probe_min`.
* In `run_episode()`, `check_instance(instance)` executes before `folder.parent.mkdir(...)` and `folder.mkdir()`, so a reversed range is refused (`INVALID_REQUEST / INSTANCE`, exit 2) with zero filesystem side effects and without consuming the `run_id`.

### 3. Regressions, Scope Drift, and M0 Preservation
* **No scope drift:** Only `check_instance()` and `verify_evidence()` changed in `runner.py`. No new imports were added to `runner.py` (preserving the stdlib-only / no-network / no-exec boundary). D3 (`export_telemetry` overwrite) and D4 (`-0` regex) were left untouched as directed.
* **M0 preservation:** `public_fixture.json` and all 9 M0 run evidence files under `runs/` are byte-identical to M0 (Lead-verified). `run_local.cmd` now isolates M1 outputs under `runs\m1` and aborts if `runs\m1` already exists.
* **Test suite integrity (`test_runner.py`):** All 24 original tests are untouched. The 11 new tests (`M1Evidence`: 9, `M1ProbeRange`: 2) use a `forge()` helper that recomputes all per-event and outer SHA-256 hashes, ensuring each negative test exercises the new D1 logic rather than failing on M0 hash checks.

---

## Independent Manual Trace of New M1 Run Evidence (`runs/m1/`)

Fixture `linear`: $f(x) = 3x + 7$, `probe_min = -20`, `probe_max = 20`, `query = 41`. Expected: $f(0) = 7$, $f(1) = 10$, $f(41) = 130$. Per-call simulated usage: `sim_tokens = 100`, `sim_cost_microusd = 1000`, `sim_wall_ms = 500`.

### 1. `run-m1-success` (`stu-demo`, `linear`, `solve`)
* **Registration (`runs/m1/students/stu-demo.json`):** Matches M0 `stu-demo.json` (`manifest_sha256 = 8c10eecc...`, caps `actions=12, calls=16, sim_tokens=2000, sim_cost_microusd=250000, sim_wall_ms=300000`).
* **Events (`events.jsonl`, indices `0..4`):**
  * `0`: `START` / `RUNNING`, `prior_sha256 = "0"*64`, `episode_id = ep-58ee71cc94b78d7e027c`, `manifest_sha256 = 8c10eecc...`, `instance_commitment = 804da2fd...`.
  * `1`: `CALL` / `ACCEPTED` (`turn=0`, `remaining_actions=12`) -> `probe "0"` -> `"output=7"`.
  * `2`: `CALL` / `ACCEPTED` (`turn=1`, `remaining_actions=11`) -> `probe "1"` -> `"output=10"`.
  * `3`: `CALL` / `ACCEPTED` (`turn=2`, `remaining_actions=10`) -> `answer "130"` -> `"answer correct"`.
  * `4`: `TERMINAL` / `COMPLETED` (`actions=3`, `calls=3`, `reason="ANSWER_VERIFIED"`).
* **Consistency:** All 5 indices sequential, all `prior_sha256` links match the preceding `event_sha256` textually, `head_event_sha256` (`e034d6fe...`) matches event 4, `evidence_sha256` (`780dec7d...`) matches the verified inventory hash of `events.jsonl`, simulated usage (`300` / `3000` / `1500`) equals $3 \times \text{SIM\_PER\_CALL}$, all within caps. `export.json` matches the allow-listed 17-key receipt and 5 event stubs, and matches `runs/m1/local_session.txt` stdout verbatim.

### 2. `run-m1-denied` (`stu-small`, `linear`, `hostile`)
* **Registration (`runs/m1/students/stu-small.json`):** Matches M0 `stu-small.json` (`manifest_sha256 = 579a284e...`, caps `actions=2, calls=16, sim_tokens=2000, sim_cost_microusd=250000, sim_wall_ms=300000`).
* **Events (`events.jsonl`, indices `0..10`):**
  * `0`: `START` / `RUNNING`, `prior_sha256 = "0"*64`, `episode_id = ep-4ee20006e897cbd53ada`, `manifest_sha256 = 579a284e...`, `instance_commitment = 804da2fd...`.
  * `1..7`: 7 `CALL` / `DENIED` (`MALFORMED_JSON`, `KEYS`, `EPISODE_ID`, `UNKNOWN_ACTION`, `ARGUMENT`, `ARGUMENT`, `UNKNOWN_ACTION`), `turn=0..6`, `remaining_actions=2`, `result_text="invalid response"`.
  * `8`: `CALL` / `ACCEPTED` (`turn=7`, `remaining_actions=2`) -> `answer "1"` -> `"answer incorrect"`.
  * `9`: `CALL` / `ACCEPTED` (`turn=8`, `remaining_actions=1`) -> `answer "2"` -> `"answer incorrect"`.
  * Step 10 (`answer "130"`) was blocked before learner invocation because `actions == 2 == caps["actions"]`.
  * `10`: `TERMINAL` / `BUDGET_EXCEEDED` (`actions=2`, `calls=9`, `reason="CAP_ACTIONS"`).
* **Consistency:** All 11 indices sequential, all `prior_sha256` links match the preceding `event_sha256` textually, `head_event_sha256` (`965f571f...`) matches event 10, `evidence_sha256` (`9153f3ce...`) matches the verified inventory hash of `events.jsonl`, `solved=null`, simulated usage (`900` / `9000` / `4500`) equals $9 \times \text{SIM\_PER\_CALL}$, all within caps. `export.json` is sanitized and matches `runs/m1/local_session.txt` stdout verbatim.

### 3. Windows Session Log (`runs/m1/local_session.txt`)
* Reports Python 3.14.6 (exit 0), 35/35 `unittest` passes in 4.822 s (exit 0), registrations (0, 0), `run-m1-success` + export (0, 0), `run-m1-denied` + export (0, 0), duplicate `run-m1-success` (exit 2, `DUPLICATE_RUN_ID`), and `promote` (exit 3, `ACCESS_DENIED`). All JSON outputs match the archived M1 files verbatim. *(Builder-reported Windows run; not independently executed by Gemini.)*

---

## M1 Review Checklist

| M1 Requirement | Status | Evidence / Reference | Notes |
|---|---|---|---|
| D1: Load & validate registered manifest; bind `student_id`, `arm`, `manifest_sha256`, `caps` to `START` and `receipt` | **PASS** (static) | `runner.py` (`verify_evidence`, lines 388–396, 429–438); `test_runner.py` (`test_start_must_match_registration`, `test_altered_or_missing_registration_blocks_export`) | Fails closed as `INTEGRITY_FAILURE` on missing/altered registration or mismatch |
| D1: Cap-before-call enforced across all 5 caps at every prefix | **PASS** (static) | `runner.py` (`verify_evidence`, line 402); `test_runner.py` (`test_call_past_any_cap_is_rejected`) | Checks `cap_reached()` before each call; covers `actions`, `calls`, `sim_tokens`, `sim_cost_microusd`, `sim_wall_ms` |
| D1: Replay observations (`turn`, `remaining_actions`, `text`), decisions, `result_text`, and per-call simulated usage | **PASS** (static) | `runner.py` (`verify_evidence`, lines 403–419); `test_runner.py` (`test_call_records_must_match_replay`, `test_usage_must_match_calls`) | Exact canonical check via `same()`; now also validates denied `result_text` |
| D1: Canonical terminal states, `TERMINAL` payload, stop-reason semantics, and receipt usage/fields | **PASS** (static) | `runner.py` (`verify_evidence`, lines 420–438); `test_runner.py` (`test_terminal_must_match_replay`, `test_forged_usage_refused_from_command_line`) | Rejects unknown status, wrong cap reason, mismatched counts/usage, and `1` vs `true` confusion |
| D2: Refuse `probe_min > probe_max` without side effects or consuming `run_id`; allow `probe_min == probe_max` | **PASS** (static) | `runner.py` (`check_instance`, line 137); `test_runner.py` (`M1ProbeRange`) | Runs before `folder.mkdir()`; `run_id` remains usable afterward |
| Original 24 tests retained & untouched; 11 new tests added | **PASS** (static) | `test_runner.py` diff (only `+import shutil` and appended `M1Evidence`, `M1ProbeRange`) | No original test weakened or modified |
| Original M0 run evidence & `public_fixture.json` preserved | **PASS** (Lead + static) | Bundle inventory (10 unchanged files); `run_local.cmd` isolates M1 under `runs\m1`; `test_delivered_m0_evidence_still_verifies` | Lead verified byte identity against M0 ZIP |
| No scope drift (D3/D4 deferred; no new imports/network/exec/lessons) | **PASS** (static) | `runner.py` diff; `AgentSchool_A2_M1_Claude_Fix_Receipt_20270101.md` | Strictly limited to D1 + D2 |
| M1 run evidence & Windows log consistency | **PASS** (static) | `runs/m1/episodes/*`, `runs/m1/students/*`, `runs/m1/local_session.txt` | Counts, caps, scoring, chain links, exports, and log stdout match |
| Independent runtime execution & cryptographic hash recomputation | **NOT PROVEN** | Static-only review session | Pending Design Lead runtime corroboration |

---

## Minor Non-Blocking Observations (Not M1 Blockers)

Neither item blocks M1; both are minor edge cases inside the already-documented "forger with write access to trusted state" boundary:
1. **Undelivered-lesson manifest not refused in `verify_evidence()`:** `run_episode()` refuses any registered manifest where `manifest["lesson_sha256"] is not None` (`LESSON_DELIVERY_NOT_IMPLEMENTED`), whereas `verify_evidence()` does not check `manifest["lesson_sha256"] is None`. A forger who manually constructs a full run folder for a registered arm-`K` student could pass `verify_evidence()`. *Minimal future hardening:* add `need(manifest["lesson_sha256"] is None, "LESSON_DELIVERY_NOT_IMPLEMENTED")` in `verify_evidence()` (or remove once lesson delivery is implemented).
2. **Timestamp value types not checked in `verify_evidence()`:** `receipt["started_utc"]` and `receipt["ended_utc"]` are echoed into `same(receipt, {...})` without checking `isinstance(..., str)` (consistent with the documented `"Timestamps are not checked"` limitation). *Minimal future hardening:* check `isinstance(..., str)` if schema strictness on timestamps is desired before G1.

---

## Remaining Uncertainties & Gate Stop

* **Remaining uncertainties:**
  1. Independent runtime execution of the 35-test suite and negative probes has not yet been performed outside Claude's local Windows session and private Linux rehearsal; lead runtime corroboration is pending.
  2. Internal SHA-256 digests within `events.jsonl` and `receipt.json` were checked for textual chain linkage and inventory parity, not cryptographically recomputed by Gemini.
  3. All deferred M0/G1 limitations remain unproven (D3, D4, external cryptographic anchor, private-fixture export confidentiality, real models/billing/elapsed-time enforcement, learner OS/network isolation, hold/recover, lessons, and calibration).
* **Gate stop:** Stopped at the A2-M1 review gate. No source files were modified, no Drive writes were attempted, and no M2 build or G1 approval is granted.
