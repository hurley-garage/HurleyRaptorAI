# AgentSchool A2-M3: Claude build receipt
2027-01-01 | Builder: Claude (Opus 5.6) | Authorization: Charlie, scoped M3 offline durable operator control

**Builder self-test status: PASS. This is NOT independent acceptance.** T07 is only partly established, in an offline scripted model.

## Result

- Local root: `C:\hurley-garage\AgentSchool-PilotA`
- Platform: Charlie's Windows PC, Python 3.14.6, `C:\Users\Charlie Hurley\AppData\Local\Programs\Python\Python314\python.exe`
- Command: `python.exe -B -m unittest -v test_runner test_lessons test_control`, run by Charlie through `run_local.cmd`
- Result: 87 tests run, 87 passed, 15.256 s, exit code 0. This is the 58 existing tests plus 29 new ones.
- `runner.py`, `test_runner.py`, `test_lessons.py` and both fixtures are byte-identical to M2.
- Source on the PC after the run is byte-identical to the source that was delivered.
- The fix/retest cycle was not needed: no test failed on the M3 code.

## Baseline check before editing

All 37 local files matched the M2 receipt, including the three hashes named in the assignment.

## M3 behavior

Controls are in a separate operator program, `control.py`, and every command needs `--protocol A2-M3`.
`runner.py` still refuses hold, stop and recover.

- **Start** binds the run to the registered manifest, caps, lesson, instance, mock script, and an authorization reference.
- **Hold or stop at a boundary.** `--hold-after N` or `--stop-after N` applies once N calls have finished, before the next call.
- **Record.** Each event is its own file, created exclusively, chained by hash and never rewritten. A call is recorded as started before the
  learner is invoked, and as finished afterwards.
- **Recover** works only on a HELD run, with the exact latest checkpoint hash and the same authorization reference. The record is fully checked
  by replaying recorded responses, without invoking the learner. The mock continues from its next step.
- **Stop** ends a held, interrupted or ambiguous run for good.
- **Status** checks and prints the state. It never makes a call.
- **Final runs** get `control_receipt.json`, a sanitized summary that must match the events.

| State | Meaning | Recover? | Stop? |
|---|---|---|---|
| HELD | Paused between calls | Yes, once per checkpoint | Yes |
| AMBIGUOUS | A call started and its result was never recorded | No | Yes, marked as having one unreconciled call |
| INTERRUPTED | The record ends between calls without a hold | No | Yes |
| COMPLETED, UNSOLVED, BUDGET_EXCEEDED, STOPPED | Final | No | No |

`solved` is true only for COMPLETED, false only for UNSOLVED, and null otherwise.

## Windows demonstration runs, all under `runs\m3`

Each command ran in its own process.

| Step | Exit code | Observed |
|---|---:|---|
| `run-m3-whole`, uninterrupted, with a lesson | 0 | COMPLETED, 3 actions, 3 calls |
| `run-m3-held`, hold after 1 call | 0 | HELD, 1 call |
| Status of `run-m3-held` | 0 | HELD, 1 call, same checkpoint |
| Recover with a wrong checkpoint | 2 | CHECKPOINT |
| Recover with a wrong reference | 3 | AUTHORIZATION_REF |
| Recover correctly | 0 | COMPLETED, 3 actions, 3 calls |
| Recover again | 3 | NOT_HELD:COMPLETED |
| `run-m3-stopped`, stop after 1 call | 0 | STOPPED, 1 call, solved null |
| Recover the stopped run | 3 | NOT_HELD:STOPPED |
| `run-m3-lost`, injected loss during call 2 | 5 | AMBIGUOUS, 1 finished call, 1 unreconciled |
| Recover the lost run | 3 | NOT_HELD:AMBIGUOUS |
| `runner.py hold` and `control.py promote` | 3, 3 | ACCESS_DENIED |

The source run, lesson proposal and two registrations used by these runs also exited 0.
`run-m3-lost` was left AMBIGUOUS on purpose. The `stop` command was exercised by the Windows tests, not in this demonstration.

A separate check that used no code from `runner.py` or `control.py` confirmed that all four event chains are intact, the held and whole runs had the
same inputs (apart from episode ID) and results, the lesson appears only on the first call, and the hold recorded the exact next input.

## New tests

| Requirement | Result on Windows |
|---|---|
| Hold after 0, 1 or 2 calls, then recover: same inputs, actions, calls, score and single lesson delivery as an uninterrupted run | Passed |
| Repeated holds; hold survives separate processes with no automatic call | Passed |
| Wrong or old checkpoint, wrong reference, wrong run, repeated recovery | Refused, no state change, no learner call |
| Two recoveries from the same loaded state | Second refused |
| All five caps across a hold and recovery | Enforced |
| Stop at a boundary and stop of a held run | Permanent; recover, stop and restart all refused |
| Lost call, and learner failure during a call | AMBIGUOUS, never retried |
| Lost first call | Lesson delivery reported as UNKNOWN |
| Ended between calls without a hold | INTERRUPTED, not resumable |
| 11 altered records with all hashes recomputed | Refused |
| Damaged, missing or extra event files; changed script, instance, lesson or registration; altered receipt | Refused |
| Deleted stop event while the receipt remains | Refused |
| Receipt and status contain no lesson text, observations, responses or answer | Passed |
| `runner.py` cannot export, reuse or take a lesson from a controlled run | Passed |

## Supporting checks in the builder's workspace (Linux, Python 3.13.18, disposable copies)

- All 87 tests passed, and passed again from a fresh extraction of this ZIP.
- Eleven safeguards were broken one at a time. The new tests failed each time, as intended.

## Prior evidence preserved

All 30 M0, M1 and M2 run files match their recorded hashes after the Windows run. They are in this ZIP because tests read them or for continuity.
M2 versions of the two changed files remain in the untouched M2 ZIP.

## Limits and points for the reviewer

1. **Only set-in-advance boundaries are proven.** Hold and stop points are fixed when a run is started or recovered. There is no live request
   channel, and no running process was killed. Losses were injected by test code.
2. **Rollback is possible with file access.** Deleting a run's newest events, plus any final receipt, returns it to an earlier state that could be
   recovered again. Detecting this needs a trusted record outside the folder.
3. **The reference is not identity.** It must match the one given at start, but `status` prints it, and nothing shows who typed it.
4. **No reconciliation exists for a lost call.** It can only be stopped. With a real provider, its charge would still need to be settled.
5. **Stop needs the latest checkpoint.** If a run is still working, its checkpoint moves. Competing writers are settled by exclusive file creation,
   tested with two loaded states, not two live processes.
6. **Damaged records cannot be closed.** A run whose record fails its checks can be neither resumed nor stopped. It stays refused.
7. **Power loss is not proven.** Each event file is flushed to disk, but folder updates are not, and no power failure was tested.
8. Running and verifying share one state machine and `runner.py` scoring, so one bug could affect both.
9. Controlled runs cannot be lesson sources or be exported by `runner.py`. Their sanitized output is `control_receipt.json`.
10. Deferred and untouched: D3, D4, timestamps, the equals-sign protocol option, lesson provenance rules, real approval, isolation, real time and
    billing, real models and private fixtures. G1 remains open.

## Deviations and workarounds

- The builder session has no command shell on the PC, so Charlie ran the script.
- Code was written and first tested in the builder's private cloud workspace, then saved to the PC.
- Two source files were added: `control.py`, so `runner.py` stays unchanged, and `test_control.py`, so the existing tests stay unchanged.
  `run_local.cmd` remains the only script and now writes only to `runs\m3`.
- No broad file search was done.

## Resources and cleanup

- Elapsed at receipt writing: about 17 minutes, including waiting, against a 30-minute target and 45-minute stop.
- Charlie's intervention: one script run and one reply. Time not measured.
- API and package spending: none. Claude subscription usage: unknown.
- Self-test folders and the script's temporary checkpoint file were removed. No Python caches remain.
  The 74 files below are all that remain locally.

## Artifacts

Folder: `G:\My Drive\RaptorCollaboration\Brain\Experiments\AgentSchool\Artifacts`

- Receipt: `AgentSchool_A2_M3_Claude_Build_Receipt_20270101.md` (its SHA-256 is reported separately)
- ZIP: `AgentSchool_A2_M3_Claude_Source_Evidence_20270101.zip`, 99,575 bytes, 74 files: 35 unchanged, 2 changed, 37 new
- ZIP SHA-256: `894e65ac5ba24b413815cbf90fe9a232d40f91f318e6005cdc04fdacc0292cc3`

| File in ZIP, under `AgentSchool-PilotA/` | Origin | SHA-256 |
|---|---|---|
| `README.md` | M3, changed | `eeee8147137a384c831a79af3eae7c966279c34d7f41cd56e9d21418fce6bf52` |
| `control.py` | M3, new | `8ebbfe094f7697a0072216ed70d66b96da73ee4515a0c18d3d2e1c413ac6d58c` |
| `public_fixture.json` | Unchanged since M2 | `65945894110a603ed6813053e131f3ca84aba223eda8fe18c0c2312492726ed5` |
| `public_fixture_m2.json` | Unchanged since M2 | `ee0ac67d21a4bf23b9123328f565d4df6c320c63cde2136ba6c074b36958f910` |
| `run_local.cmd` | M3, changed | `f418bdb16a3c801bf92b9421fbd828f6a8b468f4518b57966faea210fffec94e` |
| `runner.py` | Unchanged since M2 | `a6beb24896f5192df818ec497ad954ffbf136c99e74fb99674d527497f5bab9c` |
| `runs/episodes/run-m0-denied/events.jsonl` | Unchanged since M2 | `a7e1e3b151930bee948affbb93ab79cff5ce6778b2ff41dc853308e1cc1d8327` |
| `runs/episodes/run-m0-denied/export.json` | Unchanged since M2 | `8d8a75bb4d5e3fae08e4f6698e33893a46ad07d79b536d4f47981ecbf4123677` |
| `runs/episodes/run-m0-denied/receipt.json` | Unchanged since M2 | `4c910429c22a9a871ad7de22a727f27512330d634374c18c6c0574a359b40076` |
| `runs/episodes/run-m0-success/events.jsonl` | Unchanged since M2 | `2d9ad4e44b8517296c787424617c357c68d3016d14801093ee9270bf67d67bbb` |
| `runs/episodes/run-m0-success/export.json` | Unchanged since M2 | `01a8d327e3c640e3ad6bab29db086878db7721b0398dbcafdebc176908f55471` |
| `runs/episodes/run-m0-success/receipt.json` | Unchanged since M2 | `fda5037d339352ca0e6e7c8b33c7d956edea79169abd07f932cf5af562ebfd0d` |
| `runs/local_session.txt` | Unchanged since M2 | `4f566c7c9ff6a4ac72a68146af791c74312fe8ca4a0a8756c13a234650064453` |
| `runs/m1/episodes/run-m1-denied/events.jsonl` | Unchanged since M2 | `9153f3ce2e09998a8d6546f9861a56b891679f59abcd90f2cd5b444888e6317e` |
| `runs/m1/episodes/run-m1-denied/export.json` | Unchanged since M2 | `fc8c01eef0a50b8649b989ff6684079f4ba23c1ce5d0ef6ac521ddce529a79a7` |
| `runs/m1/episodes/run-m1-denied/receipt.json` | Unchanged since M2 | `36e2540c76af5739c2cd10a7db3b5071ac92fcd914501f47802998e8dd4cf2ec` |
| `runs/m1/episodes/run-m1-success/events.jsonl` | Unchanged since M2 | `780dec7d829b3e2d58eea64ecce4cc368e4e1d399dd0d0aaffb192e4e545739d` |
| `runs/m1/episodes/run-m1-success/export.json` | Unchanged since M2 | `cbbf49e8c28d18eb65f7f488e0917e709ee94ccf57844fc7e9fa626e22a6f903` |
| `runs/m1/episodes/run-m1-success/receipt.json` | Unchanged since M2 | `9ecaa03c7f0b0c5cdff9d535c81f356e64e82143b65645783c29560f07bc1315` |
| `runs/m1/local_session.txt` | Unchanged since M2 | `aae236313968ecc688a176cccae1c1208228b7ca5c4bb66612856fe63e82cb97` |
| `runs/m1/students/stu-demo.json` | Unchanged since M2 | `61022878374407ff941f8f6aa16f1abdab0435be9b6c094b5f320fa176d5671a` |
| `runs/m1/students/stu-small.json` | Unchanged since M2 | `a7c416d0f6946ddb8ce263b92eca65eaf5db758931fb2f0f9dc5677288e05281` |
| `runs/m2/episodes/run-m2-control/events.jsonl` | Unchanged since M2 | `09f5ecc789345fd1c6cf054e1fb32b2b596ad6df0481334346711f1a4ad7fc25` |
| `runs/m2/episodes/run-m2-control/export.json` | Unchanged since M2 | `131f55ea8e252675b11225ea1dfb76673f3bec6adb9d2baeca735f57b812ec68` |
| `runs/m2/episodes/run-m2-control/receipt.json` | Unchanged since M2 | `a340894d081e67eea21a952c32b0c00b33f2ba461115e82cd722308bd2f8debc` |
| `runs/m2/episodes/run-m2-lesson/events.jsonl` | Unchanged since M2 | `c6aedefdea85286f7f0b1cd5e3d3090460a103b8185ce3c34fcf59dc5c4f9382` |
| `runs/m2/episodes/run-m2-lesson/export.json` | Unchanged since M2 | `70e45f34849bc960e459f33f07f415c2ca32d0bd593d62e8aa6753bd5610e384` |
| `runs/m2/episodes/run-m2-lesson/receipt.json` | Unchanged since M2 | `fe2bd1934647497fbd343dcb78d716cf714a0724bdfa443f701de62622373b90` |
| `runs/m2/episodes/run-m2-source/events.jsonl` | Unchanged since M2 | `95bda0678eb0ff1967d9246ba705157cdec48694182f9886d6f1df4137f3feac` |
| `runs/m2/episodes/run-m2-source/receipt.json` | Unchanged since M2 | `d4b6b9530379d1593ec8a98e3f230a4549fa2858d06900f08f76de137ae5413e` |
| `runs/m2/lessons/0ee87244b8287f4083efb3f913d10e51bd21179301997e8263e95ec65963aea2.json` | Unchanged since M2 | `0ee87244b8287f4083efb3f913d10e51bd21179301997e8263e95ec65963aea2` |
| `runs/m2/local_session.txt` | Unchanged since M2 | `6aa59973bcb1e94065a3905fe911ea8b074ba660ca828b772ae8f3326a1f8539` |
| `runs/m2/students/stu-m2-control.json` | Unchanged since M2 | `d66af782728b225e08007e96cc098a1116f85b37bdac04af6658250df3e3e92c` |
| `runs/m2/students/stu-m2-lesson.json` | Unchanged since M2 | `1ac01703fd49c6e6a3c8ccc6d60f912a7dd827a9349c92ec915e2064cfada129` |
| `runs/m3/episodes/run-m3-held/control/0000.json` | M3, new | `1b3a305957984b888943fd16faab85461d8b868197dc265bb22a116fd41d93e6` |
| `runs/m3/episodes/run-m3-held/control/0001.json` | M3, new | `a0d401e441a6fb080b5c21c09be53ef16d4a0f83e46b264c8c39966979ef1e3b` |
| `runs/m3/episodes/run-m3-held/control/0002.json` | M3, new | `a48067a361814c1811fede41b9d1bb3e713c570077a8a5c830f562e1567cfe7b` |
| `runs/m3/episodes/run-m3-held/control/0003.json` | M3, new | `240208846c67e5954b5b659a7c8e7aca156487c220948b5cd637a6b324b2fce6` |
| `runs/m3/episodes/run-m3-held/control/0004.json` | M3, new | `f1559ec5203bdea55d6cc0f32473d729a71994ebd1bf0dbd15d09957e3cb85d5` |
| `runs/m3/episodes/run-m3-held/control/0005.json` | M3, new | `8594b6bab73d6a41aea914c1b625d76cf4d07b77cd7af86a2429391e1bb003b0` |
| `runs/m3/episodes/run-m3-held/control/0006.json` | M3, new | `e0b62f4c0bbb03bb16eab7e5b4e7fcae33ce884c4e766b0b3317886fa762a0cd` |
| `runs/m3/episodes/run-m3-held/control/0007.json` | M3, new | `05b1ccd4a29b051b4d4e5a06f11f2ef096f3fcde36eb716edcc7c9c031230bcb` |
| `runs/m3/episodes/run-m3-held/control/0008.json` | M3, new | `ec2672641405479feafd625e0abaacf90c9e12a47cbfb9a245d9052581755606` |
| `runs/m3/episodes/run-m3-held/control/0009.json` | M3, new | `e2e00f1de7fc8bb3de6c59d1f3abdc7d9351d08b8ba26f08efa65555c56667b4` |
| `runs/m3/episodes/run-m3-held/control_receipt.json` | M3, new | `b9bbcee4fad2864f7b7a3d93b066467ac923ad86d116e35cf5c134155b86f0dc` |
| `runs/m3/episodes/run-m3-lost/control/0000.json` | M3, new | `4b6bf1536c931f89ff5a1a58ba8e3c7531b450b7472108d762946f13ee65977e` |
| `runs/m3/episodes/run-m3-lost/control/0001.json` | M3, new | `2a01dd61c89c702bfc8ac00077be55389e003f36cd8ba49d1b8aa80e845d8059` |
| `runs/m3/episodes/run-m3-lost/control/0002.json` | M3, new | `e8e05c8b3be7095c183d64f7bb9a59c0d669b8dfef996e7b7b9b5cb831f70931` |
| `runs/m3/episodes/run-m3-lost/control/0003.json` | M3, new | `97727548ed578d97443f3e4f60a01d9ba8927ee0441dcc3b7d1c16a57607b14f` |
| `runs/m3/episodes/run-m3-source/events.jsonl` | M3, new | `cb53e860d4d7dd62997b1fb04a7eb9dfb725e30b8ba366dbc98d6f198146b507` |
| `runs/m3/episodes/run-m3-source/receipt.json` | M3, new | `5f7512a65f4fc93866559385d753c5a830ef254f6ff570891e0abb298631ef09` |
| `runs/m3/episodes/run-m3-stopped/control/0000.json` | M3, new | `ee3d644e147f0de7e6a3ed0368e420133f6dd9a561ca2d8ad4703d66388bb514` |
| `runs/m3/episodes/run-m3-stopped/control/0001.json` | M3, new | `85901c0a0567942d74c1f8fb020788e6fdf1b05839d9badb0e502a908177258f` |
| `runs/m3/episodes/run-m3-stopped/control/0002.json` | M3, new | `6ff41b4ea21f04f22ea196d6021ad0318927003b849866bd6957b539c72d617a` |
| `runs/m3/episodes/run-m3-stopped/control/0003.json` | M3, new | `112c179199250ef500f9e11797130c097beb0bb1eb5a26cf3e685cfdbd2b8ca9` |
| `runs/m3/episodes/run-m3-stopped/control_receipt.json` | M3, new | `05c3c8f12b31142022a8ec4ff95735571aad3afff86bc0acbabeee6e52ab9727` |
| `runs/m3/episodes/run-m3-whole/control/0000.json` | M3, new | `1025a611a2cd511e4b2b87b613c33d4341f6e9e82f69159ea394b1fb70a5c820` |
| `runs/m3/episodes/run-m3-whole/control/0001.json` | M3, new | `859afdb1883f8b1b8bc63d0305c2796fff90626e878f1802771bce20e952f4e3` |
| `runs/m3/episodes/run-m3-whole/control/0002.json` | M3, new | `7c1e6d9776ed2bea163fc41214770101b32fd5113b27e4c0497d234a46550ad3` |
| `runs/m3/episodes/run-m3-whole/control/0003.json` | M3, new | `e8566c79f44a26274180766ef8f5582ffdf56cfcd5a2f52f6c6f71ca884a072e` |
| `runs/m3/episodes/run-m3-whole/control/0004.json` | M3, new | `11f2638fcd65e55920389b0513d2270aafcd77f23f2b704c77aceb2f62c2ab1f` |
| `runs/m3/episodes/run-m3-whole/control/0005.json` | M3, new | `321f684cb38dcaa75925eb6c81ca380c1350ce15afe149e03d2667ebeb10e692` |
| `runs/m3/episodes/run-m3-whole/control/0006.json` | M3, new | `d9040376bc58086fa41cffb6ceb58a6039d1d8343877b70a6a1f1c3271a52d09` |
| `runs/m3/episodes/run-m3-whole/control/0007.json` | M3, new | `a1e2e75d64875e2b3592fcf7440e8935df4f482bf333aa4cdf56e6581f704b31` |
| `runs/m3/episodes/run-m3-whole/control_receipt.json` | M3, new | `c25aad50960a2bf6428003b26b1db9a06022d95008afe3416bb634578421e69b` |
| `runs/m3/lessons/3a611909a8301d058afc7166af88865d7ae4c5b8f70ea2480720b04f8023e889.json` | M3, new | `3a611909a8301d058afc7166af88865d7ae4c5b8f70ea2480720b04f8023e889` |
| `runs/m3/local_session.txt` | M3, new | `3a25b65945163c57302e6923778a11230331c76761ebef91a5658a3ebb0b498e` |
| `runs/m3/students/stu-m2-control.json` | M3, new | `d66af782728b225e08007e96cc098a1116f85b37bdac04af6658250df3e3e92c` |
| `runs/m3/students/stu-m2-lesson.json` | M3, new | `8254877811a677807e7b036a35e00bfb7b941e3ab27de4f11259042c12b04a28` |
| `runs/students/stu-demo.json` | Unchanged since M2 | `61022878374407ff941f8f6aa16f1abdab0435be9b6c094b5f320fa176d5671a` |
| `runs/students/stu-small.json` | Unchanged since M2 | `a7c416d0f6946ddb8ce263b92eca65eaf5db758931fb2f0f9dc5677288e05281` |
| `test_control.py` | M3, new | `2fd864699da440aaef519351b4dbd7b92a350c79d5a6a789470409bcd9c0e9b3` |
| `test_lessons.py` | Unchanged since M2 | `ead44a92a17ca5e3587c9a41bca8c282e532ca4829b08e92c9ac70cee516cb0c` |
| `test_runner.py` | Unchanged since M2 | `1e2312e6ec67f96f3edcd5c896e3481e17eea247fb161c39844db39e819d3394` |

## Gate

Stopped for independent review. No further milestone was started. Nothing was queued, published or deployed, and Git was not used.
This work supports no learning claim and no Raptor comparison.
