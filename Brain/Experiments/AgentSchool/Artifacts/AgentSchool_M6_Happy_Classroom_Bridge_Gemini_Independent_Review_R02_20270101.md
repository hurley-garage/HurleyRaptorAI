# The Wondertank — M6 Happy Classroom Bridge (Class 002) — Gemini Independent Review (R02)

2027-01-01 Eastern | Reviewer: Gemini | Supersedes R01 packaging-blocked verdict (original R01 preserved) | Mode: Independent static code/test/evidence review + cryptographic SHA-256 verification of all 6 delivered event logs (no local repo execution, no binary ZIP extraction) | Scope: Offline classroom bridge (`happy_class.py`, `happy_class_demo.py`, `test_happy_class.py`, `run_happy_class.cmd`) against approved bridge assignment only (not superseded R01 controlled learning study)

## Verdict (Offline Scope)

**ACCEPT WITH DEFERRED CONDITIONS**

**Offline Blockers:** **None.** The R01 review-access blocker (**B1**, unreadable binary ZIP) is fully resolved by the Lead's readable review bundle (`AgentSchool_M6_Happy_Classroom_Bridge_Gemini_Review_Bundle_20270101.md`), which supplied all 17 new files plus `classroom_fixture.json`.

Independent static inspection of all 4 new source/launcher files, all 17 new tests, `runs/m6/local_session.txt`, all 6 rendered `class.html` pages, and independent cryptographic SHA-256 verification of all 40 events across all 6 `events.jsonl` logs confirms that the offline bridge cleanly satisfies every requirement of the approved M6 bridge assignment with **no offline blockers, no modifications to M0–M5 files or evidence, and no scope expansion**.

Acceptance is conditioned on:

1. **Verification boundary (static + hash review vs. runtime/binary checks):** Gemini inspected all 17 new files in full and cryptographically verified all 6 `events.jsonl` chains (40 events, all `payload_sha256`, `event_sha256`, `raw_sha256`, `puzzle_commitment`, file SHA-256s, and HTML head hashes). Gemini did **not** run the 132-test suite, run `happy_class_demo.py` / `happy_class.py check`, or inspect the raw binary ZIP (`acf5f7d8...`) and its 156 unchanged M5 members. Those runtime and binary-archive checks rely on the Design Lead's independent Linux Python 3.12.16 validation (`AgentSchool_M6_Happy_Classroom_Bridge_Lead_Validation_20270101.md`, PASS) and Charlie's Windows Python 3.14.6 run.
2. **Pre-live attendance & deferred safety boundaries remain open:** This signs off the **offline synthetic bridge** only. Neither real Happy nor Raptor was contacted, and the 6 Raptor C#/XAML source files cited in Claude's receipt were not included in the archive or independently inspected. All M4, M5, and G1 deferred gates remain open; no live Happy run, spending, Raptor/Git edit, lesson promotion, or learning claim is authorized.

---

## Verification Boundary: Gemini Checks vs. Lead Checks

| Check | Performed By | Method & Scope | Status |
| --- | --- | --- | --- |
| Approved bridge assignment, Claude build receipt, Lead validation receipt, and R02 readable review bundle | Reviewer (Gemini) | Full-text read from Drive | Verified |
| Line-by-line static review of `happy_class.py`, `happy_class_demo.py`, `test_happy_class.py`, `run_happy_class.cmd`, and `classroom_fixture.json` | Reviewer (Gemini) | Static code & contract inspection | Completed by Gemini |
| Inspection of `runs/m6/local_session.txt` and all 6 rendered `runs/m6/classes/*/class.html` pages | Reviewer (Gemini) | Static inspection of logs, test counts, CSP, labels, `data-*` attributes, and head hashes | Completed by Gemini |
| Cryptographic SHA-256 verification of all 6 `events.jsonl` logs (40 events total) | Reviewer (Gemini) | Independent Python `hashlib.sha256` recomputation (`index`, `prior_sha256`, `payload_sha256`, `event_sha256`, `raw_sha256`, `puzzle_commitment`, file SHA-256 vs. manifest, and `Record SHA-256` in `class.html`) | **Verified (40/40 events & 6/6 file/head hashes matched)** |
| Raw binary ZIP (`acf5f7d8...`, 259,052 bytes) vs. M5 ZIP (`974c09a1...`), 156 unchanged M5 members, 17 new members, 132/132 unittest execution, 12 `check` replays, independent stdlib checker, HTML tamper probe | Design Lead (ChatGPT) | Clean Linux Python 3.12.16 extraction (reported in Lead validation) | Verified by Lead (not re-executed by Gemini) |
| Windows double-click launch (`run_happy_class.cmd`) & browser rendering | Human (Charlie) | Windows Python 3.14.6 (`runs/m6/local_session.txt`) | Reported by Charlie & Lead |
| Read-only claims about 6 Raptor C#/XAML source files | Builder (Claude) only | Not included in ZIP or bundle | **NOT INDEPENDENTLY VERIFIED** |

---

## 1. Re-Evaluation of R01 Blocker & M5 Preservation

* **R01 Blocker B1 Resolved:** All 17 new files from the verified ZIP were provided in readable text form in the R02 review bundle, enabling full independent inspection. The original R01 review file is preserved unchanged.
* **Additive-Only M5 Preservation:** Only 4 new source/launcher files (`happy_class.py`, `happy_class_demo.py`, `test_happy_class.py`, `run_happy_class.cmd`) and 13 new evidence files under `runs/m6/` were added. `runs/m6/local_session.txt` confirms all 115 prior M0–M5 tests passed (35.356 s, exit 0), `classroom.py check --runs-dir runs\m5\class` returned `REPORT_MATCHES_EVIDENCE` (exit 0), and `test_classroom.py hashes runs\m6` recorded 160 files (156 unchanged M5 files + 4 new files). Lead confirmed byte-identity of all 156 M5 files against the M5 ZIP.

---

## 2. Independent Static Assessment of Bridge Implementation (`happy_class.py` & `happy_class_demo.py`)

* **Scope & Reuse:** Standard-library only (`json`, `re`, `sys`, `uuid`, `datetime`, `html.escape`, `pathlib`) plus direct reuse of unchanged M0–M5 helpers (`runner.py`, `classroom.py`, `classroom_view.py`). No network, subprocess, or Raptor filesystem access exists in `happy_class.py` or `happy_class_demo.py` (guarded by `test_bridge_has_no_network_process_or_raptor_access`).
* **Classroom Ownership:** `plan()` loads the M5 fixture, computes the teacher's worked example on puzzle `first` ($3x+7$) via `r.evaluate`, and presents puzzle `unfamiliar` ($-4x+9$, probe range `-10..10`, query `25`, answer `-91`) to the student. `message_text()` never reveals the answer or suggests a move.
* **Event Correlation & Strict Reply Validation (`read_reply`):**
  * Each outbound `SENT` message gets a fresh UUID (`new_id()`), and `check()` enforces uniqueness across the log (`MESSAGE_ID_REUSED`).
  * Replies are strictly validated as bounded UTF-8 JSON (`<= 4,096` bytes, `r.strict_json` rejecting duplicate keys, NaN/Infinity, and extra text such as copied chat labels) with exact key set `{"version", "id", "replyTo", "source", "target", "type", "time", "data"}` and `version == "1.0"`.
  * Enforces ASCII `MESSAGE_ID` regex, rejects reused accepted reply IDs (`DUPLICATE_REPLY`), requires exact `replyTo == event["id"]` (`WRONG_REPLY_TO`), exact `source == "happy"` / `target == "wondertank-classroom"` (`WRONG_ADDRESS`), `type in ("probe", "answer")` (`UNKNOWN_TYPE`), UTC ISO-8601 `time` (`TIME_NOT_UTC`), and exact `data == {"argument": <r.ARGUMENT>}` (`ARGUMENT`).
  * `test_message_format_fits_happys_existing_contract` verifies zero overlap between `REPLY_KEYS` and Raptor's command fields (`messageid`, `correlationid`, `command`, `from`, `routeto`, `tag`, `jobsheet`, `payload`).
* **Fail-Closed Dispatch, Stop, and Error Handling:**
  * Rejected replies are logged (`status: "REJECTED"`), score nothing, do not advance turns, keep `state.waiting = True`, and pass `text = None` to `transport.exchange(None)` so no new message is sent. The 3rd rejected reply ends the class (`STOPPED / TOO_MANY_REJECTED_REPLIES`, `solved: null`).
  * `stop()` is checked before every dispatch/poll and terminates cleanly (`STOPPED / OPERATOR_STOP`, `solved: null`) with zero further sends.
  * Every `SENT` event is durably written (`EventLog.add` with `flush` + `fsync`) **before** `transport.exchange(text)` is invoked. Any transport exception (`INFRA_ERROR / TRANSPORT_ERROR`) or `None` return (`INFRA_ERROR / NO_REPLY`) ends the class immediately with `unanswered_message: true` and no retry.
  * An interrupted/crashed class without an `END` event is refused by `check()` (`CLASS_UNFINISHED`), and `hold_class()` refuses to overwrite or resume an existing directory (`CLASS_EXISTS`).
* **Synthetic Labeling & Offline Guard:**
  * `hold_class()` refuses any transport whose `.label != "OFFLINE/SYNTHETIC"` (`ACCESS_DENIED / LIVE_TRANSPORT_NOT_AUTHORIZED`) before creating any files.
  * CLI `main()` allows only `check` and refuses `attend`, `live`, `run`, etc. with exit 3 (`OPERATION_NOT_AVAILABLE_IN_M6`).
  * Every `START`/`END` event and every rendered `class.html` carries `"OFFLINE/SYNTHETIC"` (`"OFFLINE/SYNTHETIC: a stand-in student, not Happy"` and `"What it does not show: Happy or Raptor. Neither was contacted."`).
* **Evidence-Derived Scoring & Tamper Detection (`check` & `render`):**
  * `check()` replays `events.jsonl` through a fresh `State()`, verifying hash chain linkage, canonical payload equality (`NOT_AS_RECOMPUTED`), and byte-for-byte HTML agreement (`PAGE_DIFFERS_FROM_EVIDENCE`).
  * `render()` emits a script-free offline HTML page (`Content-Security-Policy: default-src 'none'; style-src 'unsafe-inline'`) with `html.escape()` on all dynamic text.
* **Test Suite Coverage (`test_happy_class.py`):** All 17 tests meaningfully exercise happy path with wrong-then-correct answer and teacher feedback, 1:1 message correlation, all 9 rejection categories (including unpaired surrogates, deeply nested JSON, duplicate keys, chat-label prefixes, injection strings, non-UTC timestamps), duplicate replies and reused reply IDs, 3-strike stop, 4-turn limit, operator stop at 0/1/2, transport error/silence, pre-delivery logging & non-resumable crash, live-transport refusal, HTML-to-log agreement, XSS resistance, resealed forgery detection (10 distinct forged-chain mutations + HTML tamper), Raptor field non-overlap, static source-isolation check, and CLI refusals.

---

## 3. Independent Cryptographic Verification of Delivered Evidence

Gemini independently hashed and chain-verified all 6 archived `events.jsonl` logs from the bundle using Python `hashlib.sha256` against the manifest and `class.html` pages:

| Class | Events | File SHA-256 vs. Manifest | Hash Chain & `raw_sha256` | Head SHA-256 vs. `class.html` | Outcome (`status` / `reason` / `turns` / `wrong` / `rejected`) |
| --- | ---: | --- | --- | --- | --- |
| `visit` | 10 | Match (`5be30376...`) | 10/10 Valid | Match (`df2c25b4...`) | `COMPLETED` / `ANSWER_VERIFIED` / 4 / 1 / 0 |
| `mixups` | 10 | Match (`fbd2d49c...`) | 10/10 Valid | Match (`65a51278...`) | `COMPLETED` / `ANSWER_VERIFIED` / 3 / 0 / 2 |
| `wrong-message` | 6 | Match (`221202da...`) | 6/6 Valid | Match (`146457cc...`) | `STOPPED` / `TOO_MANY_REJECTED_REPLIES` / 0 / 0 / 3 |
| `stop` | 6 | Match (`7e9c4d7e...`) | 6/6 Valid | Match (`e6399544...`) | `STOPPED` / `OPERATOR_STOP` / 2 / 0 / 0 |
| `no-reply` | 5 | Match (`62c5369f...`) | 5/5 Valid | Match (`90814b8c...`) | `INFRA_ERROR` / `NO_REPLY` / 1 / 0 / 0 |
| `delivery-error` | 3 | Match (`0204101a...`) | 3/3 Valid | Match (`6a987346...`) | `INFRA_ERROR` / `TRANSPORT_ERROR` / 0 / 0 / 0 |

* All 6 `START` events match the independently recomputed `puzzle_commitment` for `unfamiliar` (`ee102ddcfc14569903d30cff6b25db1bd9341e3fab362921320c4e81559ebaa7`).
* All arithmetic in `visit` and `mixups` matches $-4x+9$ (`probe 1 -> 5`, `answer 125 -> incorrect`, `probe 0 -> 9`, `answer -91 -> correct`), and teacher feedback in `visit` turn 3 accurately reflects `"You answered after 1 look."`.

---

## 4. Non-Blocking Observations (Offline Scope)

1. **Multi-wrong-answer edge case in reused M5 feedback helper:** `make_event()` calls unchanged `classroom.feedback({"solved": False, "turns": turns})`, which counts probes only *before the first `"answer"`*. If a student answered wrong on turn 1 (0 looks), probed on turn 2 (1 look), and answered wrong again on turn 3, turn 4's feedback would still say `"after 0 looks"` rather than 1. Minor and non-blocking (direct consequence of reusing M5's `classroom.feedback` unchanged as requested).
2. **`used_ids` tracks accepted reply IDs only:** Reusing a rejected reply's ID is still rejected for whatever defect it had (and still counts toward `MAX_REJECTED = 3`), so this poses no scoring or correlation defect.
3. **`TOO_LONG` raw omission in `check()`:** `check()` validates `TOO_LONG` transitions using a synthetic `MAX_REPLY_BYTES + 1` placeholder and copies the logged `raw_sha256` (intentional trade-off so oversized payloads are not written to `events.jsonl`).

---

## 5. Pre-Live Limitations (Distinct from Offline Acceptance)

None of the following block offline bridge acceptance, but all remain prerequisites / explicit risk acceptances before any separately approved live Happy attendance run:

1. **Unverified Raptor source claims:** The 6 Raptor C#/XAML files cited by Claude are not in the ZIP and were not independently verified by the Lead or Gemini. Claims regarding bare-JSON handling (`Empty payload`), `ClearHistory` being commented out, and restarting Raptor to reset `previous_response_id` remain builder-reported only.
2. **Pre-validation command execution in Raptor:** Raptor parses and acts on `[REQUEST_FILE]`, `[APPEND_TO]`, or `[COMMAND]` directives in Happy's reply before the classroom ever receives the pasted text. Asking for bare JSON is an instruction, not an enforcement boundary.
3. **Repository access:** Happy can request files in the local repository (including public M5 fixtures/answer keys), which is acceptable only for a clearly labeled attendance test, never for a learning or evaluation claim.
4. **Unbounded live cost, retries, and cancellation:** Per the builder receipt, `ChatGPTAIService.cs` sets no output-token or spending cap and uses an unread automatic retry helper. The classroom can stop sending new messages, but cannot cancel an in-flight Raptor request (requires Raptor's Stop button).
5. **No live transport or live labels:** A manual copy-and-paste transport with honest non-synthetic labeling requires separate explicit scope approval. Note also that `LABEL = "OFFLINE/SYNTHETIC"` is an offline contract check, not a security boundary against arbitrary transport code.
6. **Deferred M4/M5/G1 gates remain open:** No deferred safety, isolation, billing reconciliation, or scientific calibration gate is passed or waived.

---

## Gate Status

* **Offline Bridge Verdict (R02):** **ACCEPT WITH DEFERRED CONDITIONS** (R01 blocker B1 resolved; zero offline blockers).
* **Original R01 Review:** Preserved unchanged.
* **Live Happy Execution / Spending / Raptor or Git Changes / G1 Freeze / Promotion:** **NOT AUTHORIZED.**
