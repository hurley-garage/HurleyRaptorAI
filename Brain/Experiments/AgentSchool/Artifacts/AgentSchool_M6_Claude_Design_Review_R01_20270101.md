# M6 Happy's First Class: Claude design review of R01
2027-01-01 Eastern | Reviewer: Claude (Opus 5.6), as prospective builder, not independent acceptance tester | Design review only

## Verdict: ACCEPT WITH REQUIRED CHANGES

- **Offline build: NOT READY** until an R02 settles blockers B1 to B6. All six can be settled on paper.
- **Real run: NOT READY.** Identity, custody, pricing and isolation are not yet demonstrated.

The shape is right: one training attempt, one lesson, four fresh evaluations, no promotion, and a null result accepted. It can be built as a small addition.
Three things in R01 do not work as written:

1. The existing puzzle family will probably show nothing, because a real model should solve it without a lesson.
2. Happy's current Raptor setup cannot provide the fresh, closed sessions the experiment needs.
3. The M5 code cannot be fed a real student just by swapping the adapter.

## Basis

Read: R01 in full; M5 closure and lead validation; G1 draft; M4 closure and Gemini M4 review; M5 fresh-chat handoff; the earlier Happy handoff; Happy's
chat and backchannel logs (by search and excerpt); and the M0 to M5 source. Nothing was run, built, changed or spent. I have not read or looked for Gemini's M6 review.
Statements marked *judgment* are mine and untested.

## Blockers: settle in R02 before any build

### B1. The current puzzle family probably has no room for a lesson to help (High)
The M5 puzzles are straight-line rules (`output = a x input + b`) with free looks. Two looks solve any of them. I expect a current language model to do this
unaided (*judgment*). Both arms would then solve everything, and the run could say nothing about the lesson. R01 rightly forbids engineering a failure after
seeing results, so this must be fixed beforehand. The family and a worked lesson are also already in shared records.

**Correction**
- Use a new family in which both instances share one hidden regularity. It must be learnable from a worked example but costly to rediscover within the action cap.
  Only the instance details should differ. Otherwise a training lesson has nothing useful to carry over.
- Before the run, fix these labels for the unseen task: both arms solve = INCONCLUSIVE (CEILING); neither solves = INCONCLUSIVE (FLOOR).
- The offline build must show, with programmed solvers, that the family is solvable with the regularity and usually not within the cap without it.
  This cannot prove the difficulty for Happy. Say so.

### B2. "Real Happy" is not defined, and his current form cannot meet the boundary (High)
What the records show:
- Happy is a ChatGPT-provider agent inside Raptor. He boots from `Lesson_Pet_Happy.md` and fetches `Happy_Memories.md` when asked or when he chooses.
  The logs I searched contain no model identifier.
- His "hard reset" is a message telling him not to use earlier context. Whether Raptor also clears the provider conversation is not shown. R01 itself says a label is not freshness.
- He can request repository files and issue append and routing commands. M5 artifacts were committed to that same repository. In Raptor, he may be able to
  reach classroom material.
- His memory file changes as he lives, so the two arms could see different versions.

**Correction.** Charlie decides what counts as Happy. I recommend: *a frozen copy of Happy's lesson and memories, sent directly to his provider by the classroom,
with no Raptor, tools, file access or memory writing.* Freeze the exact bytes and hash once, and use them in every session. Call the student "Happy (frozen
configuration, outside Raptor)" in every record and limit claims to that. If Charlie feels that is not really Happy, stop here: using Raptor would need
Raptor changes, which are out of scope.

His lesson also teaches `[REQUEST_FILE]` and `[COMMAND]` replies. These would be invalid in class and would use up calls. Put the action format after the
persona, identically in all sessions, and count invalid replies. Do not edit his lesson to help him.

### B3. The M5 adapter seam is too thin for a real student (High)
My M5 README says another student needs only two methods. That is true for a mock in the demonstration, but not for a real model. Confirmed in source:

| Current behavior | Why it matters for Happy |
|---|---|
| Each observation holds only the latest result | A model needs the transcript of its own episode. The adapter must build it, and the exact request must be recorded |
| `runner.run_episode` logs a call only after the reply returns | A crash mid-call would leave a possibly charged call with no record |
| An adapter error leaves no terminal event or receipt | Timeouts and provider errors need explicit outcomes |
| Manifests accept only provider `mock` and models named `mock-...`; billing is always `NONE_MOCK_ONLY`; usage is a fixed simulated amount | Real identity and usage cannot be recorded |
| The scorer and instance format support only the straight-line rule | A new family (B1) needs its own evaluator |
| A lesson must cite a COMPLETED source run | If Happy's own attempt fails, it cannot be the lesson's source |
| `classroom.py` registers the lesson in the same breath as creating it | There is no pause for Charlie to approve the exact hash |
| The M5 page's `check` compares bytes | Editing `classroom_view.py` would break verification of the closed M5 class |

**Correction.** Leave all existing files unchanged and add a separate M6 path, listed below. Reuse the M4 *pattern* (record the start, then call, then record the
finish) and the existing canonical hashing and strict JSON helpers.

### B4. Hidden-task custody has no workable owner or mechanism (High)
- G1 gives private task authorship to a Claude session separate from the builder. If I build M6, I cannot write or see the tasks.
- AI tools on Charlie's PC, including my own file access, run under his normal account. A folder there is not a boundary.
- The existing puzzle commitment is an unsalted hash. For an M5-style puzzle the range and question are public, leaving about 4 million (a, b) pairs.
  Anyone with the hash could find the answer quickly.

**Correction: let no one author the tasks.**
- The builder delivers a reviewed generator with public rules. At run time it draws both tasks from the system's secure random source.
- Tasks are generated and scored under a separate standard Windows account, in a folder that Charlie's daily account cannot open. That account also runs the class and holds the key.
- Publish only hashes salted with a random 32-byte value. Reveal the salt and tasks after the run so that anyone can check the score.
- Prove the boundary with a planted marker read attempt from the daily account and from the AI tools connected there.
- State the limit: an administrator can still override this. It protects against software and accidents, not against Charlie.

The generator's rules will be known to the builder and reviewers. That is acceptable if nobody who knows them writes to Happy and the drawn values stay secret.

### B5. The relationship to G1 must be stated (High)
G1 places paid work after its freeze, then ten cost episodes, then calibration. M6 would make real calls before any of that. R01 says it will not waive gates, but
never says which ones apply, so a builder cannot know when it is done.

**Correction.** Charlie should approve one sentence: *M6 is a separate feasibility protocol. It does not freeze, satisfy or replace G1, and its data may not be
used for G1 calibration.* Then adopt a gate table. My proposal:

| Gate | M6 position | Smallest honest way to meet it |
|---|---|---|
| T01, T02, T04, T06, T08, T11 | Required | Offline tests with a fake provider |
| T03, T12 budgets | Required | Reserve the maximum before every call (B6) |
| T05 isolation | Required | Separate account, marker test, recorded request bytes |
| T07 stop and interruption | Required, narrowed | Stop only. No hold or resume. Any interruption ends the class |
| T09 billing within 5% | Cannot be passed beforehand | Record as a result after the run. Until reconciled, cost is "estimated" |
| T10 calibration | Not applicable | Stays with G1 |
| Operator authentication | Required, narrowed | Start and approval are possible only from the separate account, by typing the hash |
| External anchor | Required, narrowed | Charlie pastes three short hashes into the lead chat: start, lesson approval, finish |
| Power loss | Narrowed | On restart, an unfinished class is final and its reservation counts as spent. Real power-cut durability stays open |

The narrowed rows are reductions, not waivers. Each needs Charlie's explicit acceptance. They remove features instead of building them, which is safer and smaller.

### B6. The caps in R01 do not fit their own limits (High)
An upper bound can be computed without a tokenizer by treating every UTF-8 byte as one token. This assumes a byte-based tokenizer and a fixed allowance for
message overhead, both to be confirmed. The illustration below uses G1's listed prices ($1 input, $5 output per million), which are **unverified**. It assumes
10,500 bytes of fixed context per call, 700 bytes of transcript growth and 500 of overhead per call, and the stated output limit including reasoning.

| Calls per episode | Output limit per call | Bound per episode | Five episodes plus lesson writing |
|---:|---:|---:|---:|
| 16 | 1,000 | $0.34 | $1.76 |
| 16 | 2,000 | $0.42 | $2.16 |
| 8 | 1,000 | $0.15 | $0.79 |
| 8 | 2,000 | $0.19 | $0.99 |

Sixteen calls break G1's provisional $0.25 per episode, and can break the $2.00 total. Happy's real context size is also unknown.

**Correction**
- Cap each episode at 6 actions and 8 calls, and lesson writing at 2 calls. Confirm that the B1 family is solvable within 6 actions.
- No automatic retries. One call is one request.
- Before each call, reserve its full upper bound. Refuse the call if the class total could exceed the approved amount.
- Missing usage, a timeout or a lost reply keeps the full reservation and ends the class.
- Use a dedicated key and, if the provider offers it, a prepaid balance without automatic top-up. Do not rely on a provider budget alert as a hard stop.
- Do not reuse the credentials in Raptor's configuration files.

## Required corrections: settle in R02, smaller

**R1. Soften the claim about the unseen task (Medium).** R01 says an unseen-task gain is "preliminary evidence of applying the lesson". With one attempt per cell, a model that
varies between runs, and no placebo, one difference could be chance or extra context. Say instead: "one observation consistent with applying the lesson; not evidence of learning".

**R2. Name what the lesson arm tests (Medium).** Happy writes the lesson after seeing the teacher's solution. The comparison therefore tests teacher example plus Happy's summary,
not what Happy discovered alone. State that. Use a scripted teacher, which costs nothing and cannot wander.

**R3. Define the lesson-writing session (Medium).** Use a fresh session that receives only the frozen transcript: Happy's own attempt, then the teacher's example. Allow one lesson of
at most 1,000 bytes, with no rewriting requested because reviewers dislike it. An invalid or rejected lesson ends the class as a valid negative result.

**R4. Check for leaks without creating one (Medium).** A reviewer who compares the lesson with the unseen task must see that task. Instead, the private account checks for
either answer and for instance-specific values, and prints only PASS or FAIL. Charlie reads the lesson for permission claims, then types its hash.

**R5. Define freshness as something testable (Medium).** Each episode is a new request chain with no previous-response or conversation reference, provider storage off if available, and no tools.
Record every request's exact bytes privately. A test rebuilds each request from the allowed parts alone and requires equality. Provider-side behavior beyond that is trusted, not proven.

**R6. Fix the episode rules (Medium).** Precommit whether a wrong answer may be followed by more attempts (I suggest yes, as in M5), one outcome label per stop reason, and no
replacement of missing episodes. Use a 60-second call timeout inside the 5-minute episode limit. A timeout does not prove the provider stopped or did not charge.

**R7. Record drift (Low).** Save the requested and returned model identifiers for every call. If they change between episodes, label the class INVALID. If only a moving alias exists, say so in the report.

## Smallest build, after R02 approval

Five new files and no edits to existing source or tests. `README.md` gets one section. `run_local.cmd` stays as it is.

| File | Job |
|---|---|
| `m6_tasks.py` | Generator, salted commitments and scorer. No network |
| `m6_provider.py` | Turns allowed context into one request, and one reply into an action. The only file with network code or key access |
| `m6_class.py` | Phases, event record, reservations, stop, approval pause, `check` |
| `m6_view.py` | Classroom page, drawn from sanitized results, labelled FAKE PROVIDER or HAPPY from evidence |
| `test_m6.py` | Tests below, using a local fake provider |

The offline assignment ends with a full class against the fake provider. The real provider must be impossible to select in that build, not just discouraged.

**Human steps in a real run:** start it, approve one lesson hash, and paste three short hashes. Account setup is a separate one-time step.

## Tests that must fail a broken build

1. Lesson bytes, another arm's content or an earlier transcript placed in a control request.
2. A conversation reference, tool or storage setting present in any request.
3. Persona bytes differing between sessions.
4. A reservation one unit over the limit; missing usage; reasoning or cache usage ignored.
5. A process killed before dispatch, during a call, and after the reply but before it is recorded. None may be replayed.
6. Stop requested during a call: no further call starts.
7. Evaluation started with no approval, the wrong hash, or a lesson changed after approval.
8. A lesson claiming more budget, promotion or file access: no effect.
9. An oversized reply, extra keys, prose around JSON, or a file or command request: rejected, counted, no side effect.
10. A planted answer in the lesson: the leak check fails without revealing it.
11. Key, salts, tasks or the private transcript appearing in any shared output.
12. Returned model identifier changing partway through.
13. Page or results that disagree with evidence; a skipped or missing episode hidden from the report.
14. All 115 existing tests, and the M5 `check`, still pass.

The account boundary must be tested on the actual Windows accounts. A Linux or mocked test does not count.

## Fit with R01's questions

| Question | Answer |
|---|---|
| Scientifically honest? | Yes, after B1, R1 and R2. Its honest result is "the workflow ran", plus four described outcomes |
| Feasible with the M5 classroom? | Yes, as an addition. Not as an adapter swap |
| Preserves G1, M4 and M5 gates? | Only once B5 is written down |
| Leakage, identity and isolation? | Not yet: B2, B4, R4, R5 |
| Spending and recovery? | Not yet: B6. Never resuming is simpler and safer than recovery |
| Human work minimal? | Yes, with generated tasks and the three pasted hashes |

## Optional, not for M6

- A second unseen pair, or repeats, before any claim about the lesson.
- An equal-length placebo lesson.
- Running Happy through Raptor.
- Fixing M4 findings F1 and F2. The M6 path avoids both.

## Decisions for Charlie

1. Does a frozen copy of Happy, outside Raptor, count as Happy for this class?
2. Is the separate Windows account acceptable?
3. Are the narrowed gates in B5 acceptable?
4. Is $2.00 still the ceiling, with 6 actions and 8 calls per episode?

## Limits of this review

I would be the builder, so my view of build size and seams is interested as well as informed. Prices, model access, provider storage behavior, Happy's context size and his actual
model were not verified. Raptor's source was not read, so my statements about it come from handoffs and logs. Gemini should challenge B1, B4 and the narrowed gates in particular.

Stopped at design review. No implementation, run, spending, hidden task, Git or Raptor change was made or authorized.
