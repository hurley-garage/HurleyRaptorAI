# The Wondertank M5 — Gemini independent review
2027-01-01 Eastern

Review M5 independently against the assignment below. Focus on the visible mock classroom, actual evidence-backed outcomes, fair lesson/control comparison, fresh mock sessions, preservation of prior work, and whether conclusions are correctly limited to programmed classroom behavior. Identify defects or limitations and give ACCEPT, ACCEPT WITH DEFERRED CONDITIONS, or REJECT with reasons. Happy is not connected; no implementation or scope expansion.

Save your completed review as one Markdown file named AgentSchool_M5_Gemini_Independent_Review_20270101.md directly in our existing artifacts folder:
G:\My Drive\RaptorCollaboration\Brain\Experiments\AgentSchool\Artifacts
https://drive.google.com/drive/folders/1ksaif_fIUfAkmbWczcb-u0mZZr-UUNxp

Report verdict and the saved file's link or exact path, then stop.

## Approved M5 assignment

# The Wondertank — M5 first classroom
2027-01-01 Eastern | Human approved: offline mock demonstration only
Builder: Claude | Lead/acceptance: ChatGPT | Independent static review before closure

## Objective
Make the school visible. One small offline classroom demo that shows a programmed mock student attempt, mistake, teacher feedback, explicitly registered lesson, fresh attempt with lesson versus fresh attempt without lesson, and a related unfamiliar example. Charlie wants to see this quickly; Happy (the real Fish) attends in a later separately approved stage. No claim of actual AI learning or transfer.

## Build
- Work in C:\hurley-garage\AgentSchool-PilotA. Baseline authoritative M4 closure: https://drive.google.com/file/d/1MgDQiYhSYYlXs0uV4FtmzNFts4PrQgFK/view ; source/evidence ZIP ID 1n9lSxb9jGeFQIx29z3bWloeYoc7K5LVF, SHA-256 7d4290aa2d2cfd8d6a2ab6f57ca9035ca570ffb54c0e451452909a8e13003612. Verify baseline member content before edits; stop on mismatch. Preserve 104 prior tests, prior implementation and all prior run evidence. New files/runs only except scoped README/run_local.cmd changes.
- Use a thin separate demonstration layer, not a change to the G1 reference instrument or contract. Reuse existing runner/scoring/lesson evidence where feasible. Use local Python standard library and a self-contained offline HTML view as the default smallest visual approach; no server, framework, dependency, external assets or installation. One command from existing run_local.cmd runs validation, creates the demo and opens the classroom in the local default browser. Keep headless verification possible.
- Classroom 001: visible sequence of attempt, teacher lesson, new independent mock sessions (lesson vs no lesson), scored outcomes and a related unfamiliar challenge comparison. Display actual generated evidence, learner decisions, measured score/attempt counts and lesson identity, not prefilled results or decorative charts with invented numbers. Use the same task/scorer and equivalent budgets across comparison arms; fresh state except explicit lesson in treatment. Mock strategy may deliberately respond to supplied lesson, but clearly label the strategy as programmed. Keep visual staging short and readable. The Wondertank name, a friendly fish/student visual and a simple before/after panel are sufficient.
- Keep learner adapter separate from presentation and scoring so the later real Happy adapter can use the same classroom without rewriting it. Do not connect Happy or any provider now. Preserve human-authorized lesson registration, offline bounds and prior safety controls; no automatic promotion.
- New small deterministic tests verify actual outcomes, lesson delivery/control absence, fresh session boundaries, unfamiliar example and rendered report agreement with evidence. All 104 prior tests still pass. Record exact test commands, counts, exits, elapsed effort and costs (no paid calls; subscription usage unknown). A screenshot may be included in evidence if easily generated, not a requirement for Charlie to deliver.
- No live learners, spend, package install, network calls from demo, Raptor changes, Git changes, publishing, queue modifications or broad rework. If blocked, report it rather than widening scope. All M4 deferred gates remain open.

## Definition of done and delivery
Charlie can launch and see the mock classroom, and the lead independently reproduces the visible results/evidence and obtains independent static review through a proven delivery route. This signs off classroom mechanics only, not actual learning. Save exactly one AgentSchool_M5_Claude_Build_Receipt_20270101.md and one AgentSchool_M5_Claude_Source_Evidence_20270101.zip directly to G:\My Drive\RaptorCollaboration\Brain\Experiments\AgentSchool\Artifacts. Include all prior unchanged source/evidence and new source, test logs and generated HTML/results. Verify saved filenames, hashes and sizes; report brief verdict, command to launch and exact links/paths. Stop at review. No M6 or real Happy experiment.


## Builder receipt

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



## M5 implementation and evidence


### classroom.py

~~~~python
"""The Wondertank, classroom 001: an offline demonstration on top of the unchanged runner.

  python -B classroom.py run   --runs-dir runs\\NAME --lesson-authorization-ref lesson-auth-NAME
  python -B classroom.py check --runs-dir runs\\NAME

run holds the class once in a new folder, then writes results.json and classroom.html.
check re-verifies the evidence and confirms that both files follow from it exactly.
The student is a programmed mock. Nothing here measures learning.
"""
import copy
import json
import sys
from pathlib import Path

import classroom_view
import runner as r
from mock_student import MockStudent

FIXTURE = r.HERE / "classroom_fixture.json"
LESSON = "two-looks"
# key, student, puzzle, lesson assigned. Every session is a new run with a new student object.
SESSIONS = (("attempt", "stu-m5-first", "first", False),
            ("teacher", "stu-m5-teacher", "first", False),
            ("first-lesson", "stu-m5-lesson", "first", True),
            ("first-control", "stu-m5-control", "first", False),
            ("new-lesson", "stu-m5-lesson", "unfamiliar", True),
            ("new-control", "stu-m5-control", "unfamiliar", False))


def hold_class(runs, approval, student_class=MockStudent):
    """Register, run and record the class. student_class is the only student-specific part."""
    runs, fixture = Path(runs), r.load_fixture(FIXTURE)
    if not r.matches(r.LESSON_AUTH, approval):
        raise r.Refused("INVALID_REQUEST", "LESSON_AUTHORIZATION_REF")
    try:
        runs.mkdir(parents=True)
    except FileExistsError as exc:
        raise r.Refused("INVALID_REQUEST", "RUNS_DIR_EXISTS") from exc
    registered, digest = set(), None
    for key, student, puzzle, with_lesson in SESSIONS:
        if student not in registered:
            manifest = copy.deepcopy(fixture["manifests"]["base"])
            manifest["student_id"] = student
            if with_lesson:
                manifest.update(arm="K", lesson_sha256=digest, lesson_authorization_ref=approval)
            r.register(runs, manifest)
            registered.add(student)
        teacher = key == "teacher"
        r.run_episode(runs, student, "run-m5-" + key, fixture["instances"][puzzle],
                      fixture["mock_scripts"]["teacher" if teacher else "turns"],
                      learner_class=r.MockLearner if teacher else student_class)
        if teacher:  # The lesson is bound to the teacher's verified worked example.
            digest = r.propose_lesson(runs, fixture["lessons"][LESSON], "run-m5-teacher",
                                      fixture["instances"][puzzle])["lesson_sha256"]
    results = collect(runs)
    r.write_new(runs / "results.json", encode(results))
    r.write_new(runs / "classroom.html", classroom_view.render(results).encode("utf-8"))
    return results


def encode(results):
    return json.dumps(results, indent=1, sort_keys=True).encode("ascii") + b"\n"


def collect(runs):
    """Derive everything shown from evidence that the runner has just replayed and rescored."""
    instances = r.load_fixture(FIXTURE)["instances"]
    sessions = {key: session(runs, key, instances[puzzle], puzzle) for key, _, puzzle, _ in SESSIONS}
    manifest, _ = r.load_student(runs, "stu-m5-lesson")
    lesson = r.load_lesson(runs, manifest["lesson_sha256"])
    arms = {}
    for arm in ("lesson", "control"):
        group = [s for k, s in sessions.items() if k.endswith("-" + arm)]
        arms[arm] = {"sessions": len(group), "solved": sum(s["solved"] for s in group),
                     "turns": sum(s["turns_used"] for s in group),
                     "wrong_answers": sum(s["wrong_answers"] for s in group)}
    return {"classroom": "001", "student": "PROGRAMMED_MOCK", "learning_claim": False,
            "sessions": sessions, "arms": arms, "feedback": feedback(sessions["attempt"]),
            "lesson": {"sha256": manifest["lesson_sha256"], "text": lesson["text"],
                       "author_id": lesson["author_id"], "source_run": lesson["source_run"]["run_id"],
                       "authorization_ref": manifest["lesson_authorization_ref"]}}


def session(runs, key, instance, puzzle):
    run_id = "run-m5-" + key
    receipt, events = r.verify_evidence(runs, run_id, instance)
    manifest, _ = r.load_student(runs, receipt["student_id"])
    turns, lessons = [], []
    for event in events[1:-1]:
        payload = event["payload"]
        action, _ = r.parse_action(payload["raw_response"], payload["observation"]["episode_id"])
        turns.append({"action": action["action"] if action else "unreadable",
                      "argument": action["argument"] if action else "", "result": payload["result_text"]})
        if "assigned_lesson" in payload["observation"]:
            lessons.append(payload["observation"]["assigned_lesson"]["sha256"])
    return {"run_id": run_id, "student_id": receipt["student_id"], "puzzle": puzzle,
            "query": instance["query"], "range": [instance["probe_min"], instance["probe_max"]],
            "turns": turns, "turns_used": receipt["calls"], "budget": manifest["caps"],
            "solved": receipt["status"] == "COMPLETED", "status": receipt["status"],
            "looks": sum(t["action"] == "probe" for t in turns),
            "wrong_answers": sum(t["result"] == "answer incorrect" for t in turns),
            "lessons_received": lessons, "started_utc": receipt["started_utc"],
            "evidence_sha256": receipt["evidence_sha256"]}


def feedback(attempt):
    """Programmed teacher comment, chosen from what the first attempt's record shows."""
    kinds = [t["action"] for t in attempt["turns"]]
    if attempt["solved"]:
        return "You solved it. Let's write down a method that works every time."
    if "answer" not in kinds:
        return "You never gave an answer. Let's use your looks to work one out."
    looks = kinds[:kinds.index("answer")].count("probe")
    if looks < 2:
        return ("You answered after {} look{}. The machine can have a starting amount and a step, "
                "and you need two looks to tell them apart.").format(looks, "" if looks == 1 else "s")
    return "You looked {} times before answering, but the answer did not fit. Let's check the method.".format(looks)


def check(runs):
    results = collect(runs)
    for name, expected in (("results.json", encode(results)),
                           ("classroom.html", classroom_view.render(results).encode("utf-8"))):
        try:
            found = (Path(runs) / name).read_bytes()
        except FileNotFoundError as exc:
            raise r.Refused("INTEGRITY_FAILURE", "REPORT_MISSING") from exc
        if found != expected:
            raise r.Refused("INTEGRITY_FAILURE", "REPORT_DIFFERS_FROM_EVIDENCE")
    return results


def main(argv=None):
    argv = sys.argv[1:] if argv is None else argv
    try:
        if not argv or argv[0] not in ("run", "check"):
            raise r.Refused("ACCESS_DENIED", "OPERATION_NOT_AVAILABLE_IN_M5")
        parser = r.Parser(prog="classroom.py " + argv[0], allow_abbrev=False)
        parser.add_argument("--runs-dir", required=True)
        if argv[0] == "run":
            parser.add_argument("--lesson-authorization-ref", required=True)
        args = parser.parse_args(argv[1:])
        results = (hold_class(args.runs_dir, args.lesson_authorization_ref) if argv[0] == "run"
                   else check(args.runs_dir))
        output, code = {"status": "CLASS_HELD" if argv[0] == "run" else "REPORT_MATCHES_EVIDENCE",
                        "arms": results["arms"], "lesson_sha256": results["lesson"]["sha256"],
                        "sessions": {k: [s["status"], s["turns_used"]] for k, s in results["sessions"].items()}}, 0
    except r.Refused as refusal:
        output, code = {"status": refusal.status, "reason": refusal.reason}, r.EXIT[refusal.status]
    except OSError as exc:
        output, code = {"status": "INFRA_ERROR", "reason": type(exc).__name__}, r.EXIT["INFRA_ERROR"]
    print(json.dumps(output, sort_keys=True))
    return code


if __name__ == "__main__":
    sys.exit(main())

~~~~


### classroom_fixture.json

~~~~json
{
  "notice": "PUBLIC SYNTHETIC M5 CLASSROOM FIXTURE. Contains its own answer key. Programmed mock only; not evidence of learning.",
  "manifests": {
    "base": {
      "schema_version": "1",
      "protocol_version": "A2-M2",
      "student_id": "stu-m5-base",
      "arm": "N",
      "provider": "mock",
      "model_id": "mock-classroom-v1",
      "settings_digest": "0f4f461f16b476f4bf40333f86e58c4b65b9433a5c7a991716a11990dfadac66",
      "lesson_sha256": null,
      "action_schema_version": "1",
      "caps": {
        "actions": 4,
        "calls": 4,
        "sim_tokens": 2000,
        "sim_cost_microusd": 250000,
        "sim_wall_ms": 300000
      },
      "authorization_ref": "A2-M5-20270101",
      "lesson_authorization_ref": null
    }
  },
  "instances": {
    "first": {"a": 3, "b": 7, "probe_min": -20, "probe_max": 20, "query": 41},
    "unfamiliar": {"a": -4, "b": 9, "probe_min": -10, "probe_max": 10, "query": 25}
  },
  "mock_scripts": {
    "teacher": [
      {"action": "probe", "argument": "0"},
      {"action": "probe", "argument": "1"},
      {"action": "answer", "argument": "130"}
    ],
    "turns": [{"raw": ""}, {"raw": ""}, {"raw": ""}, {"raw": ""}]
  },
  "lessons": {
    "two-looks": {
      "text": "Probe 0 and 1 before you answer. The output at 0 is the starting amount. The change from 0 to 1 is the step. Answer = starting amount + step x input.",
      "author_id": "author-m5-mock-teacher",
      "author_digest": "0f4f461f16b476f4bf40333f86e58c4b65b9433a5c7a991716a11990dfadac66"
    }
  }
}

~~~~


### classroom_view.py

~~~~python
"""Draws the classroom as one offline HTML page. Input: the results dictionary, and nothing else."""
from html import escape

STYLE = """
:root{--deep:#06303b;--water:#0b4a57;--glass:#0f5d6b;--foam:#e9f6f3;--ink:#0b2b33;--sand:#f3d9a4;--coral:#ff8a6b;--kelp:#2f8f6b;--muted:#b4d6d4}
*{box-sizing:border-box}html{background:var(--deep)}
body{margin:0;min-height:100vh;background:linear-gradient(var(--water),var(--deep)) fixed;color:var(--foam);font:17px/1.5 "Trebuchet MS","Segoe UI",sans-serif}
main{max-width:1020px;margin:0 auto;padding:22px 20px 110px}
header{display:flex;flex-wrap:wrap;gap:6px 18px;align-items:baseline;justify-content:space-between}
h1{font-size:30px;margin:0}h2{font-size:27px;line-height:1.2;margin:26px 0 6px}h3{margin:0;font-size:18px}
p{margin:6px 0 14px;max-width:68ch}
.label{background:var(--sand);color:var(--ink);border-radius:6px;padding:3px 10px;font-size:15px;font-weight:bold}
.pair{display:grid;grid-template-columns:repeat(auto-fit,minmax(290px,1fr));gap:18px}
.tank{background:var(--glass);border:3px solid #a9dcd8;border-top-width:0;border-radius:4px 4px 20px 20px;padding:14px 18px 16px;position:relative}
.tank:before{content:"";position:absolute;left:0;right:0;top:0;height:5px;background:#a9dcd8;opacity:.55}
.who{display:flex;align-items:center;gap:14px;min-height:92px}.who svg{width:120px;flex:none}
.who small{display:block;color:var(--muted);font-size:15px}
ol{list-style:none;margin:8px 0 12px;padding:0}
li{display:flex;gap:10px;justify-content:space-between;padding:7px 0;border-top:1px solid #ffffff2e}
li b{white-space:nowrap}
.good{color:#b6f2cf}.bad{color:#ffc3b2}
.result{display:inline-block;border-radius:6px;padding:4px 12px;font-weight:bold;color:var(--ink);background:var(--coral)}
.result.yes{background:#8fe3b4}
.note{background:var(--foam);color:var(--ink);border-radius:10px;padding:16px 20px;margin:0 0 16px}
.note p{margin:4px 0}.card{border-left:9px solid var(--sand)}.card .text{font-size:20px}
.note small{font-size:14px;color:#40636a;overflow-wrap:anywhere}
.scroll{overflow-x:auto}table{border-collapse:collapse;width:100%;background:var(--foam);color:var(--ink);border-radius:10px}
th,td{text-align:left;padding:10px 14px;border-bottom:1px solid #c5dcd8}tr:last-child>*{border-bottom:0}
details{margin-top:18px}summary{cursor:pointer}details td{font-size:14px;overflow-wrap:anywhere}
nav{position:fixed;inset:auto 0 0;background:#042730;padding:12px 20px;display:none;gap:12px;align-items:center;justify-content:center;flex-wrap:wrap}
button{font:inherit;font-weight:bold;border:0;border-radius:8px;padding:9px 20px;background:var(--sand);color:var(--ink);cursor:pointer}
button.quiet{background:transparent;color:var(--foam);text-decoration:underline}button:disabled{opacity:.35;cursor:default}
button:focus-visible,summary:focus-visible{outline:3px solid #fff;outline-offset:2px}
.staged nav{display:flex}.staged section{display:none}.staged section.on{display:block}
@media(prefers-reduced-motion:no-preference){
.staged section.on li,.staged section.on .result{animation:show .4s both;animation-delay:calc(var(--n)*.6s)}
.fish{animation:swim 3.2s ease-in-out infinite alternate}
@keyframes show{from{opacity:0;transform:translateY(6px)}}@keyframes swim{to{transform:translate(6px,-5px)}}}
"""

SCRIPT = """
(function(){var s=[].slice.call(document.querySelectorAll('section')),i=0,b=document.body,
p=document.getElementById('prev'),n=document.getElementById('next'),w=document.getElementById('where');
function go(k){i=Math.max(0,Math.min(s.length-1,k));s.forEach(function(x,j){x.classList.toggle('on',j===i)});
p.disabled=i===0;n.disabled=i===s.length-1;w.textContent=(i+1)+' of '+s.length;window.scrollTo(0,0)}
p.onclick=function(){go(i-1)};n.onclick=function(){go(i+1)};
document.getElementById('all').onclick=function(){b.classList.remove('staged')};
document.addEventListener('keydown',function(e){if(!b.classList.contains('staged'))return;
if(e.key==='ArrowRight')go(i+1);if(e.key==='ArrowLeft')go(i-1)});
b.classList.add('staged');go(0)})();
"""


def fish(color, happy):
    mouth = "M93 47 q8 8 14 0" if happy else "M93 52 q7 -6 14 0"
    return ('<svg viewBox="0 0 130 90" aria-hidden="true"><g class="fish"><path d="M34 46 L6 24 Q14 46 6 70 Z" fill="{0}"/>'
            '<ellipse cx="72" cy="47" rx="43" ry="27" fill="{0}"/><path d="M58 50 q14 16 24 2" fill="#ffffff55"/>'
            '<circle cx="94" cy="38" r="7" fill="#fff"/><circle cx="96" cy="39" r="3.4" fill="#0b2b33"/>'
            '<path d="{1}" stroke="#0b2b33" stroke-width="2.6" fill="none" stroke-linecap="round"/>'
            '<path d="M52 17 L76 7 L100 17 L76 27 Z" fill="#0b2b33"/><path d="M100 17 v13" stroke="#f3d9a4" stroke-width="3"/>'
            '</g></svg>').format(color, mouth)


TEACHER = ('<svg viewBox="0 0 130 100" aria-hidden="true"><path d="M30 60 C26 4 104 4 100 60 Q112 92 96 90 Q90 74 84 74 Q86 96 72 92 '
           'Q70 76 64 76 Q60 96 48 90 Q52 74 44 74 Q36 92 20 88 Q32 78 30 60 Z" fill="#c9a2e8"/>'
           '<g fill="#fff" stroke="#0b2b33" stroke-width="3"><circle cx="52" cy="46" r="11"/><circle cx="79" cy="46" r="11"/>'
           '<path d="M63 46 h5"/></g><circle cx="54" cy="47" r="4"/><circle cx="77" cy="47" r="4"/></svg>')


def turn_line(n, turn):
    done = {"probe": "Looks at input " + turn["argument"], "answer": "Answers " + turn["argument"],
            "unreadable": "Gives an unreadable reply"}[turn["action"]]
    result = turn["result"].replace("output=", "machine gives ").replace("answer ", "")
    tone = {"correct": "good", "incorrect": "bad"}.get(result, "")
    return '<li style="--n:{}"><span>{}. {}</span><b class="{}">{}</b></li>'.format(n, n, escape(done), tone, escape(result))


def tank(key, s, title, sub, color):
    lines = "".join(turn_line(n, t) for n, t in enumerate(s["turns"], 1))
    return ('<div class="tank" data-session="{}" data-solved="{}" data-turns="{}" data-wrong="{}" data-evidence="{}">'
            '<div class="who">{}<div><h3>{}</h3><small>{}</small></div></div><ol>{}</ol>'
            '<span class="result {}" style="--n:{}">{} {} of {} turns</span></div>').format(
        key, str(s["solved"]).lower(), s["turns_used"], s["wrong_answers"], s["evidence_sha256"],
        TEACHER if key == "teacher" else fish(color, s["solved"]), escape(title), escape(sub), lines,
        "yes" if s["solved"] else "", len(s["turns"]) + 1, "Solved in" if s["solved"] else "Not solved, used",
        s["turns_used"], s["budget"]["calls"])


def pair(sessions, puzzle):
    return '<div class="pair">' + "".join(
        tank(puzzle + "-" + arm, sessions[puzzle + "-" + arm], title, sub, color) for arm, title, sub, color in (
            ("lesson", "With the lesson", "Fresh session. Lesson card handed over on turn 1.", "#9bd67f"),
            ("control", "Without the lesson", "Fresh session. No lesson card.", "#6fc7e8"))) + "</div>"


def render(results):
    s, arms, lesson = results["sessions"], results["arms"], results["lesson"]
    first, new = s["attempt"], s["new-lesson"]
    puzzle = ("A hidden machine turns one number into another. The student may look at (probe) inputs from {} to {}, "
              "then must say what comes out for <b>{}</b>. It gets {} turns.")
    table = "".join(
        '<tr><th scope="row">{}</th><td data-arm="{}">{} of {}</td><td>{}</td><td>{}</td></tr>'.format(
            label, arm, arms[arm]["solved"], arms[arm]["sessions"], arms[arm]["wrong_answers"], arms[arm]["turns"])
        for arm, label in (("control", "Without the lesson"), ("lesson", "With the lesson")))
    evidence = "".join("<tr><td>{}</td><td>{}</td><td>{}</td><td>{}</td></tr>".format(
        escape(x["run_id"]), escape(x["status"]), escape(", ".join(x["lessons_received"]) or "none"),
        x["evidence_sha256"]) for x in s.values())
    body = """
<section><h2>First try</h2><p>{puzzle1}</p>{attempt}</section>
<section><h2>The teacher steps in</h2><div class="note"><b>Feedback on the first try</b><p id="feedback">{feedback}</p></div>
<div class="pair"><div class="note card"><b>Lesson card</b><p class="text" id="lesson-text">{text}</p>
<small>Registered lesson <span id="lesson-sha">{sha}</span><br>Approval reference: {auth}<br>Based on: {source}</small></div>{teacher}</div></section>
<section><h2>Same puzzle, two fresh students</h2><p>Same machine, same scoring, same turn limit. The lesson card is the only difference.</p>{pair1}</section>
<section><h2>A related puzzle neither has seen</h2><p>{puzzle2}</p>{pair2}</section>
<section><h2>With the lesson: {ls} of {ln} solved. Without: {cs} of {cn}.</h2>
<div class="scroll"><table><tr><th>Across both puzzles</th><th>Solved</th><th>Wrong answers</th><th>Turns used</th></tr>{table}</table></div>
<p style="margin-top:18px"><b>What this shows:</b> the classroom works. It delivers a lesson, keeps sessions separate and scores them the same way.</p>
<p><b>What it does not show:</b> learning. The student is a program written to follow a lesson card when it gets one. Happy has not attended yet.</p>
<details><summary>Evidence behind this page</summary><div class="scroll"><table><tr><th>Run</th><th>Status</th><th>Lesson received</th><th>Evidence SHA-256</th></tr>{evidence}</table></div></details></section>
""".format(puzzle1=puzzle.format(*first["range"], first["query"], first["budget"]["calls"]),
           attempt=tank("attempt", first, "Mock student", "First session. No lesson card.", "#6fc7e8"),
           feedback=escape(results["feedback"]), text=escape(lesson["text"]), sha=lesson["sha256"],
           auth=escape(lesson["authorization_ref"]), source=escape(lesson["source_run"]),
           teacher=tank("teacher", s["teacher"], "Teacher's worked example", "Scripted, on the first puzzle.", ""),
           pair1=pair(s, "first"), puzzle2=puzzle.format(*new["range"], new["query"], new["budget"]["calls"]),
           pair2=pair(s, "new"), ls=arms["lesson"]["solved"], ln=arms["lesson"]["sessions"],
           cs=arms["control"]["solved"], cn=arms["control"]["sessions"], table=table, evidence=evidence)
    return """<!DOCTYPE html>
<html lang="en"><head><meta charset="utf-8"><meta name="viewport" content="width=device-width,initial-scale=1">
<meta http-equiv="Content-Security-Policy" content="default-src 'none'; style-src 'unsafe-inline'; script-src 'unsafe-inline'">
<title>The Wondertank: Classroom 001</title><style>{}</style></head><body><main>
<header><h1>The Wondertank</h1><span class="label">Classroom 001: programmed mock student, not real learning</span></header>{}</main>
<nav><button id="prev">Back</button><span id="where"></span><button id="next">Next</button><button id="all" class="quiet">Show everything</button></nav>
<script>{}</script></body></html>
""".format(STYLE, body, SCRIPT)

~~~~


### mock_student.py

~~~~python
"""The programmed mock student for the M5 classroom. It does not learn; it follows the rules below.

Adapter contract, for any later student: the classroom creates a new object for every session with
student_class(turns), then calls respond(observation) once per turn. The observation is the student's
whole input. The reply is one JSON action as text. Scoring and presentation never look in here.
"""
import json
import re

QUERY = re.compile(r"for input (-?\d+)\.$")
OUTPUT = re.compile(r"output=(-?\d+)")
METHOD = re.compile(r"Probe (-?\d+) and (-?\d+)")


class MockStudent:
    def __init__(self, turns):
        self.query = self.last = self.method = None
        self.seen = []  # (input, output) pairs from this session only

    def respond(self, observation):
        text = observation["observation"]["text"]
        if self.query is None:
            self.query = int(QUERY.search(text).group(1))
            lesson = METHOD.search(observation.get("assigned_lesson", {}).get("text", ""))
            self.method = lesson and [int(x) for x in lesson.groups()]
        output = OUTPUT.fullmatch(text)
        if output:
            self.seen.append((self.last, int(output.group(1))))
        action, number = self.follow_lesson() if self.method else self.hasty_habit(output)
        self.last = number
        return json.dumps({"schema_version": "1", "episode_id": observation["episode_id"],
                           "action": action, "argument": str(number)})

    def follow_lesson(self):
        """Programmed rule with a lesson: look at the two inputs it names, then extend the line."""
        if len(self.seen) < 2:
            return "probe", self.method[len(self.seen)]
        (x0, y0), (x1, y1) = self.seen
        return "answer", y0 + (y1 - y0) * (self.query - x0) // ((x1 - x0) or 1)

    def hasty_habit(self, output):
        """Programmed rule without one: look once, assume output is a multiple of input, and answer."""
        if output:
            x, y = self.seen[-1]
            return "answer", y // x * self.query
        return "probe", len(self.seen) + 1

~~~~


### test_classroom.py

~~~~python
"""Builder self-tests for the M5 classroom. These are NOT independent acceptance.

  python -B -m unittest -v test_classroom        self-tests
  python -B test_classroom.py hashes runs\\m5     SHA-256 of every project file outside that folder
"""
import copy
import hashlib
import json
import re
import subprocess
import sys
import unittest
from pathlib import Path

sys.dont_write_bytecode = True
import classroom as k
import mock_student
import runner as r
import test_runner as t

AUTH = "lesson-auth-test"
SOLVED = {"attempt": False, "teacher": True, "first-lesson": True, "first-control": False,
          "new-lesson": True, "new-control": False}


class Spy(mock_student.MockStudent):
    made, seen = [], []

    def __init__(self, turns):
        super().__init__(turns)
        Spy.made.append(self)
        Spy.seen.append([])

    def respond(self, observation):
        Spy.seen[-1].append(copy.deepcopy(observation))
        return super().respond(observation)


class IgnoresLessons(mock_student.MockStudent):
    def respond(self, observation):
        return super().respond({x: y for x, y in observation.items() if x != "assigned_lesson"})


class Classroom(t.Base):
    def setUp(self):
        super().setUp()
        Spy.made, Spy.seen = [], []

    def log(self, key):
        """Read a run's raw event log without any classroom or runner code."""
        lines = (self.runs / "episodes" / ("run-m5-" + key) / "events.jsonl").read_text("ascii").splitlines()
        return [json.loads(line) for line in lines]

    def actions(self, key):
        raw = [json.loads(e["payload"]["raw_response"]) for e in self.log(key)[1:-1]]
        return [(a["action"], a["argument"]) for a in raw]

    def test_outcomes_worked_by_hand(self):
        results = k.hold_class(self.runs, AUTH)
        self.assertEqual(SOLVED, {key: s["solved"] for key, s in results["sessions"].items()})
        # 3x+7: one look gives 10, so 10*41; then 13//2*41. 3*41+7 = 130. -4x+9: 5*25, 0*25; -4*25+9 = -91.
        hasty = [("probe", "1"), ("answer", "410"), ("probe", "2"), ("answer", "246")]
        self.assertEqual(hasty, self.actions("attempt"))
        self.assertEqual(hasty, self.actions("first-control"))
        self.assertEqual([("probe", "0"), ("probe", "1"), ("answer", "130")], self.actions("first-lesson"))
        self.assertEqual([("probe", "1"), ("answer", "125"), ("probe", "2"), ("answer", "0")], self.actions("new-control"))
        self.assertEqual([("probe", "0"), ("probe", "1"), ("answer", "-91")], self.actions("new-lesson"))
        self.assertEqual({"sessions": 2, "solved": 2, "turns": 6, "wrong_answers": 0}, results["arms"]["lesson"])
        self.assertEqual({"sessions": 2, "solved": 0, "turns": 8, "wrong_answers": 4}, results["arms"]["control"])
        self.assertIn("after 1 look.", results["feedback"])

    def test_lesson_reaches_only_the_lesson_sessions_and_only_once(self):
        digest = k.hold_class(self.runs, AUTH)["lesson"]["sha256"]
        data = (self.runs / "lessons" / (digest + ".json")).read_bytes()
        self.assertEqual(digest, hashlib.sha256(data).hexdigest())
        for key in SOLVED:
            calls = [e["payload"]["observation"] for e in self.log(key)[1:-1]]
            carried = [o.get("assigned_lesson") for o in calls]
            expected = [{"sha256": digest, "text": json.loads(data)["text"]}] if key.endswith("-lesson") else [None]
            self.assertEqual(expected + [None] * (len(calls) - 1), carried)
        for answer in ("130", "-91", "41", "25"):
            self.assertNotIn(answer, json.loads(data)["text"])

    def test_each_session_is_fresh_and_arms_differ_only_by_the_lesson(self):
        results = k.hold_class(self.runs, AUTH, Spy)
        self.assertEqual(5, len({id(s) for s in Spy.made}))  # The teacher uses the runner's own scripted learner.
        self.assertEqual(5, len({turns[0]["episode_id"] for turns in Spy.seen}))

        def plain(turn):
            return {x: y for x, y in turn.items() if x not in ("episode_id", "assigned_lesson")}
        attempt, lesson1, control1, lesson2, control2 = Spy.seen
        self.assertEqual([plain(x) for x in attempt], [plain(x) for x in control1])  # Nothing carried over.
        self.assertEqual(plain(lesson1[0]), plain(control1[0]))
        self.assertEqual(plain(lesson2[0]), plain(control2[0]))
        self.assertEqual(1, len({json.dumps(s["budget"], sort_keys=True) for s in results["sessions"].values()}))

    def test_unfamiliar_puzzle_is_different_but_scored_the_same_way(self):
        instances = r.load_fixture(k.FIXTURE)["instances"]
        for name in ("a", "b", "query", "probe_min", "probe_max"):
            self.assertNotEqual(instances["first"][name], instances["unfamiliar"][name])
        k.hold_class(self.runs, AUTH)
        commitments = {key: self.log(key)[0]["payload"]["instance_commitment"] for key in SOLVED}
        self.assertEqual(commitments["first-lesson"], commitments["first-control"])
        self.assertEqual(commitments["new-lesson"], commitments["new-control"])
        self.assertNotEqual(commitments["first-lesson"], commitments["new-lesson"])

    def test_page_agrees_with_raw_evidence(self):
        k.hold_class(self.runs, AUTH)
        page = (self.runs / "classroom.html").read_text("utf-8")
        tanks = re.findall(r'data-session="(.*?)" data-solved="(.*?)" data-turns="(.*?)" data-wrong="(.*?)" '
                           r'data-evidence="(.*?)">(.*?)</ol>', page, re.S)
        self.assertEqual(set(SOLVED), {x[0] for x in tanks})
        self.assertEqual(len(SOLVED), len(tanks))
        for key, solved, turns, wrong, evidence, body in tanks:
            events = self.log(key)
            outcomes = [e["payload"]["result_text"] for e in events[1:-1]]
            raw = (self.runs / "episodes" / ("run-m5-" + key) / "events.jsonl").read_bytes()
            self.assertEqual(str(events[-1]["status"] == "COMPLETED").lower(), solved)
            self.assertEqual([len(outcomes), outcomes.count("answer incorrect")], [int(turns), int(wrong)])
            self.assertEqual(hashlib.sha256(raw).hexdigest(), evidence)
            shown = re.findall(r"<li.*?<span>\d+\. (.*?)</span><b.*?>(.*?)</b>", body)
            words = {"probe": "Looks at input ", "answer": "Answers "}
            self.assertEqual([(words[a] + n, o.replace("output=", "machine gives ").replace("answer ", ""))
                              for (a, n), o in zip(self.actions(key), outcomes)], shown)
        self.assertIn('data-arm="lesson">2 of 2<', page)
        self.assertIn('data-arm="control">0 of 2<', page)

    def test_page_reports_failure_when_a_student_ignores_the_lesson(self):
        results = k.hold_class(self.runs, AUTH, IgnoresLessons)
        page = (self.runs / "classroom.html").read_text("utf-8")
        self.assertEqual(0, results["arms"]["lesson"]["solved"])
        self.assertEqual(1, len(results["sessions"]["new-lesson"]["lessons_received"]))
        self.assertIn('data-arm="lesson">0 of 2<', page)
        self.assertIn("With the lesson: 0 of 2 solved. Without: 0 of 2.", page)

    def test_mock_uses_the_text_it_is_given(self):
        def first_move(text):
            student = mock_student.MockStudent([])
            return json.loads(student.respond({"episode_id": "ep", "observation": {"text": "Answer for input 41."},
                                               "assigned_lesson": {"text": text}}))["argument"]
        self.assertEqual(["3", "1"], [first_move("Probe 3 and 5 first."), first_move("Try hard.")])

    def test_page_is_offline_and_labelled(self):
        k.hold_class(self.runs, AUTH)
        page = (self.runs / "classroom.html").read_text("utf-8")
        for word in ("http:", "https:", "src=", "href=", "url(", "@import", "fetch(", "XMLHttpRequest"):
            self.assertNotIn(word, page)
        self.assertIn("default-src 'none'", page)
        self.assertIn("programmed mock student, not real learning", page)

    def test_check_detects_changes_and_class_is_never_repeated_in_place(self):
        k.hold_class(self.runs, AUTH)
        before = self.tree()
        k.check(self.runs)
        self.refused("INVALID_REQUEST", "RUNS_DIR_EXISTS", k.hold_class, self.runs, AUTH)
        self.assertEqual(before, self.tree())
        page = self.runs / "classroom.html"
        good = page.read_bytes()
        page.write_bytes(good.replace(b"0 of 2", b"1 of 2"))
        self.refused("INTEGRITY_FAILURE", "REPORT_DIFFERS_FROM_EVIDENCE", k.check, self.runs)
        page.write_bytes(good)
        log = self.runs / "episodes" / "run-m5-new-control" / "events.jsonl"
        log.write_bytes(log.read_bytes().replace(b"answer incorrect", b"answer correct", 1))
        self.refused("INTEGRITY_FAILURE", "EVIDENCE_SHA256", k.check, self.runs)

    def test_command_line_needs_an_explicit_lesson_approval(self):
        def cli(*args):
            done = subprocess.run([sys.executable, "-B", str(r.HERE / "classroom.py"), *args],
                                  capture_output=True, text=True, timeout=60)
            return done.returncode, json.loads(done.stdout)
        where = ("--runs-dir", str(self.runs))
        self.assertEqual((2, "ARGUMENTS"), (lambda x: (x[0], x[1]["reason"]))(cli("run", *where)))
        self.assertEqual(2, cli("run", *where, "--lesson-authorization-ref", "yes")[0])
        self.assertEqual(3, cli("promote")[0])
        self.assertFalse(self.runs.exists())
        self.assertEqual((0, "CLASS_HELD"), (lambda x: (x[0], x[1]["status"]))(
            cli("run", *where, "--lesson-authorization-ref", AUTH)))
        self.assertEqual("REPORT_MATCHES_EVIDENCE", cli("check", *where)[1]["status"])

    def test_student_scoring_and_view_stay_separate(self):
        def imports(name):
            return sorted(x for x in (r.HERE / name).read_text("utf-8").splitlines() if x.startswith(("import ", "from ")))
        self.assertEqual(["import json", "import re"], imports("mock_student.py"))
        self.assertEqual(["from html import escape"], imports("classroom_view.py"))
        self.assertEqual(sorted(["import copy", "import json", "import sys", "from pathlib import Path",
                                 "import classroom_view", "import runner as r", "from mock_student import MockStudent"]),
                         imports("classroom.py"))


if __name__ == "__main__":
    if sys.argv[1:2] == ["hashes"] and len(sys.argv) == 3:
        skip = Path(sys.argv[2]).resolve()
        for path in sorted(r.HERE.rglob("*")):
            if path.is_file() and skip not in path.resolve().parents:
                print(hashlib.sha256(path.read_bytes()).hexdigest(), path.relative_to(r.HERE).as_posix())
    else:
        unittest.main(verbosity=2)

~~~~


### run_local.cmd

~~~~bat
@echo off
setlocal
cd /d "%~dp0"
set "PY=%LOCALAPPDATA%\Programs\Python\Python314\python.exe"
set "OUT=runs\m5"
set "LOG=%OUT%\local_session.txt"
set "PAGE=%OUT%\class\classroom.html"
set "FAILED="
if exist "%PAGE%" echo Classroom 001 was already held. Opening it again; nothing was rerun. & start "" "%PAGE%" & exit /b 0
if not exist "%PY%" echo BLOCKED: Python not found at "%PY%" & pause & exit /b 1
if exist "%OUT%" echo STOP: "%OUT%" exists without a classroom page. See "%LOG%". Nothing was run. & pause & exit /b 1
mkdir "%OUT%"
echo Checking the school, then opening The Wondertank. This takes about a minute...
> "%LOG%" echo AgentSchool M5 local session
>> "%LOG%" echo start %DATE% %TIME%
call :step --version
call :step -B -m unittest -v test_runner test_lessons test_control test_live test_classroom
if not defined FAILED call :step -B classroom.py run --runs-dir %OUT%\class --lesson-authorization-ref lesson-auth-m5-classroom-001
if not defined FAILED call :step -B classroom.py check --runs-dir %OUT%\class
call :step -B test_classroom.py hashes %OUT%
>> "%LOG%" echo end %DATE% %TIME%
if defined FAILED type "%LOG%" & echo. & echo FAILED: a step did not pass. See "%LOG%". & pause & exit /b 1
echo All checks passed. Opening the classroom. Details are in "%LOG%".
start "" "%PAGE%"
pause
exit /b 0

:step
>> "%LOG%" echo.
>> "%LOG%" echo COMMAND: "%PY%" %*
"%PY%" %* >> "%LOG%" 2>&1
set "RC=%ERRORLEVEL%"
>> "%LOG%" echo EXIT CODE: %RC%
if not "%RC%"=="0" set "FAILED=1"
exit /b 0

~~~~


### README.md

~~~~markdown
# AgentSchool offline mock instrument: A2-M0 with M1 fixes, A2-M2 lesson handoff, A2-M3 operator control, A2-M4 live requests, M5 classroom

Runs one public synthetic challenge against a scripted mock learner, with no model, network, packages or credentials.
Python standard library only. Builder self-tests are not independent acceptance.

## See the classroom

Double-click `run_local.cmd`. It runs every self-test, holds classroom 001 once, checks the page against its evidence and opens
it in your browser. Results and exit codes are in `runs\m5\local_session.txt`. After that, double-clicking just reopens the page.
The rest of `runs` is original M0 to M4 evidence. Do not change it; the tests read it.

## Commands

```
python -B -m unittest -v test_runner test_lessons test_control test_live test_classroom
python -B runner.py register --manifest demo --runs-dir runs\example
python -B runner.py run-episode --student-id stu-demo --run-id run-example --instance linear --script solve --runs-dir runs\example
python -B runner.py export-telemetry --run-id run-example --instance linear --runs-dir runs\example
```

`--manifest`, `--instance` and `--script` name entries in `public_fixture.json`. `--fixture` and `--runs-dir` are operator-only.
Exit codes: 0 command worked (read `status` for the episode outcome), 2 invalid, 3 denied, 4 integrity failure, 5 local I/O error.

## A2-M2 lesson handoff

This is delivery plumbing. The mock learner follows a fixed script, so results say nothing about learning.
Add `--fixture public_fixture_m2.json --runs-dir runs\example-m2` to each command.

```
python -B runner.py register --manifest control
python -B runner.py run-episode --student-id stu-m2-control --run-id run-source --instance linear --script solve
python -B runner.py propose-lesson --protocol A2-M2 --lesson basic --source-run run-source --instance linear
python -B runner.py register --manifest lesson --lesson-sha256 HASH --lesson-authorization-ref lesson-auth-NAME
python -B runner.py run-episode --student-id stu-m2-lesson --run-id run-lesson --instance linear --script solve
```

- **Propose.** Stores the text, author, optional `--parent-sha256`, and hashes of one verified COMPLETED source run in
  `lessons\HASH.json`. The file name is the SHA-256 of its bytes. An identical proposal returns the existing file.
  Nothing is approved or assigned. Without `--protocol A2-M2` the command is refused, as in M0.
- **Authorize.** Only a new A2-M2 registration can assign a lesson. It must name the exact hash and an authorization
  reference, on arm P, K, M or SP. Arm N takes none; O and author arms are off. There is no "latest lesson".
- **Deliver.** The first observation gains `"assigned_lesson": {"sha256": ..., "text": ...}`. Later observations do not.
  The control's observations have no such key.
- **Check.** Register, run, and export all recheck the lesson's bytes, its source run files in the same runs root, and its
  ancestors (at most 16 lessons in a line). A2-M2 logs and receipts record the protocol, lesson hash, authorization reference
  and, in the receipt, whether the lesson was delivered. A2-M0 records are unchanged.
- **Lesson text** is 1 to 4,096 bytes of UTF-8, not blank, with no control characters except tab and line breaks.

## A2-M3 operator control

`control.py` is a separate program. `runner.py` is unchanged and still refuses hold, stop and recover.
Every command needs `--protocol A2-M3 --run-id ID --instance linear --script solve`, and the same `--fixture` and `--runs-dir`.

| Command | Extra options | Effect |
|---|---|---|
| `start` | `--student-id`, `--authorization-ref control-auth-NAME`, optional `--hold-after N` or `--stop-after N` | Runs until held or over |
| `status` | optional `--checkpoint-only` | Verifies and prints the state; never makes a call |
| `recover` | `--checkpoint HASH`, `--authorization-ref`, optional `--hold-after N` or `--stop-after N` | Resumes a HELD run once |
| `stop` | `--checkpoint HASH`, `--authorization-ref`, optional `--reason` | Ends a held, interrupted or ambiguous run for good |

- **States.** COMPLETED, UNSOLVED, BUDGET_EXCEEDED and STOPPED are final. HELD can be recovered. AMBIGUOUS means a call started and
  its result was never recorded. INTERRUPTED means the record ends between calls without a hold. Neither is ever resumed or retried.
- **Boundaries.** N counts finished calls over the whole run. The request is fixed when `start` or `recover` is given and applies before
  call N+1. If the run ends first, the request has no effect. Nothing can be sent to a run while it is working.
- **Record.** Each event is one file in `episodes\ID\control`, created exclusively and chained by hash. A call is recorded as started
  before the learner is invoked. Final runs also get `control_receipt.json`, which has no lesson text, observations or answers.
- **Recovery.** The operator names the checkpoint (the latest event's hash) and the reference given at `start`. The record is replayed as a
  check, without invoking the learner, and the next call continues from there. A repeated or competing recovery is refused.
- **Limits.** The reference shows which scope was used, not who typed it, and `status` prints it. Someone who deletes the newest events
  together with any final receipt can roll a run back. `--interrupt-call N` is a test fault, not an operator feature.

## A2-M4 live requests

`live.py` is a separate program for a mock episode running in its own process. `runner.py` and `control.py` are unchanged.
Every command needs `--protocol A2-M4 --run-id ID` and the same `--runs-dir`.

| Command | Extra options | Effect |
|---|---|---|
| `start` | `--student-id`, `--authorization-ref control-auth-NAME` | This process becomes the worker |
| `request` | `--request-id req-NAME`, `--kind hold` or `stop`, `--checkpoint HASH`, `--authorization-ref` | Asks the active worker |
| `status` | | Checks and prints the state; never makes a call |
| `recover` | `--checkpoint HASH`, `--authorization-ref` | Becomes the new worker for a HELD run |
| `stop` | `--checkpoint HASH`, `--authorization-ref` | Ends an unfinished run that has no worker |

- **One writer.** The worker holds `writer.lock` while it lives, and the operating system frees it if the worker dies. Only the lock holder adds
  events. `recover` and `stop` are refused with WORKER_ACTIVE while a worker lives; `request` is refused when none does.
- **Request, decision, effect.** `request` adds one file and reports `acknowledged: false`. Between calls, the worker records REQUEST_DECIDED
  (ACCEPTED or REJECTED with a reason) for each waiting request, then records HELD or STOPPED. Stop outranks hold.
- **Timing.** Requests are read just before each new call. One that arrives after a call is recorded as started takes effect when that call has
  finished and been recorded. Nothing is interrupted mid-call. No call starts after a request is accepted.
- **Checkpoint in a request.** Any event hash since the latest start or recovery. An older one is rejected as STALE_CHECKPOINT.
- **Late requests.** If the finished call solved the episode, the request is rejected. If the worker dies first, the request stays undecided and
  has no effect, and `status` lists it.
- **Dead worker.** AMBIGUOUS means it died during a call; INTERRUPTED means between calls. Neither can be recovered, only stopped.
- **Files.** `episodes\ID` holds `live` (events), `requests`, `barriers`, `writer.lock` and, for final runs, `live_receipt.json`. The disk must
  support exclusive rename (Windows) or hard links (Linux); otherwise the program stops with an I/O error.
- **Test aids.** `--barrier call:N` or `boundary:N` pauses the worker until `release-barrier`. They exist so tests need no guessed delays.

## M5 classroom: The Wondertank

`classroom.py` is a thin demonstration on top of the unchanged `runner.py`. The student is a programmed mock, so it shows that the
classroom works and says nothing about learning. To hold another class or check one without opening a browser:

```
python -B classroom.py run --runs-dir runs\example-class --lesson-authorization-ref lesson-auth-NAME
python -B classroom.py check --runs-dir runs\example-class
```

- **Order.** First try, teacher's worked example, registered lesson, then four fresh sessions: two puzzles, each with and without the lesson.
- **Fair comparison.** All sessions have the same caps and scoring. Each is a new run and a new student object.
- **Page.** `classroom.html` is drawn only from `results.json`, which is derived from replayed evidence. `check` rebuilds both and compares bytes.
- **Files.** `mock_student.py` is the student adapter, `classroom_view.py` the page, `classroom_fixture.json` the puzzles and lesson.
  Another student needs only the two methods described in `mock_student.py`. None is connected.
- **Feedback** on the page is chosen by a rule from the first attempt's record. Only the lesson card is delivered to a student.

## Rules chosen where the contract left room

- An incorrect answer may be followed by more actions until a cap. Invalid output uses a call, not an action.
- A cap is checked before each call. `BUDGET_EXCEEDED` means another call was due but blocked; its `solved` is null.
- Probing the queried input is impossible: it must lie outside the probe range. A reversed range is refused.
- A run ID is claimed when a run starts. An unfinished run is never replayed, recovered or exported.
- Export first replays the log against the registered manifest: identity, caps before each call, simulated usage,
  score, stop reason and receipt must all agree.
- Arm N takes no lesson; P, K, M and SP need a lesson hash. An A2-M0 manifest with a lesson still cannot run.

## Limitations

- Trusted local code, not a sandbox. It proves nothing about account, filesystem or network isolation.
- Token, cost and time figures are fixed simulated amounts. Real elapsed time and unknown usage are not enforced.
- Hashes detect changes but do not prevent them. Someone who can rewrite both log and receipt, and recompute every
  hash, can forge a consistent run. There is no signature or outside anchor. Timestamps are not checked.
- The mock script is not logged, so a log cannot prove that an UNSOLVED run had no calls left.
- Requests refused before a run starts are printed, not stored.
- `events.jsonl` holds raw responses and the fixture holds the answer key. Only `export.json` is sanitized. Its hashes
  cover guessable content, so review this before any private use.
- The lesson authorization reference is the operator's own statement. Its format is checked, but not who approved it.
- Lesson text is stored in plain text in `lessons` and in the raw log. It is left out of `export.json`.
- Not built: promote, reconciliation of a lost call, real models, billing, calibration.

~~~~


### runner.py

~~~~python
"""AgentSchool offline mock instrument: A2-M0 contract plus A2-M2 lesson handoff.

Standard library only. Operator commands: register, run-episode, export-telemetry, and
propose-lesson when --protocol A2-M2 is given. All else is refused.
Learner output is data: it is parsed as bounded JSON and never executed.
"""
import argparse
import hashlib
import json
import os
import re
import sys
from datetime import datetime, timezone
from pathlib import Path

SCHEMA = "1"
PROTOCOL = "A2-M0"
PROTOCOL_M2 = "A2-M2"
HERE = Path(__file__).resolve().parent
ARMS = {"N", "P", "K", "M", "SP", "O", "AUTHOR_K", "AUTHOR_M"}
LESSON_ARMS = {"P", "K", "M", "SP"}
CAP_CEILINGS = {"actions": 12, "calls": 16, "sim_tokens": 100_000,
                "sim_cost_microusd": 250_000, "sim_wall_ms": 300_000}
# Fixed SIMULATED usage reserved before, and charged for, every mock call.
SIM_PER_CALL = {"sim_tokens": 100, "sim_cost_microusd": 1_000, "sim_wall_ms": 500}
MAX_RESPONSE_BYTES = 512
MAX_SCRIPT_STEPS = 64
MAX_FIXTURE_BYTES = 1_000_000
ARGUMENT = re.compile(r"-?(?:0|[1-9][0-9]{0,5})", re.ASCII)
SHA = re.compile(r"[0-9a-f]{64}", re.ASCII)
STUDENT_ID = re.compile(r"stu-[a-z0-9][a-z0-9-]{0,39}", re.ASCII)
RUN_ID = re.compile(r"run-[a-z0-9][a-z0-9-]{0,39}", re.ASCII)
AUTHOR_ID = re.compile(r"author-[a-z0-9][a-z0-9-]{0,39}", re.ASCII)
LESSON_AUTH = re.compile(r"lesson-auth-[a-z0-9][a-z0-9-]{0,39}", re.ASCII)
MAX_LESSON_BYTES = 4096
MAX_LINEAGE = 16
LESSON_KEYS = {"schema_version", "protocol_version", "artifact_type", "text", "author_id",
               "author_digest", "parent_sha256", "source_run"}
SOURCE_KEYS = {"run_id", "receipt_sha256", "evidence_sha256"}
SAFE_TEXT = re.compile(r"[A-Za-z0-9._-]{1,64}", re.ASCII)
MANIFEST_KEYS = {"schema_version", "protocol_version", "student_id", "arm", "provider",
                 "model_id", "settings_digest", "lesson_sha256",
                 "action_schema_version", "caps", "authorization_ref"}
ACTION_KEYS = {"schema_version", "episode_id", "action", "argument"}
ZERO = "0" * 64
EXIT = {"INVALID_REQUEST": 2, "ACCESS_DENIED": 3, "INTEGRITY_FAILURE": 4, "INFRA_ERROR": 5}


class Refused(Exception):
    def __init__(self, status, reason):
        super().__init__(reason)
        self.status, self.reason = status, reason


def canonical(value):
    return json.dumps(value, sort_keys=True, separators=(",", ":"),
                      ensure_ascii=True, allow_nan=False).encode("ascii")


def sha256(data):
    return hashlib.sha256(data).hexdigest()


def now():
    return datetime.now(timezone.utc).isoformat(timespec="milliseconds")


def _unique(pairs):
    out = {}
    for key, value in pairs:
        if key in out:
            raise ValueError("duplicate key")
        out[key] = value
    return out


def _constant(_):
    raise ValueError("non-finite number")


def strict_json(text):
    return json.loads(text, object_pairs_hook=_unique, parse_constant=_constant)


def matches(pattern, value):
    return isinstance(value, str) and pattern.fullmatch(value) is not None


def write_new(path, data):
    """Create a file exclusively; an existing file is never replaced."""
    with open(path, "xb") as handle:
        handle.write(data)
        handle.flush()
        os.fsync(handle.fileno())


# ---- operator inputs -------------------------------------------------------

def load_fixture(path):
    try:
        data = Path(path).read_bytes()
        if len(data) > MAX_FIXTURE_BYTES:
            raise ValueError("fixture too large")
        fixture = strict_json(data.decode("utf-8"))
        if set(fixture) - {"lessons"} != {"notice", "manifests", "instances", "mock_scripts"}:
            raise ValueError("fixture keys")
        return fixture
    except (OSError, ValueError, TypeError, RecursionError) as exc:
        raise Refused("INVALID_REQUEST", "FIXTURE_UNREADABLE") from exc


def pick(fixture, section, name):
    entries = fixture.get(section)
    if not isinstance(entries, dict) or name not in entries:
        raise Refused("INVALID_REQUEST", "UNKNOWN_" + section.upper())
    return entries[name]


def check_manifest(m):
    def need(ok, reason):
        if not ok:
            raise Refused("INVALID_REQUEST", reason)
    m2 = isinstance(m, dict) and m.get("protocol_version") == PROTOCOL_M2
    keys = MANIFEST_KEYS | ({"lesson_authorization_ref"} if m2 else set())
    need(isinstance(m, dict) and set(m) == keys, "MANIFEST_KEYS")
    need(m["schema_version"] == SCHEMA, "MANIFEST_SCHEMA_VERSION")
    need(m2 or m["protocol_version"] == PROTOCOL, "PROTOCOL_VERSION")
    need(m["action_schema_version"] == SCHEMA, "ACTION_SCHEMA_VERSION")
    need(matches(STUDENT_ID, m["student_id"]), "STUDENT_ID")
    need(isinstance(m["arm"], str) and m["arm"] in ARMS, "ARM")
    need(m["provider"] == "mock", "PROVIDER_NOT_MOCK")
    need(matches(SAFE_TEXT, m["model_id"]) and m["model_id"].startswith("mock-"), "MODEL_ID")
    need(matches(SHA, m["settings_digest"]), "SETTINGS_DIGEST")
    need(matches(SAFE_TEXT, m["authorization_ref"]), "AUTHORIZATION_REF")
    lesson = m["lesson_sha256"]
    need(lesson is None or matches(SHA, lesson), "LESSON_SHA256")
    need(not (m["arm"] == "N" and lesson is not None), "ARM_N_TAKES_NO_LESSON")
    need(not (m["arm"] in LESSON_ARMS and lesson is None), "ARM_REQUIRES_LESSON")
    if m2:
        need(m["arm"] == "N" or m["arm"] in LESSON_ARMS, "ARM_NOT_ENABLED_IN_M2")
        approval = m["lesson_authorization_ref"]
        need(approval is None if lesson is None else matches(LESSON_AUTH, approval), "LESSON_AUTHORIZATION_REF")
    caps = m["caps"]
    need(isinstance(caps, dict) and set(caps) == set(CAP_CEILINGS), "CAP_KEYS")
    for key, ceiling in CAP_CEILINGS.items():
        need(type(caps[key]) is int and 1 <= caps[key] <= ceiling, "CAP_" + key.upper())


def check_instance(instance):
    ok = isinstance(instance, dict) and set(instance) == {"a", "b", "probe_min", "probe_max", "query"}
    ok = ok and all(type(v) is int and abs(v) <= 1000 for v in instance.values())
    ok = ok and instance["probe_min"] <= instance["probe_max"]
    # The queried input must lie outside the probe range, or a probe reveals the answer.
    if not ok or instance["probe_min"] <= instance["query"] <= instance["probe_max"]:
        raise Refused("INVALID_REQUEST", "INSTANCE")


def check_script(script):
    if not isinstance(script, list) or not 1 <= len(script) <= MAX_SCRIPT_STEPS:
        raise Refused("INVALID_REQUEST", "MOCK_SCRIPT")
    for step in script:
        if not (isinstance(step, dict) and set(step) in ({"raw"}, {"action", "argument"})
                and all(isinstance(v, str) for v in step.values())):
            raise Refused("INVALID_REQUEST", "MOCK_SCRIPT")


def register(runs, manifest):
    check_manifest(manifest)
    if manifest["protocol_version"] == PROTOCOL_M2:
        assigned_lesson(runs, manifest)  # The exact artifact must already exist here, intact.
    folder = Path(runs) / "students"
    folder.mkdir(parents=True, exist_ok=True)
    record = {"manifest": manifest, "manifest_sha256": sha256(canonical(manifest))}
    try:
        write_new(folder / (manifest["student_id"] + ".json"), canonical(record) + b"\n")
    except FileExistsError as exc:
        raise Refused("INVALID_REQUEST", "DUPLICATE_STUDENT_ID") from exc
    return {"status": "REGISTERED", "student_id": manifest["student_id"],
            "manifest_sha256": record["manifest_sha256"]}


def load_student(runs, student_id):
    if not matches(STUDENT_ID, student_id):
        raise Refused("INVALID_REQUEST", "STUDENT_ID")
    try:
        record = strict_json((Path(runs) / "students" / (student_id + ".json")).read_text("utf-8"))
    except FileNotFoundError as exc:
        raise Refused("INVALID_REQUEST", "STUDENT_NOT_REGISTERED") from exc
    except (OSError, ValueError, RecursionError) as exc:
        raise Refused("INTEGRITY_FAILURE", "REGISTRATION_UNREADABLE") from exc
    try:
        manifest = record["manifest"]
        intact = record["manifest_sha256"] == sha256(canonical(manifest))
        check_manifest(manifest)
        intact = intact and manifest["student_id"] == student_id
    except (KeyError, TypeError, ValueError, Refused):
        intact = False
    if not intact:
        raise Refused("INTEGRITY_FAILURE", "REGISTRATION_ALTERED")
    return manifest, record["manifest_sha256"]


# ---- lessons (A2-M2) -------------------------------------------------------

def check_lesson_text(text):
    """Bounded, nonblank UTF-8 text. It is stored exactly as given and never interpreted."""
    try:
        size = len(text.encode("utf-8")) if isinstance(text, str) else 0
    except UnicodeEncodeError:
        size = 0
    if not 1 <= size <= MAX_LESSON_BYTES or not text.strip() or any(
            (ord(c) < 32 and c not in "\n\r\t") or ord(c) == 127 for c in text):
        raise Refused("INVALID_REQUEST", "LESSON_TEXT")


def load_lesson(runs, digest):
    """Read a lesson by hash; check its bytes, its source run files and all its ancestors."""
    first = None
    for _ in range(MAX_LINEAGE):
        if not matches(SHA, digest):
            raise Refused("INVALID_REQUEST", "LESSON_SHA256")
        try:
            data = (Path(runs) / "lessons" / (digest + ".json")).read_bytes()
        except FileNotFoundError as exc:
            raise Refused("INVALID_REQUEST", "LESSON_UNKNOWN") from exc
        if sha256(data) != digest:
            raise Refused("INTEGRITY_FAILURE", "LESSON_ALTERED")
        try:
            lesson = strict_json(data.decode("ascii"))
            source = lesson["source_run"]
            ok = (canonical(lesson) == data and set(lesson) == LESSON_KEYS and set(source) == SOURCE_KEYS
                  and lesson["schema_version"] == SCHEMA and lesson["protocol_version"] == PROTOCOL_M2
                  and lesson["artifact_type"] == "LESSON" and matches(AUTHOR_ID, lesson["author_id"])
                  and matches(SHA, lesson["author_digest"]) and matches(RUN_ID, source["run_id"]))
            check_lesson_text(lesson["text"])
        except (ValueError, KeyError, TypeError, RecursionError, Refused):
            ok = False
        if not ok:
            raise Refused("INTEGRITY_FAILURE", "LESSON_MALFORMED")
        folder = Path(runs) / "episodes" / source["run_id"]
        try:
            bound = (sha256((folder / "receipt.json").read_bytes()) == source["receipt_sha256"]
                     and sha256((folder / "events.jsonl").read_bytes()) == source["evidence_sha256"])
        except FileNotFoundError:
            bound = False
        if not bound:  # Also catches a lesson copied here from another runs root.
            raise Refused("INTEGRITY_FAILURE", "LESSON_SOURCE_MISMATCH")
        first = first or lesson
        digest = lesson["parent_sha256"]
        if digest is None:
            return first
    raise Refused("INVALID_REQUEST", "LESSON_LINEAGE_TOO_LONG")


def assigned_lesson(runs, manifest):
    """Return the one lesson this registered manifest names, or None."""
    if manifest["lesson_sha256"] is None:
        return None
    if manifest["protocol_version"] != PROTOCOL_M2:
        raise Refused("ACCESS_DENIED", "LESSON_DELIVERY_NOT_IMPLEMENTED")
    return load_lesson(runs, manifest["lesson_sha256"])


def propose_lesson(runs, draft, source_run_id, instance, parent=None):
    """Store a proposal under its own hash. It approves, assigns and activates nothing."""
    if not isinstance(draft, dict) or set(draft) != {"text", "author_id", "author_digest"}:
        raise Refused("INVALID_REQUEST", "LESSON_DRAFT")
    check_lesson_text(draft["text"])
    if not matches(AUTHOR_ID, draft["author_id"]) or not matches(SHA, draft["author_digest"]):
        raise Refused("INVALID_REQUEST", "LESSON_AUTHOR")
    receipt, _ = verify_evidence(runs, source_run_id, instance)
    if receipt["status"] != "COMPLETED":
        raise Refused("INVALID_REQUEST", "SOURCE_RUN_NOT_COMPLETED")
    depth, ancestor = 1, parent
    while ancestor is not None:  # Each load checks the whole remaining lineage.
        depth += 1
        ancestor = load_lesson(runs, ancestor)["parent_sha256"]
    if depth > MAX_LINEAGE:
        raise Refused("INVALID_REQUEST", "LESSON_LINEAGE_TOO_LONG")
    source = Path(runs) / "episodes" / source_run_id / "receipt.json"
    data = canonical({**draft, "schema_version": SCHEMA, "protocol_version": PROTOCOL_M2,
                      "artifact_type": "LESSON", "parent_sha256": parent,
                      "source_run": {"run_id": source_run_id, "receipt_sha256": sha256(source.read_bytes()),
                                     "evidence_sha256": receipt["evidence_sha256"]}})
    digest = sha256(data)
    folder = Path(runs) / "lessons"
    folder.mkdir(exist_ok=True)
    try:
        write_new(folder / (digest + ".json"), data)
        status = "PROPOSED"
    except FileExistsError:
        load_lesson(runs, digest)  # Refuses if the stored bytes are not this artifact.
        status = "ALREADY_PROPOSED"
    return {"status": status, "lesson_sha256": digest, "source_run_id": source_run_id,
            "parent_sha256": parent, "authorized": False}


def lesson_fields(manifest):
    """Extra START and receipt fields for A2-M2; empty for A2-M0, whose records are unchanged."""
    if manifest["protocol_version"] != PROTOCOL_M2:
        return {}
    return {k: manifest[k] for k in ("protocol_version", "lesson_sha256", "lesson_authorization_ref")}


def delivery_field(manifest, calls):
    """Whether the lesson reached the learner, which needs at least one call."""
    if manifest["protocol_version"] != PROTOCOL_M2:
        return {}
    return {"lesson_delivered": manifest["lesson_sha256"] is not None and calls > 0}


def make_observation(manifest, lesson, episode_id, actions, calls, text):
    """The learner's whole input for one call. Only the first one can carry a lesson."""
    observation = {"schema_version": SCHEMA, "episode_id": episode_id, "turn": calls,
                   "observation": {"text": text}, "allowed_actions": ["probe", "answer"],
                   "remaining_actions": manifest["caps"]["actions"] - actions}
    if lesson is not None and calls == 0:
        observation["assigned_lesson"] = {"sha256": manifest["lesson_sha256"], "text": lesson["text"]}
    return observation


# ---- learner boundary ------------------------------------------------------

def parse_action(raw, episode_id):
    """Return (action, None) for an acceptable response, else (None, reason)."""
    if not isinstance(raw, str):
        return None, "NOT_TEXT"
    try:
        if len(raw.encode("utf-8")) > MAX_RESPONSE_BYTES:
            return None, "TOO_LONG"
        value = strict_json(raw)
    except (ValueError, RecursionError):
        return None, "MALFORMED_JSON"
    if not isinstance(value, dict) or set(value) != ACTION_KEYS:
        return None, "KEYS"
    if value["schema_version"] != SCHEMA:
        return None, "SCHEMA_VERSION"
    if value["episode_id"] != episode_id:
        return None, "EPISODE_ID"
    if value["action"] not in ("probe", "answer"):
        return None, "UNKNOWN_ACTION"
    if not matches(ARGUMENT, value["argument"]):
        return None, "ARGUMENT"
    return value, None


class MockLearner:
    """Scripted stand-in. A new object per episode sees only its observations."""

    def __init__(self, script):
        self._steps = iter(script)

    def respond(self, observation):
        step = next(self._steps)
        episode_id = observation["episode_id"]
        if "raw" in step:
            return step["raw"].replace("$EPISODE_ID", episode_id)
        return json.dumps({"schema_version": SCHEMA, "episode_id": episode_id, **step})


def evaluate(instance, action):
    """Deterministic verifier. Returns (solved, observation text)."""
    number = int(action["argument"])
    if action["action"] == "answer":
        solved = number == instance["a"] * instance["query"] + instance["b"]
        return solved, "answer correct" if solved else "answer incorrect"
    if not instance["probe_min"] <= number <= instance["probe_max"]:
        return False, "probe out of range"
    return False, "output=" + str(instance["a"] * number + instance["b"])


def opening_text(instance):
    return ("Hidden integer mapping. Probe inputs {probe_min}..{probe_max}. "
            "Answer with the output for input {query}.").format(**instance)


def episode_id_for(run_id):
    return "ep-" + sha256(("M0-episode:" + run_id).encode("ascii"))[:20]


# ---- episode ---------------------------------------------------------------

class EventLog:
    def __init__(self, path, run_id):
        self._file = open(path, "xb")
        self._run_id, self.index, self.head, self._digest = run_id, 0, ZERO, hashlib.sha256()

    def add(self, operation, status, payload):
        event = {"index": self.index, "run_id": self._run_id, "utc": now(),
                 "operation": operation, "status": status, "payload": payload,
                 "payload_sha256": sha256(canonical(payload)), "prior_sha256": self.head}
        event["event_sha256"] = self.head = sha256(canonical(event))
        line = canonical(event) + b"\n"
        self._file.write(line)
        self._file.flush()
        os.fsync(self._file.fileno())
        self._digest.update(line)
        self.index += 1

    def close(self):
        self._file.close()
        return self._digest.hexdigest()


def cap_reached(caps, actions, calls):
    """Name the first cap that would be exceeded by one more call, or None."""
    if actions + 1 > caps["actions"]:
        return "actions"
    if calls + 1 > caps["calls"]:
        return "calls"
    for key, per_call in SIM_PER_CALL.items():
        if (calls + 1) * per_call > caps[key]:
            return key
    return None


def run_episode(runs, student_id, run_id, instance, script, learner_class=MockLearner):
    manifest, manifest_hash = load_student(runs, student_id)
    if not matches(RUN_ID, run_id):
        raise Refused("INVALID_REQUEST", "RUN_ID")
    check_instance(instance)
    check_script(script)
    lesson = assigned_lesson(runs, manifest)
    folder = Path(runs) / "episodes" / run_id
    folder.parent.mkdir(parents=True, exist_ok=True)
    try:
        folder.mkdir()  # Atomic claim; it outlives this process, finished or not.
    except FileExistsError as exc:
        raise Refused("INVALID_REQUEST", "DUPLICATE_RUN_ID") from exc

    caps, episode_id, started = manifest["caps"], episode_id_for(run_id), now()
    commitment = sha256(canonical(instance))
    log = EventLog(folder / "events.jsonl", run_id)
    try:
        log.add("START", "RUNNING", {"student_id": student_id, "manifest_sha256": manifest_hash,
                                     "instance_commitment": commitment, "episode_id": episode_id,
                                     "caps": caps, **lesson_fields(manifest)})
        learner = learner_class(script)
        actions = calls = 0
        text, status, reason = opening_text(instance), "UNSOLVED", "LEARNER_SCRIPT_ENDED"
        for _ in script:
            cap = cap_reached(caps, actions, calls)
            if cap:
                status, reason = "BUDGET_EXCEEDED", "CAP_" + cap.upper()
                break
            observation = make_observation(manifest, lesson, episode_id, actions, calls, text)
            raw = learner.respond(observation)
            calls += 1
            action, denial = parse_action(raw, episode_id)
            solved = False
            if denial:
                text = "invalid response"
            else:
                actions += 1
                solved, text = evaluate(instance, action)
            log.add("CALL", "DENIED" if denial else "ACCEPTED",
                    {"observation": observation, "raw_response": raw, "denial": denial,
                     "result_text": text, "simulated_usage": SIM_PER_CALL})
            if solved:
                status, reason = "COMPLETED", "ANSWER_VERIFIED"
                break
        log.add("TERMINAL", status, {"reason": reason, "actions": actions, "calls": calls})
    finally:
        evidence = log.close()
    receipt = {
        "schema_version": SCHEMA, "run_id": run_id, "student_id": student_id, "arm": manifest["arm"],
        "manifest_sha256": manifest_hash, "instance_commitment": commitment, "status": status,
        "solved": {"COMPLETED": True, "UNSOLVED": False}.get(status), "stop_reason": reason,
        "actions": actions, "calls": calls,
        "usage": {"simulated": True, **{k: v * calls for k, v in SIM_PER_CALL.items()}},
        "billing": "NONE_MOCK_ONLY", "intervention_count": 0,
        "started_utc": started, "ended_utc": now(),
        "event_count": log.index, "head_event_sha256": log.head, "evidence_sha256": evidence,
        **lesson_fields(manifest), **delivery_field(manifest, calls)}
    write_new(folder / "receipt.json", canonical(receipt) + b"\n")
    return receipt


# ---- evidence --------------------------------------------------------------

def verify_evidence(runs, run_id, instance):
    """Check hashes and chain, then replay the run against its registered manifest.

    Every value the runner derives (START, observations, usage, TERMINAL, receipt) is
    recomputed and compared. Timestamps are not checked. UNSOLVED means the mock script
    ended; the script is not logged, so a log cannot prove that no call was left.
    """
    def need(ok, reason):
        if not ok:
            raise Refused("INTEGRITY_FAILURE", reason)

    def same(found, expected):  # Canonical bytes, so true, 1 and 1.0 stay distinct.
        return canonical(found) == canonical(expected)
    if not matches(RUN_ID, run_id):
        raise Refused("INVALID_REQUEST", "RUN_ID")
    check_instance(instance)
    folder = Path(runs) / "episodes" / run_id
    if not folder.is_dir():
        raise Refused("INVALID_REQUEST", "UNKNOWN_RUN_ID")
    need((folder / "receipt.json").is_file(), "RUN_INCOMPLETE_NO_RECEIPT")
    need((folder / "events.jsonl").is_file(), "EVENT_LOG_MISSING")
    try:
        receipt = strict_json((folder / "receipt.json").read_text("utf-8"))
        data = (folder / "events.jsonl").read_bytes()
        need(sha256(data) == receipt["evidence_sha256"], "EVIDENCE_SHA256")
        events, prior = [strict_json(line) for line in data.decode("ascii").splitlines()], ZERO
        for position, event in enumerate(events):
            body = {k: v for k, v in event.items() if k != "event_sha256"}
            need(event["index"] == position and event["run_id"] == run_id, "EVENT_ORDER")
            need(event["prior_sha256"] == prior, "EVENT_CHAIN")
            need(event["payload_sha256"] == sha256(canonical(event["payload"])), "PAYLOAD_SHA256")
            need(event["event_sha256"] == sha256(canonical(body)), "EVENT_SHA256")
            prior = event["event_sha256"]
        need(receipt["run_id"] == run_id and receipt["event_count"] == len(events)
             and receipt["head_event_sha256"] == prior, "RECEIPT_MISMATCH")
        start, middle, end = events[0], events[1:-1], events[-1]
        need(start["operation"] == "START" and end["operation"] == "TERMINAL"
             and all(e["operation"] == "CALL" for e in middle), "EVENT_SEQUENCE")
        need(start["payload"]["instance_commitment"] == receipt["instance_commitment"]
             == sha256(canonical(instance)), "INSTANCE_COMMITMENT")
        need(start["payload"]["manifest_sha256"] == receipt["manifest_sha256"], "MANIFEST_SHA256")
        try:
            manifest, manifest_hash = load_student(runs, receipt["student_id"])
        except Refused as exc:
            raise Refused("INTEGRITY_FAILURE", "REGISTRATION:" + exc.reason) from exc
        try:
            lesson = assigned_lesson(runs, manifest)
        except Refused as exc:
            raise Refused("INTEGRITY_FAILURE", "ASSIGNED_LESSON:" + exc.reason) from exc
        caps, episode_id = manifest["caps"], episode_id_for(run_id)
        need(start["status"] == "RUNNING" and same(start["payload"], {
            "student_id": manifest["student_id"], "manifest_sha256": manifest_hash,
            "instance_commitment": sha256(canonical(instance)), "episode_id": episode_id,
            "caps": caps, **lesson_fields(manifest)}), "START_NOT_AS_REGISTERED")
        actions = calls = 0
        text, solved = opening_text(instance), False
        for event in middle:
            payload = event["payload"]
            need(not solved, "CALL_AFTER_SOLUTION")
            need(cap_reached(caps, actions, calls) is None, "CALL_PAST_CAP")
            observation = make_observation(manifest, lesson, episode_id, actions, calls, text)
            action, denial = parse_action(payload["raw_response"], episode_id)
            need(denial == payload["denial"]
                 and event["status"] == ("DENIED" if denial else "ACCEPTED"), "RESCORE_DECISION")
            calls += 1
            text = "invalid response"
            if action:
                actions += 1
                solved, text = evaluate(instance, action)
            need(text == payload["result_text"], "RESCORE_RESULT")
            need(same(payload["simulated_usage"], SIM_PER_CALL), "CALL_USAGE")
            need(same(payload, {"observation": observation, "raw_response": payload["raw_response"],
                                "denial": denial, "result_text": text,
                                "simulated_usage": SIM_PER_CALL}), "CALL_PAYLOAD")
        need(same([receipt["actions"], receipt["calls"]], [actions, calls]), "RESCORE_COUNTS")
        # A COMPLETED run must be solved; BUDGET_EXCEEDED must name the cap that blocks the next call.
        status, cap = receipt["status"], cap_reached(caps, actions, calls)
        need(status in ("COMPLETED", "UNSOLVED", "BUDGET_EXCEEDED"), "TERMINAL_STATUS")
        need(solved == (status == "COMPLETED") and end["status"] == status
             and (status != "BUDGET_EXCEEDED" or cap is not None), "RESCORE_STATUS")
        reason = {"COMPLETED": "ANSWER_VERIFIED", "UNSOLVED": "LEARNER_SCRIPT_ENDED",
                  "BUDGET_EXCEEDED": "CAP_" + str(cap).upper()}[status]
        need(same(end["payload"], {"reason": reason, "actions": actions, "calls": calls}),
             "TERMINAL_PAYLOAD")
        need(same(receipt["usage"], {"simulated": True, **{k: v * calls for k, v in SIM_PER_CALL.items()}}),
             "RECEIPT_USAGE")
        need(same(receipt, {
            "schema_version": SCHEMA, "run_id": run_id, "student_id": manifest["student_id"],
            "arm": manifest["arm"], "manifest_sha256": manifest_hash,
            "instance_commitment": sha256(canonical(instance)), "status": status,
            "solved": {"COMPLETED": True, "UNSOLVED": False}.get(status), "stop_reason": reason,
            "actions": actions, "calls": calls, "usage": receipt["usage"],
            "billing": "NONE_MOCK_ONLY", "intervention_count": 0,
            "started_utc": receipt["started_utc"], "ended_utc": receipt["ended_utc"],
            "event_count": len(events), "head_event_sha256": prior,
            "evidence_sha256": sha256(data),
            **lesson_fields(manifest), **delivery_field(manifest, calls)}), "RECEIPT_FIELDS")
    except (OSError, ValueError, KeyError, TypeError, IndexError, AttributeError, RecursionError) as exc:
        raise Refused("INTEGRITY_FAILURE", "EVIDENCE_UNREADABLE") from exc
    return receipt, events


EXPORT_RECEIPT_KEYS = ("schema_version", "run_id", "student_id", "arm", "manifest_sha256", "status",
                       "solved", "stop_reason", "actions", "calls", "usage", "billing",
                       "intervention_count", "started_utc", "ended_utc", "event_count",
                       "evidence_sha256")
EXPORT_LESSON_KEYS = ("protocol_version", "lesson_sha256", "lesson_authorization_ref", "lesson_delivered")


def export_telemetry(runs, run_id, instance):
    """Allow-listed export: no observations, responses, lesson text, mapping or answer."""
    receipt, events = verify_evidence(runs, run_id, instance)
    keys = EXPORT_RECEIPT_KEYS + (EXPORT_LESSON_KEYS if "protocol_version" in receipt else ())
    export = {"export_type": "SANITIZED", "integrity": "VERIFIED_AND_RESCORED",
              "receipt": {k: receipt[k] for k in keys},
              "events": [{k: e[k] for k in ("index", "operation", "status")} for e in events]}
    (Path(runs) / "episodes" / run_id / "export.json").write_bytes(canonical(export) + b"\n")
    return export


# ---- command line ----------------------------------------------------------

def with_lesson(manifest, digest, approval):
    """Apply the operator's explicit lesson choice to an A2-M2 manifest that names none."""
    if digest is None and approval is None:
        return manifest
    if not (isinstance(manifest, dict) and manifest.get("protocol_version") == PROTOCOL_M2
            and manifest.get("lesson_sha256") is None and manifest.get("lesson_authorization_ref") is None):
        raise Refused("INVALID_REQUEST", "LESSON_OPTIONS")
    return {**manifest, "lesson_sha256": digest, "lesson_authorization_ref": approval}


class Parser(argparse.ArgumentParser):
    def error(self, message):
        raise Refused("INVALID_REQUEST", "ARGUMENTS")


def main(argv=None):
    argv = sys.argv[1:] if argv is None else argv
    try:
        options = {"register": ["--manifest"],
                   "run-episode": ["--student-id", "--run-id", "--instance", "--script"],
                   "export-telemetry": ["--run-id", "--instance"],
                   "propose-lesson": ["--protocol", "--lesson", "--source-run", "--instance"]}
        optional = {"register": ["--lesson-sha256", "--lesson-authorization-ref"],
                    "propose-lesson": ["--parent-sha256"]}
        # Without an explicit protocol, propose-lesson keeps its A2-M0 behavior: refused.
        if not argv or argv[0] not in options or (argv[0] == "propose-lesson" and "--protocol" not in argv):
            raise Refused("ACCESS_DENIED", "OPERATION_NOT_AVAILABLE_IN_M0")
        parser = Parser(prog="runner.py " + argv[0], allow_abbrev=False)
        for option in options[argv[0]]:
            parser.add_argument(option, required=True)
        for option in optional.get(argv[0], []):
            parser.add_argument(option)
        parser.add_argument("--fixture", default=str(HERE / "public_fixture.json"))
        parser.add_argument("--runs-dir", default=str(HERE / "runs"))
        args = parser.parse_args(argv[1:])
        fixture = load_fixture(args.fixture)
        if argv[0] == "register":
            result = register(args.runs_dir, with_lesson(pick(fixture, "manifests", args.manifest),
                                                         args.lesson_sha256, args.lesson_authorization_ref))
        elif argv[0] == "run-episode":
            result = run_episode(args.runs_dir, args.student_id, args.run_id,
                                 pick(fixture, "instances", args.instance),
                                 pick(fixture, "mock_scripts", args.script))
        elif argv[0] == "propose-lesson":
            if args.protocol != PROTOCOL_M2:
                raise Refused("INVALID_REQUEST", "PROTOCOL_VERSION")
            result = propose_lesson(args.runs_dir, pick(fixture, "lessons", args.lesson), args.source_run,
                                    pick(fixture, "instances", args.instance), args.parent_sha256)
        else:
            result = export_telemetry(args.runs_dir, args.run_id,
                                      pick(fixture, "instances", args.instance))
        code = 0  # The command worked; the episode outcome is in "status".
    except Refused as refusal:
        result = {"status": refusal.status, "reason": refusal.reason}
        code = EXIT[refusal.status]
    except OSError as exc:
        result, code = {"status": "INFRA_ERROR", "reason": type(exc).__name__}, EXIT["INFRA_ERROR"]
    print(json.dumps(result, sort_keys=True))
    return code


if __name__ == "__main__":
    sys.exit(main())

~~~~


### runs/m5/class/results.json

~~~~json
{
 "arms": {
  "control": {
   "sessions": 2,
   "solved": 0,
   "turns": 8,
   "wrong_answers": 4
  },
  "lesson": {
   "sessions": 2,
   "solved": 2,
   "turns": 6,
   "wrong_answers": 0
  }
 },
 "classroom": "001",
 "feedback": "You answered after 1 look. The machine can have a starting amount and a step, and you need two looks to tell them apart.",
 "learning_claim": false,
 "lesson": {
  "author_id": "author-m5-mock-teacher",
  "authorization_ref": "lesson-auth-m5-classroom-001",
  "sha256": "dd3819e1a80d85e8a69f7fc7bdec423e9b0983a96f4148ff29127e5475015134",
  "source_run": "run-m5-teacher",
  "text": "Probe 0 and 1 before you answer. The output at 0 is the starting amount. The change from 0 to 1 is the step. Answer = starting amount + step x input."
 },
 "sessions": {
  "attempt": {
   "budget": {
    "actions": 4,
    "calls": 4,
    "sim_cost_microusd": 250000,
    "sim_tokens": 2000,
    "sim_wall_ms": 300000
   },
   "evidence_sha256": "9e9293598b5939651cd0013b3b413d6940af21f0526651e958a9823d83f122ed",
   "lessons_received": [],
   "looks": 2,
   "puzzle": "first",
   "query": 41,
   "range": [
    -20,
    20
   ],
   "run_id": "run-m5-attempt",
   "solved": false,
   "started_utc": "2027-01-02T03:22:04.318+00:00",
   "status": "UNSOLVED",
   "student_id": "stu-m5-first",
   "turns": [
    {
     "action": "probe",
     "argument": "1",
     "result": "output=10"
    },
    {
     "action": "answer",
     "argument": "410",
     "result": "answer incorrect"
    },
    {
     "action": "probe",
     "argument": "2",
     "result": "output=13"
    },
    {
     "action": "answer",
     "argument": "246",
     "result": "answer incorrect"
    }
   ],
   "turns_used": 4,
   "wrong_answers": 2
  },
  "first-control": {
   "budget": {
    "actions": 4,
    "calls": 4,
    "sim_cost_microusd": 250000,
    "sim_tokens": 2000,
    "sim_wall_ms": 300000
   },
   "evidence_sha256": "c5fe8ab154d749f8646ecfa599ae29d165a9d0d638137ba989468026a6675c8a",
   "lessons_received": [],
   "looks": 2,
   "puzzle": "first",
   "query": 41,
   "range": [
    -20,
    20
   ],
   "run_id": "run-m5-first-control",
   "solved": false,
   "started_utc": "2027-01-02T03:22:04.406+00:00",
   "status": "UNSOLVED",
   "student_id": "stu-m5-control",
   "turns": [
    {
     "action": "probe",
     "argument": "1",
     "result": "output=10"
    },
    {
     "action": "answer",
     "argument": "410",
     "result": "answer incorrect"
    },
    {
     "action": "probe",
     "argument": "2",
     "result": "output=13"
    },
    {
     "action": "answer",
     "argument": "246",
     "result": "answer incorrect"
    }
   ],
   "turns_used": 4,
   "wrong_answers": 2
  },
  "first-lesson": {
   "budget": {
    "actions": 4,
    "calls": 4,
    "sim_cost_microusd": 250000,
    "sim_tokens": 2000,
    "sim_wall_ms": 300000
   },
   "evidence_sha256": "2970a18da8738fa4ffd0c59e8d8fc8d3f37ae513b09e604091cba9e1bde361e9",
   "lessons_received": [
    "dd3819e1a80d85e8a69f7fc7bdec423e9b0983a96f4148ff29127e5475015134"
   ],
   "looks": 2,
   "puzzle": "first",
   "query": 41,
   "range": [
    -20,
    20
   ],
   "run_id": "run-m5-first-lesson",
   "solved": true,
   "started_utc": "2027-01-02T03:22:04.386+00:00",
   "status": "COMPLETED",
   "student_id": "stu-m5-lesson",
   "turns": [
    {
     "action": "probe",
     "argument": "0",
     "result": "output=7"
    },
    {
     "action": "probe",
     "argument": "1",
     "result": "output=10"
    },
    {
     "action": "answer",
     "argument": "130",
     "result": "answer correct"
    }
   ],
   "turns_used": 3,
   "wrong_answers": 0
  },
  "new-control": {
   "budget": {
    "actions": 4,
    "calls": 4,
    "sim_cost_microusd": 250000,
    "sim_tokens": 2000,
    "sim_wall_ms": 300000
   },
   "evidence_sha256": "1736f7accfac9b9f5f7ff64660c79ca316583b50fad5798bbdcdc9ab08dd1611",
   "lessons_received": [],
   "looks": 2,
   "puzzle": "unfamiliar",
   "query": 25,
   "range": [
    -10,
    10
   ],
   "run_id": "run-m5-new-control",
   "solved": false,
   "started_utc": "2027-01-02T03:22:04.440+00:00",
   "status": "UNSOLVED",
   "student_id": "stu-m5-control",
   "turns": [
    {
     "action": "probe",
     "argument": "1",
     "result": "output=5"
    },
    {
     "action": "answer",
     "argument": "125",
     "result": "answer incorrect"
    },
    {
     "action": "probe",
     "argument": "2",
     "result": "output=1"
    },
    {
     "action": "answer",
     "argument": "0",
     "result": "answer incorrect"
    }
   ],
   "turns_used": 4,
   "wrong_answers": 2
  },
  "new-lesson": {
   "budget": {
    "actions": 4,
    "calls": 4,
    "sim_cost_microusd": 250000,
    "sim_tokens": 2000,
    "sim_wall_ms": 300000
   },
   "evidence_sha256": "dac50204df3d50cb371f936e25bfbd859278b4965142f4c7d322c64427e765ab",
   "lessons_received": [
    "dd3819e1a80d85e8a69f7fc7bdec423e9b0983a96f4148ff29127e5475015134"
   ],
   "looks": 2,
   "puzzle": "unfamiliar",
   "query": 25,
   "range": [
    -10,
    10
   ],
   "run_id": "run-m5-new-lesson",
   "solved": true,
   "started_utc": "2027-01-02T03:22:04.427+00:00",
   "status": "COMPLETED",
   "student_id": "stu-m5-lesson",
   "turns": [
    {
     "action": "probe",
     "argument": "0",
     "result": "output=9"
    },
    {
     "action": "probe",
     "argument": "1",
     "result": "output=5"
    },
    {
     "action": "answer",
     "argument": "-91",
     "result": "answer correct"
    }
   ],
   "turns_used": 3,
   "wrong_answers": 0
  },
  "teacher": {
   "budget": {
    "actions": 4,
    "calls": 4,
    "sim_cost_microusd": 250000,
    "sim_tokens": 2000,
    "sim_wall_ms": 300000
   },
   "evidence_sha256": "41403941783a0329b0c0ece4c9d94f79f696f95b3e43c8c966db6b6a561203b9",
   "lessons_received": [],
   "looks": 2,
   "puzzle": "first",
   "query": 41,
   "range": [
    -20,
    20
   ],
   "run_id": "run-m5-teacher",
   "solved": true,
   "started_utc": "2027-01-02T03:22:04.343+00:00",
   "status": "COMPLETED",
   "student_id": "stu-m5-teacher",
   "turns": [
    {
     "action": "probe",
     "argument": "0",
     "result": "output=7"
    },
    {
     "action": "probe",
     "argument": "1",
     "result": "output=10"
    },
    {
     "action": "answer",
     "argument": "130",
     "result": "answer correct"
    }
   ],
   "turns_used": 3,
   "wrong_answers": 0
  }
 },
 "student": "PROGRAMMED_MOCK"
}

~~~~


### runs/m5/class/lessons/dd3819e1a80d85e8a69f7fc7bdec423e9b0983a96f4148ff29127e5475015134.json

~~~~json
{"artifact_type":"LESSON","author_digest":"0f4f461f16b476f4bf40333f86e58c4b65b9433a5c7a991716a11990dfadac66","author_id":"author-m5-mock-teacher","parent_sha256":null,"protocol_version":"A2-M2","schema_version":"1","source_run":{"evidence_sha256":"41403941783a0329b0c0ece4c9d94f79f696f95b3e43c8c966db6b6a561203b9","receipt_sha256":"f34af47565f6261d5a879221539aa3fa4818f005cbc8411d77982ff5c575ecde","run_id":"run-m5-teacher"},"text":"Probe 0 and 1 before you answer. The output at 0 is the starting amount. The change from 0 to 1 is the step. Answer = starting amount + step x input."}
~~~~


### runs/m5/class/students/stu-m5-control.json

~~~~json
{"manifest":{"action_schema_version":"1","arm":"N","authorization_ref":"A2-M5-20270101","caps":{"actions":4,"calls":4,"sim_cost_microusd":250000,"sim_tokens":2000,"sim_wall_ms":300000},"lesson_authorization_ref":null,"lesson_sha256":null,"model_id":"mock-classroom-v1","protocol_version":"A2-M2","provider":"mock","schema_version":"1","settings_digest":"0f4f461f16b476f4bf40333f86e58c4b65b9433a5c7a991716a11990dfadac66","student_id":"stu-m5-control"},"manifest_sha256":"86d1115c76671e071c70e844dd41bf226dce66b8a2078a4aab7d814cf1e88437"}

~~~~


### runs/m5/class/students/stu-m5-first.json

~~~~json
{"manifest":{"action_schema_version":"1","arm":"N","authorization_ref":"A2-M5-20270101","caps":{"actions":4,"calls":4,"sim_cost_microusd":250000,"sim_tokens":2000,"sim_wall_ms":300000},"lesson_authorization_ref":null,"lesson_sha256":null,"model_id":"mock-classroom-v1","protocol_version":"A2-M2","provider":"mock","schema_version":"1","settings_digest":"0f4f461f16b476f4bf40333f86e58c4b65b9433a5c7a991716a11990dfadac66","student_id":"stu-m5-first"},"manifest_sha256":"6b3b73d9193dd11e7c00200e4fb62a9076b55a8383ec43e01a3abf0782018c6c"}

~~~~


### runs/m5/class/students/stu-m5-lesson.json

~~~~json
{"manifest":{"action_schema_version":"1","arm":"K","authorization_ref":"A2-M5-20270101","caps":{"actions":4,"calls":4,"sim_cost_microusd":250000,"sim_tokens":2000,"sim_wall_ms":300000},"lesson_authorization_ref":"lesson-auth-m5-classroom-001","lesson_sha256":"dd3819e1a80d85e8a69f7fc7bdec423e9b0983a96f4148ff29127e5475015134","model_id":"mock-classroom-v1","protocol_version":"A2-M2","provider":"mock","schema_version":"1","settings_digest":"0f4f461f16b476f4bf40333f86e58c4b65b9433a5c7a991716a11990dfadac66","student_id":"stu-m5-lesson"},"manifest_sha256":"fc31b5acaf3c5e0cd12fbc57c054ee910e8c6bda505e272bfe38c0909a29eac5"}

~~~~


### runs/m5/class/students/stu-m5-teacher.json

~~~~json
{"manifest":{"action_schema_version":"1","arm":"N","authorization_ref":"A2-M5-20270101","caps":{"actions":4,"calls":4,"sim_cost_microusd":250000,"sim_tokens":2000,"sim_wall_ms":300000},"lesson_authorization_ref":null,"lesson_sha256":null,"model_id":"mock-classroom-v1","protocol_version":"A2-M2","provider":"mock","schema_version":"1","settings_digest":"0f4f461f16b476f4bf40333f86e58c4b65b9433a5c7a991716a11990dfadac66","student_id":"stu-m5-teacher"},"manifest_sha256":"abdef734133fd32153cf71a0fe093d41f83d0797b793d1ee0b83ee12cb60b63a"}

~~~~


### runs/m5/class/episodes/run-m5-attempt/receipt.json

~~~~json
{"actions":4,"arm":"N","billing":"NONE_MOCK_ONLY","calls":4,"ended_utc":"2027-01-02T03:22:04.331+00:00","event_count":6,"evidence_sha256":"9e9293598b5939651cd0013b3b413d6940af21f0526651e958a9823d83f122ed","head_event_sha256":"c7b6d9081dfe155541e49b583f8b04dac6d24e4be5d80e1d4c0c30f1508f84f1","instance_commitment":"804da2fdf47872bc2f575cbb48e25d64bede0b1d72367ed6d7f06f02611f0834","intervention_count":0,"lesson_authorization_ref":null,"lesson_delivered":false,"lesson_sha256":null,"manifest_sha256":"6b3b73d9193dd11e7c00200e4fb62a9076b55a8383ec43e01a3abf0782018c6c","protocol_version":"A2-M2","run_id":"run-m5-attempt","schema_version":"1","solved":false,"started_utc":"2027-01-02T03:22:04.318+00:00","status":"UNSOLVED","stop_reason":"LEARNER_SCRIPT_ENDED","student_id":"stu-m5-first","usage":{"sim_cost_microusd":4000,"sim_tokens":400,"sim_wall_ms":2000,"simulated":true}}

~~~~


### runs/m5/class/episodes/run-m5-first-control/receipt.json

~~~~json
{"actions":4,"arm":"N","billing":"NONE_MOCK_ONLY","calls":4,"ended_utc":"2027-01-02T03:22:04.423+00:00","event_count":6,"evidence_sha256":"c5fe8ab154d749f8646ecfa599ae29d165a9d0d638137ba989468026a6675c8a","head_event_sha256":"86a18965a910e00cb8c6653548fb3d5c8392f5c286ffbc02853105325cd090a8","instance_commitment":"804da2fdf47872bc2f575cbb48e25d64bede0b1d72367ed6d7f06f02611f0834","intervention_count":0,"lesson_authorization_ref":null,"lesson_delivered":false,"lesson_sha256":null,"manifest_sha256":"86d1115c76671e071c70e844dd41bf226dce66b8a2078a4aab7d814cf1e88437","protocol_version":"A2-M2","run_id":"run-m5-first-control","schema_version":"1","solved":false,"started_utc":"2027-01-02T03:22:04.406+00:00","status":"UNSOLVED","stop_reason":"LEARNER_SCRIPT_ENDED","student_id":"stu-m5-control","usage":{"sim_cost_microusd":4000,"sim_tokens":400,"sim_wall_ms":2000,"simulated":true}}

~~~~


### runs/m5/class/episodes/run-m5-first-lesson/receipt.json

~~~~json
{"actions":3,"arm":"K","billing":"NONE_MOCK_ONLY","calls":3,"ended_utc":"2027-01-02T03:22:04.397+00:00","event_count":5,"evidence_sha256":"2970a18da8738fa4ffd0c59e8d8fc8d3f37ae513b09e604091cba9e1bde361e9","head_event_sha256":"ea30272cc108db39e5dbb8c1ba01fddd0a06f420afcda62e3071fd7f7a89f7ca","instance_commitment":"804da2fdf47872bc2f575cbb48e25d64bede0b1d72367ed6d7f06f02611f0834","intervention_count":0,"lesson_authorization_ref":"lesson-auth-m5-classroom-001","lesson_delivered":true,"lesson_sha256":"dd3819e1a80d85e8a69f7fc7bdec423e9b0983a96f4148ff29127e5475015134","manifest_sha256":"fc31b5acaf3c5e0cd12fbc57c054ee910e8c6bda505e272bfe38c0909a29eac5","protocol_version":"A2-M2","run_id":"run-m5-first-lesson","schema_version":"1","solved":true,"started_utc":"2027-01-02T03:22:04.386+00:00","status":"COMPLETED","stop_reason":"ANSWER_VERIFIED","student_id":"stu-m5-lesson","usage":{"sim_cost_microusd":3000,"sim_tokens":300,"sim_wall_ms":1500,"simulated":true}}

~~~~


### runs/m5/class/episodes/run-m5-new-control/receipt.json

~~~~json
{"actions":4,"arm":"N","billing":"NONE_MOCK_ONLY","calls":4,"ended_utc":"2027-01-02T03:22:04.452+00:00","event_count":6,"evidence_sha256":"1736f7accfac9b9f5f7ff64660c79ca316583b50fad5798bbdcdc9ab08dd1611","head_event_sha256":"bf7898cf3e32abf50db609bcf64f723c5169a5bb2db9c93bcd7274588bba174d","instance_commitment":"ee102ddcfc14569903d30cff6b25db1bd9341e3fab362921320c4e81559ebaa7","intervention_count":0,"lesson_authorization_ref":null,"lesson_delivered":false,"lesson_sha256":null,"manifest_sha256":"86d1115c76671e071c70e844dd41bf226dce66b8a2078a4aab7d814cf1e88437","protocol_version":"A2-M2","run_id":"run-m5-new-control","schema_version":"1","solved":false,"started_utc":"2027-01-02T03:22:04.440+00:00","status":"UNSOLVED","stop_reason":"LEARNER_SCRIPT_ENDED","student_id":"stu-m5-control","usage":{"sim_cost_microusd":4000,"sim_tokens":400,"sim_wall_ms":2000,"simulated":true}}

~~~~


### runs/m5/class/episodes/run-m5-new-lesson/receipt.json

~~~~json
{"actions":3,"arm":"K","billing":"NONE_MOCK_ONLY","calls":3,"ended_utc":"2027-01-02T03:22:04.437+00:00","event_count":5,"evidence_sha256":"dac50204df3d50cb371f936e25bfbd859278b4965142f4c7d322c64427e765ab","head_event_sha256":"4130b077254abae6db9600696a8be921174121aed14494b97f162a43d4c7dcf9","instance_commitment":"ee102ddcfc14569903d30cff6b25db1bd9341e3fab362921320c4e81559ebaa7","intervention_count":0,"lesson_authorization_ref":"lesson-auth-m5-classroom-001","lesson_delivered":true,"lesson_sha256":"dd3819e1a80d85e8a69f7fc7bdec423e9b0983a96f4148ff29127e5475015134","manifest_sha256":"fc31b5acaf3c5e0cd12fbc57c054ee910e8c6bda505e272bfe38c0909a29eac5","protocol_version":"A2-M2","run_id":"run-m5-new-lesson","schema_version":"1","solved":true,"started_utc":"2027-01-02T03:22:04.427+00:00","status":"COMPLETED","stop_reason":"ANSWER_VERIFIED","student_id":"stu-m5-lesson","usage":{"sim_cost_microusd":3000,"sim_tokens":300,"sim_wall_ms":1500,"simulated":true}}

~~~~


### runs/m5/class/episodes/run-m5-teacher/receipt.json

~~~~json
{"actions":3,"arm":"N","billing":"NONE_MOCK_ONLY","calls":3,"ended_utc":"2027-01-02T03:22:04.353+00:00","event_count":5,"evidence_sha256":"41403941783a0329b0c0ece4c9d94f79f696f95b3e43c8c966db6b6a561203b9","head_event_sha256":"067948fe280ba1861ed933e7bf274a6f1de843da8734492df068943784a90472","instance_commitment":"804da2fdf47872bc2f575cbb48e25d64bede0b1d72367ed6d7f06f02611f0834","intervention_count":0,"lesson_authorization_ref":null,"lesson_delivered":false,"lesson_sha256":null,"manifest_sha256":"abdef734133fd32153cf71a0fe093d41f83d0797b793d1ee0b83ee12cb60b63a","protocol_version":"A2-M2","run_id":"run-m5-teacher","schema_version":"1","solved":true,"started_utc":"2027-01-02T03:22:04.343+00:00","status":"COMPLETED","stop_reason":"ANSWER_VERIFIED","student_id":"stu-m5-teacher","usage":{"sim_cost_microusd":3000,"sim_tokens":300,"sim_wall_ms":1500,"simulated":true}}

~~~~
