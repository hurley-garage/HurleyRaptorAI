# The Wondertank, AgentSchool M5: Claude build receipt
2027-01-01 Eastern | Builder: Claude (Opus 5.6) | Authorization: Charlie, offline mock classroom only

**Builder self-test status: PASS. This is NOT independent acceptance.** It covers classroom mechanics with a programmed mock student.
It is not evidence of learning or transfer.

## Result

- **Launch:** double-click `C:\hurley-garage\AgentSchool-PilotA\run_local.cmd`
- **Windows run:** started by Charlie, 22:21:29 to 22:22:05 Eastern, Python 3.14.6. Charlie reported that all checks passed and the classroom opened.
- **Page:** `C:\hurley-garage\AgentSchool-PilotA\runs\m5\class\classroom.html`

| Command on Windows (`python.exe` is Python314) | Result | Exit |
|---|---|---:|
| `python.exe -B -m unittest -v test_runner test_lessons test_control test_live test_classroom` | 115 of 115 passed in 34.432 s: 104 earlier, 11 new | 0 |
| `python.exe -B classroom.py run --runs-dir runs\m5\class --lesson-authorization-ref lesson-auth-m5-classroom-001` | CLASS_HELD | 0 |
| `python.exe -B classroom.py check --runs-dir runs\m5\class` | REPORT_MATCHES_EVIDENCE | 0 |
| `python.exe -B test_classroom.py hashes runs\m5` | 136 files hashed | 0 |

Full output is in `runs/m5/local_session.txt`.

## What the classroom recorded

| Session | Puzzle | Lesson received | Outcome | Turns used (limit 4) | Wrong answers |
|---|---|---|---|---:|---:|
| `attempt` | First | No | Not solved | 4 | 2 |
| `teacher` (scripted worked example) | First | No | Solved | 3 | 0 |
| `first-lesson` | First | Yes | Solved | 3 | 0 |
| `first-control` | First | No | Not solved | 4 | 2 |
| `new-lesson` | Unfamiliar | Yes | Solved | 3 | 0 |
| `new-control` | Unfamiliar | No | Not solved | 4 | 2 |

- With the lesson: 2 of 2 solved. Without: 0 of 2.
- Lesson SHA-256: `dd3819e1a80d85e8a69f7fc7bdec423e9b0983a96f4148ff29127e5475015134`, registered with `lesson-auth-m5-classroom-001`
- The lesson text contains neither puzzle's answer. It was delivered once, on turn 1, to the two lesson sessions only.

## How it is built

- **`classroom.py`** runs the class through the unchanged `runner.py`, then derives `results.json` from replayed evidence.
- **`classroom_view.py`** draws the page from those results only. The page is one offline file that blocks all outside loading.
- **`mock_student.py`** is the student adapter. It imports no scoring or page code. A later student needs the same two methods. None is connected.
- **`classroom_fixture.json`** holds the two puzzles and the lesson text.
- **`check`** rebuilds the results and page from the evidence and compares them byte for byte.

## Checks

- **Baseline before edits:** the M4 ZIP hash matched, and all 131 files on the PC matched its contents.
- **Prior work after the Windows run:** 129 of 131 files are unchanged, including all earlier source, tests and run evidence.
  The other two are `README.md` and `run_local.cmd`.
- **Separate evidence checker,** using no project code: event chains, scoring, turn counts, equal limits, lesson delivery, lesson hash and page
  figures all agree for the six Windows sessions.
- **New tests cover:** hand-worked outcomes, lesson delivery and its absence in controls, fresh sessions, the unfamiliar puzzle, page agreement with
  raw logs, tampering, the approval requirement and separation of the parts. One test uses a student that ignores lessons; the page then shows 0 of 2.
- **Clean extraction of this ZIP** on Linux (Python 3.13.18) as user `nobody`: 115 of 115 passed, a new class ran, and the Windows evidence
  passed `check`. Nothing in the extracted folder changed.
- **Page viewed** in Chromium at desktop and phone widths: no errors and no outside requests.

## To reproduce

`run_local.cmd` only reopens the page when `runs\m5` already holds a class. In an extracted copy, use:

```
python -B -m unittest -v test_runner test_lessons test_control test_live test_classroom
python -B classroom.py check --runs-dir runs/m5/class
python -B classroom.py run --runs-dir runs/review-class --lesson-authorization-ref lesson-auth-review
```

A new class has the same outcomes but different hashes, because the evidence contains timestamps.

## Limits and points for the reviewer

1. **The contrast is by design.** Without a lesson, the mock uses a hasty rule that cannot solve these puzzles. With one, it follows the two inputs the lesson
   names. The 2 of 2 against 0 of 2 result says nothing about a real student.
2. **"Unfamiliar" is narrow.** The second puzzle has a different rule, range and question, but it is the same kind of puzzle (a straight-line rule).
3. **The approval reference is written in `run_local.cmd`.** The builder took the M5 authorization as covering it. As in M2, the program checks its format,
   not who approved it, and the exact lesson hash exists only once the class runs.
4. **The teacher's feedback is a programmed rule** applied to the first attempt's record. It is shown on the page but never sent to a student.
5. **Fresh means a new run and a new student object in the same process.** It is not process or account isolation, which a real student would need.
6. A turn limit reached by the mock is recorded by the runner as `LEARNER_SCRIPT_ENDED`. The page shows it as "Not solved, used 4 of 4 turns".
7. All deferred M4 gates remain open.

## Resources

- Elapsed: about 30 minutes, including roughly 15 to 20 minutes of waiting. Charlie's part: two folder approvals in one prompt, one double-click and one reply.
- Paid API calls, packages and other spending: none. Claude subscription usage: unknown.
- Code was written and first tested in the builder's private workspace, then saved to the PC. The builder has no command shell there.

## Artifacts

Folder: `G:\My Drive\RaptorCollaboration\Brain\Experiments\AgentSchool\Artifacts`

- Receipt: `AgentSchool_M5_Claude_Build_Receipt_20270101.md` (its SHA-256 is reported separately)
- ZIP: `AgentSchool_M5_Claude_Source_Evidence_20270101.zip`, 203,843 bytes, 156 files and 6 empty folders: 129 unchanged, 2 changed, 25 new
- ZIP SHA-256: `974c09a1df7c273e72ae66114dbeb36a4efad4f2fcdad85a356c9922ba5261c0`

The 129 unchanged files match the hashes in the M4 receipt. The other 27, under `AgentSchool-PilotA/`:

| File | Origin | SHA-256 |
|---|---|---|
| `README.md` | Changed | `6943100aacd96fd6a3ce35f5a0f5db8267caa77ebb594e64075e1aec202e8453` |
| `classroom.py` | New | `321632d29e65e2a4fe095524cc882772c3671bd115b67378f43f72f0efe27d2b` |
| `classroom_fixture.json` | New | `8cdcf5d96d05364209b6cd25b29758c3c94d88d53de8d91136e6db73db8211b6` |
| `classroom_view.py` | New | `af914f9c0968d6fbf71a132561dee09bf06e29b8878a9ef582e4c8d08cafcdd3` |
| `mock_student.py` | New | `4ce7211d0ef15292d85591ce5bd1f501bc2802bba9e6e7f7fea6366a8f317ee9` |
| `run_local.cmd` | Changed | `440598223132425aaf5b4ac53184a3f933f327250cb6d2b09cc96ba64b9ccc4f` |
| `runs/m5/class/classroom.html` | New | `32a161d423c1eb3ac79bc9a40ecffcfaf37d07d4f508b95eba0890601358d2f5` |
| `runs/m5/class/episodes/run-m5-attempt/events.jsonl` | New | `9e9293598b5939651cd0013b3b413d6940af21f0526651e958a9823d83f122ed` |
| `runs/m5/class/episodes/run-m5-attempt/receipt.json` | New | `0e6ca0d39e9d09b5ce6b81a6887a96d21fbb9c11272a9213a7b752a34727ab34` |
| `runs/m5/class/episodes/run-m5-first-control/events.jsonl` | New | `c5fe8ab154d749f8646ecfa599ae29d165a9d0d638137ba989468026a6675c8a` |
| `runs/m5/class/episodes/run-m5-first-control/receipt.json` | New | `07f300bcd390387c24a3ce6946fd3e4c7d0b0c684cd2ea332d371a8dec0ee2fc` |
| `runs/m5/class/episodes/run-m5-first-lesson/events.jsonl` | New | `2970a18da8738fa4ffd0c59e8d8fc8d3f37ae513b09e604091cba9e1bde361e9` |
| `runs/m5/class/episodes/run-m5-first-lesson/receipt.json` | New | `33769469952f2ffc08318988e9931f0f3aca6de2a79a906b8ec420e68dfa11a1` |
| `runs/m5/class/episodes/run-m5-new-control/events.jsonl` | New | `1736f7accfac9b9f5f7ff64660c79ca316583b50fad5798bbdcdc9ab08dd1611` |
| `runs/m5/class/episodes/run-m5-new-control/receipt.json` | New | `6f083a50c8772802f63de041371c002c3d72ebbb0f16c50266a6bca54e35e8b7` |
| `runs/m5/class/episodes/run-m5-new-lesson/events.jsonl` | New | `dac50204df3d50cb371f936e25bfbd859278b4965142f4c7d322c64427e765ab` |
| `runs/m5/class/episodes/run-m5-new-lesson/receipt.json` | New | `cc73ed5d6689214cec8cd98ea9f639cb5530ce015228a1cce2f24202e9977d23` |
| `runs/m5/class/episodes/run-m5-teacher/events.jsonl` | New | `41403941783a0329b0c0ece4c9d94f79f696f95b3e43c8c966db6b6a561203b9` |
| `runs/m5/class/episodes/run-m5-teacher/receipt.json` | New | `f34af47565f6261d5a879221539aa3fa4818f005cbc8411d77982ff5c575ecde` |
| `runs/m5/class/lessons/dd3819e1a80d85e8a69f7fc7bdec423e9b0983a96f4148ff29127e5475015134.json` | New | `dd3819e1a80d85e8a69f7fc7bdec423e9b0983a96f4148ff29127e5475015134` |
| `runs/m5/class/results.json` | New | `ff02855beb58a0041eaabed184b69d0d17c9eb66ede704f38ece5814abf55150` |
| `runs/m5/class/students/stu-m5-control.json` | New | `652535fd4489211b6b5fa8566eab3f7ee97c748940fe7a2e09ecac6c223e8b6c` |
| `runs/m5/class/students/stu-m5-first.json` | New | `3a4ba9cac151a16e14a654995e274eb7b70d5ba5fcfb66d8caaca1c0bc5d6d37` |
| `runs/m5/class/students/stu-m5-lesson.json` | New | `1f28327474a07dc75e9fe3fa2d9e6079ed952469d529092a36c6144b612d440b` |
| `runs/m5/class/students/stu-m5-teacher.json` | New | `480658df635a049e0734d98fb6ea02713716c3c883288003d10fe56f2addbda2` |
| `runs/m5/local_session.txt` | New | `efca3aab3214dcb9e1ab4678e9bf3ffd131fb9afe58617afa2396bac3cd87969` |
| `test_classroom.py` | New | `d3e5ac151bccc02abc7287f592854e78a76216173a4caa131da03b1d0ebbdc0a` |

## Gate

Stopped for independent review. M6 and the real Happy experiment were not started. Nothing was queued, published or deployed, and Git and Raptor were not touched.
