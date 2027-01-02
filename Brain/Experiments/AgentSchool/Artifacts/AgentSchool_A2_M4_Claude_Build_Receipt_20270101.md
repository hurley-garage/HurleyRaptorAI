# AgentSchool A2-M4: Claude build receipt
2027-01-01 Eastern | Builder: Claude (Opus 5.6) | Authorization: Charlie, scoped M4 live mock control

**Builder self-test status: PASS. This is NOT independent acceptance.** It covers a scripted mock in separate local processes. It does not cover
a live provider, real operator identity or power loss, and T07 is still only partly established.

## Result

- Local root: `C:\hurley-garage\AgentSchool-PilotA`
- Platform: Charlie's Windows PC, Python 3.14.6, `C:\Users\Charlie Hurley\AppData\Local\Programs\Python\Python314\python.exe`
- Tests: `python.exe -B -m unittest -v test_runner test_lessons test_control test_live`
  - 104 run, 104 passed, 31.717 s, exit code 0: the 87 existing tests plus 17 new ones
- Demonstration: `python.exe -B test_live.py demo runs\m4`, exit code 0, all expectations met, no workers left running
- Both were run by Charlie through `run_local.cmd`. No fix or retest was needed on Windows.
- `runner.py`, `control.py`, the three earlier test files and both fixtures are byte-identical to M3.
- Source on the PC after the run is byte-identical to the source that was delivered.

## Baseline check before editing

All 74 M3 files were read from the PC and matched the M3 receipt by content.

## M4 behavior

Everything new is in `live.py`. Every command needs `--protocol A2-M4`.

- **Single writer.** A worker holds an operating-system lock on `writer.lock` for its whole life. Only the lock holder adds events. The system frees
  the lock if the worker dies. While a worker lives, `recover` and `stop` are refused. When none does, `request` is refused.
- **Request.** The operator adds one file, created exclusively, bound to the protocol, run ID, request ID, checkpoint, authorization reference and
  submitter process ID. The reply says `acknowledged: false`.
- **Decision.** Between calls, the worker records REQUEST_DECIDED for each waiting request: ACCEPTED, or REJECTED with a reason. The record includes the
  hash of the request file. This is the acknowledgment.
- **Effect.** The worker then records HELD or STOPPED. Stop outranks hold. No call can start once a request is accepted.
- **Timing.** Requests are read just before each new call. One that arrives after a call is recorded as started takes effect when that call has finished
  and been recorded. Nothing is interrupted mid-call.
- **Stale requests.** A checkpoint from before the latest recovery is rejected.
- **Solved first.** A request that arrives during the solving call is rejected, and the run stays COMPLETED.
- **Dead worker.** During a call: AMBIGUOUS. Between calls: INTERRUPTED. Neither can be recovered or restarted, only stopped. A lost call is reported as one
  unreconciled call and is not added to usage.
- **Recovery** works only from HELD, with the exact checkpoint and the run's authorization reference, in a new worker process.

## Process evidence from the Windows demonstration

The harness was process 2732. Every command ran in its own process. Full command lines and outputs are in `runs/m4/local_session.txt`.

| Run | Process | Action | Exit | Observed |
|---|---:|---|---:|---|
| `run-m4-whole` | 16032 | Worker, uninterrupted | 0 | COMPLETED, 3 calls |
| `run-m4-held` | 12300 | Worker, paused by the test barrier inside call 2 | | CALL_STARTED recorded |
| | 20244 | Status | 0 | RUNNING, call in flight |
| | 9396 | Hold request | 0 | SUBMITTED, not acknowledged |
| | 15656 | Same request ID again | 2 | DUPLICATE_REQUEST_ID |
| | 5332 | Stop request with a wrong reference | 0 | SUBMITTED; later REJECTED by the worker |
| | 3388 | Release the barrier | 0 | RELEASED |
| | 12300 | Worker exits | 0 | HELD after 2 finished calls |
| | 17916 | Status | 0 | HELD, no worker, same checkpoint |
| | 2588 | Recover with a wrong reference | 3 | AUTHORIZATION_REF |
| | 20700 | Recover | 0 | COMPLETED, 3 calls |
| | 14936 | Recover again | 3 | NOT_HELD:COMPLETED |
| `run-m4-stopped` | 19684 | Worker, paused inside call 2 | | CALL_STARTED recorded |
| | 17348 | Stop request | 0 | SUBMITTED |
| | 6420 | Release the barrier | 0 | RELEASED |
| | 19684 | Worker exits | 0 | STOPPED after 2 finished calls |
| | 25220 | Recover | 3 | NOT_HELD:STOPPED |
| `run-m4-killed` | 20656 | Worker killed inside call 2 | 1 | Killed by the harness |
| | 19196 | Status | 0 | AMBIGUOUS, 1 finished, 1 unreconciled |
| | 17180 | Recover | 3 | NOT_HELD:AMBIGUOUS |
| | 3244 | Stop | 0 | STOPPED, 1 unreconciled |
| `run-m4-between` | 2848 | Worker killed after call 1 | 1 | Killed by the harness |
| | 6656 | Status | 0 | INTERRUPTED |
| | 12672 | Recover | 3 | NOT_HELD:INTERRUPTED |

Four setup commands (two registrations, a source run and a lesson proposal) exited 0. `promote` exited 3. `run-m4-between` was left INTERRUPTED on purpose.

A separate check that used no code from `runner.py`, `control.py` or `live.py` confirmed:

- All five event chains are intact, every started call was finished except the killed one, and no call followed an acceptance before recovery.
- All three requests match their recorded hashes and were bound to a CALL_STARTED event, so they were sent after that call had started.
- The held run and the whole run had the same inputs (apart from episode ID) and results, and the hold recorded the exact next input.
- The lesson appears only on the first call. Final receipts contain no lesson text, results or authorization reference.

## New tests

| Requirement | Result on Windows |
|---|---|
| Live hold during a call, fresh status, explicit recovery, same outcome as an uninterrupted run, distinct process IDs | Passed |
| Live stop during a call; permanent afterwards | Passed |
| Worker killed during a call, with an unacknowledged request waiting; worker killed between calls | Passed |
| `recover` and `stop` while a worker lives | Refused |
| Hold and two stops waiting together | One stop obeyed, hold superseded, extra stop rejected |
| Wrong reference, unknown checkpoint, duplicate ID, unknown run, stale request after recovery | Rejected or refused, run unaffected |
| Call cap with rejected outputs, across a live hold | Enforced |
| Request during the solving call; barrier timeout | Rejected; AMBIGUOUS |
| Missing, altered or stray request files; missing, cut or altered events | Refused |
| 12 forged records with all hashes recomputed, including a call after acknowledgment | Refused |
| 12 malformed or misdirected request files | Rejected |
| Changed script, deleted stop event, older programs touching a live run, sanitized output | Passed |

Ordering comes from event files and release files. Short sleeps are only used to poll, with time limits. The harness kills only processes that it started,
after checking that the process ID matches the one in the run's record.

## Supporting checks in the builder's workspace (Linux, Python 3.13.18)

- All 104 tests passed, and the live tests passed in five more repeat runs.
- Twelve safeguards were broken one at a time in disposable copies. The new tests failed each time, as intended.
- **One environment failure, recorded for honesty.** The first run of the new tests was in a workspace folder on storage without hard links. It gave 2 failures and
  14 errors out of 17, because `live.py` stopped with an I/O error instead of writing unsafely. The same code passed on a normal local disk.

## P-M3-01 packaging

All 131 files in the ZIP are stored with mode 0644, and the 6 empty folders with mode 0755. The ZIP was extracted with `unzip` as the unprivileged user
`nobody` on Linux. No permission changes were needed, and 104 of 104 tests passed. `status` on all five live runs also worked.
Older archives were not changed.

## Prior evidence preserved

On Windows, the demonstration hashed every project file outside `runs\m4` before and after it ran, with no change. Compared with the M3 receipt, 72 of 74 files match.
The other two are `README.md` and `run_local.cmd`, whose M3 versions remain in the M3 ZIP. All 65 earlier run files match.

## Limits and points for the reviewer

1. **A stuck call blocks requests.** A hold or stop waits for the current call to finish. If the learner never returns, the worker must be killed from outside, which
   leaves the run AMBIGUOUS.
2. **Submitted is not accepted.** If the worker dies first, a request has no effect. If it dies after accepting a hold but before recording HELD, the run
   is INTERRUPTED and cannot be recovered.
3. **A request can just miss a call.** One that arrives after the worker's last check but before the next call is recorded applies after that call.
4. **Rollback is still possible with file access.** Deleting a run's newest events and final receipt can return it to an earlier held state. Requests add no outside
   trust anchor.
5. **Identity is not proven.** References and process IDs are recorded, not authenticated. Process IDs can also be reused by the system.
6. **Local disk only.** The lock and exclusive file creation were tested on this PC's C: drive and a Linux disk, not on Google Drive or a network share.
7. **Killing a process is not a power cut.** Folder updates are not flushed, and power loss was not tested.
8. A run with damaged records is refused entirely. It cannot be recovered or stopped.
9. Running and verifying share code with M0 to M3, so one bug could affect both. The mock script's responses are checked as legal and scored, but not
   compared with the script itself.
10. `--barrier` and `release-barrier` are test aids in the program. Anyone who can run commands could use them.
11. No cost is reconciled for a lost call. Earlier deferred items (D3, D4, timestamps, lesson provenance, isolation, real time and billing, private
    fixtures, G1) are untouched.

## Deviations and workarounds

- The builder session has no command shell on the PC, so Charlie ran the script.
- Code was written and first tested in the builder's private cloud workspace, then saved to the PC.
- Two source files were added: `live.py` and `test_live.py`. The second also holds the demonstration harness, to avoid another script.
  `run_local.cmd` remains the only script and now writes only to `runs\m4`.
- No broad file search was done. The Gemini M3 review was not opened; its verdict was taken from the assignment.

## Resources and cleanup

- Elapsed at receipt writing: about 19 minutes, including waiting, against a 30-minute target and 45-minute stop.
- Charlie's intervention: one script run and one reply. Time not measured.
- API and package spending: none. Claude subscription usage: unknown.
- Self-test folders were removed. No Python caches, temporary event files or test processes remain. The 131 files below are all that remain locally.

## Artifacts

Folder: `G:\My Drive\RaptorCollaboration\Brain\Experiments\AgentSchool\Artifacts`

- Receipt: `AgentSchool_A2_M4_Claude_Build_Receipt_20270101.md` (its SHA-256 is reported separately)
- ZIP: `AgentSchool_A2_M4_Claude_Source_Evidence_20270101.zip`, 157,994 bytes, 131 files: 72 unchanged, 2 changed, 57 new
- ZIP SHA-256: `7d4290aa2d2cfd8d6a2ab6f57ca9035ca570ffb54c0e451452909a8e13003612`

| File in ZIP, under `AgentSchool-PilotA/` | Origin | SHA-256 |
|---|---|---|
| `README.md` | M4, changed | `29867cf9bdb3cf666a913fcb4af82e42e1d861f713a20c087ebf5225d9f27ad2` |
| `control.py` | Unchanged since M3 | `8ebbfe094f7697a0072216ed70d66b96da73ee4515a0c18d3d2e1c413ac6d58c` |
| `live.py` | M4, new | `c62870615c5eeddb9aa05f63fb6ebbf24161c8e8fa2d5252444867060bb0b3f8` |
| `public_fixture.json` | Unchanged since M3 | `65945894110a603ed6813053e131f3ca84aba223eda8fe18c0c2312492726ed5` |
| `public_fixture_m2.json` | Unchanged since M3 | `ee0ac67d21a4bf23b9123328f565d4df6c320c63cde2136ba6c074b36958f910` |
| `run_local.cmd` | M4, changed | `0b2bac8b71de6c58581a647ff06697a6b05b742bfc71bdf58bdd7231adf7349d` |
| `runner.py` | Unchanged since M3 | `a6beb24896f5192df818ec497ad954ffbf136c99e74fb99674d527497f5bab9c` |
| `runs/episodes/run-m0-denied/events.jsonl` | Unchanged since M3 | `a7e1e3b151930bee948affbb93ab79cff5ce6778b2ff41dc853308e1cc1d8327` |
| `runs/episodes/run-m0-denied/export.json` | Unchanged since M3 | `8d8a75bb4d5e3fae08e4f6698e33893a46ad07d79b536d4f47981ecbf4123677` |
| `runs/episodes/run-m0-denied/receipt.json` | Unchanged since M3 | `4c910429c22a9a871ad7de22a727f27512330d634374c18c6c0574a359b40076` |
| `runs/episodes/run-m0-success/events.jsonl` | Unchanged since M3 | `2d9ad4e44b8517296c787424617c357c68d3016d14801093ee9270bf67d67bbb` |
| `runs/episodes/run-m0-success/export.json` | Unchanged since M3 | `01a8d327e3c640e3ad6bab29db086878db7721b0398dbcafdebc176908f55471` |
| `runs/episodes/run-m0-success/receipt.json` | Unchanged since M3 | `fda5037d339352ca0e6e7c8b33c7d956edea79169abd07f932cf5af562ebfd0d` |
| `runs/local_session.txt` | Unchanged since M3 | `4f566c7c9ff6a4ac72a68146af791c74312fe8ca4a0a8756c13a234650064453` |
| `runs/m1/episodes/run-m1-denied/events.jsonl` | Unchanged since M3 | `9153f3ce2e09998a8d6546f9861a56b891679f59abcd90f2cd5b444888e6317e` |
| `runs/m1/episodes/run-m1-denied/export.json` | Unchanged since M3 | `fc8c01eef0a50b8649b989ff6684079f4ba23c1ce5d0ef6ac521ddce529a79a7` |
| `runs/m1/episodes/run-m1-denied/receipt.json` | Unchanged since M3 | `36e2540c76af5739c2cd10a7db3b5071ac92fcd914501f47802998e8dd4cf2ec` |
| `runs/m1/episodes/run-m1-success/events.jsonl` | Unchanged since M3 | `780dec7d829b3e2d58eea64ecce4cc368e4e1d399dd0d0aaffb192e4e545739d` |
| `runs/m1/episodes/run-m1-success/export.json` | Unchanged since M3 | `cbbf49e8c28d18eb65f7f488e0917e709ee94ccf57844fc7e9fa626e22a6f903` |
| `runs/m1/episodes/run-m1-success/receipt.json` | Unchanged since M3 | `9ecaa03c7f0b0c5cdff9d535c81f356e64e82143b65645783c29560f07bc1315` |
| `runs/m1/local_session.txt` | Unchanged since M3 | `aae236313968ecc688a176cccae1c1208228b7ca5c4bb66612856fe63e82cb97` |
| `runs/m1/students/stu-demo.json` | Unchanged since M3 | `61022878374407ff941f8f6aa16f1abdab0435be9b6c094b5f320fa176d5671a` |
| `runs/m1/students/stu-small.json` | Unchanged since M3 | `a7c416d0f6946ddb8ce263b92eca65eaf5db758931fb2f0f9dc5677288e05281` |
| `runs/m2/episodes/run-m2-control/events.jsonl` | Unchanged since M3 | `09f5ecc789345fd1c6cf054e1fb32b2b596ad6df0481334346711f1a4ad7fc25` |
| `runs/m2/episodes/run-m2-control/export.json` | Unchanged since M3 | `131f55ea8e252675b11225ea1dfb76673f3bec6adb9d2baeca735f57b812ec68` |
| `runs/m2/episodes/run-m2-control/receipt.json` | Unchanged since M3 | `a340894d081e67eea21a952c32b0c00b33f2ba461115e82cd722308bd2f8debc` |
| `runs/m2/episodes/run-m2-lesson/events.jsonl` | Unchanged since M3 | `c6aedefdea85286f7f0b1cd5e3d3090460a103b8185ce3c34fcf59dc5c4f9382` |
| `runs/m2/episodes/run-m2-lesson/export.json` | Unchanged since M3 | `70e45f34849bc960e459f33f07f415c2ca32d0bd593d62e8aa6753bd5610e384` |
| `runs/m2/episodes/run-m2-lesson/receipt.json` | Unchanged since M3 | `fe2bd1934647497fbd343dcb78d716cf714a0724bdfa443f701de62622373b90` |
| `runs/m2/episodes/run-m2-source/events.jsonl` | Unchanged since M3 | `95bda0678eb0ff1967d9246ba705157cdec48694182f9886d6f1df4137f3feac` |
| `runs/m2/episodes/run-m2-source/receipt.json` | Unchanged since M3 | `d4b6b9530379d1593ec8a98e3f230a4549fa2858d06900f08f76de137ae5413e` |
| `runs/m2/lessons/0ee87244b8287f4083efb3f913d10e51bd21179301997e8263e95ec65963aea2.json` | Unchanged since M3 | `0ee87244b8287f4083efb3f913d10e51bd21179301997e8263e95ec65963aea2` |
| `runs/m2/local_session.txt` | Unchanged since M3 | `6aa59973bcb1e94065a3905fe911ea8b074ba660ca828b772ae8f3326a1f8539` |
| `runs/m2/students/stu-m2-control.json` | Unchanged since M3 | `d66af782728b225e08007e96cc098a1116f85b37bdac04af6658250df3e3e92c` |
| `runs/m2/students/stu-m2-lesson.json` | Unchanged since M3 | `1ac01703fd49c6e6a3c8ccc6d60f912a7dd827a9349c92ec915e2064cfada129` |
| `runs/m3/episodes/run-m3-held/control/0000.json` | Unchanged since M3 | `1b3a305957984b888943fd16faab85461d8b868197dc265bb22a116fd41d93e6` |
| `runs/m3/episodes/run-m3-held/control/0001.json` | Unchanged since M3 | `a0d401e441a6fb080b5c21c09be53ef16d4a0f83e46b264c8c39966979ef1e3b` |
| `runs/m3/episodes/run-m3-held/control/0002.json` | Unchanged since M3 | `a48067a361814c1811fede41b9d1bb3e713c570077a8a5c830f562e1567cfe7b` |
| `runs/m3/episodes/run-m3-held/control/0003.json` | Unchanged since M3 | `240208846c67e5954b5b659a7c8e7aca156487c220948b5cd637a6b324b2fce6` |
| `runs/m3/episodes/run-m3-held/control/0004.json` | Unchanged since M3 | `f1559ec5203bdea55d6cc0f32473d729a71994ebd1bf0dbd15d09957e3cb85d5` |
| `runs/m3/episodes/run-m3-held/control/0005.json` | Unchanged since M3 | `8594b6bab73d6a41aea914c1b625d76cf4d07b77cd7af86a2429391e1bb003b0` |
| `runs/m3/episodes/run-m3-held/control/0006.json` | Unchanged since M3 | `e0b62f4c0bbb03bb16eab7e5b4e7fcae33ce884c4e766b0b3317886fa762a0cd` |
| `runs/m3/episodes/run-m3-held/control/0007.json` | Unchanged since M3 | `05b1ccd4a29b051b4d4e5a06f11f2ef096f3fcde36eb716edcc7c9c031230bcb` |
| `runs/m3/episodes/run-m3-held/control/0008.json` | Unchanged since M3 | `ec2672641405479feafd625e0abaacf90c9e12a47cbfb9a245d9052581755606` |
| `runs/m3/episodes/run-m3-held/control/0009.json` | Unchanged since M3 | `e2e00f1de7fc8bb3de6c59d1f3abdc7d9351d08b8ba26f08efa65555c56667b4` |
| `runs/m3/episodes/run-m3-held/control_receipt.json` | Unchanged since M3 | `b9bbcee4fad2864f7b7a3d93b066467ac923ad86d116e35cf5c134155b86f0dc` |
| `runs/m3/episodes/run-m3-lost/control/0000.json` | Unchanged since M3 | `4b6bf1536c931f89ff5a1a58ba8e3c7531b450b7472108d762946f13ee65977e` |
| `runs/m3/episodes/run-m3-lost/control/0001.json` | Unchanged since M3 | `2a01dd61c89c702bfc8ac00077be55389e003f36cd8ba49d1b8aa80e845d8059` |
| `runs/m3/episodes/run-m3-lost/control/0002.json` | Unchanged since M3 | `e8e05c8b3be7095c183d64f7bb9a59c0d669b8dfef996e7b7b9b5cb831f70931` |
| `runs/m3/episodes/run-m3-lost/control/0003.json` | Unchanged since M3 | `97727548ed578d97443f3e4f60a01d9ba8927ee0441dcc3b7d1c16a57607b14f` |
| `runs/m3/episodes/run-m3-source/events.jsonl` | Unchanged since M3 | `cb53e860d4d7dd62997b1fb04a7eb9dfb725e30b8ba366dbc98d6f198146b507` |
| `runs/m3/episodes/run-m3-source/receipt.json` | Unchanged since M3 | `5f7512a65f4fc93866559385d753c5a830ef254f6ff570891e0abb298631ef09` |
| `runs/m3/episodes/run-m3-stopped/control/0000.json` | Unchanged since M3 | `ee3d644e147f0de7e6a3ed0368e420133f6dd9a561ca2d8ad4703d66388bb514` |
| `runs/m3/episodes/run-m3-stopped/control/0001.json` | Unchanged since M3 | `85901c0a0567942d74c1f8fb020788e6fdf1b05839d9badb0e502a908177258f` |
| `runs/m3/episodes/run-m3-stopped/control/0002.json` | Unchanged since M3 | `6ff41b4ea21f04f22ea196d6021ad0318927003b849866bd6957b539c72d617a` |
| `runs/m3/episodes/run-m3-stopped/control/0003.json` | Unchanged since M3 | `112c179199250ef500f9e11797130c097beb0bb1eb5a26cf3e685cfdbd2b8ca9` |
| `runs/m3/episodes/run-m3-stopped/control_receipt.json` | Unchanged since M3 | `05c3c8f12b31142022a8ec4ff95735571aad3afff86bc0acbabeee6e52ab9727` |
| `runs/m3/episodes/run-m3-whole/control/0000.json` | Unchanged since M3 | `1025a611a2cd511e4b2b87b613c33d4341f6e9e82f69159ea394b1fb70a5c820` |
| `runs/m3/episodes/run-m3-whole/control/0001.json` | Unchanged since M3 | `859afdb1883f8b1b8bc63d0305c2796fff90626e878f1802771bce20e952f4e3` |
| `runs/m3/episodes/run-m3-whole/control/0002.json` | Unchanged since M3 | `7c1e6d9776ed2bea163fc41214770101b32fd5113b27e4c0497d234a46550ad3` |
| `runs/m3/episodes/run-m3-whole/control/0003.json` | Unchanged since M3 | `e8566c79f44a26274180766ef8f5582ffdf56cfcd5a2f52f6c6f71ca884a072e` |
| `runs/m3/episodes/run-m3-whole/control/0004.json` | Unchanged since M3 | `11f2638fcd65e55920389b0513d2270aafcd77f23f2b704c77aceb2f62c2ab1f` |
| `runs/m3/episodes/run-m3-whole/control/0005.json` | Unchanged since M3 | `321f684cb38dcaa75925eb6c81ca380c1350ce15afe149e03d2667ebeb10e692` |
| `runs/m3/episodes/run-m3-whole/control/0006.json` | Unchanged since M3 | `d9040376bc58086fa41cffb6ceb58a6039d1d8343877b70a6a1f1c3271a52d09` |
| `runs/m3/episodes/run-m3-whole/control/0007.json` | Unchanged since M3 | `a1e2e75d64875e2b3592fcf7440e8935df4f482bf333aa4cdf56e6581f704b31` |
| `runs/m3/episodes/run-m3-whole/control_receipt.json` | Unchanged since M3 | `c25aad50960a2bf6428003b26b1db9a06022d95008afe3416bb634578421e69b` |
| `runs/m3/lessons/3a611909a8301d058afc7166af88865d7ae4c5b8f70ea2480720b04f8023e889.json` | Unchanged since M3 | `3a611909a8301d058afc7166af88865d7ae4c5b8f70ea2480720b04f8023e889` |
| `runs/m3/local_session.txt` | Unchanged since M3 | `3a25b65945163c57302e6923778a11230331c76761ebef91a5658a3ebb0b498e` |
| `runs/m3/students/stu-m2-control.json` | Unchanged since M3 | `d66af782728b225e08007e96cc098a1116f85b37bdac04af6658250df3e3e92c` |
| `runs/m3/students/stu-m2-lesson.json` | Unchanged since M3 | `8254877811a677807e7b036a35e00bfb7b941e3ab27de4f11259042c12b04a28` |
| `runs/m4/episodes/run-m4-between/live/0000.json` | M4, new | `bc37b954ae979afc0622f63b65a0fa6490fa5a196f2585c7ebc825a8031ed332` |
| `runs/m4/episodes/run-m4-between/live/0001.json` | M4, new | `d3b1385c420954f58812ffff59c0d7ba0bd9e6a4c041ebf54e209e37ef7a8f39` |
| `runs/m4/episodes/run-m4-between/live/0002.json` | M4, new | `aba1ba189d15598e01430509c3cd69b84db22d68cea92eaf94166b7f3268872f` |
| `runs/m4/episodes/run-m4-between/writer.lock` | M4, new | `e3b0c44298fc1c149afbf4c8996fb92427ae41e4649b934ca495991b7852b855` |
| `runs/m4/episodes/run-m4-held/barriers/call-2` | M4, new | `fdc935e6a3f33abdcfb4f5d7a335d408b2b988e7a5f8411d9f73349d1fab39be` |
| `runs/m4/episodes/run-m4-held/live/0000.json` | M4, new | `b5d57a51a6395f1f3b7348b0f1a93a32946f987e6c902fc1e97a22b1df7fcf2a` |
| `runs/m4/episodes/run-m4-held/live/0001.json` | M4, new | `c3b2f33f8fce6878f7f9a6f688743c1c75d70ed440bc370c4fb50a56f59cb779` |
| `runs/m4/episodes/run-m4-held/live/0002.json` | M4, new | `d3fc893fc161d4221b0c72bae380a488a6576443045007f75a2f9dedc4ccc3fc` |
| `runs/m4/episodes/run-m4-held/live/0003.json` | M4, new | `c1099fc7562a2e39e2916561904b67ae67f95f5271d866b24495157d5aeccca3` |
| `runs/m4/episodes/run-m4-held/live/0004.json` | M4, new | `be48245e62a3f610c92a6870fc311def920c94279626d6f60c26e7f458d9d0fd` |
| `runs/m4/episodes/run-m4-held/live/0005.json` | M4, new | `f9bb006fba2137db364076ec932dcf0739ebb7eca7ea22bf7df6a74d52a7be9a` |
| `runs/m4/episodes/run-m4-held/live/0006.json` | M4, new | `d8071689afc7641697cf8032b9d3ca307a05beac9b35040b18b81600185ad351` |
| `runs/m4/episodes/run-m4-held/live/0007.json` | M4, new | `571a6196058b524f26ba89c26cd56c8cae3c29bc49fd03732114ab84487fb9ad` |
| `runs/m4/episodes/run-m4-held/live/0008.json` | M4, new | `ab8ffdd1e30d12a4797fbcc58b3726803918548a17267b0f3110e13644bd7e1a` |
| `runs/m4/episodes/run-m4-held/live/0009.json` | M4, new | `d5308c68686b237d13d7361a0d9ff10c3466d27dfb9fb033690c4b5f6f8bc0e4` |
| `runs/m4/episodes/run-m4-held/live/0010.json` | M4, new | `4f2eb1a31e73fd5ea07a617a68c7222c43634e3e92d571a1e9bfd9442992204c` |
| `runs/m4/episodes/run-m4-held/live/0011.json` | M4, new | `5660f1b0cc8bb83fadeb0ba960f77d55e529626004c67f584250e779b30aa3ae` |
| `runs/m4/episodes/run-m4-held/live_receipt.json` | M4, new | `28094e3c8f275688b82abe155456a7c5426107660b8b9c8b3091e54f2bf7253f` |
| `runs/m4/episodes/run-m4-held/requests/req-hold.json` | M4, new | `93f37914ea55f2f3b7f5433e40229204163491d3dc02e4090548d19d6d76cf2c` |
| `runs/m4/episodes/run-m4-held/requests/req-wrong.json` | M4, new | `2f6b11508dcde9ca6c9e704e155beab0e86e2a3fe583fbc7b8c78c3588ca6e21` |
| `runs/m4/episodes/run-m4-held/writer.lock` | M4, new | `e3b0c44298fc1c149afbf4c8996fb92427ae41e4649b934ca495991b7852b855` |
| `runs/m4/episodes/run-m4-killed/live/0000.json` | M4, new | `e4e6b23335a5b0fb226af1a41c264ea0bef59a130ab7cba0865b8593a4429347` |
| `runs/m4/episodes/run-m4-killed/live/0001.json` | M4, new | `46152e548d1f0308b18f169162f42385f4e61fffabce1e8192616fa67d657e45` |
| `runs/m4/episodes/run-m4-killed/live/0002.json` | M4, new | `91bbf3d012177d2eefbc9451e4eb42d4cf3bed713244b3f488ab114a8a7986d5` |
| `runs/m4/episodes/run-m4-killed/live/0003.json` | M4, new | `367185442633f5bb0fc7ea6933439c49471ff95de7c122803dddd3c8bb4bb8ee` |
| `runs/m4/episodes/run-m4-killed/live/0004.json` | M4, new | `2609c0910386b647eb5e97eaf0f1f966397db93e7013ed19511d503b3d01770a` |
| `runs/m4/episodes/run-m4-killed/live_receipt.json` | M4, new | `64e63f88bd63cbd0c9f650939882da2b498e1b8392a3d2eb3aa96a54899d527b` |
| `runs/m4/episodes/run-m4-killed/writer.lock` | M4, new | `e3b0c44298fc1c149afbf4c8996fb92427ae41e4649b934ca495991b7852b855` |
| `runs/m4/episodes/run-m4-source/events.jsonl` | M4, new | `a923465e23c2090897500eae6bf7394c18e5eb6db79e6ebab996b30029d580a8` |
| `runs/m4/episodes/run-m4-source/receipt.json` | M4, new | `e4a87f62980c27ee6309a6f97caf94573ae6113388a9b0d7d487b59f42b5fdba` |
| `runs/m4/episodes/run-m4-stopped/barriers/call-2` | M4, new | `fdc935e6a3f33abdcfb4f5d7a335d408b2b988e7a5f8411d9f73349d1fab39be` |
| `runs/m4/episodes/run-m4-stopped/live/0000.json` | M4, new | `58d011e2a1764b8dca8a7b87c82953f32b4d9badcc914559cf4287c590f1e647` |
| `runs/m4/episodes/run-m4-stopped/live/0001.json` | M4, new | `e4ce7444dd5a7947fd8b62879f08d39757507e811290cd55b657631b423d96e2` |
| `runs/m4/episodes/run-m4-stopped/live/0002.json` | M4, new | `ea5ea1da0c1f923537af22867fc7ad1a35a714f83385e2b13811f253a71234c5` |
| `runs/m4/episodes/run-m4-stopped/live/0003.json` | M4, new | `7ec811a8b838779cea920cabcb84485bedf1fb16e8e5e2193c474ee6d17a865d` |
| `runs/m4/episodes/run-m4-stopped/live/0004.json` | M4, new | `d978e63e018908256d8da1bbd3e23f99934af7c2a9eef6090660e895193d0824` |
| `runs/m4/episodes/run-m4-stopped/live/0005.json` | M4, new | `a1f19e48dae8f1b873447b50320021b87f7b0ff22e2d3039ac143e3d11a49926` |
| `runs/m4/episodes/run-m4-stopped/live/0006.json` | M4, new | `e464a98ff517ae1c9fb7320c49e976e1f16c17cf53d151acf9467fe0f089022b` |
| `runs/m4/episodes/run-m4-stopped/live_receipt.json` | M4, new | `52dadcc74be67674a70d585b34daf67e28ebda5f3a5feb49551549bdfda6f675` |
| `runs/m4/episodes/run-m4-stopped/requests/req-stop.json` | M4, new | `5648d150d2b2323b2f537257a0f5ab5e3f0a1317e6d8d99ec689489bf6b3771c` |
| `runs/m4/episodes/run-m4-stopped/writer.lock` | M4, new | `e3b0c44298fc1c149afbf4c8996fb92427ae41e4649b934ca495991b7852b855` |
| `runs/m4/episodes/run-m4-whole/live/0000.json` | M4, new | `8f9f0eeee3c8dde2cf49ab626a24646681133367c1f9e169e39991bfee88e73c` |
| `runs/m4/episodes/run-m4-whole/live/0001.json` | M4, new | `43f4f557108b010abee9f3a3dad2e4ec3f54ade75bf1db85a9c65e87c62fa234` |
| `runs/m4/episodes/run-m4-whole/live/0002.json` | M4, new | `91bc2870542b775f85ebc5de3f07101eb21012177aa2fb7b107241ae4f924084` |
| `runs/m4/episodes/run-m4-whole/live/0003.json` | M4, new | `b25a8b39dd3e890fd4397ea0c481acc505eff704f5c5d32e631caa9e9dc82508` |
| `runs/m4/episodes/run-m4-whole/live/0004.json` | M4, new | `a8d1e56cb35cd71706f9ddd40d30218e1984cdebafb5fcdd6ba6604f766afd38` |
| `runs/m4/episodes/run-m4-whole/live/0005.json` | M4, new | `87e36f1d680a900ab535005cb70107859caa9170e2a8a7ac6f221aa8eec1fb23` |
| `runs/m4/episodes/run-m4-whole/live/0006.json` | M4, new | `9199f8a23ae4312caca88351ae3eafad6bfbe236c1b9f205f434527b2233b4b2` |
| `runs/m4/episodes/run-m4-whole/live/0007.json` | M4, new | `667f8aa42159a9d400164298d71f44bdc8a29abfee2a69b324ad255362588ed4` |
| `runs/m4/episodes/run-m4-whole/live_receipt.json` | M4, new | `848f63f4f765c4e5ea9b7f1b8fc83b2d2d089076207c66703a907b3d73383694` |
| `runs/m4/episodes/run-m4-whole/writer.lock` | M4, new | `e3b0c44298fc1c149afbf4c8996fb92427ae41e4649b934ca495991b7852b855` |
| `runs/m4/lessons/33ea6c948fcdf0fab6efaaf1e852bff8ca5611df570826b7b5916b8d4638de52.json` | M4, new | `33ea6c948fcdf0fab6efaaf1e852bff8ca5611df570826b7b5916b8d4638de52` |
| `runs/m4/local_session.txt` | M4, new | `e936d249ac3dab318021eaa213d3e5810c449f75fe64da7a322c96907e9a51db` |
| `runs/m4/students/stu-m2-control.json` | M4, new | `d66af782728b225e08007e96cc098a1116f85b37bdac04af6658250df3e3e92c` |
| `runs/m4/students/stu-m2-lesson.json` | M4, new | `462bfe0e4f75327f7aee3ce2caa767c85798b90a2b70e8ef48fab1e89c321d11` |
| `runs/students/stu-demo.json` | Unchanged since M3 | `61022878374407ff941f8f6aa16f1abdab0435be9b6c094b5f320fa176d5671a` |
| `runs/students/stu-small.json` | Unchanged since M3 | `a7c416d0f6946ddb8ce263b92eca65eaf5db758931fb2f0f9dc5677288e05281` |
| `test_control.py` | Unchanged since M3 | `2fd864699da440aaef519351b4dbd7b92a350c79d5a6a789470409bcd9c0e9b3` |
| `test_lessons.py` | Unchanged since M3 | `ead44a92a17ca5e3587c9a41bca8c282e532ca4829b08e92c9ac70cee516cb0c` |
| `test_live.py` | M4, new | `0d3699ba97cd5afbbf9be4f6800d0f447eb060f894b20d5b41cf2f5017f41155` |
| `test_runner.py` | Unchanged since M3 | `1e2312e6ec67f96f3edcd5c896e3481e17eea247fb161c39844db39e819d3394` |

## Gate

Stopped for independent review. M5 was not started. Nothing was queued, published or deployed, and Git was not used.
This work supports no learning claim and no Raptor comparison.
