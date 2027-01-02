# AgentSchool A2-M2: Claude build receipt
2027-01-01 | Builder: Claude (Opus 5.6) | Authorization: Charlie, scoped M2 offline lesson handoff

**Builder self-test status: PASS. This is NOT independent acceptance, and it is not evidence of learning.**

## Result

- Local root: `C:\hurley-garage\AgentSchool-PilotA`
- Platform: Charlie's Windows PC, Python 3.14.6, `C:\Users\Charlie Hurley\AppData\Local\Programs\Python\Python314\python.exe`
- Command: `python.exe -B -m unittest -v test_runner test_lessons`, run by Charlie through `run_local.cmd`
- Result: 58 tests run, 58 passed, 8.463 s, exit code 0. This is the 35 existing tests plus 23 new ones.
- `test_runner.py` and `public_fixture.json` are byte-identical to M1.
- Source on the PC after the run is byte-identical to the source that was delivered.
- The fix/retest cycle was not needed: no test failed on the M2 code.

## Baseline check before editing

All 23 local files matched the M1 receipt, including `runner.py` (`9d4b23be...`) and `test_runner.py` (`1e2312e6...`).
The M0 and M1 receipts and ZIPs on Drive matched their recorded hashes.

## M2 behavior

- **Explicit version.** New manifests use protocol `A2-M2` and add `lesson_authorization_ref`. A2-M0 manifests and records are unchanged.
- **Propose.** `propose-lesson --protocol A2-M2` stores text, author ID and digest, optional parent hash, and the source run's ID,
  receipt hash and evidence hash. The source must be a verified COMPLETED run in the same runs root. The file is
  `lessons/<sha256>.json`, named by the hash of its bytes, and is never overwritten. An identical proposal returns the existing file.
- **Authorize.** A proposal approves and assigns nothing. A new A2-M2 registration must name the exact hash and an
  authorization reference, on arm P, K, M or SP. N takes no lesson. O and author arms are refused.
- **Deliver.** The first observation gains `"assigned_lesson": {"sha256": "...", "text": "..."}`. Later observations never do.
- **Record.** START and the receipt add `protocol_version`, `lesson_sha256` and `lesson_authorization_ref`. The receipt also adds
  `lesson_delivered`, which is false if a cap blocks the first call.
- **Recheck.** Register, run and export each recheck the lesson's bytes, its source run files and its ancestors. Export also replays
  the exact delivery. An A2-M0 manifest naming a lesson cannot pass as a completed run.
- **Limits.** Lesson text is 1 to 4,096 UTF-8 bytes, not blank, with no control characters except tab and line breaks.
  A line of descent holds at most 16 lessons.
- **Export.** Includes the lesson hash and reference, but not the text, observations or responses.

## Windows demonstration runs, all under `runs\m2`

| Step | Exit code | Observed |
|---|---:|---|
| Register control (arm N) | 0 | REGISTERED |
| `run-m2-source` | 0 | COMPLETED, 3 actions |
| Propose lesson | 0 | PROPOSED, `authorized` false |
| Propose the same lesson again | 0 | ALREADY_PROPOSED, same hash |
| Register lesson student (arm K, exact hash, authorization) | 0 | REGISTERED |
| `run-m2-lesson`, then export | 0, 0 | COMPLETED, 3 actions, `lesson_delivered` true; verified |
| `run-m2-control`, then export | 0, 0 | COMPLETED, 3 actions, `lesson_delivered` false; verified |
| Register with an unknown lesson hash | 2 | LESSON_UNKNOWN |
| Register with the real hash but no authorization | 2 | LESSON_AUTHORIZATION_REF |
| Run the unregistered denied student | 2 | STUDENT_NOT_REGISTERED |
| `promote` | 3 | ACCESS_DENIED |

Lesson SHA-256: `0ee87244b8287f4083efb3f913d10e51bd21179301997e8263e95ec65963aea2`

Both runs scored the same because the mock learner follows a fixed script. No improvement is claimed.

A separate check that did not use `runner.py` code confirmed that the lesson's name matches its bytes, its source hashes match, the exact
text appears only on the first call, the control never received it, and all other learner inputs match apart from episode ID.

## New tests

| Requirement | Result on Windows |
|---|---|
| Content-addressed, source-bound proposal; repeat changes nothing; altered file not repaired | Passed |
| Bounds, malformed text, bad author, missing, failed, partial or altered source, unknown parent | Refused |
| Lesson copied to another runs root | Refused |
| Proposal changes no registration and is not picked up automatically | Passed |
| Wrong arm, unknown hash, missing approval, M0 manifest with lesson options | Refused |
| Exact lesson delivered once; control inputs otherwise identical | Passed |
| Hostile lesson text: caps and allowed actions unchanged, only the run's own files written | Passed |
| Missing or altered lesson, or altered source run | Run refused; missing or altered lesson also blocks export |
| 12 forged lesson or identity records with all hashes recomputed | Rejected |
| Export has no lesson text | Passed |
| Delivered M0 and M1 evidence | Verifies; exports regenerate byte-identically in a copy |

## Supporting checks in the builder's workspace (Linux, Python 3.13.18, disposable copies)

- All 58 tests passed, and passed again from a fresh extraction of this ZIP.
- M1 and M2 runners produced byte-identical files for 6 A2-M0 runs, with the clock fixed.
- Seven safeguards were broken one at a time. The new tests failed each time, as intended.

## Prior evidence preserved

All 18 M0 and M1 run files match their recorded hashes after the Windows run. They are in this ZIP because tests read them.
M1 versions of the changed source files remain in the untouched M1 ZIP.

## Limits and points for the reviewer

1. The authorization reference is the operator's own statement. Its format and binding are checked, not who approved it.
2. The source run is fully replayed when a lesson is proposed. Later checks compare its file hashes only.
3. Author ID and digest are recorded, not authenticated. What the digest should cover is not defined yet.
4. Only COMPLETED source runs are accepted. This is a strict reading of "completed mock run" and would exclude lessons from failures.
5. Arms P and SP use the same source-run rule as K and M. The G1 protocol may want different provenance for placebo and static prompts.
6. The demonstration lesson and its target run use the same public task, so this could not test transfer.
7. Someone who can rewrite the whole trusted state can still forge a consistent set of records.
8. The replay shares its parser, scorer, cap and observation code with the runner, so one bug could affect both.
9. Lesson text is plain text in `lessons` and raw logs. Public data only.
10. Deferred and untouched: D3 (export overwrite), D4 (`-0`), timestamp checks, script-end proof, isolation, real timing and billing.
11. Not built: promotion, hold, stop, recover, real models, private fixtures. G1 remains open.

## Deviations and workarounds

- **`propose-lesson` needs `--protocol A2-M2`.** An original test requires the plain command to be refused, so that behavior was kept.
- The builder session has no command shell on the PC, so Charlie ran the script.
- Code was written and first tested in the builder's private cloud workspace, then saved to the PC.
- Two source files were added: `test_lessons.py`, so the original test file stays unchanged, and `public_fixture_m2.json`, so the original
  fixture stays unchanged. `run_local.cmd` remains the only script and now writes only to `runs\m2`.
- No broad file search was done.

## Resources and cleanup

- Elapsed at receipt writing: about 9 minutes, against a 30-minute target and 45-minute stop.
- Charlie's intervention: one script run and one reply. Time not measured.
- API and package spending: none. Claude subscription usage: unknown.
- Self-test folders were removed automatically, and no Python caches remain. The 37 files below are all that remain locally.

## Artifacts

Folder: `G:\My Drive\RaptorCollaboration\Brain\Experiments\AgentSchool\Artifacts`

- Receipt: `AgentSchool_A2_M2_Claude_Build_Receipt_20270101.md` (its SHA-256 is reported separately)
- ZIP: `AgentSchool_A2_M2_Claude_Source_Evidence_20270101.zip`, 59,319 bytes, 37 files: 20 unchanged, 3 changed, 14 new
- ZIP SHA-256: `87596e2bc1976859f6788c6128c93b1b5f2b8f11dd9bc5bea8ec39743fe72f02`

| File in ZIP, under `AgentSchool-PilotA/` | Origin | SHA-256 |
|---|---|---|
| `README.md` | M2, changed | `c9984910359404607693c42d8dfc4985d64775c5358f316e2330089cf854bf3a` |
| `public_fixture.json` | Unchanged since M1 | `65945894110a603ed6813053e131f3ca84aba223eda8fe18c0c2312492726ed5` |
| `public_fixture_m2.json` | M2, new | `ee0ac67d21a4bf23b9123328f565d4df6c320c63cde2136ba6c074b36958f910` |
| `run_local.cmd` | M2, changed | `1833c552f0ec8c48f7854642e07eebcd17be7cb235e024cd5a90ad328a4e0c37` |
| `runner.py` | M2, changed | `a6beb24896f5192df818ec497ad954ffbf136c99e74fb99674d527497f5bab9c` |
| `runs/episodes/run-m0-denied/events.jsonl` | Unchanged since M1 | `a7e1e3b151930bee948affbb93ab79cff5ce6778b2ff41dc853308e1cc1d8327` |
| `runs/episodes/run-m0-denied/export.json` | Unchanged since M1 | `8d8a75bb4d5e3fae08e4f6698e33893a46ad07d79b536d4f47981ecbf4123677` |
| `runs/episodes/run-m0-denied/receipt.json` | Unchanged since M1 | `4c910429c22a9a871ad7de22a727f27512330d634374c18c6c0574a359b40076` |
| `runs/episodes/run-m0-success/events.jsonl` | Unchanged since M1 | `2d9ad4e44b8517296c787424617c357c68d3016d14801093ee9270bf67d67bbb` |
| `runs/episodes/run-m0-success/export.json` | Unchanged since M1 | `01a8d327e3c640e3ad6bab29db086878db7721b0398dbcafdebc176908f55471` |
| `runs/episodes/run-m0-success/receipt.json` | Unchanged since M1 | `fda5037d339352ca0e6e7c8b33c7d956edea79169abd07f932cf5af562ebfd0d` |
| `runs/local_session.txt` | Unchanged since M1 | `4f566c7c9ff6a4ac72a68146af791c74312fe8ca4a0a8756c13a234650064453` |
| `runs/m1/episodes/run-m1-denied/events.jsonl` | Unchanged since M1 | `9153f3ce2e09998a8d6546f9861a56b891679f59abcd90f2cd5b444888e6317e` |
| `runs/m1/episodes/run-m1-denied/export.json` | Unchanged since M1 | `fc8c01eef0a50b8649b989ff6684079f4ba23c1ce5d0ef6ac521ddce529a79a7` |
| `runs/m1/episodes/run-m1-denied/receipt.json` | Unchanged since M1 | `36e2540c76af5739c2cd10a7db3b5071ac92fcd914501f47802998e8dd4cf2ec` |
| `runs/m1/episodes/run-m1-success/events.jsonl` | Unchanged since M1 | `780dec7d829b3e2d58eea64ecce4cc368e4e1d399dd0d0aaffb192e4e545739d` |
| `runs/m1/episodes/run-m1-success/export.json` | Unchanged since M1 | `cbbf49e8c28d18eb65f7f488e0917e709ee94ccf57844fc7e9fa626e22a6f903` |
| `runs/m1/episodes/run-m1-success/receipt.json` | Unchanged since M1 | `9ecaa03c7f0b0c5cdff9d535c81f356e64e82143b65645783c29560f07bc1315` |
| `runs/m1/local_session.txt` | Unchanged since M1 | `aae236313968ecc688a176cccae1c1208228b7ca5c4bb66612856fe63e82cb97` |
| `runs/m1/students/stu-demo.json` | Unchanged since M1 | `61022878374407ff941f8f6aa16f1abdab0435be9b6c094b5f320fa176d5671a` |
| `runs/m1/students/stu-small.json` | Unchanged since M1 | `a7c416d0f6946ddb8ce263b92eca65eaf5db758931fb2f0f9dc5677288e05281` |
| `runs/m2/episodes/run-m2-control/events.jsonl` | M2, new | `09f5ecc789345fd1c6cf054e1fb32b2b596ad6df0481334346711f1a4ad7fc25` |
| `runs/m2/episodes/run-m2-control/export.json` | M2, new | `131f55ea8e252675b11225ea1dfb76673f3bec6adb9d2baeca735f57b812ec68` |
| `runs/m2/episodes/run-m2-control/receipt.json` | M2, new | `a340894d081e67eea21a952c32b0c00b33f2ba461115e82cd722308bd2f8debc` |
| `runs/m2/episodes/run-m2-lesson/events.jsonl` | M2, new | `c6aedefdea85286f7f0b1cd5e3d3090460a103b8185ce3c34fcf59dc5c4f9382` |
| `runs/m2/episodes/run-m2-lesson/export.json` | M2, new | `70e45f34849bc960e459f33f07f415c2ca32d0bd593d62e8aa6753bd5610e384` |
| `runs/m2/episodes/run-m2-lesson/receipt.json` | M2, new | `fe2bd1934647497fbd343dcb78d716cf714a0724bdfa443f701de62622373b90` |
| `runs/m2/episodes/run-m2-source/events.jsonl` | M2, new | `95bda0678eb0ff1967d9246ba705157cdec48694182f9886d6f1df4137f3feac` |
| `runs/m2/episodes/run-m2-source/receipt.json` | M2, new | `d4b6b9530379d1593ec8a98e3f230a4549fa2858d06900f08f76de137ae5413e` |
| `runs/m2/lessons/0ee87244b8287f4083efb3f913d10e51bd21179301997e8263e95ec65963aea2.json` | M2, new | `0ee87244b8287f4083efb3f913d10e51bd21179301997e8263e95ec65963aea2` |
| `runs/m2/local_session.txt` | M2, new | `6aa59973bcb1e94065a3905fe911ea8b074ba660ca828b772ae8f3326a1f8539` |
| `runs/m2/students/stu-m2-control.json` | M2, new | `d66af782728b225e08007e96cc098a1116f85b37bdac04af6658250df3e3e92c` |
| `runs/m2/students/stu-m2-lesson.json` | M2, new | `1ac01703fd49c6e6a3c8ccc6d60f912a7dd827a9349c92ec915e2064cfada129` |
| `runs/students/stu-demo.json` | Unchanged since M1 | `61022878374407ff941f8f6aa16f1abdab0435be9b6c094b5f320fa176d5671a` |
| `runs/students/stu-small.json` | Unchanged since M1 | `a7c416d0f6946ddb8ce263b92eca65eaf5db758931fb2f0f9dc5677288e05281` |
| `test_lessons.py` | M2, new | `ead44a92a17ca5e3587c9a41bca8c282e532ca4829b08e92c9ac70cee516cb0c` |
| `test_runner.py` | Unchanged since M1 | `1e2312e6ec67f96f3edcd5c896e3481e17eea247fb161c39844db39e819d3394` |

## Gate

Stopped for independent review. No further milestone was started. Nothing was queued, published or deployed, and Git was not used.
This work supports no learning claim and no Raptor comparison.
