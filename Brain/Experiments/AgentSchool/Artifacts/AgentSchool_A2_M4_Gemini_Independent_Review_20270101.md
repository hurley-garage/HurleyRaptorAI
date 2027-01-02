# AgentSchool — A2-M4 Independent Static Review (Gemini)

2027-01-01 Eastern | Reviewer: Gemini | Mode: Static review only (no code execution, no independent binary/SHA-256 hashing) | Scope: Offline mock live operator control (`live.py`) in separate local processes only

## Verdict

**ACCEPT WITH DEFERRED CONDITIONS**

Static review of the self-contained M4 review bundle (`AgentSchool_A2_M4_Gemini_Static_Review_Assignment_Bundle_20270101.md`) confirms that `live.py` and `test_live.py` satisfy the narrow A2-M4 separate-process offline mock contract with no M4 blockers, no regressions to M0–M3, and no scope drift. Single-writer OS locking, atomic exclusive file publication, separation of request submission from worker event writing, stop-over-hold precedence, safe boundary acknowledgment, crash-to-`AMBIGUOUS`/`INTERRUPTED` handling, sanitized receipts/status, and all 17 new tests + 5 delivered runs are sound on static inspection.

Acceptance is conditioned on:

1. **Pending independent runtime & cryptographic corroboration:** Gemini performed static text inspection only—no code was executed, no independent negative probes were run, and no SHA-256 digests were cryptographically recomputed in this session. Lead runtime execution of the 104-test suite and evidence checks remains required.
2. **Deferred G1 / pre-real-learner boundaries:** Local mock process termination is not live provider cancellation, authenticated operator identity, external tamper-evident trust anchor, or verified OS crash/power-loss durability (**T07 remains partial**). All prior deferred items (real models/billing/elapsed-time caps, learner OS/network isolation, private-fixture confidentiality, failure-derived lessons, P/SP provenance, D3/D4, `promote`) remain unproven.

This review does **not** authorize M5, certify G1, or support any learning, isolation, spending, Raptor-comparison, or production-readiness claim.

---

## Verification Boundary: Lead Checks vs. Gemini Static Review

| Check | Performed By | Method & Scope | Status |
| --- | --- | --- | --- |
| Raw M4 ZIP (`7d4290aa...`, 157,994 bytes) & receipt (`b570bc1e...`, 28,873 bytes); all 131 member SHA-256 hashes; path safety; P-M3-01 modes (`0644` files / `0755` empty dirs); M3 parity (72 identical, 2 changed, 57 new) | Design Lead (ChatGPT) | Binary download & archive inspection (reported in bundle header) | Verified by Lead (not re-hashed by Gemini) |
| Static review of `live.py`, `test_live.py`, `README.md` diff, `run_local.cmd` diff, embedded M4 requirements & receipt narrative | Reviewer (Gemini) | Line-by-line static inspection of attached bundle | Completed by Gemini |
| Independent manual trace of all 5 delivered M4 runs (`whole`, `held`, `stopped`, `killed`, `between`), `run-m4-source`, lesson, students, requests, and Windows session log | Reviewer (Gemini) | Manual trace of indices, hash linkage, PIDs, observations, counts, usage, receipts, and refusals | Completed by Gemini |
| Cryptographic SHA-256 recomputation (`event_sha256`, `payload_sha256`, `request_sha256`, `next_observation_sha256`, etc.) | None in this session | No hashing runtime available to Gemini | **NOT PROVEN** (by Gemini) |
| Independent runtime execution of 104 bundled tests & negative probes | Pending (Design Lead) | Static review only; no Windows or Linux execution claimed by Gemini | **NOT PROVEN** (runtime) |

---

## 1. Requirements Mapping & Concurrency / Race Analysis (`live.py`)

* **Separate explicit protocol & preservation:** `live.py` is standalone and requires `--protocol A2-M4` on every command (`start`, `recover`, `status`, `request`, `stop`, `release-barrier`). Unsupported commands (`promote`, etc.) fail closed with exit 3 (`OPERATION_NOT_AVAILABLE_IN_M4`). `runner.py`, `control.py`, `test_runner.py`, `test_lessons.py`, `test_control.py`, both fixtures, and all 65 prior run files are byte-identical to M3 (Lead-verified). Shared `episodes/<run_id>` prevents cross-program ID reuse.
* **Single-writer OS lock (`Writer`, `try_lock`, `worker_active`):**
  * Uses `msvcrt.locking(fd, LK_NBLCK, 1)` on Windows and `fcntl.flock(fd, LOCK_EX | LOCK_NB)` on POSIX, held on `writer.lock` for the full lifetime of `start()`, `recover()`, and `stop()`. OS frees the lock on worker death.
  * `Writer.__enter__` retries for `LOCK_WAIT = 2.0s` before refusing with `ACCESS_DENIED / WORKER_ACTIVE` (outlasting brief `status` lock probes).
* **Atomic exclusive publication (`publish`) & temp-file scan safety:**
  * Writes to `folder / f"tmp-{os.getpid()}-{path.name}"`, flushes and `fsync`s, then publishes via `os.rename()` (Windows, fails if target exists) or `os.link()` + `os.unlink()` (POSIX, fails if target exists).
  * **Directory-scan race check:** Because `temp` is created in `episodes/<run_id>/`—**outside** `live/`, `requests/`, and `barriers/`—concurrent `iterdir()` scans in `load()`, `work()`, and `request_ids()` never see partial `tmp-*` files.
* **Request submission vs. worker decision & boundary invariants:**
  * `submit()` validates format, checks `worker_active(folder)`, enforces `len(request_ids(folder)) < MAX_REQUESTS`, and publishes `requests/<request_id>.json` exclusively (`DUPLICATE_REQUEST_ID` on collision), returning `acknowledged: False`.
  * `work()` scans `requests/` only at `phase == "BETWEEN"`, commits `REQUEST_DECIDED` (binding `request_sha256`, `ACCEPTED` or `REJECTED` + reason), then obeys `chosen(state)` where `stop` outranks `hold` (`superseded` records any superseded hold).
  * `advance()` enforces `need(request is None, "ACKNOWLEDGED_REQUEST_NOT_OBEYED")` on `CALL_STARTED` and `TERMINAL`, preventing any call from starting after an accepted request until authorized `RECOVERED`.
  * Solved-first: `decide()` rejects requests arriving during the solving call with `EPISODE_ALREADY_SOLVED`, preserving `COMPLETED`.
  * Stale requests: `segment` resets on `RECOVERED`, so checkpoints from prior segments are rejected as `STALE_CHECKPOINT`.
* **No arbitrary tools or executable learner surfaces:** `live.py` imports only stdlib modules (`json`, `os`, `re`, `sys`, `time`, `Path`, `msvcrt`/`fcntl`) plus `control` and `runner`. No `subprocess`, `socket`, `eval`, `exec`, `os.system`, or `os.kill`.
* **Race analysis (non-blocking / deferred boundaries):**
  1. **Submit vs. worker exit:** A request can pass `worker_active()` just before the worker exits; it lands in `requests/` as an undecided request (listed in `status()["undecided_requests"]`) and has no effect.
  2. **Submit vs. last queue scan:** A request published after `work()` scans `requests/` but before `CALL_STARTED` is committed takes effect after that call finishes (explicitly documented; no instantaneous interruption claimed).
  3. **Crash between `REQUEST_DECIDED(ACCEPTED)` and `HELD`:** Leaves `phase == "BETWEEN"` with no active worker -> `status` reports `INTERRUPTED`; recovery is refused (`NOT_HELD:INTERRUPTED`); `stop` is permitted.
  4. **Concurrent `submit()` at `MAX_REQUESTS - 1` (Minor non-blocking observation — see Findings F1).**
  5. **Transient `status()` race:** If a worker dies between `before = worker_active(folder)` and `load()`, `status()` transiently reports `RUNNING` once; the next `status()` reports `AMBIGUOUS`/`INTERRUPTED`. Read-only and harmless.

---

## 2. Independent Trace of All Five Delivered M4 Runs (`runs/m4/`)

Fixture `linear`: $f(x) = 3x + 7$, `probe_min = -20`, `probe_max = 20`, `query = 41` ($f(0)=7, f(1)=10, f(41)=130$). Per-call simulated usage: `100` tokens, `1000` microusd, `500` ms.

* **Setup:** `stu-m2-control` (`arm="N"`, `71f9070c...`) completed `run-m4-source` (`actions=3, calls=3, solved=true`, `evidence_sha256=a923465e...`). Lesson `33ea6c94...json` binds `run-m4-source`. `stu-m2-lesson` (`arm="K"`, `lesson_sha256=33ea6c94...`, `lesson_authorization_ref="lesson-auth-m4-demo"`, `manifest_sha256=9a20f39a...`) is used for all 5 live runs under `authorization_ref="control-auth-m4-demo"`.

| Run | Worker PID(s) | Events (`0000`..`N`) | Textual Chain Continuity | Counts / Usage / Unreconciled | Lesson Delivered | Terminal / Receipt / Log Match |
| --- | --- | --- | --- | --- | --- | --- |
| `run-m4-whole` | `16032` | `0000`–`0007` (8) | Continuous (`0000...` -> `ab725e81`) | `3/3`, `300/3000/1500`, `0` | `true` (turn 0 only) | `COMPLETED`, matches `live_receipt.json` & log |
| `run-m4-held` | `12300`, `20700` | `0000`–`0011` (12) | Continuous (`0000...` -> `a1329ec2` \[HELD\] -> `0c922476` \[RECOVERED\] -> `09bd2595`) | `3/3`, `300/3000/1500`, `0` | `true` (turn 0 only; absent on turns 1–2) | `COMPLETED`, `holds=1, recoveries=1`; matches `run-m4-whole` on all observations/results/score |
| `run-m4-stopped` | `19684` | `0000`–`0006` (7) | Continuous (`0000...` -> `0dcc6e62`) | `2/2`, `200/2000/1000`, `0` | `true` (turn 0 only) | `STOPPED`, `solved=null, stops=1`; `recover` (PID `25220`) exit 3 `NOT_HELD:STOPPED` |
| `run-m4-killed` | `20656` (killed, exit 1) | `0000`–`0004` (5) | Continuous (`0000...` -> `ab5eef65` \[CALL_STARTED\] -> `37a7e517` \[STOP_COMMAND, PID `3244`\]) | `1/1`, `100/1000/500`, `1` | `true` (call 0 finished; call 2 lost) | `AMBIGUOUS` -> `recover` (PID `17180`) exit 3 -> `STOPPED` (`lost_call=true`, `unreconciled_calls=1`) |
| `run-m4-between` | `2848` (killed, exit 1) | `0000`–`0002` (3) | Continuous (`0000...` -> `adc04ad1` \[CALL_FINISHED\]) | `1/1`, `100/1000/500`, `0` | `true` (call 0 finished) | `INTERRUPTED` (no receipt); `recover` (PID `12672`) exit 3 `NOT_HELD:INTERRUPTED` |

* **Request correlation & `HELD` commitment:**
  * `run-m4-held`: `req-hold.json` (PID `9396`, `checkpoint=79c291c9...` = `0003.json` `CALL_STARTED`) -> `0005.json` `ACCEPTED` (`93f37914...`); duplicate `req-hold` (PID `15656`) exit 2 (`DUPLICATE_REQUEST_ID`); `req-wrong.json` (PID `5332`, `control-auth-wrong`) -> `0006.json` `REJECTED / AUTHORIZATION_REF` (`2f6b1150...`); `0007.json` `HELD` (`actions=2, calls=2, remaining_actions=10, next_observation_sha256=9dc6dd3a...`) matches `0009.json` `CALL_STARTED` (`turn=2, remaining_actions=10, text="output=10"`). *(SHA-256 recomputation of `9dc6dd3a...` and request hashes is **NOT PROVEN** in this static session.)*
  * `run-m4-stopped`: `req-stop.json` (PID `17348`, `checkpoint=8b35c793...` = `0003.json` `CALL_STARTED`) -> `0005.json` `ACCEPTED` (`5648d150...`) -> `0006.json` `STOPPED`.
* **Harness safety & cleanup:** `Bench.kill()` kills only processes in `self.workers` whose PID matches `0000.json`'s `worker_pid`, waits for `writer.lock` release with bounded `LIMIT = 30s`, and `demo()` reports `files_outside_this_run: unchanged=true` (76 files) and `workers_still_running: 0`. `live.py promote` (PID `13904`) exited 3 (`OPERATION_NOT_AVAILABLE_IN_M4`).

---

## 3. Assessment of 17 New Tests & P-M3-01

* **Test quality (`test_live.py`):** 10 `SeparateProcesses` tests and 7 `RecordChecks` tests cover live hold/recover, live stop, killed during/between calls, lock contention (`WORKER_ACTIVE`), stop-outranks-hold + `SAME_KIND_PENDING`, bad/stale requests, call caps with rejected outputs across a live hold, request during solving call, barrier timeout -> `AMBIGUOUS`, damaged/stray request & event files, 12 resealed forgeries (including call-after-acknowledgment), 12 malformed/misdirected request cases, sanitization (confirming `authorization_ref` is now omitted from `live_receipt.json` and `status()`), older-program isolation, and static import/exec checks.
* **Determinism:** Ordering uses `Bench.event()` file presence and `barriers/` release files (with 30s timeout), not arbitrary sleeps as test oracles.
* **P-M3-01:** Lead verified all 131 file modes `0644` and 6 empty directory modes `0755` in the M4 ZIP. Builder reported clean unprivileged Linux extraction (`nobody`) and 104/104 passes (builder-reported; not independently executed by Gemini).

---

## 4. Findings (Non-Blocking / Deferred — Zero M4 Blockers)

### F1 — Unsynchronized `MAX_REQUESTS` check in `submit()` (Low / Non-blocking for M4)

* **Location:** `live.py`, `submit()` (`need(len(request_ids(folder)) < MAX_REQUESTS, ...)`).
* **Hypothesis:** Because `submit()` does not hold a lock, two concurrent `submit()` processes at 31 existing requests can both pass `< 32` and publish distinct `request_id` files, leaving 33 files in `requests/`. The worker's next `request_ids(folder)` call then raises `INTEGRITY_FAILURE / REQUEST_FILES`, aborting the worker cleanly (fail-closed) and leaving the run `INTERRUPTED`.
* **Smallest future fix:** Either tolerate `> MAX_REQUESTS` in `work()` by rejecting excess requests, or serialize `submit()` with a separate `requests.lock` if concurrent operator floods are in scope before G1.

### F2 — Orphan `tmp-<pid>-*` file on non-`FileExistsError` failure in `publish()` (Low / Non-blocking for M4)

* **Location:** `live.py`, `publish()`.
* **Hypothesis:** If `os.link()` or `os.rename()` fails with an `OSError` other than `FileExistsError` (e.g., `PermissionError` after 50 retries or a filesystem lacking hard links), `temp` is not unlinked. Because `temp` lives in `episodes/<run_id>/` (outside `live/` and `requests/`), it does not corrupt event or request scans, but leaves an orphan file.
* **Smallest future fix:** Unlink `temp` in a `finally:` or `except BaseException:` block when publication did not succeed.

### F3 — Known deferred boundaries (Accepted for M4; required before real learners / G1)

* **Replay verifier & mock script fidelity:** `load()` validates legal parsed actions and scores, not exact match to `state["script"][calls]` (shared with M0–M3; only affects an attacker with write access to trusted storage).
* **Live provider & crash durability:** Local mock process kill is not real provider cancellation, reconciled billing for `unreconciled_calls`, or verified OS crash/power-loss directory durability (`fsync` is on files, not parent directories). **T07 remains partial.**
* **Identity & trust anchor:** `authorization_ref` and PIDs are unauthenticated; whole-state rollback (deleting newest events + `live_receipt.json`) remains possible with local file access.
* **Test aids in CLI:** `--barrier` and `release-barrier` are exposed in `live.py` and must be removed or gated before production/G1 use.

---

## Review Time, Limitations & Gate Stop

* **Actual review time:** \~12 minutes elapsed.
* **Limitations:** Static text review only; no code execution, no independent Windows/Linux retest, and no cryptographic SHA-256 recomputation performed by Gemini. All sections of the self-contained M4 bundle were read completely (no missing scope).
* **Delivery boundary:** Direct write to `G:` / Google Drive is unavailable in this session; this review is delivered as a downloadable Markdown file for placement at `G:\My Drive\RaptorCollaboration\Brain\Experiments\AgentSchool\Artifacts\AgentSchool_A2_M4_Gemini_Independent_Review_20270101.md`.
* **Gate stop:** Stopped at the A2-M4 review gate. No builder files modified, no Drive writes performed, and no M5 or G1 approval granted.