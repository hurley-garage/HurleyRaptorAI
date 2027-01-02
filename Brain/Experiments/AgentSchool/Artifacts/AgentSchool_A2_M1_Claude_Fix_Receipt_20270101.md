# AgentSchool A2-M1: Claude fix receipt
2027-01-01 | Builder: Claude (Opus 5.6) | Authorization: Charlie, scoped M1 corrective maintenance (D1 and D2 only)

**Builder self-test status: PASS. This is NOT independent acceptance.**

## Result

- Local root: `C:\hurley-garage\AgentSchool-PilotA`
- Platform: Charlie's Windows PC, Python 3.14.6, `C:\Users\Charlie Hurley\AppData\Local\Programs\Python\Python314\python.exe`
- Command: `python.exe -B -m unittest -v test_runner`, run by Charlie through `run_local.cmd`
- Result: 35 tests run, 35 passed, 4.822 s, exit code 0. This is the 24 original tests plus 11 new ones.
- Source on the PC after the run is byte-identical to the source that was delivered.
- The fix/retest cycle was not needed: no test failed on the fixed code.

## Baseline check before editing

All 14 local files, including `runner.py` and `test_runner.py`, matched the M0 receipt hashes. The M0 receipt and ZIP on Drive
matched `5b5d438b...` and `2568d033...`.

## What changed

| File | Change | M0 SHA-256 |
|---|---|---|
| `runner.py` | D1 in `verify_evidence()`, D2 in `check_instance()`. No other function changed. | `652f7158b7cd763ac9c1ac8f86ab9ddb4b577c2f01e50cb767894c142f233ce2` |
| `test_runner.py` | 11 tests added and one import. No original test line changed or removed. | `869d1c0635bf33137b23d34e9c3863cd2052cdd3a3d5d36b4a149a189d8edba3` |
| `run_local.cmd` | Retained as the one script; now writes only to new `runs\m1`, and stops if it exists. | `1f6812ea2415f5b0f6ae7daa3435019736cd6fcd38b0ee91f2f0eaf57959aaef` |
| `README.md` | M1 notes and limitations; example commands use a separate runs folder. | `91083b735495d2293b7c1b95f491c1b5413f1457c96df92d903e6650ea73b4be` |

**D1.** Evidence verification now loads and validates the registered manifest, then replays the run and compares:

- START: status, student, manifest hash, instance, episode ID and caps
- Each call: caps checked before the call, observation (turn and remaining actions), decision, result and simulated usage
- End of run: known status, matching score, exact stop reason, and terminal action and call counts
- Receipt: every field except timestamps, including arm and simulated usage totals

Scoring and the way episodes run are unchanged. Export now needs the student's registration file, which M0 did not require.

**D2.** An instance with `probe_min` greater than `probe_max` is refused as INVALID_REQUEST before a run is created.

## Regression tests

| Requirement | Test | Windows result |
|---|---|---|
| Inconsistent receipt and per-call usage | `test_usage_must_match_calls` | Rejected |
| Forged usage through the command line | `test_forged_usage_refused_from_command_line` | Exit 0 intact, exit 4 forged |
| Start cap, identity or reference mismatch | `test_start_must_match_registration` | Rejected |
| Altered or missing registration | `test_altered_or_missing_registration_blocks_export` | Rejected |
| Call past each of the five caps | `test_call_past_any_cap_is_rejected` | Rejected; runs within the cap pass |
| Observation, result or decision mismatch | `test_call_records_must_match_replay` | Rejected |
| Terminal payload, unknown status, wrong reason | `test_terminal_must_match_replay` | Rejected |
| Intact runs, also after resealing | `test_intact_runs_pass_even_after_resealing` | Accepted |
| Delivered M0 evidence | `test_delivered_m0_evidence_still_verifies` | Accepted |
| Reversed probe range | `test_reversed_range_refused_without_allocating` | Exit 2, no files written, run ID still usable |
| Single-value probe range | `test_single_value_range_is_valid` | Accepted |

Forged logs in these tests have every hash and the chain recomputed, so they test the new checks rather than the old hash checks.

## Supporting runs in the builder's workspace (Linux, Python 3.13.18, disposable copies)

| Code | Tests | Result |
|---|---|---|
| M1 runner | M1 tests | 35 of 35 passed |
| M1 runner | Original M0 test file | 24 of 24 passed |
| M0 runner | M1 tests | 8 of the 11 new tests failed, as intended. The 3 that passed check valid input. |
| This ZIP, freshly extracted | M1 tests | 35 of 35 passed |

## Windows demonstration runs, all under `runs\m1`

| Step | Exit code | Observed |
|---|---:|---|
| Register `stu-demo` and `stu-small` | 0, 0 | REGISTERED |
| `run-m1-success`, then export | 0, 0 | COMPLETED, 3 actions, 3 calls; verified |
| `run-m1-denied`, then export | 0, 0 | BUDGET_EXCEEDED, 2 actions, 9 calls; verified |
| Repeat `run-m1-success` | 2 | DUPLICATE_RUN_ID |
| `promote` | 3 | ACCESS_DENIED |

## M0 evidence preserved

After the Windows run, all 9 files of M0 run evidence still match the M0 receipt. They are included in the M1 ZIP because one test
reads them. Earlier versions of the four changed source files remain in the untouched M0 ZIP.

## Deferred or still limited

- **D3** (export overwrites `export.json`) and **D4** (`-0` accepted) were left alone, as directed.
- Someone who can rewrite the whole trusted state, including the registration, can still forge a consistent run.
- Timestamps are not checked.
- The mock script is not logged. A log cannot prove that an UNSOLVED run had no calls left to make.
- The replay shares its parser, scorer and cap function with the runner, so a bug in one of those could affect both.
- Token, cost and time figures are simulated. Real billing, elapsed time and learner isolation remain unproven.
- Lessons, hold, recover, real models and private fixtures remain unbuilt.
- The ZIP holds raw logs and the public answer key. The session logs show the Windows user name.

## Deviations and workarounds

- The builder session has no command shell on the PC, so Charlie ran the script.
- Code was written and first tested in the builder's private cloud workspace, then saved to the PC.
- The builder searched the M0 independent review for its defect findings, for context.
- No broad file search was done. Local access was limited to the project folder.

## Resources and cleanup

- Elapsed at receipt writing: about 11 minutes of the 30 allowed, including waiting time.
- Charlie's intervention: one script run and one reply. Time not measured.
- API and package spending: none. Claude subscription usage: unknown.
- Self-test folders were removed automatically, and no Python caches remain. The 23 files below are all that remain locally.

## Artifacts

Folder: `G:\My Drive\RaptorCollaboration\Brain\Experiments\AgentSchool\Artifacts`

- Receipt: `AgentSchool_A2_M1_Claude_Fix_Receipt_20270101.md` (its SHA-256 is reported separately)
- ZIP: `AgentSchool_A2_M1_Claude_Source_Evidence_20270101.zip`, 36,726 bytes, 23 files
- ZIP SHA-256: `a58ba56e2897d59b413859d891c956d31f083f59ee1cc22f529d49a7bbd5d5c0`

| File in ZIP, under `AgentSchool-PilotA/` | Origin | SHA-256 |
|---|---|---|
| `README.md` | M1, changed | `66170daf2da4c6bdf1f4d73114739a1b1074a22239bf3e30be12c8ac7b54c7e2` |
| `public_fixture.json` | M0, unchanged | `65945894110a603ed6813053e131f3ca84aba223eda8fe18c0c2312492726ed5` |
| `run_local.cmd` | M1, changed | `fb47e57a6d1459e7047b4a39f51550d0af747eec275205f99472b2d966671ca4` |
| `runner.py` | M1, changed | `9d4b23bea83ae1a901b6421aeca90cc2a589e4cddce7651fc65908baea9cb2d8` |
| `runs/episodes/run-m0-denied/events.jsonl` | M0, unchanged | `a7e1e3b151930bee948affbb93ab79cff5ce6778b2ff41dc853308e1cc1d8327` |
| `runs/episodes/run-m0-denied/export.json` | M0, unchanged | `8d8a75bb4d5e3fae08e4f6698e33893a46ad07d79b536d4f47981ecbf4123677` |
| `runs/episodes/run-m0-denied/receipt.json` | M0, unchanged | `4c910429c22a9a871ad7de22a727f27512330d634374c18c6c0574a359b40076` |
| `runs/episodes/run-m0-success/events.jsonl` | M0, unchanged | `2d9ad4e44b8517296c787424617c357c68d3016d14801093ee9270bf67d67bbb` |
| `runs/episodes/run-m0-success/export.json` | M0, unchanged | `01a8d327e3c640e3ad6bab29db086878db7721b0398dbcafdebc176908f55471` |
| `runs/episodes/run-m0-success/receipt.json` | M0, unchanged | `fda5037d339352ca0e6e7c8b33c7d956edea79169abd07f932cf5af562ebfd0d` |
| `runs/local_session.txt` | M0, unchanged | `4f566c7c9ff6a4ac72a68146af791c74312fe8ca4a0a8756c13a234650064453` |
| `runs/m1/episodes/run-m1-denied/events.jsonl` | M1, new | `9153f3ce2e09998a8d6546f9861a56b891679f59abcd90f2cd5b444888e6317e` |
| `runs/m1/episodes/run-m1-denied/export.json` | M1, new | `fc8c01eef0a50b8649b989ff6684079f4ba23c1ce5d0ef6ac521ddce529a79a7` |
| `runs/m1/episodes/run-m1-denied/receipt.json` | M1, new | `36e2540c76af5739c2cd10a7db3b5071ac92fcd914501f47802998e8dd4cf2ec` |
| `runs/m1/episodes/run-m1-success/events.jsonl` | M1, new | `780dec7d829b3e2d58eea64ecce4cc368e4e1d399dd0d0aaffb192e4e545739d` |
| `runs/m1/episodes/run-m1-success/export.json` | M1, new | `cbbf49e8c28d18eb65f7f488e0917e709ee94ccf57844fc7e9fa626e22a6f903` |
| `runs/m1/episodes/run-m1-success/receipt.json` | M1, new | `9ecaa03c7f0b0c5cdff9d535c81f356e64e82143b65645783c29560f07bc1315` |
| `runs/m1/local_session.txt` | M1, new | `aae236313968ecc688a176cccae1c1208228b7ca5c4bb66612856fe63e82cb97` |
| `runs/m1/students/stu-demo.json` | M1, new | `61022878374407ff941f8f6aa16f1abdab0435be9b6c094b5f320fa176d5671a` |
| `runs/m1/students/stu-small.json` | M1, new | `a7c416d0f6946ddb8ce263b92eca65eaf5db758931fb2f0f9dc5677288e05281` |
| `runs/students/stu-demo.json` | M0, unchanged | `61022878374407ff941f8f6aa16f1abdab0435be9b6c094b5f320fa176d5671a` |
| `runs/students/stu-small.json` | M0, unchanged | `a7c416d0f6946ddb8ce263b92eca65eaf5db758931fb2f0f9dc5677288e05281` |
| `test_runner.py` | M1, changed | `1e2312e6ec67f96f3edcd5c896e3481e17eea247fb161c39844db39e819d3394` |

## Gate

Stopped for independent review. No further milestone was started. Nothing was queued, published or deployed, and Git was not used.
This work supports no learning claim and no Raptor comparison.
