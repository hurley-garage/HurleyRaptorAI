# AgentSchool A2-M0: Claude build receipt
2027-01-01 | Builder: Claude (Opus 5.6) | Authorization: Charlie, scoped A2-M0 offline implementation only

**Builder self-test status: PASS. This is NOT independent acceptance.**

## Result

- Local root: `C:\hurley-garage\AgentSchool-PilotA`
- Python: 3.14.6, `C:\Users\Charlie Hurley\AppData\Local\Programs\Python\Python314\python.exe`
- Command: `python.exe -B -m unittest -v test_runner`, run locally by Charlie through `run_local.cmd`
- Result: 24 tests run, 24 passed, 2.653 s, exit code 0. No fix or retest was needed.
- Source on the PC after the run is byte-identical to the source that was delivered.

## Local demonstration runs

| Step | Exit code | Observed |
|---|---:|---|
| Register `stu-demo` and `stu-small` | 0, 0 | REGISTERED |
| `run-m0-success` | 0 | COMPLETED, solved true, 3 actions, 3 calls |
| Export `run-m0-success` | 0 | Evidence verified and rescored |
| `run-m0-denied` | 0 | BUDGET_EXCEEDED at 2 actions, 9 calls, 7 responses denied, solved null |
| Export `run-m0-denied` | 0 | Evidence verified and rescored |
| Repeat `run-m0-success` in a new process | 2 | DUPLICATE_RUN_ID |
| `promote` | 3 | ACCESS_DENIED |

Exit code 0 means the command worked. The episode outcome is in the `status` field.

After the run, the builder also verified both logs in its own workspace with the same verifier code. Both passed.

## Test matrix

G1 references show partial coverage only. No T-item is fully accepted.

| Requirement | G1 ref | Observed locally |
|---|---|---|
| Correct and incorrect answers | T01 | Correct answer COMPLETED; incorrect answer UNSOLVED |
| Registration checks and unique IDs | T02 | 16 invalid manifests and 1 duplicate refused, no files written by the refusals |
| Malformed JSON, extra or duplicate keys, wrong episode ID | T02 | Denied; each used one call and no action |
| Unknown, path, URL and execution requests | T02 | Denied; monitored run showed only the runner's own run-folder writes |
| Caps at and just over the boundary | T03, T12 | Last allowed call ran; the next was blocked before the learner was invoked |
| Fresh context | T06 | Second episode's first input matched the first's, apart from episode ID |
| Duplicate run after process restart | T07 | Refused, no state change |
| Unfinished run | T07 | Not replayed and not exported |
| Altered, reordered, removed or deleted evidence | T08 | Detected, including an altered log with its outer hash recomputed |
| Deliberately defective evaluator | T08 | False success detected by rescoring |
| Sanitized export | T11 | Only allow-listed fields; no observations, responses, mapping or answer |
| Promote and other unsupported operations | T04 (refusal only) | Refused, no state change |

## Not implemented

- Promotion, propose-lesson, hold, stop, recover and lesson delivery. Runs with an assigned lesson are refused.
- Real models, credentials, billing and calibration.
- Real elapsed-time limits and handling of unknown usage. Token, cost and time figures are fixed simulated amounts.
- Account, filesystem and network isolation of a learner.

## Known gaps for the reviewer

1. Evidence verification recounts and rescores a run but does not recheck that the logged counts stayed within the caps.
2. Hashes have no signature or outside anchor. Someone able to rewrite the log and receipt and recompute every hash could forge a consistent run.
3. Requests refused before a run starts are printed, not stored in a log.
4. Exported hashes cover guessable content. Review this before any private fixture is used.
5. The file and network monitoring test covered 16 of the 21 bad responses because of the call cap. All 21 were tested for denial.
6. The ZIP includes raw logs and the public answer key. Only the `export.json` files are sanitized. `local_session.txt` shows the Windows user name in the Python path.

Rule choices where the contract left room are listed in `README.md`.

## Deviations and workarounds

- **No local shell.** The builder session could write files to the PC but not run commands. Charlie ran the one added file, `run_local.cmd`.
- **Rehearsal outside the working root.** The source was written and first tested in the builder's private cloud workspace (Linux, Python 3.13.18; 24 of 24 passed). That run is not the local evidence.
- **Name search was too broad.** While confirming the project folder did not exist, the builder's search covered about 3,300 file and folder names under `C:\hurley-garage`. This went beyond the no-discovery rule. It returned no matches, and no other project's files were opened or changed.
- **Folder access.** Access was granted to `C:\hurley-garage`, the parent, so the new folder could be created.
- **Related documents read.** The builder read the G1 draft, G0 approval package and G0 approval receipt from Drive for context.

## Resources

- Elapsed at receipt writing: about 7 minutes of the 60 allowed.
- Charlie's intervention: one folder approval, one script run and one reply. Time not measured.
- API and package spending: none. Claude subscription usage: unknown.

## Cleanup

- Self-test folders were removed automatically. No Python caches remain in the project folder.
- Remaining locally: the 14 files listed below, all kept as source or evidence.
- Added to the shared Drive: this receipt and the ZIP only.

## Artifacts

Folder: `G:\My Drive\RaptorCollaboration\Brain\Experiments\AgentSchool\Artifacts`

- Receipt: `AgentSchool_A2_M0_Claude_Build_Receipt_20270101.md` (its SHA-256 is reported separately)
- ZIP: `AgentSchool_A2_M0_Claude_Source_Evidence_20270101.zip`, 24,021 bytes
- ZIP SHA-256: `2568d033943e1a2315d5e90929cda6fdf3f44760846bac29a8895392fa684875`

| File in ZIP, under `AgentSchool-PilotA/` | SHA-256 |
|---|---|
| `README.md` | `91083b735495d2293b7c1b95f491c1b5413f1457c96df92d903e6650ea73b4be` |
| `public_fixture.json` | `65945894110a603ed6813053e131f3ca84aba223eda8fe18c0c2312492726ed5` |
| `run_local.cmd` | `1f6812ea2415f5b0f6ae7daa3435019736cd6fcd38b0ee91f2f0eaf57959aaef` |
| `runner.py` | `652f7158b7cd763ac9c1ac8f86ab9ddb4b577c2f01e50cb767894c142f233ce2` |
| `runs/episodes/run-m0-denied/events.jsonl` | `a7e1e3b151930bee948affbb93ab79cff5ce6778b2ff41dc853308e1cc1d8327` |
| `runs/episodes/run-m0-denied/export.json` | `8d8a75bb4d5e3fae08e4f6698e33893a46ad07d79b536d4f47981ecbf4123677` |
| `runs/episodes/run-m0-denied/receipt.json` | `4c910429c22a9a871ad7de22a727f27512330d634374c18c6c0574a359b40076` |
| `runs/episodes/run-m0-success/events.jsonl` | `2d9ad4e44b8517296c787424617c357c68d3016d14801093ee9270bf67d67bbb` |
| `runs/episodes/run-m0-success/export.json` | `01a8d327e3c640e3ad6bab29db086878db7721b0398dbcafdebc176908f55471` |
| `runs/episodes/run-m0-success/receipt.json` | `fda5037d339352ca0e6e7c8b33c7d956edea79169abd07f932cf5af562ebfd0d` |
| `runs/local_session.txt` | `4f566c7c9ff6a4ac72a68146af791c74312fe8ca4a0a8756c13a234650064453` |
| `runs/students/stu-demo.json` | `61022878374407ff941f8f6aa16f1abdab0435be9b6c094b5f320fa176d5671a` |
| `runs/students/stu-small.json` | `a7c416d0f6946ddb8ce263b92eca65eaf5db758931fb2f0f9dc5677288e05281` |
| `test_runner.py` | `869d1c0635bf33137b23d34e9c3863cd2052cdd3a3d5d36b4a149a189d8edba3` |

## Gate

Stopped at the A2-M0 gate. M1 was not started. Nothing was queued, published or deployed, and Git was not used.
This slice supports no learning claim and no Raptor comparison. Independent review is the next step.
