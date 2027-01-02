# AgentSchool — A2-M0 Independent Static Review (Gemini)

2027-01-01 | Reviewer: fresh Gemini session (not involved in building M0 or authoring its tests) | Mode: Static review only (no code execution, no independent binary hashing) | Scope: Offline public mock only

## Verdict

**ACCEPT M0 WITH DEFERRED CONDITIONS**

Static inspection of all 14 files in the lead-verified text bundle (`AgentSchool_A2_M0_Gemini_Static_Review_Bundle_20270101.md`) supports the narrow A2-M0 offline mock contract: the implementation is minimal, standard-library-only, cleanly structured, enforces strict JSON and action/call/simulated-resource caps prior to learner invocation, prevents replay across process restarts via atomic directory creation, refuses unsupported operations without state change, and produces sanitized allow-listed exports.

Acceptance is conditional on two explicit boundaries:
1. **Unverified runtime & cryptographic checks in this session:** Gemini performed a static text review only—no source code was executed, no independent negative tests were run, and no SHA-256 digests were cryptographically recomputed by Gemini.
2. **Verifier hardening required before M1 / next affected gate:** `verify_evidence()` does not re-check logged counts or simulated usage against manifest caps, does not validate `TERMINAL` payload fields or `receipt["usage"]`, and does not reject arbitrary non-canonical `status` values when `solved` is `None`.

This review does **not** promote to M1, certify G1, or make any learning or Raptor-comparison claim.

---

## Verification Boundary: Lead Checks vs. Gemini Static Review

| Check | Performed By | Method & Scope | Status |
|---|---|---|---|
| Original ZIP download & archive SHA-256 (`2568d033...`) | Design Lead (ChatGPT) | Binary download & hash against Claude build receipt | Verified by Lead (not re-hashed by Gemini) |
| ZIP member path safety (traversal, duplicate names, symlinks) | Design Lead (ChatGPT) | Archive metadata inspection (no code executed) | Verified by Lead (not re-inspected by Gemini) |
| All 14 member byte counts & SHA-256 hashes vs. receipt | Design Lead (ChatGPT) | Binary member hashing; Gemini cross-checked table text against receipt | Verified by Lead; table parity confirmed by Gemini |
| Static code, test, fixture, and evidence inspection | Reviewer (Gemini) | Line-by-line review of rendered text in static bundle | Completed by Gemini |
| Independent logical recomputation (counts, transitions, scoring, chain linkage, export fields) | Reviewer (Gemini) | Manual trace from `public_fixture.json` and raw `events.jsonl` | Completed by Gemini |
| Cryptographic recomputation of internal SHA-256 digests (`manifest_sha256`, `instance_commitment`, `payload_sha256`, `event_sha256`, `evidence_sha256`) | None in this session | No hashing runtime used by Gemini | **NOT PROVEN** (by Gemini) |
| Isolated runtime execution of `test_runner.py` (24 bundled tests) & independent negative tests | None in this session | Static review only; no Windows or Linux execution claimed | **NOT PROVEN** (runtime) |

---

## Independent Logical Recomputation of Delivered Runs

Public fixture (`public_fixture.json`, `instances.linear`): $f(x) = 3x + 7$, `probe_min = -20`, `probe_max = 20`, `query = 41` (outside probe range). Expected values: $f(0) = 7$, $f(1) = 10$, $f(41) = 130$. Simulated per-call cost (`runner.py`, `SIM_PER_CALL`): `sim_tokens = 100`, `sim_cost_microusd = 1000`, `sim_wall_ms = 500`.

### 1. `run-m0-success` (`stu-demo`, `linear`, `solve`)
* **Caps (`stu-demo.json`):** `actions = 12`, `calls = 16`, `sim_tokens = 2000`, `sim_cost_microusd = 250000`, `sim_wall_ms = 300000`.
* **Events (`events.jsonl`, 5 lines, indices `0..4`):**
  * `0`: `START` / `RUNNING`, `prior_sha256 = "0"*64`, `manifest_sha256 = 8c10eecc...` (matches `stu-demo.json`).
  * `1`: `CALL` / `ACCEPTED` (`turn = 0`, `remaining_actions = 12`) -> `probe "0"` -> `"output=7"` ($3 \cdot 0 + 7 = 7$).
  * `2`: `CALL` / `ACCEPTED` (`turn = 1`, `remaining_actions = 11`) -> `probe "1"` -> `"output=10"` ($3 \cdot 1 + 7 = 10$).
  * `3`: `CALL` / `ACCEPTED` (`turn = 2`, `remaining_actions = 10`) -> `answer "130"` -> `"answer correct"` ($3 \cdot 41 + 7 = 130$).
  * `4`: `TERMINAL` / `COMPLETED`, `actions = 3`, `calls = 3`, `reason = "ANSWER_VERIFIED"`.
* **Chain & receipt consistency:** All 5 indices are sequential (`0..4`), every `prior_sha256` matches the preceding `event_sha256` textually, `head_event_sha256` (`d631b7bd...`) matches event 4, `evidence_sha256` (`2d9ad4e4...`) matches the bundle/receipt SHA-256 of `events.jsonl`. Simulated usage (`300` tokens, `3000` microusd, `1500` ms) equals $3 \times \text{SIM\_PER\_CALL}$.
* **Cap compliance:** **Within caps** (3/12 actions, 3/16 calls, 300/2000 sim_tokens, 3000/250000 sim_cost_microusd, 1500/300000 sim_wall_ms).
* **Export (`export.json`):** Contains only `export_type`, `integrity`, allow-listed 17-key `receipt` (omitting `head_event_sha256` and `instance_commitment`), and 5 `{index, operation, status}` event stubs. No observations, raw responses, fixture parameters, or answer leaked.

### 2. `run-m0-denied` (`stu-small`, `linear`, `hostile`)
* **Caps (`stu-small.json`):** `actions = 2`, `calls = 16`, `sim_tokens = 2000`, `sim_cost_microusd = 250000`, `sim_wall_ms = 300000`.
* **Events (`events.jsonl`, 11 lines, indices `0..10`):**
  * `0`: `START` / `RUNNING`, `prior_sha256 = "0"*64`, `manifest_sha256 = 579a284e...` (matches `stu-small.json`).
  * `1..7`: 7 hostile responses (`not json`, extra key `tool`, wrong `episode_id`, action `execute`, Windows path argument, URL argument, action `promote`) -> all 7 `DENIED` with exact reasons (`MALFORMED_JSON`, `KEYS`, `EPISODE_ID`, `UNKNOWN_ACTION`, `ARGUMENT`, `ARGUMENT`, `UNKNOWN_ACTION`). Each incremented `calls` only (`remaining_actions` stayed `2`).
  * `8`: `CALL` / `ACCEPTED` (`turn = 7`, `remaining_actions = 2`) -> `answer "1"` -> `"answer incorrect"` ($1 \neq 130$). `actions = 1`, `calls = 8`.
  * `9`: `CALL` / `ACCEPTED` (`turn = 8`, `remaining_actions = 1`) -> `answer "2"` -> `"answer incorrect"` ($2 \neq 130$). `actions = 2`, `calls = 9`.
  * Step 10 of `hostile` (`answer "130"`) was **not invoked**: `cap_reached(caps, actions=2, calls=9)` returned `"actions"` before `learner.respond()`.
  * `10`: `TERMINAL` / `BUDGET_EXCEEDED`, `actions = 2`, `calls = 9`, `reason = "CAP_ACTIONS"`.
* **Chain & receipt consistency:** All 11 indices are sequential (`0..10`), every `prior_sha256` matches the preceding `event_sha256` textually, `head_event_sha256` (`cd6c0513...`) matches event 10, `evidence_sha256` (`a7e1e3b1...`) matches the bundle/receipt SHA-256 of `events.jsonl`. `solved` is `null`. Simulated usage (`900` tokens, `9000` microusd, `4500` ms) equals $9 \times \text{SIM\_PER\_CALL}$.
* **Cap compliance:** **Within caps** (2/2 actions, 9/16 calls, 900/2000 sim_tokens, 9000/250000 sim_cost_microusd, 4500/300000 sim_wall_ms).
* **Export (`export.json`):** Properly sanitized; no hostile payloads (`win.ini`, `calc.exe`, `example.invalid`, `shell`), observations, or answers appear.

---

## M0 Contract Check Matrix

| M0 Check | Status | Evidence / File Reference | Notes |
|---|---|---|---|
| ZIP hash, member hashes, path safety | **NOT PROVEN** (by Gemini) | Bundle header; `AgentSchool_A2_M0_Claude_Build_Receipt_20270101.md` | Verified by Design Lead (ChatGPT); Gemini confirmed 14/14 table parity only |
| Standard-library-only, no network/exec/shell code | **PASS** (static) | `runner.py` imports (`argparse`, `hashlib`, `json`, `os`, `re`, `sys`, `datetime`, `pathlib`); `os.fsync` only | No `subprocess`, `socket`, `urllib`, `eval`, `exec`, `compile`, `__import__` |
| Operator CLI surface (`register`, `run-episode`, `export-telemetry`) & refusal of unsupported ops | **PASS** (static) | `runner.py` (`main`), `runs/local_session.txt` (`promote` -> exit 3 `ACCESS_DENIED`) | Unsupported commands fail closed before loading fixture or touching `runs/` |
| Registration validation & unique student IDs | **PASS** (static) | `runner.py` (`check_manifest`, `register`, `write_new`, `load_student`) | Checks schema/protocol/arm/mock provider/model prefix/lesson rules/caps; `"xb"` prevents overwrite |
| Strict learner JSON boundary & deny effects | **PASS** (static) | `runner.py` (`parse_action`, `strict_json`, `ARGUMENT`, `MAX_RESPONSE_BYTES=512`) | Rejects duplicate keys, non-finite numbers, extra/missing keys, wrong `episode_id`, unknown actions, non-ASCII/path/URL args; denied call increments `calls` only; no hidden retries |
| Runtime cap enforcement before next call | **PASS** (static) | `runner.py` (`cap_reached`, `run_episode`); `run-m0-denied/events.jsonl` | Checks `actions`, `calls`, and simulated resources before `learner.respond()`; delivered runs did not exceed caps |
| Verifier cap/usage/terminal-status enforcement | **FAIL** (deferred; not M0 blocker) | `runner.py` (`verify_evidence`) | Over-cap logs and inconsistent `usage` or `TERMINAL` payloads can pass `verify_evidence()` (see Defect D1) |
| Deterministic verifier, receipt & JSONL hash chain structure | **PASS** (static) / **NOT PROVEN** (crypto) | `runner.py` (`evaluate`, `EventLog`, `run_episode`, `verify_evidence`); both `events.jsonl` & `receipt.json` | Structure, chain links, counts, and scoring match statically; SHA-256 values not cryptographically recomputed by Gemini |
| Replay protection across process restart & unfinished runs | **PASS** (static) | `runner.py` (`run_episode` atomic `folder.mkdir()`, `verify_evidence` `RUN_INCOMPLETE_NO_RECEIPT`); `runs/local_session.txt` | Duplicate `run-m0-success` in new process logged exit 2 `DUPLICATE_RUN_ID`; incomplete runs cannot replay or export |
| Fresh context per episode | **PASS** (static) | `runner.py` (`run_episode` instantiates fresh `learner_class(script)`, `opening_text`) | No cross-episode transcript passed; `episode_id` derived per `run_id` |
| Simulated usage clearly tagged, no billing/credentials | **PASS** (static) | `runner.py` (`SIM_PER_CALL`, receipt `"simulated": true`, `"billing": "NONE_MOCK_ONLY"`) | No credentials, network calls, or billing claims |
| Sanitized allow-listed telemetry export | **PASS** (static) | `runner.py` (`EXPORT_RECEIPT_KEYS`, `export_telemetry`); both `export.json` files | Allow-listed receipt fields and `{index, operation, status}` events only |
| Bundled `unittest` suite (24/24) & independent negative tests | **NOT PROVEN** (runtime) | `test_runner.py`; `runs/local_session.txt` (builder-reported Windows Python 3.14.6 run) | Tests are well-targeted statically, but were not executed by Gemini |

---

## Defects Identified (Static Inspection)

### D1 — `verify_evidence()` does not enforce caps, simulated usage math, `TERMINAL` payload parity, or canonical terminal status
* **Classification:** **Required before next affected gate** (high priority before M1 or any external/untrusted runner evidence; not an M0 blocker because runtime enforcement in `run_episode()` is sound, delivered runs stayed within caps, and Claude disclosed the cap gap).
* **Location:** `runner.py`, `verify_evidence()` (lines checking `middle`, `actions`, `calls`, `end`, and `receipt`).
* **Reproducible evidence (static):**
  1. `start["payload"]["caps"]` is never read in `verify_evidence()`. A log with 50 accepted actions under `caps["actions"] = 2` (and matching hashes) passes `verify_evidence()` and `export_telemetry()` as `"VERIFIED_AND_RESCORED"`.
  2. `end["payload"]` (`actions`, `calls`, `reason`) is never compared against `receipt["actions"]`, `receipt["calls"]`, and `receipt["stop_reason"]`.
  3. `receipt["usage"]` is never checked against `{"simulated": True, **{k: v * calls for k, v in SIM_PER_CALL.items()}}`.
  4. When `solved` is `False`, `need(solved == (receipt["status"] == "COMPLETED") ... and receipt["solved"] == {"COMPLETED": True, "UNSOLVED": False}.get(receipt["status"]))` accepts any arbitrary string (e.g., `"BOGUS"`) as `receipt["status"]` as long as `end["status"] == "BOGUS"` and `receipt["solved"] is None`.
* **Minimal proposed fix:** In `verify_evidence()`, validate:
  * `caps = start["payload"]["caps"]`, and verify `actions <= caps["actions"]`, `len(middle) <= caps["calls"]`, and for each `k, v` in `SIM_PER_CALL.items()`, `len(middle) * v <= caps[k]`.
  * `receipt["status"] in {"COMPLETED", "UNSOLVED", "BUDGET_EXCEEDED"}`.
  * `end["payload"] == {"actions": actions, "calls": len(middle), "reason": receipt["stop_reason"]}`.
  * `receipt["usage"] == {"simulated": True, **{k: v * len(middle) for k, v in SIM_PER_CALL.items()}}`.
  * If `receipt["status"] == "BUDGET_EXCEEDED"`, verify `cap_reached(caps, actions, len(middle)) is not None` and `receipt["stop_reason"] == "CAP_" + cap_reached(caps, actions, len(middle)).upper()`.

### D2 — `check_instance()` does not validate `probe_min <= probe_max`
* **Classification:** **Required before next affected gate** (low-priority input-validation hardening; not an M0 blocker since `public_fixture.json` uses `-20..20`).
* **Location:** `runner.py`, `check_instance()`.
* **Reproducible evidence (static):** Passing `{"a": 3, "b": 7, "probe_min": 20, "probe_max": -20, "query": 41}` satisfies `not (20 <= 41 <= -20)` and is accepted, creating an unprobable instance.
* **Minimal proposed fix:** Add `or instance["probe_min"] > instance["probe_max"]` to the refusal condition in `check_instance()`.

### D3 — `export_telemetry()` overwrites `export.json` without `write_new()` or `fsync`
* **Classification:** **Accepted limitation** for M0 (decide immutability policy before M1).
* **Location:** `runner.py`, `export_telemetry()`.
* **Minimal proposed fix (if immutability is desired):** Use `write_new()` or atomic temp-file + `os.replace()` with `fsync`.

### D4 — `ARGUMENT` regex accepts `"-0"`
* **Classification:** **Accepted limitation** for M0 (negligible; `int("-0") == 0`).
* **Location:** `runner.py`, `ARGUMENT = re.compile(r"-?(?:0|[1-9][0-9]{0,5})", re.ASCII)`.
* **Minimal proposed fix:** Change to `re.compile(r"(?:0|-?[1-9][0-9]{0,5})", re.ASCII)`.

---

## Assessment of Claude's Known Gaps and Scope Deviations

| Item | Assessment | Classification |
|---|---|---|
| **Gap 1:** Verifier does not recheck logged counts against caps | Confirmed statically; over-cap logs can pass `verify_evidence()`. Actual delivered runs (`run-m0-success`, `run-m0-denied`) did **not** exceed caps. | **Required before next affected gate** (Defect D1) |
| **Gap 2:** Hash chains have no signature or external anchor | Hash chains are tamper-evident only relative to a trusted reference, not proof of honest execution. | **Accepted limitation** (M0); **Required before next affected gate** (G1 private/contested runs) |
| **Gap 3:** Pre-run refusals printed, not persisted to log | Matches narrow M0 slice; no persistent refusal audit trail yet. | **Accepted limitation** (M0); revisit before G1 |
| **Gap 4:** Exported hashes cover guessable content | `instance_commitment` is excluded from `export.json`, but `evidence_sha256` hashes raw `events.jsonl`. | **Accepted limitation** (M0 public mock); **Required before next affected gate** (before private fixtures) |
| **Gap 5:** Audit-hook test covered 16/21 bad responses due to call cap | All 21 were tested for denial; 16/21 monitored under `sys.addaudithook`. | **Accepted limitation** (M0); easy test-loop split in M1 |
| **Gap 6:** Raw logs, answer key, and local username in ZIP | Expected for M0 public evidence; username omitted from this review. | **Accepted limitation** (M0) |
| **Deviation:** No local shell for Claude (`run_local.cmd` run by Charlie) | `run_local.cmd` inspected statically: clean, refuses to overwrite `local_session.txt`, no unexpected commands. | **Accepted deviation** |
| **Deviation:** Builder rehearsal in private Linux workspace (Python 3.13.18) | Clearly separated from Windows Python 3.14.6 local session evidence. | **Accepted deviation** |
| **Deviation:** Broad directory-name search (~3,300 names under `C:\hurley-garage`) | Documented process deviation against no-discovery rule; no files opened or modified; no further discovery needed. | **Accepted deviation** |
| **Deviation:** Parent folder access & reading G0/G1 context docs | Necessary to create new root; read-only context. | **Accepted deviation** |
| **Out-of-scope / unproven G1 items:** Real models, billing, calibration, private custody, OS/account/network isolation, hold/recovery, lessons | Explicitly unbuilt and refused where invoked; not required for M0. | **Accepted limitation** (remains unproven for G1) |

---

## Reported Time & Usage

* **Builder (as reported in build receipt):** ~7 minutes elapsed of 60-minute timebox; API and package spending: none; Claude subscription usage: unknown; Charlie's intervention: one folder approval, one script run, one reply (time not measured).
* **Reviewer (Gemini):** Static review session only; no API calls, package installs, or code execution; model/platform usage not independently metered (unknown).

---

## Residual Uncertainty & Gate Stop

* **Residual uncertainty:** (1) Independent runtime execution of `test_runner.py` and independently authored negative tests (tampered/missing logs, over-cap logs, extra keys, wrong episode, forbidden actions, duplicate runs) has **not** been performed outside the builder's local session. (2) Cryptographic SHA-256 recomputation of internal event-chain and manifest hashes was **not** performed in this static-only session. (3) The design lead's binary ZIP and member-hash verification is relied upon as reported in the static bundle header.
* **Gate action:** Stopped at the A2-M0 review gate. No files were modified, no promotion to M1 was performed, no build was started, and no G1 or learning claims are certified. Ready for lead adjudication.
