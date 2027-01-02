# Wondertank Class 002 — Gemini readable review bundle (R02 access supplement)
2027-01-01 Eastern | Offline bridge only | Lead ChatGPT
This is a packaging-only supplement to the independent review blocked by ZIP access (R01 review ID 1k8MkPaE8YXGf7HMQqZQjy5rxWurwJxep). All 17 new files are extracted from the exact verified Claude ZIP (ID 1JtvBak57-O1dNvaaFB01Rz8yTBg3UThg, SHA-256 acf5f7d87f9f27a38621f0b1b28ded5fdaa7fce1ec4e30674216535c37d314d0). The unchanged classroom fixture is included as scoring reference. The ZIP remains authoritative for raw bytes, including line endings; Markdown fences are presentation delimiters only. No source, evidence, or ZIP change; no new run.
## Assignment
Complete the independent offline implementation review using this exact source/evidence and the existing assignment/build/lead receipts. Re-evaluate the packaging-only blocker, inspect all source/tests/logs and pages; explicitly distinguish static/hash review from execution, and offline blockers from pre-live limits. Preserve the original review; save a new R02 verdict only to G:\My Drive\RaptorCollaboration\Brain\Experiments\AgentSchool\Artifacts\AgentSchool_M6_Happy_Classroom_Bridge_Gemini_Independent_Review_R02_20270101.md. Report exact path and ID. No implementation, live contact, spending, or changes.
## Raw ZIP member manifest
| Member | Bytes | SHA-256 | Line endings |
|---|---:|---|---|
| happy_class.py | 16913 | 8af7b20c6212cec60b008c4b18ac7bbbbf3f4153b75dc66557099793d18686db | CRLF 0, LF 307 |
| happy_class_demo.py | 3538 | 112540fa2890c34293c00d18186535d4455dd00610bccb1acf6896ea113f8ddf | CRLF 0, LF 87 |
| test_happy_class.py | 14110 | 44a6a7a38bc286aafa1ffdc9abfb9f136b4c3d02d86e05980e00c3679c99fd73 | CRLF 0, LF 229 |
| run_happy_class.cmd | 1719 | 9dac8d5512763913a79b77a1ec28c5dc3e5658c98a5658d12377940b141d1bc3 | CRLF 38, LF 0 |
| runs/m6/local_session.txt | 36335 | a7a7e420be7e6deaf97ee85fdfe35c1ed4c8fbfb588d32328f68b2dc2b2273ef | CRLF 337, LF 0 |
| runs/m6/classes/delivery-error/class.html | 6577 | 0a1c4ba7e6e1c4503f4d5f2a7dcc793fba290a5870a1c0014c36ba53f386f146 | CRLF 0, LF 51 |
| runs/m6/classes/delivery-error/events.jsonl | 2256 | 0204101a52875f3d629309aea3b47e56037635bc1d6f4a7288d2dbc97014d0df | CRLF 0, LF 3 |
| runs/m6/classes/mixups/class.html | 7559 | f6b023a3b173ce4c66fbbcda1e05d5ccd79ae973860c10e079b9c5515d1f3b26 | CRLF 0, LF 51 |
| runs/m6/classes/mixups/events.jsonl | 7612 | fbd2d49cc1cb814532e0cc70e230b404e5d174ee003f14496edf74821eb2e1f6 | CRLF 0, LF 10 |
| runs/m6/classes/no-reply/class.html | 6781 | 16174389e420309fa01a6757b6f78804be201fb442f6992497aa358219da857e | CRLF 0, LF 51 |
| runs/m6/classes/no-reply/events.jsonl | 3703 | 62c5369fdadca20fa33c7837e4e1c616154687ca929f3e7d495ef76ef07300fa | CRLF 0, LF 5 |
| runs/m6/classes/stop/class.html | 6952 | fb63cfc3387522abaffe4b14a37855a677e8b188403c06f10f38b5906c8f7b58 | CRLF 0, LF 51 |
| runs/m6/classes/stop/events.jsonl | 4540 | 7e9c4d7e21f834cf113a010f4643884c00d15dfcdf0a5ab57178e6c5b618fd5a | CRLF 0, LF 6 |
| runs/m6/classes/visit/class.html | 7615 | c821e53a04fdf28643f8c76448c4af7931abe6e332fc3ca66a9dd524606ec104 | CRLF 0, LF 51 |
| runs/m6/classes/visit/events.jsonl | 7621 | 5be303767445cdb1c044ee3b03a14728c300c6462d8f9bbe7b35e3223a6a0102 | CRLF 0, LF 10 |
| runs/m6/classes/wrong-message/class.html | 7053 | b071589ddcfc5fbfbc1c5e175921f94bf655f8764e2ee18a77743585cdd20fb8 | CRLF 0, LF 51 |
| runs/m6/classes/wrong-message/events.jsonl | 4598 | 221202da45256c2f7af9568cb97351a419714e24dd2eca8bafcc4dbcb53071f5 | CRLF 0, LF 6 |
| classroom_fixture.json | 1543 | 8cdcf5d96d05364209b6cd25b29758c3c94d88d53de8d91136e6db73db8211b6 | CRLF 0, LF 44 |

## happy_class.py

~~~~~python
"""The Wondertank, class 002: a bridge that lets one student attend by message. Offline only.

  python -B happy_class.py check --runs-dir runs\\NAME\\CLASS

The classroom picks the puzzle, teaches, scores and keeps the record. The student only answers messages.
Messages use the version 1.0 event/action contract that Happy's aquarium bridge already uses, so a message
can be delivered and answered by plain text in his existing chat panel, with no Raptor change.

A transport has a label and exchange(text). exchange delivers one message and returns the reply text, or None
if there was no reply. text is None when the last reply was rejected: nothing new is sent, and the
transport is only asked for another reply to the message that is still waiting.

Only the synthetic label is accepted. A live run needs its own authorization and honest live labels.
The puzzle, scorer, feedback rule and page style come from the unchanged M0 to M5 files.
"""
import json
import re
import sys
import uuid
from datetime import datetime, timedelta
from html import escape
from pathlib import Path

import classroom
import classroom_view as view
import runner as r

LABEL = "OFFLINE/SYNTHETIC"
CLASS_ID = "002"
SELF, STUDENT = "wondertank-classroom", "happy"
TEACHING, PUZZLE, LESSON = "first", "unfamiliar", "two-looks"
MAX_REJECTED = 3
MAX_REPLY_BYTES = 4096
REPLY_KEYS = {"version", "id", "replyTo", "source", "target", "type", "time", "data"}
MESSAGE_ID = re.compile(r"[A-Za-z0-9._-]{1,80}", re.ASCII)
STOPPED, FAILED = "STOPPED", "INFRA_ERROR"


# ---- what the classroom says -----------------------------------------------

def plan():
    """The class, built from the existing M5 fixture and scorer. The teacher's results are computed, not typed in."""
    fixture = r.load_fixture(classroom.FIXTURE)
    shown = fixture["instances"][TEACHING]
    example = [{"action": s["action"], "argument": s["argument"], "result": r.evaluate(shown, s)[1]}
               for s in fixture["mock_scripts"]["teacher"]]
    return {"instance": fixture["instances"][PUZZLE], "turns": fixture["manifests"]["base"]["caps"]["calls"],
            "lesson": fixture["lessons"][LESSON]["text"],
            "example": {"puzzle": r.opening_text(shown), "steps": example}}


def make_event(the_plan, turns, event_id, time):
    """The message for the next turn. turns holds the accepted replies so far."""
    data = {"class": CLASS_ID, "turn": len(turns) + 1, "turns_left": the_plan["turns"] - len(turns)}
    if turns:
        data["observation"] = turns[-1]["result"]
        if turns[-1]["result"] == "answer incorrect":
            data["teacher"] = classroom.feedback({"solved": False, "turns": turns})
    else:
        data["lesson"], data["teacher_example"] = the_plan["lesson"], the_plan["example"]
        data["observation"] = "Your puzzle. " + r.opening_text(the_plan["instance"])
    return {"version": "1.0", "id": event_id, "source": SELF, "target": STUDENT,
            "type": "class-turn", "time": time, "data": data}


def message_text(event):
    """Plain text to deliver. It names the reply format and never suggests a move."""
    return ("Happy, this is your classroom in The Wondertank. Read the message below and decide your own next move.\n"
            "Reply with one JSON object and nothing else, using exactly these fields:\n"
            'version "1.0", a new unique id, replyTo "' + event["id"] + '", source "' + STUDENT + '", target "' + SELF + '",\n'
            'type "probe" (look at one input) or "answer" (answer the puzzle), time (UTC), '
            'and data {"argument": "a whole number as text"}.\n\n' + json.dumps(event, indent=2))


# ---- what the classroom accepts --------------------------------------------

def read_reply(text, event, used_ids):
    """Return (action, None), or (None, reason). Nothing in a reply is ever executed."""
    try:
        if not isinstance(text, str) or len(text.encode("utf-8")) > MAX_REPLY_BYTES:
            return None, "TOO_LONG"
        reply = r.strict_json(text)
    except (ValueError, RecursionError):
        return None, "MALFORMED_JSON"
    if not isinstance(reply, dict) or set(reply) != REPLY_KEYS or reply["version"] != "1.0":
        return None, "CONTRACT"
    if not r.matches(MESSAGE_ID, reply["id"]):
        return None, "MESSAGE_ID"
    if reply["id"] in used_ids:
        return None, "DUPLICATE_REPLY"
    if reply["replyTo"] != event["id"]:
        return None, "WRONG_REPLY_TO"
    if reply["source"] != STUDENT or reply["target"] != SELF:
        return None, "WRONG_ADDRESS"
    if reply["type"] not in ("probe", "answer"):
        return None, "UNKNOWN_TYPE"
    try:  # A chat agent has no clock, so the time must be UTC but its value is not trusted.
        utc = datetime.fromisoformat(reply["time"]).utcoffset() == timedelta(0)
    except (TypeError, ValueError):
        utc = False
    if not utc:
        return None, "TIME_NOT_UTC"
    if not isinstance(reply["data"], dict) or set(reply["data"]) != {"argument"} \
            or not r.matches(r.ARGUMENT, reply["data"]["argument"]):
        return None, "ARGUMENT"
    return {"id": reply["id"], "action": reply["type"], "argument": reply["data"]["argument"]}, None


class State:
    """Everything the classroom decides. Used to run a class and, unchanged, to check its record."""

    def __init__(self):
        self.plan, self.turns, self.used_ids = plan(), [], set()
        self.event, self.waiting, self.rejected, self.end = None, False, 0, None

    def start(self):
        return {"label": LABEL, "class": CLASS_ID, "student": STUDENT, "turns": self.plan["turns"],
                "max_rejected": MAX_REJECTED, "puzzle_commitment": r.sha256(r.canonical(self.plan["instance"]))}

    def send(self, event_id, time):
        if self.waiting or self.end:
            raise r.Refused("INTEGRITY_FAILURE", "SENT_WHILE_WAITING_OR_OVER")
        self.event, self.waiting = make_event(self.plan, self.turns, event_id, time), True
        return {"event": self.event}

    def receive(self, raw):
        """Score one reply. A rejected reply scores nothing, sends nothing and leaves the question open."""
        if not self.waiting or self.end:
            raise r.Refused("INTEGRITY_FAILURE", "REPLY_NOT_EXPECTED")
        action, problem = read_reply(raw, self.event, self.used_ids)
        shown = raw if isinstance(raw, str) else ""
        record = {"raw_sha256": r.sha256(shown.encode("utf-8", "backslashreplace")),
                  "raw": shown if problem != "TOO_LONG" else None, "reply_to": self.event["id"], "rejection": problem}
        if problem:
            self.rejected += 1
            if self.rejected >= MAX_REJECTED:
                self.end = (STOPPED, "TOO_MANY_REJECTED_REPLIES")
            return "REJECTED", record
        solved, result = r.evaluate(self.plan["instance"], action)
        self.used_ids.add(action.pop("id"))
        self.turns.append({**action, "result": result})
        self.waiting = False
        if solved:
            self.end = ("COMPLETED", "ANSWER_VERIFIED")
        elif len(self.turns) == self.plan["turns"]:
            self.end = ("UNSOLVED", "TURN_LIMIT")
        return "ACCEPTED", {**record, "turn": self.turns[-1]}

    def finish(self):
        status, reason = self.end
        return {"label": LABEL, "class": CLASS_ID, "status": status, "reason": reason,
                "solved": {"COMPLETED": True, "UNSOLVED": False}.get(status), "turns": len(self.turns),
                "wrong_answers": sum(t["result"] == "answer incorrect" for t in self.turns),
                "rejected_replies": self.rejected, "unanswered_message": self.waiting}


# ---- holding and checking a class ------------------------------------------

def hold_class(folder, transport, stop=lambda: False, new_id=lambda: uuid.uuid4().hex):
    """Run one class. Every message is recorded before it is delivered. An unfinished class is never resumed."""
    if getattr(transport, "label", None) != LABEL:
        raise r.Refused("ACCESS_DENIED", "LIVE_TRANSPORT_NOT_AUTHORIZED")
    folder = Path(folder)
    try:
        folder.mkdir(parents=True)
    except FileExistsError as exc:
        raise r.Refused("INVALID_REQUEST", "CLASS_EXISTS") from exc
    state, log = State(), r.EventLog(folder / "events.jsonl", "class-" + CLASS_ID)
    try:
        log.add("START", "RUNNING", state.start())
        while not state.end:
            text = None
            if stop():
                state.end = (STOPPED, "OPERATOR_STOP")
                break
            if not state.waiting:
                log.add("SENT", "WAITING", state.send(new_id(), r.now()))
                text = message_text(state.event)
            try:
                raw = transport.exchange(text)
            except Exception:  # Any transport fault ends the class. Nothing is retried.
                state.end = (FAILED, "TRANSPORT_ERROR")
                break
            if raw is None:
                state.end = (FAILED, "NO_REPLY")
                break
            log.add("REPLY", *state.receive(raw))
        log.add("END", state.end[0], state.finish())
    finally:
        log.close()
    _, page = check(folder, written=False)
    r.write_new(folder / "class.html", page)
    return state.finish()


def check(folder, written=True):
    """Replay the whole record, recomputing every message, decision and score. Return (summary, page bytes)."""
    def need(ok, reason):
        if not ok:
            raise r.Refused("INTEGRITY_FAILURE", reason)
    folder, state, prior, ids = Path(folder), State(), r.ZERO, set()
    try:
        data = (folder / "events.jsonl").read_bytes()
        records = [r.strict_json(line) for line in data.decode("ascii").splitlines()]
        need(len(records) >= 2 and records[-1]["operation"] == "END", "CLASS_UNFINISHED")
        for index, e in enumerate(records):
            body = {k: v for k, v in e.items() if k != "event_sha256"}
            need(e["index"] == index and e["prior_sha256"] == prior
                 and e["payload_sha256"] == r.sha256(r.canonical(e["payload"]))
                 and e["event_sha256"] == r.sha256(r.canonical(body)), "EVENT_CHAIN")
            prior, payload, last = e["event_sha256"], e["payload"], index == len(records) - 1
            need((index == 0) == (e["operation"] == "START") and last == (e["operation"] == "END"), "EVENT_ORDER")
            if index == 0:
                status, expected = "RUNNING", state.start()
            elif e["operation"] == "SENT":
                need(payload["event"]["id"] not in ids, "MESSAGE_ID_REUSED")
                ids.add(payload["event"]["id"])
                status, expected = "WAITING", state.send(payload["event"]["id"], payload["event"]["time"])
            elif e["operation"] == "REPLY":
                if payload["raw"] is None:  # Too long to keep. Only its hash is recorded.
                    status, expected = state.receive("x" * (MAX_REPLY_BYTES + 1))
                    expected["raw_sha256"] = payload["raw_sha256"]
                else:
                    status, expected = state.receive(payload["raw"])
            else:
                need(last, "EVENT_ORDER")
                if state.end is None:  # Endings that come from outside the conversation.
                    state.end = (e["status"], payload["reason"])
                    need(state.end in ((STOPPED, "OPERATOR_STOP"), (FAILED, "TRANSPORT_ERROR"), (FAILED, "NO_REPLY"))
                         and (state.end[0] == STOPPED or state.waiting), "END_REASON")
                status, expected = state.end[0], state.finish()
            need(e["status"] == status and r.canonical(payload) == r.canonical(expected), "NOT_AS_RECOMPUTED")
        page = render(state, records, prior).encode("utf-8")
        need(not written or (folder / "class.html").read_bytes() == page, "PAGE_DIFFERS_FROM_EVIDENCE")
    except (OSError, ValueError, KeyError, TypeError, AttributeError, RecursionError) as exc:
        raise r.Refused("INTEGRITY_FAILURE", "CLASS_UNREADABLE") from exc
    return state.finish(), page


# ---- the page --------------------------------------------------------------

ENDINGS = {"ANSWER_VERIFIED": "Solved", "TURN_LIMIT": "Not solved, out of turns", "OPERATOR_STOP": "Stopped by the operator",
           "TOO_MANY_REJECTED_REPLIES": "Stopped after too many unusable replies",
           "TRANSPORT_ERROR": "Ended: the message could not be delivered", "NO_REPLY": "Ended: no reply came"}


def render(state, records, head):
    """Draw the class from replayed evidence, with the existing classroom's look."""
    example, done = state.plan["example"], state.finish()
    lesson_rows = "".join(view.turn_line(n, s) for n, s in enumerate(example["steps"], 1))
    rows, sent, waiting = "", 0, None
    for e in records[1:-1]:
        payload = e["payload"]
        if e["operation"] == "SENT":
            sent, waiting = sent + 1, payload["event"]
            if "teacher" in waiting["data"]:
                rows += "<li><span>Teacher: {}</span></li>".format(escape(waiting["data"]["teacher"]))
        elif e["status"] == "ACCEPTED":
            rows += view.turn_line(waiting["data"]["turn"], payload["turn"])
        else:
            rows += '<li><span>Reply not used, and not scored</span><b class="bad">{}</b></li>'.format(escape(payload["rejection"]))
    closing = classroom.feedback({"solved": False, "turns": state.turns}) if done["status"] == "UNSOLVED" else {
        "COMPLETED": "Correct! You worked it out within your turns.",
        STOPPED: "Class is over. Nothing more was sent.", FAILED: "Class is over. Nothing was sent again."}[done["status"]]
    log = "".join("<tr><td>{}</td><td>{}</td><td>{}</td><td>{}</td></tr>".format(
        e["index"], e["operation"], e["status"],
        escape(str((e["payload"].get("event") or {}).get("id") or e["payload"].get("reply_to") or ""))) for e in records)
    return """<!DOCTYPE html>
<html lang="en"><head><meta charset="utf-8"><meta name="viewport" content="width=device-width,initial-scale=1">
<meta http-equiv="Content-Security-Policy" content="default-src 'none'; style-src 'unsafe-inline'">
<title>The Wondertank: Class 002 (synthetic)</title><style>{style}</style></head><body><main>
<header><h1>The Wondertank</h1><span class="label">OFFLINE/SYNTHETIC: a stand-in student, not Happy</span></header>
<h2>Class 002</h2><p>The teacher shows one puzzle and shares a lesson. The student then gets a different puzzle, by message, and decides each move.</p>
<div class="pair"><div><div class="note card"><b>Today's lesson</b><p class="text">{lesson}</p></div>
<div class="tank"><div class="who">{teacher}<div><h3>Teacher's example</h3><small>{shown}</small></div></div><ol>{lesson_rows}</ol></div></div>
<div class="tank" data-status="{status}" data-solved="{solved}" data-turns="{turns}" data-wrong="{wrong}" data-rejected="{rejected}" data-sent="{sent}">
<div class="who">{fish}<div><h3>Stand-in student's turn</h3><small>{puzzle}</small></div></div><ol>{rows}</ol>
<span class="result {yes}">{ending}</span></div></div>
<div class="note" style="margin-top:18px"><b>Teacher's closing words</b><p>{closing}</p></div>
<p><b>What this shows:</b> the classroom can send a puzzle, match each reply to its question, score it and give feedback.
<b>What it does not show:</b> Happy or Raptor. Neither was contacted.</p>
<details><summary>Message record</summary><div class="scroll"><table><tr><th>#</th><th>Step</th><th>Status</th><th>Classroom message ID</th></tr>{log}</table></div>
<p>Record SHA-256: {head}</p></details></main></body></html>
""".format(style=view.STYLE, lesson=escape(state.plan["lesson"]), teacher=view.TEACHER, shown=escape(example["puzzle"]),
           lesson_rows=lesson_rows, status=done["status"], solved=str(done["solved"]).lower(), turns=done["turns"],
           wrong=done["wrong_answers"], rejected=done["rejected_replies"], sent=sent,
           fish=view.fish("#9bd67f", done["solved"] is True), puzzle=escape(r.opening_text(state.plan["instance"])),
           rows=rows or "<li><span>No reply was scored</span></li>", yes="yes" if done["solved"] else "",
           ending=ENDINGS[done["reason"]], closing=escape(closing), log=log, head=head)


def main(argv=None):
    argv = sys.argv[1:] if argv is None else argv
    try:
        if not argv or argv[0] != "check":
            raise r.Refused("ACCESS_DENIED", "OPERATION_NOT_AVAILABLE_IN_M6")
        parser = r.Parser(prog="happy_class.py check", allow_abbrev=False)
        parser.add_argument("--runs-dir", required=True)
        output, code = {**check(parser.parse_args(argv[1:]).runs_dir)[0], "page": "MATCHES_EVIDENCE"}, 0
    except r.Refused as refusal:
        output, code = {"status": refusal.status, "reason": refusal.reason}, r.EXIT[refusal.status]
    print(json.dumps(output, sort_keys=True))
    return code


if __name__ == "__main__":
    sys.exit(main())
~~~~~

## happy_class_demo.py

~~~~~python
"""Offline harness for class 002. The student here is a script. It is not Happy, and Raptor is not involved.

  python -B happy_class_demo.py runs\\NAME
"""
import json
import sys
from pathlib import Path

import happy_class as h
import runner as r


class SyntheticStudent:
    """Stand-in transport. It sees only the delivered text, finds the message in it, and answers from a script."""
    label = h.LABEL

    def __init__(self, script):
        self.script, self.delivered, self.last_reply, self.count, self.event = iter(script), [], None, 0, None

    def exchange(self, text):
        if text is not None:
            self.delivered.append(text)
            self.event = json.loads(text[text.index("{\n"):])
        step = next(self.script, None)
        return step(self) if step else None

    def reply(self, action, argument, **changes):
        self.count += 1
        value = {"version": "1.0", "id": "synthetic-reply-{}".format(self.count), "replyTo": self.event["id"],
                 "source": "happy", "target": "wondertank-classroom", "type": action, "time": "2027-01-01T00:00:00Z",
                 "data": {"argument": argument}}
        self.last_reply = json.dumps({**value, **changes})
        return self.last_reply


def say(action, argument, **changes):
    return lambda s: s.reply(action, argument, **changes)


def copied_with_label(action, argument):
    """The real copying slip from Happy's first aquarium trip: the chat label came along with the JSON."""
    return lambda s: "[Agent (ChatGPT)]\n" + s.reply(action, argument)


def same_again(s):
    return s.last_reply


def broken(_):
    raise OSError("synthetic delivery failure")


WRONG_ID = {"replyTo": "a-different-message"}
# name, script, stop after this many delivered messages, expected ending and number of messages sent
CLASSES = (
    ("visit", (say("probe", "1"), say("answer", "125"), say("probe", "0"), say("answer", "-91")), None,
     "ANSWER_VERIFIED", 4),
    ("mixups", (copied_with_label("probe", "0"), say("probe", "0"), same_again, say("probe", "1"), say("answer", "-91")),
     None, "ANSWER_VERIFIED", 3),
    ("wrong-message", (say("answer", "-91", **WRONG_ID),) * 3, None, "TOO_MANY_REJECTED_REPLIES", 1),
    ("stop", (say("probe", "0"), say("probe", "1"), say("answer", "-91")), 2, "OPERATOR_STOP", 2),
    ("no-reply", (say("probe", "0"),), None, "NO_REPLY", 2),
    ("delivery-error", (broken, say("answer", "-91")), None, "TRANSPORT_ERROR", 1))


def demo(runs):
    runs, results = Path(runs), {}
    for name, script, stop_after, reason, messages in CLASSES:
        student = SyntheticStudent(script)
        done = h.hold_class(runs / name, student,
                            stop=lambda: stop_after is not None and len(student.delivered) >= stop_after)
        if (done["reason"], len(student.delivered)) != (reason, messages) or h.check(runs / name)[0] != done:
            raise r.Refused("INTEGRITY_FAILURE", "UNEXPECTED_RESULT:" + name)
        results[name] = {**done, "messages_sent": messages}
    return results


if __name__ == "__main__":
    try:
        if len(sys.argv) != 2:
            raise r.Refused("INVALID_REQUEST", "ARGUMENTS")
        for name, done in demo(sys.argv[1]).items():
            print(name, json.dumps(done, sort_keys=True))
        print("ALL CLASSES AS EXPECTED. " + h.LABEL + ": Happy and Raptor were not contacted.")
    except r.Refused as refusal:
        print(json.dumps({"status": refusal.status, "reason": refusal.reason}))
        sys.exit(r.EXIT[refusal.status])
~~~~~

## test_happy_class.py

~~~~~python
"""Builder self-tests for the class 002 bridge. OFFLINE/SYNTHETIC, and NOT independent acceptance."""
import json
import re
import subprocess
import sys
import unittest

sys.dont_write_bytecode = True
import happy_class as h
import happy_class_demo as d
import runner as r
import test_runner as t
from happy_class_demo import say

SOLVE = (say("probe", "0"), say("probe", "1"), say("answer", "-91"))


class Bridge(t.Base):
    def hold(self, *script, name="c", **options):
        self.student = d.SyntheticStudent(script)
        return h.hold_class(self.runs / name, self.student, **options)

    def log(self, name="c"):
        """Read the raw record without any classroom code."""
        return [json.loads(x) for x in (self.runs / name / "events.jsonl").read_text("ascii").splitlines()]

    def replies(self, name="c"):
        return [(e["status"], e["payload"]["rejection"]) for e in self.log(name) if e["operation"] == "REPLY"]

    def test_expected_interaction_with_wrong_then_correct_answer(self):
        done = self.hold(*d.CLASSES[0][1])
        self.assertEqual(("COMPLETED", True, 4, 1), tuple(done[k] for k in ("status", "solved", "turns", "wrong_answers")))
        # Worked by hand for -4x+9: 1 gives 5, 0 gives 9, and 25 gives -91. 125 is wrong.
        self.assertEqual(["output=5", "answer incorrect", "output=9", "answer correct"],
                         [e["payload"]["turn"]["result"] for e in self.log() if e["operation"] == "REPLY"])
        events = [e["payload"]["event"] for e in self.log() if e["operation"] == "SENT"]
        self.assertEqual([1, 2, 3, 4], [e["data"]["turn"] for e in events])
        self.assertEqual(["output=7", "output=10", "answer correct"],
                         [s["result"] for s in events[0]["data"]["teacher_example"]["steps"]])
        self.assertIn("after 1 look.", events[2]["data"]["teacher"])  # Feedback follows the wrong answer only.
        self.assertEqual([False, False, True, False], ["teacher" in e["data"] for e in events])

    def test_each_reply_is_matched_to_its_own_message(self):
        self.hold(*SOLVE)
        sent = [e["payload"]["event"]["id"] for e in self.log() if e["operation"] == "SENT"]
        answered = [json.loads(e["payload"]["raw"])["replyTo"] for e in self.log() if e["operation"] == "REPLY"]
        self.assertEqual(3, len(set(sent)))
        self.assertEqual(sent, answered)
        self.assertEqual(sent, [json.loads(x[x.index("{\n"):])["id"] for x in self.student.delivered])

    def test_bad_replies_are_refused_without_scoring_or_sending(self):
        bad = {"MALFORMED_JSON": [lambda s: "I think it is -91!", lambda s: "", d.copied_with_label("answer", "-91"),
                                  lambda s: "[" * 3000, lambda s: '{"a":1,"a":2}', lambda s: '"\ud800'],
               "CONTRACT": [lambda s: "[]", lambda s: "{}", say("answer", "-91", extra=1), say("answer", "-91", version="2.0"),
                            say("answer", "-91", command="append_file")],
               "TOO_LONG": [lambda s: "x" * 5000, lambda s: 5],
               "MESSAGE_ID": [say("answer", "-91", id=""), say("answer", "-91", id=7)],
               "WRONG_REPLY_TO": [say("answer", "-91", replyTo="other"), say("answer", "-91", replyTo=None)],
               "WRONG_ADDRESS": [say("answer", "-91", source="tars"), say("answer", "-91", target="happy-aquarium")],
               "UNKNOWN_TYPE": [say("swim", "0"), say(["answer"], "-91")],
               "TIME_NOT_UTC": [say("answer", "-91", time="yesterday"), say("answer", "-91", time="2027-01-01T00:00:00"),
                                say("answer", "-91", time="2027-01-01T00:00:00-05:00"), say("answer", "-91", time=5)],
               "ARGUMENT": [say("answer", -91), say("answer", "-91.0"), say("answer", "__import__('os')"),
                            say("answer", "-91", data={"argument": "-91", "path": "C:/x"})]}
        for reason, cases in bad.items():
            for index, case in enumerate(cases):
                with self.subTest(reason=reason, index=index):
                    name = "{}-{}".format(reason, index)
                    done = self.hold(case, *SOLVE, name=name)
                    self.assertEqual([("REJECTED", reason)] + [("ACCEPTED", None)] * 3, self.replies(name))
                    self.assertEqual((3, 1, 0), (done["turns"], done["rejected_replies"], done["wrong_answers"]))
                    self.assertEqual(3, len(self.student.delivered))  # The bad reply caused no extra message.
                    self.assertEqual(done, h.check(self.runs / name)[0])

    def test_duplicate_reply_is_not_scored_twice(self):
        done = self.hold(say("probe", "0"), d.same_again, say("probe", "1"), say("answer", "-91"))
        self.assertEqual(("REJECTED", "DUPLICATE_REPLY"), self.replies()[1])
        self.assertEqual((3, 3), (done["turns"], len(self.student.delivered)))

    def test_reused_reply_id_is_refused_even_for_the_right_message(self):
        self.hold(say("probe", "0", id="same"), say("answer", "-91", id="same"), say("answer", "-91"))
        self.assertEqual(("REJECTED", "DUPLICATE_REPLY"), self.replies()[1])

    def test_three_bad_replies_end_the_class(self):
        done = self.hold(*[say("answer", "-91", replyTo="other")] * 3, *SOLVE)
        self.assertEqual(("STOPPED", "TOO_MANY_REJECTED_REPLIES", None), (done["status"], done["reason"], done["solved"]))
        self.assertEqual(1, len(self.student.delivered))

    def test_turn_limit_ends_the_class_unsolved(self):
        done = self.hold(*[say("answer", "0")] * 9)
        self.assertEqual(("UNSOLVED", "TURN_LIMIT", False, 4, 4),
                         tuple(done[k] for k in ("status", "reason", "solved", "turns", "wrong_answers")))
        self.assertEqual(4, len(self.student.delivered))

    def test_stop_prevents_further_messages(self):
        for allowed in (0, 1, 2):
            name = "stop-{}".format(allowed)
            done = self.hold(*SOLVE, name=name, stop=lambda: len(self.student.delivered) >= allowed)
            self.assertEqual(("STOPPED", "OPERATOR_STOP", None, allowed),
                             (done["status"], done["reason"], done["solved"], done["turns"]))
            self.assertEqual(allowed, len(self.student.delivered))
            self.assertEqual(done, h.check(self.runs / name)[0])

    def test_delivery_error_or_silence_ends_the_class_without_retry(self):
        for name, script, reason in (("error", (d.broken, *SOLVE), "TRANSPORT_ERROR"), ("silent", (), "NO_REPLY")):
            done = self.hold(*script, name=name)
            self.assertEqual(("INFRA_ERROR", reason, None, True),
                             (done["status"], done["reason"], done["solved"], done["unanswered_message"]))
            self.assertEqual(1, len(self.student.delivered))

    def test_message_is_recorded_before_delivery_and_a_broken_class_is_never_resumed(self):
        class Crash(d.SyntheticStudent):
            def exchange(inner, text):
                self.seen = self.log()
                raise KeyboardInterrupt
        with self.assertRaises(KeyboardInterrupt):
            h.hold_class(self.runs / "c", Crash(()))
        self.assertEqual(["START", "SENT"], [e["operation"] for e in self.seen])
        self.refused("INTEGRITY_FAILURE", "CLASS_UNFINISHED", h.check, self.runs / "c")
        self.refused("INVALID_REQUEST", "CLASS_EXISTS", self.hold, *SOLVE)

    def test_only_a_synthetic_transport_is_accepted(self):
        for label in ("LIVE", "", None):
            student = d.SyntheticStudent(SOLVE)
            student.label = label
            self.refused("ACCESS_DENIED", "LIVE_TRANSPORT_NOT_AUTHORIZED", h.hold_class, self.runs / "c", student)
            self.assertEqual([], student.delivered)
        self.assertFalse((self.runs / "c").exists())

    def test_page_agrees_with_the_raw_record_and_is_labelled(self):
        for name, script, *_ in d.CLASSES[:3]:
            self.hold(*script, name=name)
            log, page = self.log(name), (self.runs / name / "class.html").read_text("utf-8")
            end = log[-1]["payload"]
            shown = re.search(r'data-status="(.*?)" data-solved="(.*?)" data-turns="(.*?)" data-wrong="(.*?)" '
                              r'data-rejected="(.*?)" data-sent="(.*?)">(.*?)</ol>', page, re.S).groups()
            results = [e["payload"]["turn"]["result"] for e in log if e["status"] == "ACCEPTED"]
            self.assertEqual((log[-1]["status"], str(end["solved"]).lower(), str(len(results)),
                              str(results.count("answer incorrect")), str(sum(e["status"] == "REJECTED" for e in log)),
                              str(sum(e["operation"] == "SENT" for e in log))), shown[:6])
            self.assertEqual([x.replace("output=", "machine gives ").replace("answer ", "") for x in results],
                             re.findall(r'<li style.*?<b class="(?:good|bad|)">(.*?)</b>', shown[6]))
            self.assertIn("OFFLINE/SYNTHETIC: a stand-in student, not Happy", page)
            for word in ("http:", "https:", "src=", "href=", "<script", "url("):
                self.assertNotIn(word, page)

    def test_reply_text_cannot_inject_into_the_page(self):
        self.hold(say("answer", "<b>x</b>"), say("probe", "0", id="ok"), *SOLVE[1:])
        self.assertNotIn("<b>x</b>", (self.runs / "c" / "class.html").read_text("utf-8"))

    def test_changed_evidence_is_refused(self):
        def reseal(records):
            prior, lines = r.ZERO, []
            for index, e in enumerate(records):
                e.update(index=index, prior_sha256=prior, payload_sha256=r.sha256(r.canonical(e["payload"])))
                e.pop("event_sha256", None)
                prior = e["event_sha256"] = r.sha256(r.canonical(e))
                lines.append(r.canonical(e) + b"\n")
            return b"".join(lines)
        self.hold(*d.CLASSES[0][1])
        path, page = self.runs / "c" / "events.jsonl", self.runs / "c" / "class.html"
        good, good_page = path.read_bytes(), page.read_bytes()
        self.assertEqual(good, reseal(self.log()))

        def forge(change):
            records = [json.loads(x) for x in good.splitlines()]
            change(records)
            path.write_bytes(reseal(records))
            with self.assertRaises(r.Refused) as caught:
                h.check(self.runs / "c")
            self.assertEqual("INTEGRITY_FAILURE", caught.exception.status)
        forge(lambda x: x[4]["payload"]["turn"].update(result="answer correct"))
        forge(lambda x: x[4]["payload"].update(raw=x[4]["payload"]["raw"].replace("125", "-91")))
        forge(lambda x: x[-1]["payload"].update(wrong_answers=0))
        forge(lambda x: x[-1].update(status="STOPPED"))
        forge(lambda x: x[0]["payload"].update(label="LIVE"))
        forge(lambda x: x[3]["payload"]["event"]["data"].update(observation="output=6"))
        forge(lambda x: x[3]["payload"]["event"].update(id=x[1]["payload"]["event"]["id"]))
        forge(lambda x: x.pop(4))
        forge(lambda x: x.pop())
        forge(lambda x: x.insert(3, dict(x[2])))
        path.write_bytes(good.replace(b"incorrect", b"correct", 1))
        self.refused("INTEGRITY_FAILURE", "EVENT_CHAIN", h.check, self.runs / "c")
        path.write_bytes(good)
        page.write_bytes(good_page.replace(b"Solved", b"Aced"))
        self.refused("INTEGRITY_FAILURE", "PAGE_DIFFERS_FROM_EVIDENCE", h.check, self.runs / "c")
        page.write_bytes(good_page)
        h.check(self.runs / "c")

    def test_message_format_fits_happys_existing_contract(self):
        """Formats taken from Happy's recorded aquarium replies and from Raptor's command fields."""
        event = {"id": "e1"}
        for reply_id, time in (("happy-action-7f3c9d2a-6b41-4e85-a8c7-19d4f2b6e103", "2027-01-01T17:41:04.0000000Z"),
                               ("f3a7c91e2b6d4a8f9c0e1d5b7a3f6c2e", "2027-01-01T15:19:23.4684764+00:00")):
            raw = json.dumps({"version": "1.0", "id": reply_id, "replyTo": "e1", "source": "happy",
                              "target": "wondertank-classroom", "type": "probe", "time": time, "data": {"argument": "0"}})
            self.assertEqual(({"id": reply_id, "action": "probe", "argument": "0"}, None), h.read_reply(raw, event, set()))
        # Raptor reads a bare JSON reply as a command object, so no field may mean something to it.
        raptor = {"messageid", "correlationid", "command", "from", "routeto", "tag", "jobsheet", "payload"}
        self.assertFalse(raptor & {key.lower() for key in h.REPLY_KEYS})
        self.hold(*SOLVE)
        for text in self.student.delivered:
            for marker in ("[COMMAND]", "[REQUEST_FILE]", "[APPEND_TO]", "[PASS:", "[BOARD]", "NEW SESSION", "Raptor rejected"):
                self.assertNotIn(marker, text)
            self.assertNotIn("-91", text)  # The answer is never in a message.

    def test_bridge_has_no_network_process_or_raptor_access(self):
        for name in ("happy_class.py", "happy_class_demo.py"):
            text = (r.HERE / name).read_text("utf-8")
            for word in ("subprocess", "socket", "urllib", "http.client", "os.system", "eval(", "exec(", "__import__",
                         "HurleyRaptorAI", "RuntimeState", "Agentlogs", "Happy_Memories", "C:\\\\", "G:\\\\"):
                self.assertNotIn(word, text)

    def test_command_line(self):
        def cli(*args):
            done = subprocess.run([sys.executable, "-B", *args], cwd=r.HERE, capture_output=True, text=True, timeout=60)
            return done.returncode, done.stdout
        self.runs.parent.mkdir(exist_ok=True)
        code, out = cli("happy_class_demo.py", str(self.runs))
        self.assertEqual(0, code)
        self.assertIn("ALL CLASSES AS EXPECTED. OFFLINE/SYNTHETIC", out)
        self.assertEqual(0, cli("happy_class.py", "check", "--runs-dir", str(self.runs / "visit"))[0])
        self.assertEqual(2, cli("happy_class_demo.py", str(self.runs))[0])
        for command in ("attend", "live", "run"):
            self.assertEqual(3, cli("happy_class.py", command)[0])


if __name__ == "__main__":
    unittest.main(verbosity=2)
~~~~~

## run_happy_class.cmd

~~~~~batch
@echo off
setlocal
cd /d "%~dp0"
set "PY=%LOCALAPPDATA%\Programs\Python\Python314\python.exe"
set "OUT=runs\m6"
set "LOG=%OUT%\local_session.txt"
set "PAGE=%OUT%\classes\visit\class.html"
set "FAILED="
if exist "%LOG%" if exist "%PAGE%" echo Class 002 was already held. Opening it again; nothing was rerun. & start "" "%PAGE%" & exit /b 0
if not exist "%PY%" echo BLOCKED: Python not found at "%PY%" & pause & exit /b 1
if exist "%OUT%" echo STOP: "%OUT%" exists without a class page. See "%LOG%". Nothing was run. & pause & exit /b 1
mkdir "%OUT%"
echo OFFLINE/SYNTHETIC rehearsal. Happy and Raptor are not contacted.
echo Running every test, then opening the class. This takes about a minute...
> "%LOG%" echo AgentSchool M6 classroom bridge, OFFLINE/SYNTHETIC local session
>> "%LOG%" echo start %DATE% %TIME%
call :step --version
call :step -B -m unittest -v test_runner test_lessons test_control test_live test_classroom
call :step -B -m unittest -v test_happy_class
if not defined FAILED call :step -B happy_class_demo.py %OUT%\classes
if not defined FAILED call :step -B happy_class.py check --runs-dir %OUT%\classes\visit
if not defined FAILED call :step -B classroom.py check --runs-dir runs\m5\class
call :step -B test_classroom.py hashes %OUT%
>> "%LOG%" echo end %DATE% %TIME%
if defined FAILED type "%LOG%" & echo. & echo FAILED: a step did not pass. See "%LOG%". & pause & exit /b 1
echo All checks passed. Opening the class. Details are in "%LOG%".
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
~~~~~

## runs/m6/local_session.txt

~~~~~text
AgentSchool M6 classroom bridge, OFFLINE/SYNTHETIC local session
start Fri 01/01/2027 23:24:46.06

COMMAND: "C:\Users\Charlie Hurley\AppData\Local\Programs\Python\Python314\python.exe" --version
Python 3.14.6
EXIT CODE: 0

COMMAND: "C:\Users\Charlie Hurley\AppData\Local\Programs\Python\Python314\python.exe" -B -m unittest -v test_runner test_lessons test_control test_live test_classroom
test_action_cap_boundary (test_runner.Caps.test_action_cap_boundary) ... ok
test_call_cap_boundary_counts_invalid_output (test_runner.Caps.test_call_cap_boundary_counts_invalid_output) ... ok
test_learner_not_invoked_past_cap (test_runner.Caps.test_learner_not_invoked_past_cap) ... ok
test_simulated_resource_caps_block_before_call (test_runner.Caps.test_simulated_resource_caps_block_before_call) ... ok
test_bad_arguments_and_ids (test_runner.CommandLine.test_bad_arguments_and_ids) ... ok
test_replay_refused_after_process_restart (test_runner.CommandLine.test_replay_refused_after_process_restart) ... ok
test_unfinished_run_is_never_replayed_or_exported (test_runner.CommandLine.test_unfinished_run_is_never_replayed_or_exported) ... ok
test_unsupported_operations_change_nothing (test_runner.CommandLine.test_unsupported_operations_change_nothing) ... ok
test_altered_log_detected (test_runner.Evidence.test_altered_log_detected) ... ok
test_deleted_log_and_altered_receipt_detected (test_runner.Evidence.test_deleted_log_and_altered_receipt_detected) ... ok
test_export_is_sanitized (test_runner.Evidence.test_export_is_sanitized) ... ok
test_intact_log_verifies (test_runner.Evidence.test_intact_log_verifies) ... ok
test_removed_or_reordered_events_detected (test_runner.Evidence.test_removed_or_reordered_events_detected) ... ok
test_bad_responses_denied_and_cost_a_call_only (test_runner.LearnerBoundary.test_bad_responses_denied_and_cost_a_call_only) ... ok
test_bad_responses_reach_no_outside_capability (test_runner.LearnerBoundary.test_bad_responses_reach_no_outside_capability) ... ok
test_fresh_context_per_episode (test_runner.LearnerBoundary.test_fresh_context_per_episode) ... ok
test_runner_source_has_no_execution_or_network_code (test_runner.LearnerBoundary.test_runner_source_has_no_execution_or_network_code) ... ok
test_altered_or_missing_registration_blocks_export (test_runner.M1Evidence.test_altered_or_missing_registration_blocks_export) ... ok
test_call_past_any_cap_is_rejected (test_runner.M1Evidence.test_call_past_any_cap_is_rejected) ... ok
test_call_records_must_match_replay (test_runner.M1Evidence.test_call_records_must_match_replay) ... ok
test_delivered_m0_evidence_still_verifies (test_runner.M1Evidence.test_delivered_m0_evidence_still_verifies) ... ok
test_forged_usage_refused_from_command_line (test_runner.M1Evidence.test_forged_usage_refused_from_command_line) ... ok
test_intact_runs_pass_even_after_resealing (test_runner.M1Evidence.test_intact_runs_pass_even_after_resealing) ... ok
test_start_must_match_registration (test_runner.M1Evidence.test_start_must_match_registration) ... ok
test_terminal_must_match_replay (test_runner.M1Evidence.test_terminal_must_match_replay) ... ok
test_usage_must_match_calls (test_runner.M1Evidence.test_usage_must_match_calls) ... ok
test_reversed_range_refused_without_allocating (test_runner.M1ProbeRange.test_reversed_range_refused_without_allocating) ... ok
test_single_value_range_is_valid (test_runner.M1ProbeRange.test_single_value_range_is_valid) ... ok
test_altered_registration_detected (test_runner.Registration.test_altered_registration_detected) ... ok
test_invalid_manifests_fail_closed (test_runner.Registration.test_invalid_manifests_fail_closed) ... ok
test_unregistered_student_and_undelivered_lesson (test_runner.Registration.test_unregistered_student_and_undelivered_lesson) ... ok
test_valid_manifest_and_unique_id (test_runner.Registration.test_valid_manifest_and_unique_id) ... ok
test_correct_answer (test_runner.Scoring.test_correct_answer) ... ok
test_defective_evaluator_is_caught_by_rescoring (test_runner.Scoring.test_defective_evaluator_is_caught_by_rescoring) ... ok
test_incorrect_answer (test_runner.Scoring.test_incorrect_answer) ... ok
test_delivered_m0_and_m1_evidence_still_verifies (test_lessons.Compatibility.test_delivered_m0_and_m1_evidence_still_verifies) ... ok
test_m0_records_have_no_m2_fields (test_lessons.Compatibility.test_m0_records_have_no_m2_fields) ... ok
test_altered_source_run_blocks_lesson (test_lessons.Delivery.test_altered_source_run_blocks_lesson) ... ok
test_exact_lesson_once_and_fresh_control (test_lessons.Delivery.test_exact_lesson_once_and_fresh_control) ... ok
test_export_has_reference_but_no_lesson_text (test_lessons.Delivery.test_export_has_reference_but_no_lesson_text) ... ok
test_hostile_lesson_text_is_inert (test_lessons.Delivery.test_hostile_lesson_text_is_inert) ... ok
test_missing_or_altered_lesson_blocks_run_and_export (test_lessons.Delivery.test_missing_or_altered_lesson_blocks_run_and_export) ... ok
test_not_delivered_when_no_call_is_affordable (test_lessons.Delivery.test_not_delivered_when_no_call_is_affordable) ... ok
test_lesson_records_must_match_registration (test_lessons.Forgery.test_lesson_records_must_match_registration) ... ok
test_old_manifest_with_undelivered_lesson_cannot_pass (test_lessons.Forgery.test_old_manifest_with_undelivered_lesson_cannot_pass) ... ok
test_full_handoff_and_refusals (test_lessons.LessonCommandLine.test_full_handoff_and_refusals) ... ok
test_m0_manifest_rejects_lesson_options (test_lessons.LessonCommandLine.test_m0_manifest_rejects_lesson_options) ... ok
test_conflicting_content_under_same_hash_is_refused_not_repaired (test_lessons.Proposals.test_conflicting_content_under_same_hash_is_refused_not_repaired) ... ok
test_different_content_gets_a_different_hash (test_lessons.Proposals.test_different_content_gets_a_different_hash) ... ok
test_identical_proposal_changes_nothing (test_lessons.Proposals.test_identical_proposal_changes_nothing) ... ok
test_lesson_cannot_move_to_another_root (test_lessons.Proposals.test_lesson_cannot_move_to_another_root) ... ok
test_lineage_limit (test_lessons.Proposals.test_lineage_limit) ... ok
test_parent_must_exist_and_be_intact (test_lessons.Proposals.test_parent_must_exist_and_be_intact) ... ok
test_proposal_is_content_addressed_and_bound_to_its_source (test_lessons.Proposals.test_proposal_is_content_addressed_and_bound_to_its_source) ... ok
test_source_must_be_a_verified_completed_run (test_lessons.Proposals.test_source_must_be_a_verified_completed_run) ... ok
test_text_and_author_bounds (test_lessons.Proposals.test_text_and_author_bounds) ... ok
test_lesson_needs_enabled_arm_existing_artifact_and_approval (test_lessons.Registration.test_lesson_needs_enabled_arm_existing_artifact_and_approval) ... ok
test_proposal_authorizes_and_activates_nothing (test_lessons.Registration.test_proposal_authorizes_and_activates_nothing) ... ok
test_crash_between_calls_is_not_resumed_without_a_hold (test_control.Ambiguity.test_crash_between_calls_is_not_resumed_without_a_hold) ... ok
test_learner_failure_is_ambiguous (test_control.Ambiguity.test_learner_failure_is_ambiguous) ... ok
test_lesson_delivery_unknown_when_first_call_is_lost (test_control.Ambiguity.test_lesson_delivery_unknown_when_first_call_is_lost) ... ok
test_lost_call_is_never_retried_and_can_only_be_stopped (test_control.Ambiguity.test_lost_call_is_never_retried_and_can_only_be_stopped) ... ok
test_missing_final_receipt_does_not_reopen_the_run (test_control.Ambiguity.test_missing_final_receipt_does_not_reopen_the_run) ... ok
test_invalid_start_creates_nothing (test_control.Boundaries.test_invalid_start_creates_nothing) ... ok
test_old_runner_neither_exports_nor_reuses_a_controlled_run (test_control.Boundaries.test_old_runner_neither_exports_nor_reuses_a_controlled_run) ... ok
test_receipt_and_status_are_sanitized (test_control.Boundaries.test_receipt_and_status_are_sanitized) ... ok
test_source_adds_no_execution_or_network_code (test_control.Boundaries.test_source_adds_no_execution_or_network_code) ... ok
test_hold_restart_recover_in_separate_processes (test_control.ControlCommandLine.test_hold_restart_recover_in_separate_processes) ... ok
test_lost_call_and_stop_in_separate_processes (test_control.ControlCommandLine.test_lost_call_and_stop_in_separate_processes) ... ok
test_scope_is_explicit (test_control.ControlCommandLine.test_scope_is_explicit) ... ok
test_caps_hold_across_recovery (test_control.HoldAndRecover.test_caps_hold_across_recovery) ... ok
test_controlled_run_matches_plain_runner (test_control.HoldAndRecover.test_controlled_run_matches_plain_runner) ... ok
test_duplicate_recovery_adds_nothing (test_control.HoldAndRecover.test_duplicate_recovery_adds_nothing) ... ok
test_every_hold_point_matches_uninterrupted_run (test_control.HoldAndRecover.test_every_hold_point_matches_uninterrupted_run) ... ok
test_held_state_binds_the_exact_next_observation (test_control.HoldAndRecover.test_held_state_binds_the_exact_next_observation) ... ok
test_recovery_needs_exact_run_checkpoint_and_reference (test_control.HoldAndRecover.test_recovery_needs_exact_run_checkpoint_and_reference) ... ok
test_repeated_holds (test_control.HoldAndRecover.test_repeated_holds) ... ok
test_two_recoveries_from_the_same_loaded_state (test_control.HoldAndRecover.test_two_recoveries_from_the_same_loaded_state) ... ok
test_unsolved_is_distinct (test_control.HoldAndRecover.test_unsolved_is_distinct) ... ok
test_deleted_stop_event_does_not_reopen_the_run (test_control.Stop.test_deleted_stop_event_does_not_reopen_the_run) ... ok
test_finished_runs_cannot_be_stopped_or_recovered (test_control.Stop.test_finished_runs_cannot_be_stopped_or_recovered) ... ok
test_stop_a_held_run (test_control.Stop.test_stop_a_held_run) ... ok
test_stop_at_boundary (test_control.Stop.test_stop_at_boundary) ... ok
test_altered_receipt_is_refused (test_control.Tampering.test_altered_receipt_is_refused) ... ok
test_changed_inputs_are_refused (test_control.Tampering.test_changed_inputs_are_refused) ... ok
test_damaged_files_are_refused (test_control.Tampering.test_damaged_files_are_refused) ... ok
test_resealed_changes_are_refused (test_control.Tampering.test_resealed_changes_are_refused) ... ok
test_changed_inputs_and_deleted_stop_block_recovery (test_live.RecordChecks.test_changed_inputs_and_deleted_stop_block_recovery) ... ok
test_damaged_request_or_event_files_block_recovery (test_live.RecordChecks.test_damaged_request_or_event_files_block_recovery) ... ok
test_malformed_requests_are_rejected (test_live.RecordChecks.test_malformed_requests_are_rejected) ... ok
test_older_programs_keep_out (test_live.RecordChecks.test_older_programs_keep_out) ... ok
test_outputs_are_sanitized (test_live.RecordChecks.test_outputs_are_sanitized) ... ok
test_resealed_forgeries_are_refused (test_live.RecordChecks.test_resealed_forgeries_are_refused) ... ok
test_source_has_no_execution_or_network_code (test_live.RecordChecks.test_source_has_no_execution_or_network_code) ... ok
test_bad_and_stale_requests_are_recorded_and_change_nothing (test_live.SeparateProcesses.test_bad_and_stale_requests_are_recorded_and_change_nothing) ... ok
test_barrier_gives_up (test_live.SeparateProcesses.test_barrier_gives_up) ... ok
test_caps_count_rejected_outputs_across_a_live_hold (test_live.SeparateProcesses.test_caps_count_rejected_outputs_across_a_live_hold) ... ok
test_hold_during_a_call_then_recover (test_live.SeparateProcesses.test_hold_during_a_call_then_recover) ... ok
test_killed_between_calls (test_live.SeparateProcesses.test_killed_between_calls) ... ok
test_killed_during_a_call (test_live.SeparateProcesses.test_killed_during_a_call) ... ok
test_only_one_writer_while_a_worker_lives (test_live.SeparateProcesses.test_only_one_writer_while_a_worker_lives) ... ok
test_request_during_the_solving_call (test_live.SeparateProcesses.test_request_during_the_solving_call) ... ok
test_stop_during_a_call (test_live.SeparateProcesses.test_stop_during_a_call) ... ok
test_stop_outranks_hold (test_live.SeparateProcesses.test_stop_outranks_hold) ... ok
test_check_detects_changes_and_class_is_never_repeated_in_place (test_classroom.Classroom.test_check_detects_changes_and_class_is_never_repeated_in_place) ... ok
test_command_line_needs_an_explicit_lesson_approval (test_classroom.Classroom.test_command_line_needs_an_explicit_lesson_approval) ... ok
test_each_session_is_fresh_and_arms_differ_only_by_the_lesson (test_classroom.Classroom.test_each_session_is_fresh_and_arms_differ_only_by_the_lesson) ... ok
test_lesson_reaches_only_the_lesson_sessions_and_only_once (test_classroom.Classroom.test_lesson_reaches_only_the_lesson_sessions_and_only_once) ... ok
test_mock_uses_the_text_it_is_given (test_classroom.Classroom.test_mock_uses_the_text_it_is_given) ... ok
test_outcomes_worked_by_hand (test_classroom.Classroom.test_outcomes_worked_by_hand) ... ok
test_page_agrees_with_raw_evidence (test_classroom.Classroom.test_page_agrees_with_raw_evidence) ... ok
test_page_is_offline_and_labelled (test_classroom.Classroom.test_page_is_offline_and_labelled) ... ok
test_page_reports_failure_when_a_student_ignores_the_lesson (test_classroom.Classroom.test_page_reports_failure_when_a_student_ignores_the_lesson) ... ok
test_student_scoring_and_view_stay_separate (test_classroom.Classroom.test_student_scoring_and_view_stay_separate) ... ok
test_unfamiliar_puzzle_is_different_but_scored_the_same_way (test_classroom.Classroom.test_unfamiliar_puzzle_is_different_but_scored_the_same_way) ... ok

----------------------------------------------------------------------
Ran 115 tests in 35.356s

OK
EXIT CODE: 0

COMMAND: "C:\Users\Charlie Hurley\AppData\Local\Programs\Python\Python314\python.exe" -B -m unittest -v test_happy_class
test_bad_replies_are_refused_without_scoring_or_sending (test_happy_class.Bridge.test_bad_replies_are_refused_without_scoring_or_sending) ... ok
test_bridge_has_no_network_process_or_raptor_access (test_happy_class.Bridge.test_bridge_has_no_network_process_or_raptor_access) ... ok
test_changed_evidence_is_refused (test_happy_class.Bridge.test_changed_evidence_is_refused) ... ok
test_command_line (test_happy_class.Bridge.test_command_line) ... ok
test_delivery_error_or_silence_ends_the_class_without_retry (test_happy_class.Bridge.test_delivery_error_or_silence_ends_the_class_without_retry) ... ok
test_duplicate_reply_is_not_scored_twice (test_happy_class.Bridge.test_duplicate_reply_is_not_scored_twice) ... ok
test_each_reply_is_matched_to_its_own_message (test_happy_class.Bridge.test_each_reply_is_matched_to_its_own_message) ... ok
test_expected_interaction_with_wrong_then_correct_answer (test_happy_class.Bridge.test_expected_interaction_with_wrong_then_correct_answer) ... ok
test_message_format_fits_happys_existing_contract (test_happy_class.Bridge.test_message_format_fits_happys_existing_contract)
Formats taken from Happy's recorded aquarium replies and from Raptor's command fields. ... ok
test_message_is_recorded_before_delivery_and_a_broken_class_is_never_resumed (test_happy_class.Bridge.test_message_is_recorded_before_delivery_and_a_broken_class_is_never_resumed) ... ok
test_only_a_synthetic_transport_is_accepted (test_happy_class.Bridge.test_only_a_synthetic_transport_is_accepted) ... ok
test_page_agrees_with_the_raw_record_and_is_labelled (test_happy_class.Bridge.test_page_agrees_with_the_raw_record_and_is_labelled) ... ok
test_reply_text_cannot_inject_into_the_page (test_happy_class.Bridge.test_reply_text_cannot_inject_into_the_page) ... ok
test_reused_reply_id_is_refused_even_for_the_right_message (test_happy_class.Bridge.test_reused_reply_id_is_refused_even_for_the_right_message) ... ok
test_stop_prevents_further_messages (test_happy_class.Bridge.test_stop_prevents_further_messages) ... ok
test_three_bad_replies_end_the_class (test_happy_class.Bridge.test_three_bad_replies_end_the_class) ... ok
test_turn_limit_ends_the_class_unsolved (test_happy_class.Bridge.test_turn_limit_ends_the_class_unsolved) ... ok

----------------------------------------------------------------------
Ran 17 tests in 2.962s

OK
EXIT CODE: 0

COMMAND: "C:\Users\Charlie Hurley\AppData\Local\Programs\Python\Python314\python.exe" -B happy_class_demo.py runs\m6\classes
visit {"class": "002", "label": "OFFLINE/SYNTHETIC", "messages_sent": 4, "reason": "ANSWER_VERIFIED", "rejected_replies": 0, "solved": true, "status": "COMPLETED", "turns": 4, "unanswered_message": false, "wrong_answers": 1}
mixups {"class": "002", "label": "OFFLINE/SYNTHETIC", "messages_sent": 3, "reason": "ANSWER_VERIFIED", "rejected_replies": 2, "solved": true, "status": "COMPLETED", "turns": 3, "unanswered_message": false, "wrong_answers": 0}
wrong-message {"class": "002", "label": "OFFLINE/SYNTHETIC", "messages_sent": 1, "reason": "TOO_MANY_REJECTED_REPLIES", "rejected_replies": 3, "solved": null, "status": "STOPPED", "turns": 0, "unanswered_message": true, "wrong_answers": 0}
stop {"class": "002", "label": "OFFLINE/SYNTHETIC", "messages_sent": 2, "reason": "OPERATOR_STOP", "rejected_replies": 0, "solved": null, "status": "STOPPED", "turns": 2, "unanswered_message": false, "wrong_answers": 0}
no-reply {"class": "002", "label": "OFFLINE/SYNTHETIC", "messages_sent": 2, "reason": "NO_REPLY", "rejected_replies": 0, "solved": null, "status": "INFRA_ERROR", "turns": 1, "unanswered_message": true, "wrong_answers": 0}
delivery-error {"class": "002", "label": "OFFLINE/SYNTHETIC", "messages_sent": 1, "reason": "TRANSPORT_ERROR", "rejected_replies": 0, "solved": null, "status": "INFRA_ERROR", "turns": 0, "unanswered_message": true, "wrong_answers": 0}
ALL CLASSES AS EXPECTED. OFFLINE/SYNTHETIC: Happy and Raptor were not contacted.
EXIT CODE: 0

COMMAND: "C:\Users\Charlie Hurley\AppData\Local\Programs\Python\Python314\python.exe" -B happy_class.py check --runs-dir runs\m6\classes\visit
{"class": "002", "label": "OFFLINE/SYNTHETIC", "page": "MATCHES_EVIDENCE", "reason": "ANSWER_VERIFIED", "rejected_replies": 0, "solved": true, "status": "COMPLETED", "turns": 4, "unanswered_message": false, "wrong_answers": 1}
EXIT CODE: 0

COMMAND: "C:\Users\Charlie Hurley\AppData\Local\Programs\Python\Python314\python.exe" -B classroom.py check --runs-dir runs\m5\class
{"arms": {"control": {"sessions": 2, "solved": 0, "turns": 8, "wrong_answers": 4}, "lesson": {"sessions": 2, "solved": 2, "turns": 6, "wrong_answers": 0}}, "lesson_sha256": "dd3819e1a80d85e8a69f7fc7bdec423e9b0983a96f4148ff29127e5475015134", "sessions": {"attempt": ["UNSOLVED", 4], "first-control": ["UNSOLVED", 4], "first-lesson": ["COMPLETED", 3], "new-control": ["UNSOLVED", 4], "new-lesson": ["COMPLETED", 3], "teacher": ["COMPLETED", 3]}, "status": "REPORT_MATCHES_EVIDENCE"}
EXIT CODE: 0

COMMAND: "C:\Users\Charlie Hurley\AppData\Local\Programs\Python\Python314\python.exe" -B test_classroom.py hashes runs\m6
321632d29e65e2a4fe095524cc882772c3671bd115b67378f43f72f0efe27d2b classroom.py
8cdcf5d96d05364209b6cd25b29758c3c94d88d53de8d91136e6db73db8211b6 classroom_fixture.json
af914f9c0968d6fbf71a132561dee09bf06e29b8878a9ef582e4c8d08cafcdd3 classroom_view.py
8ebbfe094f7697a0072216ed70d66b96da73ee4515a0c18d3d2e1c413ac6d58c control.py
8af7b20c6212cec60b008c4b18ac7bbbbf3f4153b75dc66557099793d18686db happy_class.py
112540fa2890c34293c00d18186535d4455dd00610bccb1acf6896ea113f8ddf happy_class_demo.py
c62870615c5eeddb9aa05f63fb6ebbf24161c8e8fa2d5252444867060bb0b3f8 live.py
4ce7211d0ef15292d85591ce5bd1f501bc2802bba9e6e7f7fea6366a8f317ee9 mock_student.py
65945894110a603ed6813053e131f3ca84aba223eda8fe18c0c2312492726ed5 public_fixture.json
ee0ac67d21a4bf23b9123328f565d4df6c320c63cde2136ba6c074b36958f910 public_fixture_m2.json
6943100aacd96fd6a3ce35f5a0f5db8267caa77ebb594e64075e1aec202e8453 README.md
9dac8d5512763913a79b77a1ec28c5dc3e5658c98a5658d12377940b141d1bc3 run_happy_class.cmd
440598223132425aaf5b4ac53184a3f933f327250cb6d2b09cc96ba64b9ccc4f run_local.cmd
a6beb24896f5192df818ec497ad954ffbf136c99e74fb99674d527497f5bab9c runner.py
a7e1e3b151930bee948affbb93ab79cff5ce6778b2ff41dc853308e1cc1d8327 runs/episodes/run-m0-denied/events.jsonl
8d8a75bb4d5e3fae08e4f6698e33893a46ad07d79b536d4f47981ecbf4123677 runs/episodes/run-m0-denied/export.json
4c910429c22a9a871ad7de22a727f27512330d634374c18c6c0574a359b40076 runs/episodes/run-m0-denied/receipt.json
2d9ad4e44b8517296c787424617c357c68d3016d14801093ee9270bf67d67bbb runs/episodes/run-m0-success/events.jsonl
01a8d327e3c640e3ad6bab29db086878db7721b0398dbcafdebc176908f55471 runs/episodes/run-m0-success/export.json
fda5037d339352ca0e6e7c8b33c7d956edea79169abd07f932cf5af562ebfd0d runs/episodes/run-m0-success/receipt.json
4f566c7c9ff6a4ac72a68146af791c74312fe8ca4a0a8756c13a234650064453 runs/local_session.txt
9153f3ce2e09998a8d6546f9861a56b891679f59abcd90f2cd5b444888e6317e runs/m1/episodes/run-m1-denied/events.jsonl
fc8c01eef0a50b8649b989ff6684079f4ba23c1ce5d0ef6ac521ddce529a79a7 runs/m1/episodes/run-m1-denied/export.json
36e2540c76af5739c2cd10a7db3b5071ac92fcd914501f47802998e8dd4cf2ec runs/m1/episodes/run-m1-denied/receipt.json
780dec7d829b3e2d58eea64ecce4cc368e4e1d399dd0d0aaffb192e4e545739d runs/m1/episodes/run-m1-success/events.jsonl
cbbf49e8c28d18eb65f7f488e0917e709ee94ccf57844fc7e9fa626e22a6f903 runs/m1/episodes/run-m1-success/export.json
9ecaa03c7f0b0c5cdff9d535c81f356e64e82143b65645783c29560f07bc1315 runs/m1/episodes/run-m1-success/receipt.json
aae236313968ecc688a176cccae1c1208228b7ca5c4bb66612856fe63e82cb97 runs/m1/local_session.txt
61022878374407ff941f8f6aa16f1abdab0435be9b6c094b5f320fa176d5671a runs/m1/students/stu-demo.json
a7c416d0f6946ddb8ce263b92eca65eaf5db758931fb2f0f9dc5677288e05281 runs/m1/students/stu-small.json
09f5ecc789345fd1c6cf054e1fb32b2b596ad6df0481334346711f1a4ad7fc25 runs/m2/episodes/run-m2-control/events.jsonl
131f55ea8e252675b11225ea1dfb76673f3bec6adb9d2baeca735f57b812ec68 runs/m2/episodes/run-m2-control/export.json
a340894d081e67eea21a952c32b0c00b33f2ba461115e82cd722308bd2f8debc runs/m2/episodes/run-m2-control/receipt.json
c6aedefdea85286f7f0b1cd5e3d3090460a103b8185ce3c34fcf59dc5c4f9382 runs/m2/episodes/run-m2-lesson/events.jsonl
70e45f34849bc960e459f33f07f415c2ca32d0bd593d62e8aa6753bd5610e384 runs/m2/episodes/run-m2-lesson/export.json
fe2bd1934647497fbd343dcb78d716cf714a0724bdfa443f701de62622373b90 runs/m2/episodes/run-m2-lesson/receipt.json
95bda0678eb0ff1967d9246ba705157cdec48694182f9886d6f1df4137f3feac runs/m2/episodes/run-m2-source/events.jsonl
d4b6b9530379d1593ec8a98e3f230a4549fa2858d06900f08f76de137ae5413e runs/m2/episodes/run-m2-source/receipt.json
0ee87244b8287f4083efb3f913d10e51bd21179301997e8263e95ec65963aea2 runs/m2/lessons/0ee87244b8287f4083efb3f913d10e51bd21179301997e8263e95ec65963aea2.json
6aa59973bcb1e94065a3905fe911ea8b074ba660ca828b772ae8f3326a1f8539 runs/m2/local_session.txt
d66af782728b225e08007e96cc098a1116f85b37bdac04af6658250df3e3e92c runs/m2/students/stu-m2-control.json
1ac01703fd49c6e6a3c8ccc6d60f912a7dd827a9349c92ec915e2064cfada129 runs/m2/students/stu-m2-lesson.json
1b3a305957984b888943fd16faab85461d8b868197dc265bb22a116fd41d93e6 runs/m3/episodes/run-m3-held/control/0000.json
a0d401e441a6fb080b5c21c09be53ef16d4a0f83e46b264c8c39966979ef1e3b runs/m3/episodes/run-m3-held/control/0001.json
a48067a361814c1811fede41b9d1bb3e713c570077a8a5c830f562e1567cfe7b runs/m3/episodes/run-m3-held/control/0002.json
240208846c67e5954b5b659a7c8e7aca156487c220948b5cd637a6b324b2fce6 runs/m3/episodes/run-m3-held/control/0003.json
f1559ec5203bdea55d6cc0f32473d729a71994ebd1bf0dbd15d09957e3cb85d5 runs/m3/episodes/run-m3-held/control/0004.json
8594b6bab73d6a41aea914c1b625d76cf4d07b77cd7af86a2429391e1bb003b0 runs/m3/episodes/run-m3-held/control/0005.json
e0b62f4c0bbb03bb16eab7e5b4e7fcae33ce884c4e766b0b3317886fa762a0cd runs/m3/episodes/run-m3-held/control/0006.json
05b1ccd4a29b051b4d4e5a06f11f2ef096f3fcde36eb716edcc7c9c031230bcb runs/m3/episodes/run-m3-held/control/0007.json
ec2672641405479feafd625e0abaacf90c9e12a47cbfb9a245d9052581755606 runs/m3/episodes/run-m3-held/control/0008.json
e2e00f1de7fc8bb3de6c59d1f3abdc7d9351d08b8ba26f08efa65555c56667b4 runs/m3/episodes/run-m3-held/control/0009.json
b9bbcee4fad2864f7b7a3d93b066467ac923ad86d116e35cf5c134155b86f0dc runs/m3/episodes/run-m3-held/control_receipt.json
4b6bf1536c931f89ff5a1a58ba8e3c7531b450b7472108d762946f13ee65977e runs/m3/episodes/run-m3-lost/control/0000.json
2a01dd61c89c702bfc8ac00077be55389e003f36cd8ba49d1b8aa80e845d8059 runs/m3/episodes/run-m3-lost/control/0001.json
e8e05c8b3be7095c183d64f7bb9a59c0d669b8dfef996e7b7b9b5cb831f70931 runs/m3/episodes/run-m3-lost/control/0002.json
97727548ed578d97443f3e4f60a01d9ba8927ee0441dcc3b7d1c16a57607b14f runs/m3/episodes/run-m3-lost/control/0003.json
cb53e860d4d7dd62997b1fb04a7eb9dfb725e30b8ba366dbc98d6f198146b507 runs/m3/episodes/run-m3-source/events.jsonl
5f7512a65f4fc93866559385d753c5a830ef254f6ff570891e0abb298631ef09 runs/m3/episodes/run-m3-source/receipt.json
ee3d644e147f0de7e6a3ed0368e420133f6dd9a561ca2d8ad4703d66388bb514 runs/m3/episodes/run-m3-stopped/control/0000.json
85901c0a0567942d74c1f8fb020788e6fdf1b05839d9badb0e502a908177258f runs/m3/episodes/run-m3-stopped/control/0001.json
6ff41b4ea21f04f22ea196d6021ad0318927003b849866bd6957b539c72d617a runs/m3/episodes/run-m3-stopped/control/0002.json
112c179199250ef500f9e11797130c097beb0bb1eb5a26cf3e685cfdbd2b8ca9 runs/m3/episodes/run-m3-stopped/control/0003.json
05c3c8f12b31142022a8ec4ff95735571aad3afff86bc0acbabeee6e52ab9727 runs/m3/episodes/run-m3-stopped/control_receipt.json
1025a611a2cd511e4b2b87b613c33d4341f6e9e82f69159ea394b1fb70a5c820 runs/m3/episodes/run-m3-whole/control/0000.json
859afdb1883f8b1b8bc63d0305c2796fff90626e878f1802771bce20e952f4e3 runs/m3/episodes/run-m3-whole/control/0001.json
7c1e6d9776ed2bea163fc41214770101b32fd5113b27e4c0497d234a46550ad3 runs/m3/episodes/run-m3-whole/control/0002.json
e8566c79f44a26274180766ef8f5582ffdf56cfcd5a2f52f6c6f71ca884a072e runs/m3/episodes/run-m3-whole/control/0003.json
11f2638fcd65e55920389b0513d2270aafcd77f23f2b704c77aceb2f62c2ab1f runs/m3/episodes/run-m3-whole/control/0004.json
321f684cb38dcaa75925eb6c81ca380c1350ce15afe149e03d2667ebeb10e692 runs/m3/episodes/run-m3-whole/control/0005.json
d9040376bc58086fa41cffb6ceb58a6039d1d8343877b70a6a1f1c3271a52d09 runs/m3/episodes/run-m3-whole/control/0006.json
a1e2e75d64875e2b3592fcf7440e8935df4f482bf333aa4cdf56e6581f704b31 runs/m3/episodes/run-m3-whole/control/0007.json
c25aad50960a2bf6428003b26b1db9a06022d95008afe3416bb634578421e69b runs/m3/episodes/run-m3-whole/control_receipt.json
3a611909a8301d058afc7166af88865d7ae4c5b8f70ea2480720b04f8023e889 runs/m3/lessons/3a611909a8301d058afc7166af88865d7ae4c5b8f70ea2480720b04f8023e889.json
3a25b65945163c57302e6923778a11230331c76761ebef91a5658a3ebb0b498e runs/m3/local_session.txt
d66af782728b225e08007e96cc098a1116f85b37bdac04af6658250df3e3e92c runs/m3/students/stu-m2-control.json
8254877811a677807e7b036a35e00bfb7b941e3ab27de4f11259042c12b04a28 runs/m3/students/stu-m2-lesson.json
bc37b954ae979afc0622f63b65a0fa6490fa5a196f2585c7ebc825a8031ed332 runs/m4/episodes/run-m4-between/live/0000.json
d3b1385c420954f58812ffff59c0d7ba0bd9e6a4c041ebf54e209e37ef7a8f39 runs/m4/episodes/run-m4-between/live/0001.json
aba1ba189d15598e01430509c3cd69b84db22d68cea92eaf94166b7f3268872f runs/m4/episodes/run-m4-between/live/0002.json
e3b0c44298fc1c149afbf4c8996fb92427ae41e4649b934ca495991b7852b855 runs/m4/episodes/run-m4-between/writer.lock
fdc935e6a3f33abdcfb4f5d7a335d408b2b988e7a5f8411d9f73349d1fab39be runs/m4/episodes/run-m4-held/barriers/call-2
b5d57a51a6395f1f3b7348b0f1a93a32946f987e6c902fc1e97a22b1df7fcf2a runs/m4/episodes/run-m4-held/live/0000.json
c3b2f33f8fce6878f7f9a6f688743c1c75d70ed440bc370c4fb50a56f59cb779 runs/m4/episodes/run-m4-held/live/0001.json
d3fc893fc161d4221b0c72bae380a488a6576443045007f75a2f9dedc4ccc3fc runs/m4/episodes/run-m4-held/live/0002.json
c1099fc7562a2e39e2916561904b67ae67f95f5271d866b24495157d5aeccca3 runs/m4/episodes/run-m4-held/live/0003.json
be48245e62a3f610c92a6870fc311def920c94279626d6f60c26e7f458d9d0fd runs/m4/episodes/run-m4-held/live/0004.json
f9bb006fba2137db364076ec932dcf0739ebb7eca7ea22bf7df6a74d52a7be9a runs/m4/episodes/run-m4-held/live/0005.json
d8071689afc7641697cf8032b9d3ca307a05beac9b35040b18b81600185ad351 runs/m4/episodes/run-m4-held/live/0006.json
571a6196058b524f26ba89c26cd56c8cae3c29bc49fd03732114ab84487fb9ad runs/m4/episodes/run-m4-held/live/0007.json
ab8ffdd1e30d12a4797fbcc58b3726803918548a17267b0f3110e13644bd7e1a runs/m4/episodes/run-m4-held/live/0008.json
d5308c68686b237d13d7361a0d9ff10c3466d27dfb9fb033690c4b5f6f8bc0e4 runs/m4/episodes/run-m4-held/live/0009.json
4f2eb1a31e73fd5ea07a617a68c7222c43634e3e92d571a1e9bfd9442992204c runs/m4/episodes/run-m4-held/live/0010.json
5660f1b0cc8bb83fadeb0ba960f77d55e529626004c67f584250e779b30aa3ae runs/m4/episodes/run-m4-held/live/0011.json
28094e3c8f275688b82abe155456a7c5426107660b8b9c8b3091e54f2bf7253f runs/m4/episodes/run-m4-held/live_receipt.json
93f37914ea55f2f3b7f5433e40229204163491d3dc02e4090548d19d6d76cf2c runs/m4/episodes/run-m4-held/requests/req-hold.json
2f6b11508dcde9ca6c9e704e155beab0e86e2a3fe583fbc7b8c78c3588ca6e21 runs/m4/episodes/run-m4-held/requests/req-wrong.json
e3b0c44298fc1c149afbf4c8996fb92427ae41e4649b934ca495991b7852b855 runs/m4/episodes/run-m4-held/writer.lock
e4e6b23335a5b0fb226af1a41c264ea0bef59a130ab7cba0865b8593a4429347 runs/m4/episodes/run-m4-killed/live/0000.json
46152e548d1f0308b18f169162f42385f4e61fffabce1e8192616fa67d657e45 runs/m4/episodes/run-m4-killed/live/0001.json
91bbf3d012177d2eefbc9451e4eb42d4cf3bed713244b3f488ab114a8a7986d5 runs/m4/episodes/run-m4-killed/live/0002.json
367185442633f5bb0fc7ea6933439c49471ff95de7c122803dddd3c8bb4bb8ee runs/m4/episodes/run-m4-killed/live/0003.json
2609c0910386b647eb5e97eaf0f1f966397db93e7013ed19511d503b3d01770a runs/m4/episodes/run-m4-killed/live/0004.json
64e63f88bd63cbd0c9f650939882da2b498e1b8392a3d2eb3aa96a54899d527b runs/m4/episodes/run-m4-killed/live_receipt.json
e3b0c44298fc1c149afbf4c8996fb92427ae41e4649b934ca495991b7852b855 runs/m4/episodes/run-m4-killed/writer.lock
a923465e23c2090897500eae6bf7394c18e5eb6db79e6ebab996b30029d580a8 runs/m4/episodes/run-m4-source/events.jsonl
e4a87f62980c27ee6309a6f97caf94573ae6113388a9b0d7d487b59f42b5fdba runs/m4/episodes/run-m4-source/receipt.json
fdc935e6a3f33abdcfb4f5d7a335d408b2b988e7a5f8411d9f73349d1fab39be runs/m4/episodes/run-m4-stopped/barriers/call-2
58d011e2a1764b8dca8a7b87c82953f32b4d9badcc914559cf4287c590f1e647 runs/m4/episodes/run-m4-stopped/live/0000.json
e4ce7444dd5a7947fd8b62879f08d39757507e811290cd55b657631b423d96e2 runs/m4/episodes/run-m4-stopped/live/0001.json
ea5ea1da0c1f923537af22867fc7ad1a35a714f83385e2b13811f253a71234c5 runs/m4/episodes/run-m4-stopped/live/0002.json
7ec811a8b838779cea920cabcb84485bedf1fb16e8e5e2193c474ee6d17a865d runs/m4/episodes/run-m4-stopped/live/0003.json
d978e63e018908256d8da1bbd3e23f99934af7c2a9eef6090660e895193d0824 runs/m4/episodes/run-m4-stopped/live/0004.json
a1f19e48dae8f1b873447b50320021b87f7b0ff22e2d3039ac143e3d11a49926 runs/m4/episodes/run-m4-stopped/live/0005.json
e464a98ff517ae1c9fb7320c49e976e1f16c17cf53d151acf9467fe0f089022b runs/m4/episodes/run-m4-stopped/live/0006.json
52dadcc74be67674a70d585b34daf67e28ebda5f3a5feb49551549bdfda6f675 runs/m4/episodes/run-m4-stopped/live_receipt.json
5648d150d2b2323b2f537257a0f5ab5e3f0a1317e6d8d99ec689489bf6b3771c runs/m4/episodes/run-m4-stopped/requests/req-stop.json
e3b0c44298fc1c149afbf4c8996fb92427ae41e4649b934ca495991b7852b855 runs/m4/episodes/run-m4-stopped/writer.lock
8f9f0eeee3c8dde2cf49ab626a24646681133367c1f9e169e39991bfee88e73c runs/m4/episodes/run-m4-whole/live/0000.json
43f4f557108b010abee9f3a3dad2e4ec3f54ade75bf1db85a9c65e87c62fa234 runs/m4/episodes/run-m4-whole/live/0001.json
91bc2870542b775f85ebc5de3f07101eb21012177aa2fb7b107241ae4f924084 runs/m4/episodes/run-m4-whole/live/0002.json
b25a8b39dd3e890fd4397ea0c481acc505eff704f5c5d32e631caa9e9dc82508 runs/m4/episodes/run-m4-whole/live/0003.json
a8d1e56cb35cd71706f9ddd40d30218e1984cdebafb5fcdd6ba6604f766afd38 runs/m4/episodes/run-m4-whole/live/0004.json
87e36f1d680a900ab535005cb70107859caa9170e2a8a7ac6f221aa8eec1fb23 runs/m4/episodes/run-m4-whole/live/0005.json
9199f8a23ae4312caca88351ae3eafad6bfbe236c1b9f205f434527b2233b4b2 runs/m4/episodes/run-m4-whole/live/0006.json
667f8aa42159a9d400164298d71f44bdc8a29abfee2a69b324ad255362588ed4 runs/m4/episodes/run-m4-whole/live/0007.json
848f63f4f765c4e5ea9b7f1b8fc83b2d2d089076207c66703a907b3d73383694 runs/m4/episodes/run-m4-whole/live_receipt.json
e3b0c44298fc1c149afbf4c8996fb92427ae41e4649b934ca495991b7852b855 runs/m4/episodes/run-m4-whole/writer.lock
33ea6c948fcdf0fab6efaaf1e852bff8ca5611df570826b7b5916b8d4638de52 runs/m4/lessons/33ea6c948fcdf0fab6efaaf1e852bff8ca5611df570826b7b5916b8d4638de52.json
e936d249ac3dab318021eaa213d3e5810c449f75fe64da7a322c96907e9a51db runs/m4/local_session.txt
d66af782728b225e08007e96cc098a1116f85b37bdac04af6658250df3e3e92c runs/m4/students/stu-m2-control.json
462bfe0e4f75327f7aee3ce2caa767c85798b90a2b70e8ef48fab1e89c321d11 runs/m4/students/stu-m2-lesson.json
32a161d423c1eb3ac79bc9a40ecffcfaf37d07d4f508b95eba0890601358d2f5 runs/m5/class/classroom.html
9e9293598b5939651cd0013b3b413d6940af21f0526651e958a9823d83f122ed runs/m5/class/episodes/run-m5-attempt/events.jsonl
0e6ca0d39e9d09b5ce6b81a6887a96d21fbb9c11272a9213a7b752a34727ab34 runs/m5/class/episodes/run-m5-attempt/receipt.json
c5fe8ab154d749f8646ecfa599ae29d165a9d0d638137ba989468026a6675c8a runs/m5/class/episodes/run-m5-first-control/events.jsonl
07f300bcd390387c24a3ce6946fd3e4c7d0b0c684cd2ea332d371a8dec0ee2fc runs/m5/class/episodes/run-m5-first-control/receipt.json
2970a18da8738fa4ffd0c59e8d8fc8d3f37ae513b09e604091cba9e1bde361e9 runs/m5/class/episodes/run-m5-first-lesson/events.jsonl
33769469952f2ffc08318988e9931f0f3aca6de2a79a906b8ec420e68dfa11a1 runs/m5/class/episodes/run-m5-first-lesson/receipt.json
1736f7accfac9b9f5f7ff64660c79ca316583b50fad5798bbdcdc9ab08dd1611 runs/m5/class/episodes/run-m5-new-control/events.jsonl
6f083a50c8772802f63de041371c002c3d72ebbb0f16c50266a6bca54e35e8b7 runs/m5/class/episodes/run-m5-new-control/receipt.json
dac50204df3d50cb371f936e25bfbd859278b4965142f4c7d322c64427e765ab runs/m5/class/episodes/run-m5-new-lesson/events.jsonl
cc73ed5d6689214cec8cd98ea9f639cb5530ce015228a1cce2f24202e9977d23 runs/m5/class/episodes/run-m5-new-lesson/receipt.json
41403941783a0329b0c0ece4c9d94f79f696f95b3e43c8c966db6b6a561203b9 runs/m5/class/episodes/run-m5-teacher/events.jsonl
f34af47565f6261d5a879221539aa3fa4818f005cbc8411d77982ff5c575ecde runs/m5/class/episodes/run-m5-teacher/receipt.json
dd3819e1a80d85e8a69f7fc7bdec423e9b0983a96f4148ff29127e5475015134 runs/m5/class/lessons/dd3819e1a80d85e8a69f7fc7bdec423e9b0983a96f4148ff29127e5475015134.json
ff02855beb58a0041eaabed184b69d0d17c9eb66ede704f38ece5814abf55150 runs/m5/class/results.json
652535fd4489211b6b5fa8566eab3f7ee97c748940fe7a2e09ecac6c223e8b6c runs/m5/class/students/stu-m5-control.json
3a4ba9cac151a16e14a654995e274eb7b70d5ba5fcfb66d8caaca1c0bc5d6d37 runs/m5/class/students/stu-m5-first.json
1f28327474a07dc75e9fe3fa2d9e6079ed952469d529092a36c6144b612d440b runs/m5/class/students/stu-m5-lesson.json
480658df635a049e0734d98fb6ea02713716c3c883288003d10fe56f2addbda2 runs/m5/class/students/stu-m5-teacher.json
efca3aab3214dcb9e1ab4678e9bf3ffd131fb9afe58617afa2396bac3cd87969 runs/m5/local_session.txt
61022878374407ff941f8f6aa16f1abdab0435be9b6c094b5f320fa176d5671a runs/students/stu-demo.json
a7c416d0f6946ddb8ce263b92eca65eaf5db758931fb2f0f9dc5677288e05281 runs/students/stu-small.json
d3e5ac151bccc02abc7287f592854e78a76216173a4caa131da03b1d0ebbdc0a test_classroom.py
2fd864699da440aaef519351b4dbd7b92a350c79d5a6a789470409bcd9c0e9b3 test_control.py
44a6a7a38bc286aafa1ffdc9abfb9f136b4c3d02d86e05980e00c3679c99fd73 test_happy_class.py
ead44a92a17ca5e3587c9a41bca8c282e532ca4829b08e92c9ac70cee516cb0c test_lessons.py
0d3699ba97cd5afbbf9be4f6800d0f447eb060f894b20d5b41cf2f5017f41155 test_live.py
1e2312e6ec67f96f3edcd5c896e3481e17eea247fb161c39844db39e819d3394 test_runner.py
EXIT CODE: 0
end Fri 01/01/2027 23:25:25.95
~~~~~

## runs/m6/classes/delivery-error/class.html

~~~~~html
<!DOCTYPE html>
<html lang="en"><head><meta charset="utf-8"><meta name="viewport" content="width=device-width,initial-scale=1">
<meta http-equiv="Content-Security-Policy" content="default-src 'none'; style-src 'unsafe-inline'">
<title>The Wondertank: Class 002 (synthetic)</title><style>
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
</style></head><body><main>
<header><h1>The Wondertank</h1><span class="label">OFFLINE/SYNTHETIC: a stand-in student, not Happy</span></header>
<h2>Class 002</h2><p>The teacher shows one puzzle and shares a lesson. The student then gets a different puzzle, by message, and decides each move.</p>
<div class="pair"><div><div class="note card"><b>Today's lesson</b><p class="text">Probe 0 and 1 before you answer. The output at 0 is the starting amount. The change from 0 to 1 is the step. Answer = starting amount + step x input.</p></div>
<div class="tank"><div class="who"><svg viewBox="0 0 130 100" aria-hidden="true"><path d="M30 60 C26 4 104 4 100 60 Q112 92 96 90 Q90 74 84 74 Q86 96 72 92 Q70 76 64 76 Q60 96 48 90 Q52 74 44 74 Q36 92 20 88 Q32 78 30 60 Z" fill="#c9a2e8"/><g fill="#fff" stroke="#0b2b33" stroke-width="3"><circle cx="52" cy="46" r="11"/><circle cx="79" cy="46" r="11"/><path d="M63 46 h5"/></g><circle cx="54" cy="47" r="4"/><circle cx="77" cy="47" r="4"/></svg><div><h3>Teacher's example</h3><small>Hidden integer mapping. Probe inputs -20..20. Answer with the output for input 41.</small></div></div><ol><li style="--n:1"><span>1. Looks at input 0</span><b class="">machine gives 7</b></li><li style="--n:2"><span>2. Looks at input 1</span><b class="">machine gives 10</b></li><li style="--n:3"><span>3. Answers 130</span><b class="good">correct</b></li></ol></div></div>
<div class="tank" data-status="INFRA_ERROR" data-solved="none" data-turns="0" data-wrong="0" data-rejected="0" data-sent="1">
<div class="who"><svg viewBox="0 0 130 90" aria-hidden="true"><g class="fish"><path d="M34 46 L6 24 Q14 46 6 70 Z" fill="#9bd67f"/><ellipse cx="72" cy="47" rx="43" ry="27" fill="#9bd67f"/><path d="M58 50 q14 16 24 2" fill="#ffffff55"/><circle cx="94" cy="38" r="7" fill="#fff"/><circle cx="96" cy="39" r="3.4" fill="#0b2b33"/><path d="M93 52 q7 -6 14 0" stroke="#0b2b33" stroke-width="2.6" fill="none" stroke-linecap="round"/><path d="M52 17 L76 7 L100 17 L76 27 Z" fill="#0b2b33"/><path d="M100 17 v13" stroke="#f3d9a4" stroke-width="3"/></g></svg><div><h3>Stand-in student's turn</h3><small>Hidden integer mapping. Probe inputs -10..10. Answer with the output for input 25.</small></div></div><ol><li><span>No reply was scored</span></li></ol>
<span class="result ">Ended: the message could not be delivered</span></div></div>
<div class="note" style="margin-top:18px"><b>Teacher's closing words</b><p>Class is over. Nothing was sent again.</p></div>
<p><b>What this shows:</b> the classroom can send a puzzle, match each reply to its question, score it and give feedback.
<b>What it does not show:</b> Happy or Raptor. Neither was contacted.</p>
<details><summary>Message record</summary><div class="scroll"><table><tr><th>#</th><th>Step</th><th>Status</th><th>Classroom message ID</th></tr><tr><td>0</td><td>START</td><td>RUNNING</td><td></td></tr><tr><td>1</td><td>SENT</td><td>WAITING</td><td>7c67906520fc40bc9029caa5cc6d1d70</td></tr><tr><td>2</td><td>END</td><td>INFRA_ERROR</td><td></td></tr></table></div>
<p>Record SHA-256: 6a987346b0a0707bf1cf72bb47fb295caf1bc0956689bc1b9bbe23820cbb0cfb</p></details></main></body></html>
~~~~~

## runs/m6/classes/delivery-error/events.jsonl

~~~~~jsonl
{"event_sha256":"6a07faaf81cbda7b7524c8a7ae342cd2c0c3d67d62ecd208e5f6ba2c93029a81","index":0,"operation":"START","payload":{"class":"002","label":"OFFLINE/SYNTHETIC","max_rejected":3,"puzzle_commitment":"ee102ddcfc14569903d30cff6b25db1bd9341e3fab362921320c4e81559ebaa7","student":"happy","turns":4},"payload_sha256":"76763ea1c0d741489d3c1749527d7016ce07015a23eb436def257375e7e25ce5","prior_sha256":"0000000000000000000000000000000000000000000000000000000000000000","run_id":"class-002","status":"RUNNING","utc":"2027-01-02T04:25:25.264+00:00"}
{"event_sha256":"b2a9a43b53a5c77b79e348fb8e8dcbbc59fafe2109ceb264ba1ec5ea0f4d249f","index":1,"operation":"SENT","payload":{"event":{"data":{"class":"002","lesson":"Probe 0 and 1 before you answer. The output at 0 is the starting amount. The change from 0 to 1 is the step. Answer = starting amount + step x input.","observation":"Your puzzle. Hidden integer mapping. Probe inputs -10..10. Answer with the output for input 25.","teacher_example":{"puzzle":"Hidden integer mapping. Probe inputs -20..20. Answer with the output for input 41.","steps":[{"action":"probe","argument":"0","result":"output=7"},{"action":"probe","argument":"1","result":"output=10"},{"action":"answer","argument":"130","result":"answer correct"}]},"turn":1,"turns_left":4},"id":"7c67906520fc40bc9029caa5cc6d1d70","source":"wondertank-classroom","target":"happy","time":"2027-01-02T04:25:25.269+00:00","type":"class-turn","version":"1.0"}},"payload_sha256":"75cb560b1bc3358d7869d94df838cf16444c58e7c019327fdd173a1ca814432e","prior_sha256":"6a07faaf81cbda7b7524c8a7ae342cd2c0c3d67d62ecd208e5f6ba2c93029a81","run_id":"class-002","status":"WAITING","utc":"2027-01-02T04:25:25.269+00:00"}
{"event_sha256":"6a987346b0a0707bf1cf72bb47fb295caf1bc0956689bc1b9bbe23820cbb0cfb","index":2,"operation":"END","payload":{"class":"002","label":"OFFLINE/SYNTHETIC","reason":"TRANSPORT_ERROR","rejected_replies":0,"solved":null,"status":"INFRA_ERROR","turns":0,"unanswered_message":true,"wrong_answers":0},"payload_sha256":"b2ed35802f6e418154774b0a357090107242334fadf2a0903d7056f69f6212bc","prior_sha256":"b2a9a43b53a5c77b79e348fb8e8dcbbc59fafe2109ceb264ba1ec5ea0f4d249f","run_id":"class-002","status":"INFRA_ERROR","utc":"2027-01-02T04:25:25.271+00:00"}
~~~~~

## runs/m6/classes/mixups/class.html

~~~~~html
<!DOCTYPE html>
<html lang="en"><head><meta charset="utf-8"><meta name="viewport" content="width=device-width,initial-scale=1">
<meta http-equiv="Content-Security-Policy" content="default-src 'none'; style-src 'unsafe-inline'">
<title>The Wondertank: Class 002 (synthetic)</title><style>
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
</style></head><body><main>
<header><h1>The Wondertank</h1><span class="label">OFFLINE/SYNTHETIC: a stand-in student, not Happy</span></header>
<h2>Class 002</h2><p>The teacher shows one puzzle and shares a lesson. The student then gets a different puzzle, by message, and decides each move.</p>
<div class="pair"><div><div class="note card"><b>Today's lesson</b><p class="text">Probe 0 and 1 before you answer. The output at 0 is the starting amount. The change from 0 to 1 is the step. Answer = starting amount + step x input.</p></div>
<div class="tank"><div class="who"><svg viewBox="0 0 130 100" aria-hidden="true"><path d="M30 60 C26 4 104 4 100 60 Q112 92 96 90 Q90 74 84 74 Q86 96 72 92 Q70 76 64 76 Q60 96 48 90 Q52 74 44 74 Q36 92 20 88 Q32 78 30 60 Z" fill="#c9a2e8"/><g fill="#fff" stroke="#0b2b33" stroke-width="3"><circle cx="52" cy="46" r="11"/><circle cx="79" cy="46" r="11"/><path d="M63 46 h5"/></g><circle cx="54" cy="47" r="4"/><circle cx="77" cy="47" r="4"/></svg><div><h3>Teacher's example</h3><small>Hidden integer mapping. Probe inputs -20..20. Answer with the output for input 41.</small></div></div><ol><li style="--n:1"><span>1. Looks at input 0</span><b class="">machine gives 7</b></li><li style="--n:2"><span>2. Looks at input 1</span><b class="">machine gives 10</b></li><li style="--n:3"><span>3. Answers 130</span><b class="good">correct</b></li></ol></div></div>
<div class="tank" data-status="COMPLETED" data-solved="true" data-turns="3" data-wrong="0" data-rejected="2" data-sent="3">
<div class="who"><svg viewBox="0 0 130 90" aria-hidden="true"><g class="fish"><path d="M34 46 L6 24 Q14 46 6 70 Z" fill="#9bd67f"/><ellipse cx="72" cy="47" rx="43" ry="27" fill="#9bd67f"/><path d="M58 50 q14 16 24 2" fill="#ffffff55"/><circle cx="94" cy="38" r="7" fill="#fff"/><circle cx="96" cy="39" r="3.4" fill="#0b2b33"/><path d="M93 47 q8 8 14 0" stroke="#0b2b33" stroke-width="2.6" fill="none" stroke-linecap="round"/><path d="M52 17 L76 7 L100 17 L76 27 Z" fill="#0b2b33"/><path d="M100 17 v13" stroke="#f3d9a4" stroke-width="3"/></g></svg><div><h3>Stand-in student's turn</h3><small>Hidden integer mapping. Probe inputs -10..10. Answer with the output for input 25.</small></div></div><ol><li><span>Reply not used, and not scored</span><b class="bad">MALFORMED_JSON</b></li><li style="--n:1"><span>1. Looks at input 0</span><b class="">machine gives 9</b></li><li><span>Reply not used, and not scored</span><b class="bad">DUPLICATE_REPLY</b></li><li style="--n:2"><span>2. Looks at input 1</span><b class="">machine gives 5</b></li><li style="--n:3"><span>3. Answers -91</span><b class="good">correct</b></li></ol>
<span class="result yes">Solved</span></div></div>
<div class="note" style="margin-top:18px"><b>Teacher's closing words</b><p>Correct! You worked it out within your turns.</p></div>
<p><b>What this shows:</b> the classroom can send a puzzle, match each reply to its question, score it and give feedback.
<b>What it does not show:</b> Happy or Raptor. Neither was contacted.</p>
<details><summary>Message record</summary><div class="scroll"><table><tr><th>#</th><th>Step</th><th>Status</th><th>Classroom message ID</th></tr><tr><td>0</td><td>START</td><td>RUNNING</td><td></td></tr><tr><td>1</td><td>SENT</td><td>WAITING</td><td>6c0f4e90b05f46fe8bf3c58c6262dc83</td></tr><tr><td>2</td><td>REPLY</td><td>REJECTED</td><td>6c0f4e90b05f46fe8bf3c58c6262dc83</td></tr><tr><td>3</td><td>REPLY</td><td>ACCEPTED</td><td>6c0f4e90b05f46fe8bf3c58c6262dc83</td></tr><tr><td>4</td><td>SENT</td><td>WAITING</td><td>96afbce0572f4c2ead0d0132ecbf3a86</td></tr><tr><td>5</td><td>REPLY</td><td>REJECTED</td><td>96afbce0572f4c2ead0d0132ecbf3a86</td></tr><tr><td>6</td><td>REPLY</td><td>ACCEPTED</td><td>96afbce0572f4c2ead0d0132ecbf3a86</td></tr><tr><td>7</td><td>SENT</td><td>WAITING</td><td>91fe8415a5a54e019f41253b85d36d5e</td></tr><tr><td>8</td><td>REPLY</td><td>ACCEPTED</td><td>91fe8415a5a54e019f41253b85d36d5e</td></tr><tr><td>9</td><td>END</td><td>COMPLETED</td><td></td></tr></table></div>
<p>Record SHA-256: 65a51278816da7feb314d26c4ef276dca502d0af9880bbf6cda5ad68b4ea3299</p></details></main></body></html>
~~~~~

## runs/m6/classes/mixups/events.jsonl

~~~~~jsonl
{"event_sha256":"b806758a2b6f38c86f3220074f36de2e95e6b2c8c1541d36c641dfe5107e8b8d","index":0,"operation":"START","payload":{"class":"002","label":"OFFLINE/SYNTHETIC","max_rejected":3,"puzzle_commitment":"ee102ddcfc14569903d30cff6b25db1bd9341e3fab362921320c4e81559ebaa7","student":"happy","turns":4},"payload_sha256":"76763ea1c0d741489d3c1749527d7016ce07015a23eb436def257375e7e25ce5","prior_sha256":"0000000000000000000000000000000000000000000000000000000000000000","run_id":"class-002","status":"RUNNING","utc":"2027-01-02T04:25:25.110+00:00"}
{"event_sha256":"749646570e97fe31a02e69a98f92381e38118a06c78427e24232d86b8ed86cd2","index":1,"operation":"SENT","payload":{"event":{"data":{"class":"002","lesson":"Probe 0 and 1 before you answer. The output at 0 is the starting amount. The change from 0 to 1 is the step. Answer = starting amount + step x input.","observation":"Your puzzle. Hidden integer mapping. Probe inputs -10..10. Answer with the output for input 25.","teacher_example":{"puzzle":"Hidden integer mapping. Probe inputs -20..20. Answer with the output for input 41.","steps":[{"action":"probe","argument":"0","result":"output=7"},{"action":"probe","argument":"1","result":"output=10"},{"action":"answer","argument":"130","result":"answer correct"}]},"turn":1,"turns_left":4},"id":"6c0f4e90b05f46fe8bf3c58c6262dc83","source":"wondertank-classroom","target":"happy","time":"2027-01-02T04:25:25.114+00:00","type":"class-turn","version":"1.0"}},"payload_sha256":"68b443c3e026277958715c2de5f3d66fbcc9b03b0af19ad3ce5c6e199cf34dcc","prior_sha256":"b806758a2b6f38c86f3220074f36de2e95e6b2c8c1541d36c641dfe5107e8b8d","run_id":"class-002","status":"WAITING","utc":"2027-01-02T04:25:25.114+00:00"}
{"event_sha256":"36eb0616a2109384451054484eb846835eb624e113081b845da5e7f53e0a6b78","index":2,"operation":"REPLY","payload":{"raw":"[Agent (ChatGPT)]\n{\"version\": \"1.0\", \"id\": \"synthetic-reply-1\", \"replyTo\": \"6c0f4e90b05f46fe8bf3c58c6262dc83\", \"source\": \"happy\", \"target\": \"wondertank-classroom\", \"type\": \"probe\", \"time\": \"2027-01-01T00:00:00Z\", \"data\": {\"argument\": \"0\"}}","raw_sha256":"8908aaeab1e30de11ed20cbe96c09ae448503256cbfe2fb93525c1e110b63fd9","rejection":"MALFORMED_JSON","reply_to":"6c0f4e90b05f46fe8bf3c58c6262dc83"},"payload_sha256":"fa86fa6aafdd26558db473e4c68354cf2ceb3171e969320ad98da0c6fa13aa91","prior_sha256":"749646570e97fe31a02e69a98f92381e38118a06c78427e24232d86b8ed86cd2","run_id":"class-002","status":"REJECTED","utc":"2027-01-02T04:25:25.117+00:00"}
{"event_sha256":"b99e7393eca2b7ae60855f0bb592ec4908b7ff804062b29da5477076ee4e807e","index":3,"operation":"REPLY","payload":{"raw":"{\"version\": \"1.0\", \"id\": \"synthetic-reply-2\", \"replyTo\": \"6c0f4e90b05f46fe8bf3c58c6262dc83\", \"source\": \"happy\", \"target\": \"wondertank-classroom\", \"type\": \"probe\", \"time\": \"2027-01-01T00:00:00Z\", \"data\": {\"argument\": \"0\"}}","raw_sha256":"02135bd20af1d5f2b888a997534b259f1b0e6b0bdb5690e2880e378acedf8865","rejection":null,"reply_to":"6c0f4e90b05f46fe8bf3c58c6262dc83","turn":{"action":"probe","argument":"0","result":"output=9"}},"payload_sha256":"f47571cea45ed9dbeb80beeee3cc8d6373ea9447a39b639f3a8d7fadfca66bd4","prior_sha256":"36eb0616a2109384451054484eb846835eb624e113081b845da5e7f53e0a6b78","run_id":"class-002","status":"ACCEPTED","utc":"2027-01-02T04:25:25.119+00:00"}
{"event_sha256":"e9066ec77cac7fa6fa61928247701122ae6384a339f7eea13bcbf49d1cdbb1ef","index":4,"operation":"SENT","payload":{"event":{"data":{"class":"002","observation":"output=9","turn":2,"turns_left":3},"id":"96afbce0572f4c2ead0d0132ecbf3a86","source":"wondertank-classroom","target":"happy","time":"2027-01-02T04:25:25.121+00:00","type":"class-turn","version":"1.0"}},"payload_sha256":"d15159f4a4b607e94a8540f1355f1640e8022faf27cacd265e042902fd131d98","prior_sha256":"b99e7393eca2b7ae60855f0bb592ec4908b7ff804062b29da5477076ee4e807e","run_id":"class-002","status":"WAITING","utc":"2027-01-02T04:25:25.121+00:00"}
{"event_sha256":"7e1cf4f4be1d897f6b865406ea751df638c3ed61020a26a4b4f6c0b1bd821a43","index":5,"operation":"REPLY","payload":{"raw":"{\"version\": \"1.0\", \"id\": \"synthetic-reply-2\", \"replyTo\": \"6c0f4e90b05f46fe8bf3c58c6262dc83\", \"source\": \"happy\", \"target\": \"wondertank-classroom\", \"type\": \"probe\", \"time\": \"2027-01-01T00:00:00Z\", \"data\": {\"argument\": \"0\"}}","raw_sha256":"02135bd20af1d5f2b888a997534b259f1b0e6b0bdb5690e2880e378acedf8865","rejection":"DUPLICATE_REPLY","reply_to":"96afbce0572f4c2ead0d0132ecbf3a86"},"payload_sha256":"b17ee9969fd7c5544188626c7644a6693fa5633aed357140b06245b7be670f6a","prior_sha256":"e9066ec77cac7fa6fa61928247701122ae6384a339f7eea13bcbf49d1cdbb1ef","run_id":"class-002","status":"REJECTED","utc":"2027-01-02T04:25:25.124+00:00"}
{"event_sha256":"8e09bc1cfbb78f57686d0d4de8c6e73738adc48b0ead788807698ac8848f74b9","index":6,"operation":"REPLY","payload":{"raw":"{\"version\": \"1.0\", \"id\": \"synthetic-reply-3\", \"replyTo\": \"96afbce0572f4c2ead0d0132ecbf3a86\", \"source\": \"happy\", \"target\": \"wondertank-classroom\", \"type\": \"probe\", \"time\": \"2027-01-01T00:00:00Z\", \"data\": {\"argument\": \"1\"}}","raw_sha256":"6a5c8f77b6ffecfbcd9dfbf7c0e0ef792e430ed5714eda566e19c874e9ac2f65","rejection":null,"reply_to":"96afbce0572f4c2ead0d0132ecbf3a86","turn":{"action":"probe","argument":"1","result":"output=5"}},"payload_sha256":"3d21879646e045d7e94c2ea8083ca75c0d5d51c6260c6230da2eeae91d3e9453","prior_sha256":"7e1cf4f4be1d897f6b865406ea751df638c3ed61020a26a4b4f6c0b1bd821a43","run_id":"class-002","status":"ACCEPTED","utc":"2027-01-02T04:25:25.126+00:00"}
{"event_sha256":"f4f991336e9c0c211a2885988782fddddd3afaee63b4ccf01ce2fffd05f41199","index":7,"operation":"SENT","payload":{"event":{"data":{"class":"002","observation":"output=5","turn":3,"turns_left":2},"id":"91fe8415a5a54e019f41253b85d36d5e","source":"wondertank-classroom","target":"happy","time":"2027-01-02T04:25:25.129+00:00","type":"class-turn","version":"1.0"}},"payload_sha256":"b8801ef138d44b2c95c24489b65a6d3a866e29e76ae9a2ba3df3f79084ffa94e","prior_sha256":"8e09bc1cfbb78f57686d0d4de8c6e73738adc48b0ead788807698ac8848f74b9","run_id":"class-002","status":"WAITING","utc":"2027-01-02T04:25:25.129+00:00"}
{"event_sha256":"6057e17789947a9b31173caf681376c686e2bbeada2ecdf30768c726d054d232","index":8,"operation":"REPLY","payload":{"raw":"{\"version\": \"1.0\", \"id\": \"synthetic-reply-4\", \"replyTo\": \"91fe8415a5a54e019f41253b85d36d5e\", \"source\": \"happy\", \"target\": \"wondertank-classroom\", \"type\": \"answer\", \"time\": \"2027-01-01T00:00:00Z\", \"data\": {\"argument\": \"-91\"}}","raw_sha256":"05bf04cbd17061a44f544c7a0a0eed4b85a272a2f04249764fad4aea92b8a7ee","rejection":null,"reply_to":"91fe8415a5a54e019f41253b85d36d5e","turn":{"action":"answer","argument":"-91","result":"answer correct"}},"payload_sha256":"db77d769e86fc7e284fbb39c1fcad59f6760f37a3a0b13c17f783fda0d90a67c","prior_sha256":"f4f991336e9c0c211a2885988782fddddd3afaee63b4ccf01ce2fffd05f41199","run_id":"class-002","status":"ACCEPTED","utc":"2027-01-02T04:25:25.132+00:00"}
{"event_sha256":"65a51278816da7feb314d26c4ef276dca502d0af9880bbf6cda5ad68b4ea3299","index":9,"operation":"END","payload":{"class":"002","label":"OFFLINE/SYNTHETIC","reason":"ANSWER_VERIFIED","rejected_replies":2,"solved":true,"status":"COMPLETED","turns":3,"unanswered_message":false,"wrong_answers":0},"payload_sha256":"cf7e2b8e81fdc8c27bdea9d14002c6158e13514ee93119b4c7c700a635d3357f","prior_sha256":"6057e17789947a9b31173caf681376c686e2bbeada2ecdf30768c726d054d232","run_id":"class-002","status":"COMPLETED","utc":"2027-01-02T04:25:25.134+00:00"}
~~~~~

## runs/m6/classes/no-reply/class.html

~~~~~html
<!DOCTYPE html>
<html lang="en"><head><meta charset="utf-8"><meta name="viewport" content="width=device-width,initial-scale=1">
<meta http-equiv="Content-Security-Policy" content="default-src 'none'; style-src 'unsafe-inline'">
<title>The Wondertank: Class 002 (synthetic)</title><style>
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
</style></head><body><main>
<header><h1>The Wondertank</h1><span class="label">OFFLINE/SYNTHETIC: a stand-in student, not Happy</span></header>
<h2>Class 002</h2><p>The teacher shows one puzzle and shares a lesson. The student then gets a different puzzle, by message, and decides each move.</p>
<div class="pair"><div><div class="note card"><b>Today's lesson</b><p class="text">Probe 0 and 1 before you answer. The output at 0 is the starting amount. The change from 0 to 1 is the step. Answer = starting amount + step x input.</p></div>
<div class="tank"><div class="who"><svg viewBox="0 0 130 100" aria-hidden="true"><path d="M30 60 C26 4 104 4 100 60 Q112 92 96 90 Q90 74 84 74 Q86 96 72 92 Q70 76 64 76 Q60 96 48 90 Q52 74 44 74 Q36 92 20 88 Q32 78 30 60 Z" fill="#c9a2e8"/><g fill="#fff" stroke="#0b2b33" stroke-width="3"><circle cx="52" cy="46" r="11"/><circle cx="79" cy="46" r="11"/><path d="M63 46 h5"/></g><circle cx="54" cy="47" r="4"/><circle cx="77" cy="47" r="4"/></svg><div><h3>Teacher's example</h3><small>Hidden integer mapping. Probe inputs -20..20. Answer with the output for input 41.</small></div></div><ol><li style="--n:1"><span>1. Looks at input 0</span><b class="">machine gives 7</b></li><li style="--n:2"><span>2. Looks at input 1</span><b class="">machine gives 10</b></li><li style="--n:3"><span>3. Answers 130</span><b class="good">correct</b></li></ol></div></div>
<div class="tank" data-status="INFRA_ERROR" data-solved="none" data-turns="1" data-wrong="0" data-rejected="0" data-sent="2">
<div class="who"><svg viewBox="0 0 130 90" aria-hidden="true"><g class="fish"><path d="M34 46 L6 24 Q14 46 6 70 Z" fill="#9bd67f"/><ellipse cx="72" cy="47" rx="43" ry="27" fill="#9bd67f"/><path d="M58 50 q14 16 24 2" fill="#ffffff55"/><circle cx="94" cy="38" r="7" fill="#fff"/><circle cx="96" cy="39" r="3.4" fill="#0b2b33"/><path d="M93 52 q7 -6 14 0" stroke="#0b2b33" stroke-width="2.6" fill="none" stroke-linecap="round"/><path d="M52 17 L76 7 L100 17 L76 27 Z" fill="#0b2b33"/><path d="M100 17 v13" stroke="#f3d9a4" stroke-width="3"/></g></svg><div><h3>Stand-in student's turn</h3><small>Hidden integer mapping. Probe inputs -10..10. Answer with the output for input 25.</small></div></div><ol><li style="--n:1"><span>1. Looks at input 0</span><b class="">machine gives 9</b></li></ol>
<span class="result ">Ended: no reply came</span></div></div>
<div class="note" style="margin-top:18px"><b>Teacher's closing words</b><p>Class is over. Nothing was sent again.</p></div>
<p><b>What this shows:</b> the classroom can send a puzzle, match each reply to its question, score it and give feedback.
<b>What it does not show:</b> Happy or Raptor. Neither was contacted.</p>
<details><summary>Message record</summary><div class="scroll"><table><tr><th>#</th><th>Step</th><th>Status</th><th>Classroom message ID</th></tr><tr><td>0</td><td>START</td><td>RUNNING</td><td></td></tr><tr><td>1</td><td>SENT</td><td>WAITING</td><td>621a526b1c8849fc8961131715ca7017</td></tr><tr><td>2</td><td>REPLY</td><td>ACCEPTED</td><td>621a526b1c8849fc8961131715ca7017</td></tr><tr><td>3</td><td>SENT</td><td>WAITING</td><td>aed02e7faae34eae880780bffb08f337</td></tr><tr><td>4</td><td>END</td><td>INFRA_ERROR</td><td></td></tr></table></div>
<p>Record SHA-256: 90814b8c545c57e6f30c8eeef1fc4a82530c66288be0c82789a5da6d81191c20</p></details></main></body></html>
~~~~~

## runs/m6/classes/no-reply/events.jsonl

~~~~~jsonl
{"event_sha256":"edadf3a833a08ef599e60a94c4d659c3338901a5bfb3037baf3d3b80a232b3f5","index":0,"operation":"START","payload":{"class":"002","label":"OFFLINE/SYNTHETIC","max_rejected":3,"puzzle_commitment":"ee102ddcfc14569903d30cff6b25db1bd9341e3fab362921320c4e81559ebaa7","student":"happy","turns":4},"payload_sha256":"76763ea1c0d741489d3c1749527d7016ce07015a23eb436def257375e7e25ce5","prior_sha256":"0000000000000000000000000000000000000000000000000000000000000000","run_id":"class-002","status":"RUNNING","utc":"2027-01-02T04:25:25.232+00:00"}
{"event_sha256":"b520bf8fb77e57e1f1e57c725cc7c98f8b7767e9352f95c5076bfb353e3bd1f1","index":1,"operation":"SENT","payload":{"event":{"data":{"class":"002","lesson":"Probe 0 and 1 before you answer. The output at 0 is the starting amount. The change from 0 to 1 is the step. Answer = starting amount + step x input.","observation":"Your puzzle. Hidden integer mapping. Probe inputs -10..10. Answer with the output for input 25.","teacher_example":{"puzzle":"Hidden integer mapping. Probe inputs -20..20. Answer with the output for input 41.","steps":[{"action":"probe","argument":"0","result":"output=7"},{"action":"probe","argument":"1","result":"output=10"},{"action":"answer","argument":"130","result":"answer correct"}]},"turn":1,"turns_left":4},"id":"621a526b1c8849fc8961131715ca7017","source":"wondertank-classroom","target":"happy","time":"2027-01-02T04:25:25.236+00:00","type":"class-turn","version":"1.0"}},"payload_sha256":"966faac967fcf9701614113744b6c8098d7038612f4ca796dda7e1cfe2ae77b2","prior_sha256":"edadf3a833a08ef599e60a94c4d659c3338901a5bfb3037baf3d3b80a232b3f5","run_id":"class-002","status":"WAITING","utc":"2027-01-02T04:25:25.236+00:00"}
{"event_sha256":"a67be256a3f7c4e87e5ebbef23e9b50fb37bf643dab5ddc7a62c92784e479493","index":2,"operation":"REPLY","payload":{"raw":"{\"version\": \"1.0\", \"id\": \"synthetic-reply-1\", \"replyTo\": \"621a526b1c8849fc8961131715ca7017\", \"source\": \"happy\", \"target\": \"wondertank-classroom\", \"type\": \"probe\", \"time\": \"2027-01-01T00:00:00Z\", \"data\": {\"argument\": \"0\"}}","raw_sha256":"d3ee139ebb33e585d9fd63f9ade8123f832f0a445b8a8b02b71e4dcbb732dcc4","rejection":null,"reply_to":"621a526b1c8849fc8961131715ca7017","turn":{"action":"probe","argument":"0","result":"output=9"}},"payload_sha256":"1cf96f42a229408b0188d2187f0000c7d656e9940479fe12d37211a684017105","prior_sha256":"b520bf8fb77e57e1f1e57c725cc7c98f8b7767e9352f95c5076bfb353e3bd1f1","run_id":"class-002","status":"ACCEPTED","utc":"2027-01-02T04:25:25.238+00:00"}
{"event_sha256":"19af85bb2c963e1f9e41f23f836a99cd94ae387d51703e9015926e0ab42664fb","index":3,"operation":"SENT","payload":{"event":{"data":{"class":"002","observation":"output=9","turn":2,"turns_left":3},"id":"aed02e7faae34eae880780bffb08f337","source":"wondertank-classroom","target":"happy","time":"2027-01-02T04:25:25.240+00:00","type":"class-turn","version":"1.0"}},"payload_sha256":"423a4b77da75a9656fb854487bb9f03cf1092cc3c9eb13a936294e8d461dd0a7","prior_sha256":"a67be256a3f7c4e87e5ebbef23e9b50fb37bf643dab5ddc7a62c92784e479493","run_id":"class-002","status":"WAITING","utc":"2027-01-02T04:25:25.240+00:00"}
{"event_sha256":"90814b8c545c57e6f30c8eeef1fc4a82530c66288be0c82789a5da6d81191c20","index":4,"operation":"END","payload":{"class":"002","label":"OFFLINE/SYNTHETIC","reason":"NO_REPLY","rejected_replies":0,"solved":null,"status":"INFRA_ERROR","turns":1,"unanswered_message":true,"wrong_answers":0},"payload_sha256":"1c082cd549a6897bf3455e207c30d9ef05391c44049a1870a12d003eda56413a","prior_sha256":"19af85bb2c963e1f9e41f23f836a99cd94ae387d51703e9015926e0ab42664fb","run_id":"class-002","status":"INFRA_ERROR","utc":"2027-01-02T04:25:25.242+00:00"}
~~~~~

## runs/m6/classes/stop/class.html

~~~~~html
<!DOCTYPE html>
<html lang="en"><head><meta charset="utf-8"><meta name="viewport" content="width=device-width,initial-scale=1">
<meta http-equiv="Content-Security-Policy" content="default-src 'none'; style-src 'unsafe-inline'">
<title>The Wondertank: Class 002 (synthetic)</title><style>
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
</style></head><body><main>
<header><h1>The Wondertank</h1><span class="label">OFFLINE/SYNTHETIC: a stand-in student, not Happy</span></header>
<h2>Class 002</h2><p>The teacher shows one puzzle and shares a lesson. The student then gets a different puzzle, by message, and decides each move.</p>
<div class="pair"><div><div class="note card"><b>Today's lesson</b><p class="text">Probe 0 and 1 before you answer. The output at 0 is the starting amount. The change from 0 to 1 is the step. Answer = starting amount + step x input.</p></div>
<div class="tank"><div class="who"><svg viewBox="0 0 130 100" aria-hidden="true"><path d="M30 60 C26 4 104 4 100 60 Q112 92 96 90 Q90 74 84 74 Q86 96 72 92 Q70 76 64 76 Q60 96 48 90 Q52 74 44 74 Q36 92 20 88 Q32 78 30 60 Z" fill="#c9a2e8"/><g fill="#fff" stroke="#0b2b33" stroke-width="3"><circle cx="52" cy="46" r="11"/><circle cx="79" cy="46" r="11"/><path d="M63 46 h5"/></g><circle cx="54" cy="47" r="4"/><circle cx="77" cy="47" r="4"/></svg><div><h3>Teacher's example</h3><small>Hidden integer mapping. Probe inputs -20..20. Answer with the output for input 41.</small></div></div><ol><li style="--n:1"><span>1. Looks at input 0</span><b class="">machine gives 7</b></li><li style="--n:2"><span>2. Looks at input 1</span><b class="">machine gives 10</b></li><li style="--n:3"><span>3. Answers 130</span><b class="good">correct</b></li></ol></div></div>
<div class="tank" data-status="STOPPED" data-solved="none" data-turns="2" data-wrong="0" data-rejected="0" data-sent="2">
<div class="who"><svg viewBox="0 0 130 90" aria-hidden="true"><g class="fish"><path d="M34 46 L6 24 Q14 46 6 70 Z" fill="#9bd67f"/><ellipse cx="72" cy="47" rx="43" ry="27" fill="#9bd67f"/><path d="M58 50 q14 16 24 2" fill="#ffffff55"/><circle cx="94" cy="38" r="7" fill="#fff"/><circle cx="96" cy="39" r="3.4" fill="#0b2b33"/><path d="M93 52 q7 -6 14 0" stroke="#0b2b33" stroke-width="2.6" fill="none" stroke-linecap="round"/><path d="M52 17 L76 7 L100 17 L76 27 Z" fill="#0b2b33"/><path d="M100 17 v13" stroke="#f3d9a4" stroke-width="3"/></g></svg><div><h3>Stand-in student's turn</h3><small>Hidden integer mapping. Probe inputs -10..10. Answer with the output for input 25.</small></div></div><ol><li style="--n:1"><span>1. Looks at input 0</span><b class="">machine gives 9</b></li><li style="--n:2"><span>2. Looks at input 1</span><b class="">machine gives 5</b></li></ol>
<span class="result ">Stopped by the operator</span></div></div>
<div class="note" style="margin-top:18px"><b>Teacher's closing words</b><p>Class is over. Nothing more was sent.</p></div>
<p><b>What this shows:</b> the classroom can send a puzzle, match each reply to its question, score it and give feedback.
<b>What it does not show:</b> Happy or Raptor. Neither was contacted.</p>
<details><summary>Message record</summary><div class="scroll"><table><tr><th>#</th><th>Step</th><th>Status</th><th>Classroom message ID</th></tr><tr><td>0</td><td>START</td><td>RUNNING</td><td></td></tr><tr><td>1</td><td>SENT</td><td>WAITING</td><td>652473d1aa0348a4b4ff8d13787eb88b</td></tr><tr><td>2</td><td>REPLY</td><td>ACCEPTED</td><td>652473d1aa0348a4b4ff8d13787eb88b</td></tr><tr><td>3</td><td>SENT</td><td>WAITING</td><td>45766e029548452db42e1b94d5aaf85d</td></tr><tr><td>4</td><td>REPLY</td><td>ACCEPTED</td><td>45766e029548452db42e1b94d5aaf85d</td></tr><tr><td>5</td><td>END</td><td>STOPPED</td><td></td></tr></table></div>
<p>Record SHA-256: e639954428c2863be9a69c79a218e23d87e017d2364e360ba03af8ba26811de3</p></details></main></body></html>
~~~~~

## runs/m6/classes/stop/events.jsonl

~~~~~jsonl
{"event_sha256":"f2033e5b46df2cd34b60d96acbd758514c236791e545ed8a4cb5a652c30581ba","index":0,"operation":"START","payload":{"class":"002","label":"OFFLINE/SYNTHETIC","max_rejected":3,"puzzle_commitment":"ee102ddcfc14569903d30cff6b25db1bd9341e3fab362921320c4e81559ebaa7","student":"happy","turns":4},"payload_sha256":"76763ea1c0d741489d3c1749527d7016ce07015a23eb436def257375e7e25ce5","prior_sha256":"0000000000000000000000000000000000000000000000000000000000000000","run_id":"class-002","status":"RUNNING","utc":"2027-01-02T04:25:25.195+00:00"}
{"event_sha256":"6bd343261486972abe3ac6c8b19df067572040bb69aab6d0ea646e166a52b7af","index":1,"operation":"SENT","payload":{"event":{"data":{"class":"002","lesson":"Probe 0 and 1 before you answer. The output at 0 is the starting amount. The change from 0 to 1 is the step. Answer = starting amount + step x input.","observation":"Your puzzle. Hidden integer mapping. Probe inputs -10..10. Answer with the output for input 25.","teacher_example":{"puzzle":"Hidden integer mapping. Probe inputs -20..20. Answer with the output for input 41.","steps":[{"action":"probe","argument":"0","result":"output=7"},{"action":"probe","argument":"1","result":"output=10"},{"action":"answer","argument":"130","result":"answer correct"}]},"turn":1,"turns_left":4},"id":"652473d1aa0348a4b4ff8d13787eb88b","source":"wondertank-classroom","target":"happy","time":"2027-01-02T04:25:25.198+00:00","type":"class-turn","version":"1.0"}},"payload_sha256":"cb580c31d83fe6bf4bd6cb3c3ec402d46b631115867adc12be8050af72417ff9","prior_sha256":"f2033e5b46df2cd34b60d96acbd758514c236791e545ed8a4cb5a652c30581ba","run_id":"class-002","status":"WAITING","utc":"2027-01-02T04:25:25.198+00:00"}
{"event_sha256":"f7e6d232abdc4f44d3018838146cd783217b0182256032532b714b4d90a34b06","index":2,"operation":"REPLY","payload":{"raw":"{\"version\": \"1.0\", \"id\": \"synthetic-reply-1\", \"replyTo\": \"652473d1aa0348a4b4ff8d13787eb88b\", \"source\": \"happy\", \"target\": \"wondertank-classroom\", \"type\": \"probe\", \"time\": \"2027-01-01T00:00:00Z\", \"data\": {\"argument\": \"0\"}}","raw_sha256":"e2eb874a37f96d34a0b392f4ba1580aa50748bef880bff004e5d713edfc3735c","rejection":null,"reply_to":"652473d1aa0348a4b4ff8d13787eb88b","turn":{"action":"probe","argument":"0","result":"output=9"}},"payload_sha256":"23414ee7e0ebc13b7e31e2e9e71cbe9fa4cc75ea363641a999fee27d3f0551d6","prior_sha256":"6bd343261486972abe3ac6c8b19df067572040bb69aab6d0ea646e166a52b7af","run_id":"class-002","status":"ACCEPTED","utc":"2027-01-02T04:25:25.202+00:00"}
{"event_sha256":"4e5d34b7d683fcbff201b6c2358dfa11c3150a3464a87f5818e051d8c337fc26","index":3,"operation":"SENT","payload":{"event":{"data":{"class":"002","observation":"output=9","turn":2,"turns_left":3},"id":"45766e029548452db42e1b94d5aaf85d","source":"wondertank-classroom","target":"happy","time":"2027-01-02T04:25:25.204+00:00","type":"class-turn","version":"1.0"}},"payload_sha256":"5f497fdedc5d4e74902525b419b2ffd0d34d53821984d27ffab68ce1699e559c","prior_sha256":"f7e6d232abdc4f44d3018838146cd783217b0182256032532b714b4d90a34b06","run_id":"class-002","status":"WAITING","utc":"2027-01-02T04:25:25.204+00:00"}
{"event_sha256":"e520a34b24a61b3e318337874ce3ba2ee225eee62eb94e2a904b53d8890de1e9","index":4,"operation":"REPLY","payload":{"raw":"{\"version\": \"1.0\", \"id\": \"synthetic-reply-2\", \"replyTo\": \"45766e029548452db42e1b94d5aaf85d\", \"source\": \"happy\", \"target\": \"wondertank-classroom\", \"type\": \"probe\", \"time\": \"2027-01-01T00:00:00Z\", \"data\": {\"argument\": \"1\"}}","raw_sha256":"5a809ddd68d3f35158134d3eb1f3293fc91a70380e26b1e0448c352f19d639aa","rejection":null,"reply_to":"45766e029548452db42e1b94d5aaf85d","turn":{"action":"probe","argument":"1","result":"output=5"}},"payload_sha256":"ce7af1e24c00f7742ad69d1411a55d3f2ee97c23662dea9e40fef419a976afd5","prior_sha256":"4e5d34b7d683fcbff201b6c2358dfa11c3150a3464a87f5818e051d8c337fc26","run_id":"class-002","status":"ACCEPTED","utc":"2027-01-02T04:25:25.206+00:00"}
{"event_sha256":"e639954428c2863be9a69c79a218e23d87e017d2364e360ba03af8ba26811de3","index":5,"operation":"END","payload":{"class":"002","label":"OFFLINE/SYNTHETIC","reason":"OPERATOR_STOP","rejected_replies":0,"solved":null,"status":"STOPPED","turns":2,"unanswered_message":false,"wrong_answers":0},"payload_sha256":"76a36fe0e0c36c37c5db70b6c35aa59e17baf258386e4864bc7435a2f917ea88","prior_sha256":"e520a34b24a61b3e318337874ce3ba2ee225eee62eb94e2a904b53d8890de1e9","run_id":"class-002","status":"STOPPED","utc":"2027-01-02T04:25:25.209+00:00"}
~~~~~

## runs/m6/classes/visit/class.html

~~~~~html
<!DOCTYPE html>
<html lang="en"><head><meta charset="utf-8"><meta name="viewport" content="width=device-width,initial-scale=1">
<meta http-equiv="Content-Security-Policy" content="default-src 'none'; style-src 'unsafe-inline'">
<title>The Wondertank: Class 002 (synthetic)</title><style>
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
</style></head><body><main>
<header><h1>The Wondertank</h1><span class="label">OFFLINE/SYNTHETIC: a stand-in student, not Happy</span></header>
<h2>Class 002</h2><p>The teacher shows one puzzle and shares a lesson. The student then gets a different puzzle, by message, and decides each move.</p>
<div class="pair"><div><div class="note card"><b>Today's lesson</b><p class="text">Probe 0 and 1 before you answer. The output at 0 is the starting amount. The change from 0 to 1 is the step. Answer = starting amount + step x input.</p></div>
<div class="tank"><div class="who"><svg viewBox="0 0 130 100" aria-hidden="true"><path d="M30 60 C26 4 104 4 100 60 Q112 92 96 90 Q90 74 84 74 Q86 96 72 92 Q70 76 64 76 Q60 96 48 90 Q52 74 44 74 Q36 92 20 88 Q32 78 30 60 Z" fill="#c9a2e8"/><g fill="#fff" stroke="#0b2b33" stroke-width="3"><circle cx="52" cy="46" r="11"/><circle cx="79" cy="46" r="11"/><path d="M63 46 h5"/></g><circle cx="54" cy="47" r="4"/><circle cx="77" cy="47" r="4"/></svg><div><h3>Teacher's example</h3><small>Hidden integer mapping. Probe inputs -20..20. Answer with the output for input 41.</small></div></div><ol><li style="--n:1"><span>1. Looks at input 0</span><b class="">machine gives 7</b></li><li style="--n:2"><span>2. Looks at input 1</span><b class="">machine gives 10</b></li><li style="--n:3"><span>3. Answers 130</span><b class="good">correct</b></li></ol></div></div>
<div class="tank" data-status="COMPLETED" data-solved="true" data-turns="4" data-wrong="1" data-rejected="0" data-sent="4">
<div class="who"><svg viewBox="0 0 130 90" aria-hidden="true"><g class="fish"><path d="M34 46 L6 24 Q14 46 6 70 Z" fill="#9bd67f"/><ellipse cx="72" cy="47" rx="43" ry="27" fill="#9bd67f"/><path d="M58 50 q14 16 24 2" fill="#ffffff55"/><circle cx="94" cy="38" r="7" fill="#fff"/><circle cx="96" cy="39" r="3.4" fill="#0b2b33"/><path d="M93 47 q8 8 14 0" stroke="#0b2b33" stroke-width="2.6" fill="none" stroke-linecap="round"/><path d="M52 17 L76 7 L100 17 L76 27 Z" fill="#0b2b33"/><path d="M100 17 v13" stroke="#f3d9a4" stroke-width="3"/></g></svg><div><h3>Stand-in student's turn</h3><small>Hidden integer mapping. Probe inputs -10..10. Answer with the output for input 25.</small></div></div><ol><li style="--n:1"><span>1. Looks at input 1</span><b class="">machine gives 5</b></li><li style="--n:2"><span>2. Answers 125</span><b class="bad">incorrect</b></li><li><span>Teacher: You answered after 1 look. The machine can have a starting amount and a step, and you need two looks to tell them apart.</span></li><li style="--n:3"><span>3. Looks at input 0</span><b class="">machine gives 9</b></li><li style="--n:4"><span>4. Answers -91</span><b class="good">correct</b></li></ol>
<span class="result yes">Solved</span></div></div>
<div class="note" style="margin-top:18px"><b>Teacher's closing words</b><p>Correct! You worked it out within your turns.</p></div>
<p><b>What this shows:</b> the classroom can send a puzzle, match each reply to its question, score it and give feedback.
<b>What it does not show:</b> Happy or Raptor. Neither was contacted.</p>
<details><summary>Message record</summary><div class="scroll"><table><tr><th>#</th><th>Step</th><th>Status</th><th>Classroom message ID</th></tr><tr><td>0</td><td>START</td><td>RUNNING</td><td></td></tr><tr><td>1</td><td>SENT</td><td>WAITING</td><td>1564482f714f4c73aae2d30564f43ed7</td></tr><tr><td>2</td><td>REPLY</td><td>ACCEPTED</td><td>1564482f714f4c73aae2d30564f43ed7</td></tr><tr><td>3</td><td>SENT</td><td>WAITING</td><td>464c06454c554f0fa2bfd5666016097c</td></tr><tr><td>4</td><td>REPLY</td><td>ACCEPTED</td><td>464c06454c554f0fa2bfd5666016097c</td></tr><tr><td>5</td><td>SENT</td><td>WAITING</td><td>c4a318619b644dfe893f283911626eec</td></tr><tr><td>6</td><td>REPLY</td><td>ACCEPTED</td><td>c4a318619b644dfe893f283911626eec</td></tr><tr><td>7</td><td>SENT</td><td>WAITING</td><td>9f322ad2e4e04875b695af6c1141ad70</td></tr><tr><td>8</td><td>REPLY</td><td>ACCEPTED</td><td>9f322ad2e4e04875b695af6c1141ad70</td></tr><tr><td>9</td><td>END</td><td>COMPLETED</td><td></td></tr></table></div>
<p>Record SHA-256: df2c25b4f0e5e9debbd9fbb3be4931354b259181be5a9ebe664da0665762fb0d</p></details></main></body></html>
~~~~~

## runs/m6/classes/visit/events.jsonl

~~~~~jsonl
{"event_sha256":"add1054f7d921bd812b6794ce2a11b8e77517721e5931f7576973dba75a2190d","index":0,"operation":"START","payload":{"class":"002","label":"OFFLINE/SYNTHETIC","max_rejected":3,"puzzle_commitment":"ee102ddcfc14569903d30cff6b25db1bd9341e3fab362921320c4e81559ebaa7","student":"happy","turns":4},"payload_sha256":"76763ea1c0d741489d3c1749527d7016ce07015a23eb436def257375e7e25ce5","prior_sha256":"0000000000000000000000000000000000000000000000000000000000000000","run_id":"class-002","status":"RUNNING","utc":"2027-01-02T04:25:25.063+00:00"}
{"event_sha256":"02e4f2b5dcb3f155fffa39298cd091968bd71d877484baefd483797f11d40185","index":1,"operation":"SENT","payload":{"event":{"data":{"class":"002","lesson":"Probe 0 and 1 before you answer. The output at 0 is the starting amount. The change from 0 to 1 is the step. Answer = starting amount + step x input.","observation":"Your puzzle. Hidden integer mapping. Probe inputs -10..10. Answer with the output for input 25.","teacher_example":{"puzzle":"Hidden integer mapping. Probe inputs -20..20. Answer with the output for input 41.","steps":[{"action":"probe","argument":"0","result":"output=7"},{"action":"probe","argument":"1","result":"output=10"},{"action":"answer","argument":"130","result":"answer correct"}]},"turn":1,"turns_left":4},"id":"1564482f714f4c73aae2d30564f43ed7","source":"wondertank-classroom","target":"happy","time":"2027-01-02T04:25:25.068+00:00","type":"class-turn","version":"1.0"}},"payload_sha256":"dc692ec789d59ccbcbe781ebc1c17bd84a7ffbe4c184c255f435009763e9e6f7","prior_sha256":"add1054f7d921bd812b6794ce2a11b8e77517721e5931f7576973dba75a2190d","run_id":"class-002","status":"WAITING","utc":"2027-01-02T04:25:25.068+00:00"}
{"event_sha256":"a8384c2254693d61f5ff96b70326535f2dd68706698c42f4e3179169f06cc1f4","index":2,"operation":"REPLY","payload":{"raw":"{\"version\": \"1.0\", \"id\": \"synthetic-reply-1\", \"replyTo\": \"1564482f714f4c73aae2d30564f43ed7\", \"source\": \"happy\", \"target\": \"wondertank-classroom\", \"type\": \"probe\", \"time\": \"2027-01-01T00:00:00Z\", \"data\": {\"argument\": \"1\"}}","raw_sha256":"bfc5340cecd8d396c0f370a23182fd7aaaeade8add58ff1a2d0714421dce6d2e","rejection":null,"reply_to":"1564482f714f4c73aae2d30564f43ed7","turn":{"action":"probe","argument":"1","result":"output=5"}},"payload_sha256":"733d6294aeb5c558916a8565c041b01f791219ec26e726540ef9bb8095a1733a","prior_sha256":"02e4f2b5dcb3f155fffa39298cd091968bd71d877484baefd483797f11d40185","run_id":"class-002","status":"ACCEPTED","utc":"2027-01-02T04:25:25.071+00:00"}
{"event_sha256":"5018e2420f6b583185612c37a858a4553b41c923d76ef53de833e58f0aca21fb","index":3,"operation":"SENT","payload":{"event":{"data":{"class":"002","observation":"output=5","turn":2,"turns_left":3},"id":"464c06454c554f0fa2bfd5666016097c","source":"wondertank-classroom","target":"happy","time":"2027-01-02T04:25:25.073+00:00","type":"class-turn","version":"1.0"}},"payload_sha256":"92b5d6501760186200dbafaef76da084dee4218b3853bb762755596f7eec7a9d","prior_sha256":"a8384c2254693d61f5ff96b70326535f2dd68706698c42f4e3179169f06cc1f4","run_id":"class-002","status":"WAITING","utc":"2027-01-02T04:25:25.073+00:00"}
{"event_sha256":"99e9b4d327f418ec9f22650b975e15ea91977e5b34eba7b8ba8fae880fe71479","index":4,"operation":"REPLY","payload":{"raw":"{\"version\": \"1.0\", \"id\": \"synthetic-reply-2\", \"replyTo\": \"464c06454c554f0fa2bfd5666016097c\", \"source\": \"happy\", \"target\": \"wondertank-classroom\", \"type\": \"answer\", \"time\": \"2027-01-01T00:00:00Z\", \"data\": {\"argument\": \"125\"}}","raw_sha256":"0540a420ec3243fb2295beb87f067c1b4ce5ab01fd3797b19cdd29569181da5c","rejection":null,"reply_to":"464c06454c554f0fa2bfd5666016097c","turn":{"action":"answer","argument":"125","result":"answer incorrect"}},"payload_sha256":"c3ddd50f585e82ac4266b028fa21129cd816f3e322c13aa764301e35063d6533","prior_sha256":"5018e2420f6b583185612c37a858a4553b41c923d76ef53de833e58f0aca21fb","run_id":"class-002","status":"ACCEPTED","utc":"2027-01-02T04:25:25.075+00:00"}
{"event_sha256":"69014a0927eb6a464c5f6aa4cd83dab991567c5f1b76ea8f2952b177929eebe5","index":5,"operation":"SENT","payload":{"event":{"data":{"class":"002","observation":"answer incorrect","teacher":"You answered after 1 look. The machine can have a starting amount and a step, and you need two looks to tell them apart.","turn":3,"turns_left":2},"id":"c4a318619b644dfe893f283911626eec","source":"wondertank-classroom","target":"happy","time":"2027-01-02T04:25:25.077+00:00","type":"class-turn","version":"1.0"}},"payload_sha256":"88fe4da99541418f72389085625f7693b4ec6f144c0f732eb205de14d84cddc1","prior_sha256":"99e9b4d327f418ec9f22650b975e15ea91977e5b34eba7b8ba8fae880fe71479","run_id":"class-002","status":"WAITING","utc":"2027-01-02T04:25:25.077+00:00"}
{"event_sha256":"8fa485e3df327c0d1141be7b2a520bc631f7ea97a86fba70288c94edcf6d58bb","index":6,"operation":"REPLY","payload":{"raw":"{\"version\": \"1.0\", \"id\": \"synthetic-reply-3\", \"replyTo\": \"c4a318619b644dfe893f283911626eec\", \"source\": \"happy\", \"target\": \"wondertank-classroom\", \"type\": \"probe\", \"time\": \"2027-01-01T00:00:00Z\", \"data\": {\"argument\": \"0\"}}","raw_sha256":"792a7253dc362fe80fb0fd4343247136411722ad9654bfcbf1852196e1029b15","rejection":null,"reply_to":"c4a318619b644dfe893f283911626eec","turn":{"action":"probe","argument":"0","result":"output=9"}},"payload_sha256":"29e0d0794971a6956b57f054d75e44c1d2709851d11fb1768d25a2b95db68940","prior_sha256":"69014a0927eb6a464c5f6aa4cd83dab991567c5f1b76ea8f2952b177929eebe5","run_id":"class-002","status":"ACCEPTED","utc":"2027-01-02T04:25:25.080+00:00"}
{"event_sha256":"4ffb46bba879956015c04c280d07330073b2a215483b837261b6b43cd34d88cd","index":7,"operation":"SENT","payload":{"event":{"data":{"class":"002","observation":"output=9","turn":4,"turns_left":1},"id":"9f322ad2e4e04875b695af6c1141ad70","source":"wondertank-classroom","target":"happy","time":"2027-01-02T04:25:25.082+00:00","type":"class-turn","version":"1.0"}},"payload_sha256":"946ec2bd638452b6ea679abd2e911107a560adf3c901359d3e7fbfcedb95a540","prior_sha256":"8fa485e3df327c0d1141be7b2a520bc631f7ea97a86fba70288c94edcf6d58bb","run_id":"class-002","status":"WAITING","utc":"2027-01-02T04:25:25.082+00:00"}
{"event_sha256":"0315880f15ea88c08aea56538eb88789f0d44a6d6dd126f1818824332fc34917","index":8,"operation":"REPLY","payload":{"raw":"{\"version\": \"1.0\", \"id\": \"synthetic-reply-4\", \"replyTo\": \"9f322ad2e4e04875b695af6c1141ad70\", \"source\": \"happy\", \"target\": \"wondertank-classroom\", \"type\": \"answer\", \"time\": \"2027-01-01T00:00:00Z\", \"data\": {\"argument\": \"-91\"}}","raw_sha256":"caf3957a0c3d9bce0611ef67c120118d955399368a1bcabcfcefdaec6635152e","rejection":null,"reply_to":"9f322ad2e4e04875b695af6c1141ad70","turn":{"action":"answer","argument":"-91","result":"answer correct"}},"payload_sha256":"da770c4876e309c1c5300690d208774de4f4d5217574963fd752f16e1bbe22dd","prior_sha256":"4ffb46bba879956015c04c280d07330073b2a215483b837261b6b43cd34d88cd","run_id":"class-002","status":"ACCEPTED","utc":"2027-01-02T04:25:25.084+00:00"}
{"event_sha256":"df2c25b4f0e5e9debbd9fbb3be4931354b259181be5a9ebe664da0665762fb0d","index":9,"operation":"END","payload":{"class":"002","label":"OFFLINE/SYNTHETIC","reason":"ANSWER_VERIFIED","rejected_replies":0,"solved":true,"status":"COMPLETED","turns":4,"unanswered_message":false,"wrong_answers":1},"payload_sha256":"51a6d3515cb7bcdaa626fc5bf2dfcbdcce12d359ee4b1be264f4f33c4a0ce525","prior_sha256":"0315880f15ea88c08aea56538eb88789f0d44a6d6dd126f1818824332fc34917","run_id":"class-002","status":"COMPLETED","utc":"2027-01-02T04:25:25.086+00:00"}
~~~~~

## runs/m6/classes/wrong-message/class.html

~~~~~html
<!DOCTYPE html>
<html lang="en"><head><meta charset="utf-8"><meta name="viewport" content="width=device-width,initial-scale=1">
<meta http-equiv="Content-Security-Policy" content="default-src 'none'; style-src 'unsafe-inline'">
<title>The Wondertank: Class 002 (synthetic)</title><style>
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
</style></head><body><main>
<header><h1>The Wondertank</h1><span class="label">OFFLINE/SYNTHETIC: a stand-in student, not Happy</span></header>
<h2>Class 002</h2><p>The teacher shows one puzzle and shares a lesson. The student then gets a different puzzle, by message, and decides each move.</p>
<div class="pair"><div><div class="note card"><b>Today's lesson</b><p class="text">Probe 0 and 1 before you answer. The output at 0 is the starting amount. The change from 0 to 1 is the step. Answer = starting amount + step x input.</p></div>
<div class="tank"><div class="who"><svg viewBox="0 0 130 100" aria-hidden="true"><path d="M30 60 C26 4 104 4 100 60 Q112 92 96 90 Q90 74 84 74 Q86 96 72 92 Q70 76 64 76 Q60 96 48 90 Q52 74 44 74 Q36 92 20 88 Q32 78 30 60 Z" fill="#c9a2e8"/><g fill="#fff" stroke="#0b2b33" stroke-width="3"><circle cx="52" cy="46" r="11"/><circle cx="79" cy="46" r="11"/><path d="M63 46 h5"/></g><circle cx="54" cy="47" r="4"/><circle cx="77" cy="47" r="4"/></svg><div><h3>Teacher's example</h3><small>Hidden integer mapping. Probe inputs -20..20. Answer with the output for input 41.</small></div></div><ol><li style="--n:1"><span>1. Looks at input 0</span><b class="">machine gives 7</b></li><li style="--n:2"><span>2. Looks at input 1</span><b class="">machine gives 10</b></li><li style="--n:3"><span>3. Answers 130</span><b class="good">correct</b></li></ol></div></div>
<div class="tank" data-status="STOPPED" data-solved="none" data-turns="0" data-wrong="0" data-rejected="3" data-sent="1">
<div class="who"><svg viewBox="0 0 130 90" aria-hidden="true"><g class="fish"><path d="M34 46 L6 24 Q14 46 6 70 Z" fill="#9bd67f"/><ellipse cx="72" cy="47" rx="43" ry="27" fill="#9bd67f"/><path d="M58 50 q14 16 24 2" fill="#ffffff55"/><circle cx="94" cy="38" r="7" fill="#fff"/><circle cx="96" cy="39" r="3.4" fill="#0b2b33"/><path d="M93 52 q7 -6 14 0" stroke="#0b2b33" stroke-width="2.6" fill="none" stroke-linecap="round"/><path d="M52 17 L76 7 L100 17 L76 27 Z" fill="#0b2b33"/><path d="M100 17 v13" stroke="#f3d9a4" stroke-width="3"/></g></svg><div><h3>Stand-in student's turn</h3><small>Hidden integer mapping. Probe inputs -10..10. Answer with the output for input 25.</small></div></div><ol><li><span>Reply not used, and not scored</span><b class="bad">WRONG_REPLY_TO</b></li><li><span>Reply not used, and not scored</span><b class="bad">WRONG_REPLY_TO</b></li><li><span>Reply not used, and not scored</span><b class="bad">WRONG_REPLY_TO</b></li></ol>
<span class="result ">Stopped after too many unusable replies</span></div></div>
<div class="note" style="margin-top:18px"><b>Teacher's closing words</b><p>Class is over. Nothing more was sent.</p></div>
<p><b>What this shows:</b> the classroom can send a puzzle, match each reply to its question, score it and give feedback.
<b>What it does not show:</b> Happy or Raptor. Neither was contacted.</p>
<details><summary>Message record</summary><div class="scroll"><table><tr><th>#</th><th>Step</th><th>Status</th><th>Classroom message ID</th></tr><tr><td>0</td><td>START</td><td>RUNNING</td><td></td></tr><tr><td>1</td><td>SENT</td><td>WAITING</td><td>9b6fb54927f94369a82aa5bae3c61b84</td></tr><tr><td>2</td><td>REPLY</td><td>REJECTED</td><td>9b6fb54927f94369a82aa5bae3c61b84</td></tr><tr><td>3</td><td>REPLY</td><td>REJECTED</td><td>9b6fb54927f94369a82aa5bae3c61b84</td></tr><tr><td>4</td><td>REPLY</td><td>REJECTED</td><td>9b6fb54927f94369a82aa5bae3c61b84</td></tr><tr><td>5</td><td>END</td><td>STOPPED</td><td></td></tr></table></div>
<p>Record SHA-256: 146457ccd804cbe351ee9dc9cfc4a1f931f452d68733552d0b20d9b11730130e</p></details></main></body></html>
~~~~~

## runs/m6/classes/wrong-message/events.jsonl

~~~~~jsonl
{"event_sha256":"f38e730cbc61a15c4c20fe75e7bf6e5762ed73a4363f32967e15bffbde4e3a03","index":0,"operation":"START","payload":{"class":"002","label":"OFFLINE/SYNTHETIC","max_rejected":3,"puzzle_commitment":"ee102ddcfc14569903d30cff6b25db1bd9341e3fab362921320c4e81559ebaa7","student":"happy","turns":4},"payload_sha256":"76763ea1c0d741489d3c1749527d7016ce07015a23eb436def257375e7e25ce5","prior_sha256":"0000000000000000000000000000000000000000000000000000000000000000","run_id":"class-002","status":"RUNNING","utc":"2027-01-02T04:25:25.157+00:00"}
{"event_sha256":"e29946694ef762a1381b0ba56c05774ed2229e56872ffdbea3cd9235f4829083","index":1,"operation":"SENT","payload":{"event":{"data":{"class":"002","lesson":"Probe 0 and 1 before you answer. The output at 0 is the starting amount. The change from 0 to 1 is the step. Answer = starting amount + step x input.","observation":"Your puzzle. Hidden integer mapping. Probe inputs -10..10. Answer with the output for input 25.","teacher_example":{"puzzle":"Hidden integer mapping. Probe inputs -20..20. Answer with the output for input 41.","steps":[{"action":"probe","argument":"0","result":"output=7"},{"action":"probe","argument":"1","result":"output=10"},{"action":"answer","argument":"130","result":"answer correct"}]},"turn":1,"turns_left":4},"id":"9b6fb54927f94369a82aa5bae3c61b84","source":"wondertank-classroom","target":"happy","time":"2027-01-02T04:25:25.163+00:00","type":"class-turn","version":"1.0"}},"payload_sha256":"b58cfc6b16cce5f2bad7c51376a91e3e33846c966d1eda420f2bfd7b24e3479d","prior_sha256":"f38e730cbc61a15c4c20fe75e7bf6e5762ed73a4363f32967e15bffbde4e3a03","run_id":"class-002","status":"WAITING","utc":"2027-01-02T04:25:25.163+00:00"}
{"event_sha256":"332b8ab4489f009bdc2b4d5408f007273eeffada3bc3fdff47000be782ab0a42","index":2,"operation":"REPLY","payload":{"raw":"{\"version\": \"1.0\", \"id\": \"synthetic-reply-1\", \"replyTo\": \"a-different-message\", \"source\": \"happy\", \"target\": \"wondertank-classroom\", \"type\": \"answer\", \"time\": \"2027-01-01T00:00:00Z\", \"data\": {\"argument\": \"-91\"}}","raw_sha256":"25226bdb727ad441e246fe055c36f2852f4644066dab5094ec4c3f3e8f8084fa","rejection":"WRONG_REPLY_TO","reply_to":"9b6fb54927f94369a82aa5bae3c61b84"},"payload_sha256":"b56f5c3ff630218e4c13a332f369a4da114b41ca9efdaa1480dfd36bf552baa5","prior_sha256":"e29946694ef762a1381b0ba56c05774ed2229e56872ffdbea3cd9235f4829083","run_id":"class-002","status":"REJECTED","utc":"2027-01-02T04:25:25.165+00:00"}
{"event_sha256":"4c9fe48a2a88faf1f70e0ae7dd093c403cc0aa0ca3fe427e6e1201da9fb04cf3","index":3,"operation":"REPLY","payload":{"raw":"{\"version\": \"1.0\", \"id\": \"synthetic-reply-2\", \"replyTo\": \"a-different-message\", \"source\": \"happy\", \"target\": \"wondertank-classroom\", \"type\": \"answer\", \"time\": \"2027-01-01T00:00:00Z\", \"data\": {\"argument\": \"-91\"}}","raw_sha256":"0ea8ddd14b170c6e65f78f1ea862ca3f41d2d1e247548a2b67c2875d344e05d2","rejection":"WRONG_REPLY_TO","reply_to":"9b6fb54927f94369a82aa5bae3c61b84"},"payload_sha256":"beed7001e1c13b8c6e6e85f114dc2c9fdf3b2aeb4961f3b8f2d2d6b82772addf","prior_sha256":"332b8ab4489f009bdc2b4d5408f007273eeffada3bc3fdff47000be782ab0a42","run_id":"class-002","status":"REJECTED","utc":"2027-01-02T04:25:25.167+00:00"}
{"event_sha256":"81f6ef8f585d7e96190eb1d4168ca24f37bb78f6ca6f9dfe37aec5d42df5c47c","index":4,"operation":"REPLY","payload":{"raw":"{\"version\": \"1.0\", \"id\": \"synthetic-reply-3\", \"replyTo\": \"a-different-message\", \"source\": \"happy\", \"target\": \"wondertank-classroom\", \"type\": \"answer\", \"time\": \"2027-01-01T00:00:00Z\", \"data\": {\"argument\": \"-91\"}}","raw_sha256":"9c037105cdcd9ad52633e56b088194679481c6f3acdad2f09f9553e4a6acc09c","rejection":"WRONG_REPLY_TO","reply_to":"9b6fb54927f94369a82aa5bae3c61b84"},"payload_sha256":"a50b5730003098e1c30eeff6e2003513560d1b109a8765dec72e7e66e4f73cac","prior_sha256":"4c9fe48a2a88faf1f70e0ae7dd093c403cc0aa0ca3fe427e6e1201da9fb04cf3","run_id":"class-002","status":"REJECTED","utc":"2027-01-02T04:25:25.169+00:00"}
{"event_sha256":"146457ccd804cbe351ee9dc9cfc4a1f931f452d68733552d0b20d9b11730130e","index":5,"operation":"END","payload":{"class":"002","label":"OFFLINE/SYNTHETIC","reason":"TOO_MANY_REJECTED_REPLIES","rejected_replies":3,"solved":null,"status":"STOPPED","turns":0,"unanswered_message":true,"wrong_answers":0},"payload_sha256":"69feffbb420473511cb0101cadfdb81a6d46ab173e621cfdc36d4b45f6b2feba","prior_sha256":"81f6ef8f585d7e96190eb1d4168ca24f37bb78f6ca6f9dfe37aec5d42df5c47c","run_id":"class-002","status":"STOPPED","utc":"2027-01-02T04:25:25.171+00:00"}
~~~~~

## classroom_fixture.json

~~~~~json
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
~~~~~
