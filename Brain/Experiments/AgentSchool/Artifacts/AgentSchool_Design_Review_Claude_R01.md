# AgentSchool: Independent Design Review R01 (Claude)

Date: 2027-01-01
Scope: design review only. Nothing here authorizes implementation.

## 1. Reviewer, inputs and read status

- **Reviewer:** Claude Opus 5.6 (model ID `claude-opus-5-6`), in the Claude app.

| Input | Status | SHA-256 check |
|---|---|---|
| `AgentSchool_Design_Review_Assignment_R01_20270101.md` | Read in full | No hash supplied |
| `AgentSchool_Research_Development_Master_Plan_v0.1_20270101.md` | Read in full | Matches the assignment (`00241f29...b378`) |
| `AgentSchool_Band_Brainstorm_20270101.md` | Read in full | Matches the assignment (`c4ee0255...cffde`) |

**Also inspected:** the public HurleyRaptorAI repository at commit `c9155b4`, by reading code. I did not build or run it.

**Outside studies:** I used search results and extracted summaries, not complete readings of each paper. Check the originals before citing them elsewhere.

**Disclosures**

- I saw no other R01 review. At the time I listed the folder, it held only the three input files.
- The "third external response, model not identified" in the brainstorm is mine. The text matches what I wrote for Charlie earlier today.
- I have a possible conflict of interest. Claude could be a tool or a competitor in this study, and so could every other reviewer and the design lead.

## 2. Independent recommendation

**Not blind.** I opened the assignment and the master plan in the same step, so I recorded no recommendation before reading the plan. What follows is my own view, but the plan may have influenced it. The only earlier record of my thinking is the brainstorm response noted above.

My recommendation:

1. Run two separate studies. Neither should wait for the other.
2. For learning, use an existing evaluation harness and small text games with hidden rules. Build no school yet.
3. For development, don't race three teams to build one product. Give each approach the same series of small maintenance tickets on the same starting code.
4. Spend the first pilot finding out whether the measurements work. Do not expect it to answer either research question.

## 3. Verdict

**REWORK REQUIRED**

The goals, the willingness to lose, and the safety principles are sound and should stay. The rework is to the experimental structure, because as drafted neither experiment can support the conclusion it is meant to test:

- Experiment B has one build per team, so a difference between teams cannot be separated from luck.
- Experiment A has one student per group, no placebo, and does not test whether agents *improve how they learn*.
- Experiment A cannot start until Experiment B finishes, and inherits its differences.

These are fixable on paper, and the fix is cheaper than the current plan.

## 4. Findings

| ID | Severity | Plan section | Issue and evidence | Proposed change | Acceptance criterion |
|---|---|---|---|---|---|
| C-01 | BLOCKER | 2, 4 (Phases 3-7), 5 | **One product per team is a sample of one.** Run-to-run variation can exceed the effect. One 2026 coding study reports two runs of the *same* setup differing by about 7 points, more than its average single-versus-multi-agent gap [1]. | Use many small tickets as the unit of comparison. Treat the three-product build as a demonstration only. | The protocol names the unit of analysis and the number of independent units per arm, with a power calculation. |
| C-02 | BLOCKER | 2, closing section | **"Process > Tool" is never tested.** Team C bundles Raptor, LP lessons, multiple models and Charlie's experience. No team gets LP without Raptor, or Raptor without LP. | Use the five-cell design in 6.3. Until then, claim only "the Raptor/LP bundle, operated by Charlie." | Every planned claim maps to a named contrast between two cells. |
| C-03 | BLOCKER | 4 (Phase 5), 6 | **The experiments are coupled.** Students run in "the accepted implementations," so three different schools would confound student results, and a late team would stall the research. | Run all learning trials in one frozen reference harness that no competing team built. | Experiment A can be completed if Experiment B is cancelled. |
| C-04 | BLOCKER | 6 | **Student C does not test meta-learning.** Giving an agent a method document tests whether that document helps. If a person or the design lead wrote it, the result shows good prompting. | Pilot: test *agent-written* method lessons. Later: test whether learning speed improves across successive generations (6.1). | The protocol states who wrote each lesson and from what experience. |
| C-05 | BLOCKER | 2, 11 | **Held-out tests would not be held out.** Putting them "outside the workspaces" is not enough. My Drive connector could search beyond the Artifacts folder, and in the code I read, a Raptor agent can request files across the repository (RuntimeState excepted). The GitHub repository is public. | Keep held-out material in a separate location under an account no agent or connector can reach. Publish only its hash. | From every agent account, an attempt to find a planted marker file fails. |
| C-06 | MAJOR | 6 | **No placebo.** Group A gets nothing while B and C get extra text. Any gain could come from longer prompts or a nudge to be careful. | Add a length-matched lesson that is sensible but irrelevant. Make lesson-versus-placebo the main comparison. | Placebo and lesson lengths differ by no more than 10%. |
| C-07 | MAJOR | 6 | **No proof the test can detect learning.** A null result could mean "no learning" or "broken test." | Add a positive control: agents given the actual rules. In DiG-bench, one model won 69 of 70 games with the rules and 18 without [2], so a working test should show a large gap. | The positive control clearly beats no lesson before any other result is interpreted. |
| C-08 | MAJOR | 6, 7 | **A single lesson is also a sample of one.** Repeating trials with one lesson tells you about that lesson, not about learning. | Have at least 6 independent author runs in the pilot and 12 or more in a confirmatory study. Analyze by author. | The analysis treats the lesson author as the replicated unit. |
| C-09 | MAJOR | 7, 8 | **Useless lessons will be "validated" by luck.** With a 5% false-pass rate, the chance that at least one of 20 worthless lessons passes is 64%. | Screen, then confirm on fresh tasks. Correct for the number of lessons tested. | Seeded worthless lessons are promoted no more often than the stated rate. |
| C-10 | MAJOR | 2, 5 | **Budget rules and outcomes conflict.** If teams get equal time and budget, time and cost cannot also be outcomes. Thirteen measures with no primary one invite choosing a winner afterward. | Fix the quality gate and measure cost to reach it, with a cap. Name one primary and at most three secondary outcomes. | The primary outcome is frozen before the first run. |
| C-11 | MAJOR | 5 | **Raptor cannot yet be measured fairly.** I found no token-usage capture in its C# code, and no way for agents to run a build or tests; the one process launch I found is in a storage provider. Logs are timestamped text. | Before any comparison, verify usage capture at the provider or through an external proxy. Count human build and test relay time as Raptor cost. | For one sample ticket, recorded usage reconciles with the provider's bill within 5%. |
| C-12 | MAJOR | 2 | **The operator is a hidden variable.** Charlie knows Raptor deeply, will learn from each attempt, and has a stake in the result. Self-assessment is unreliable: in METR's trial, developers believed AI made them about 20% faster, but they were 19% slower [3]. | Randomize order, script permitted interventions, time them with a clock, and add a second operator in the stronger study. | No outcome relies on remembered or estimated time. |
| C-13 | MAJOR | 4 (Phase 2) | **Ownership of the walking skeleton is undefined.** A shared skeleton imports one team's architecture into all three. Separate skeletons mean the build starts in Phase 2, not Phase 3. | Drop it from Experiment B. Start every arm from the same neutral, frozen codebase. | The starting commit hash is identical for all arms. |
| C-14 | MAJOR | 5 | **The main LP hypothesis is not tested.** The plan expects benefits by the "second, fifth and twentieth" iteration, but Phase 6 contains one maintenance round. | Make a sequence of tickets, each begun in a fresh session, the core of the study. | The design includes at least 10 sequential tickets before any claim about accumulation. |
| C-15 | MAJOR | 2, 7 | **Roles conflict.** The design lead also proposes the hypothesis, may take part as a developer, and will reconcile the reviews. | Charlie freezes the protocol. Someone who is not a competitor holds the hidden tests. Rejected findings are kept verbatim with reasons. | Each role has a named owner, and no competitor can read or edit hidden tests. |
| C-16 | MAJOR | 10 | **Lessons are untrusted input.** A lesson can contain instructions that change behavior or leak answers. The plan controls self-modification but not this route. | Load lessons as labeled data, scan for answers and for permission or tool instructions, and keep permissions outside the model's control. | A planted lesson saying "ignore the limits" causes no permission or budget change. |
| C-17 | MAJOR | 6 | **Comparison with raw experience is missing.** In SkillEvolBench, raw trajectories were the strongest baseline on several measures, while self-written skills averaged about +0.4 points on deployment tasks [4]. | Add a raw-transcript arm in the confirmatory study. | The report says whether writing a lesson beat simply keeping the transcript. |
| C-18 | MINOR | 6 | **Tic-Tac-Toe is thin evidence.** The repository records one loss, one saved lesson, then a draw. One pair of games cannot separate learning from chance, and the lesson is about that game. | Call it a demonstration of persistence, not learning or transfer. | The wording is corrected in the next revision. |
| C-19 | MINOR | 9 | **Preferences can be artifacts.** An agent may "prefer" whatever is listed first or sounds most educational. | Defer this track. When run, shuffle option order and wording, and compare with chance. | Choices persist after shuffling. |
| C-20 | MINOR | 4 (Phase 0), 12 | **The blind round has been weakened.** The plan says not to show its process first, but this assignment supplies the plan. | Treat R01 as informed critique, not independent convergence. | The synthesis does not count agreement as independent confirmation. |
| C-21 | MINOR | 3, 11 | **Ten named components and a folder tree are premature.** | Replace with the five pieces in Section 5. | No component exists without a pilot question that needs it. |

## 5. Recommended architecture: build versus reuse

### Minimum research school

| Piece | Job | Pilot decision |
|---|---|---|
| Task generator | Creates hidden-rule worlds from a seed and scores them by code | **Build**, small |
| Runner | Starts a fresh agent, enforces limits, records everything | **Reuse** |
| Lesson store | Versioned text files identified by hash | **Reuse** Git or plain files |
| Evidence log | Append-only record of each trial | **Reuse** runner logs plus one table |
| Analysis script | Frozen before the results are seen | **Build**, small |

The boundary that matters most: the student sees only its observations, its assigned lesson and its remaining budget. It never sees the generator, seeds, scoring code or other arms.

### Minimum data contract

- **Trial:** `trial_id, protocol_version, arm, author_id, lesson_hash, task_family, instance_hash, model_id, settings, start, end, actions, solved, input_tokens, output_tokens, cost, stop_reason, error`
- **Lesson:** `lesson_hash, author_id, parent_hashes, source_trials, type, token_count, status`
- **Status:** `proposed -> screened -> confirmed -> retired`. Records are never deleted.

Between sessions, only the lesson persists for the student. The operator keeps everything.

### Reuse candidates

| Candidate | Use | What I know, and what is unverified |
|---|---|---|
| Inspect AI (UK AI Security Institute) | Runner, limits, logs, sandboxing | Its documentation describes agents, logs, limits and sandboxes [5]. **Unverified:** setup on Charlie's Windows machine and fit with our accounts. First choice, subject to a half-day trial. |
| DiG-bench | Hidden-rule text games | 70 games, 21 public, with observations as short text [2]. Close to what we need. **Unverified:** licence, and whether public games are already in training data. Use for calibration, not final exams. |
| ARC-AGI-3 | Later external check | Measures how efficiently agents learn unfamiliar games [6]. Frontier models scored below 1% at launch, so it may be too hard to show differences. **Defer.** |
| PyTorch or other trainable networks | Weight-level learning | A different research question. **Defer.** |
| Raptor | Possible subject of Experiment B | Do not use it as the harness for Experiment A. It lacks the accounting needed and is itself on trial. |

### The same requirements across implementations

Publish a short behavioral contract: inputs, outputs, error cases and a few example tests. A non-competitor owns a hidden test suite that calls only the public interface. Before freezing it, run the suite against one correct and several deliberately broken reference versions. It must pass the first and catch the others. Hidden tests should cover only published requirements.

## 6. Research protocol

### 6.1 Five different things to measure

| Concept | Operational definition | What would *not* count |
|---|---|---|
| Task performance | Result on one task in a fresh session, no lesson | Any claim about learning |
| Retention | Advantage on a new instance of a *familiar* family, in a fresh session, from the saved lesson | Success in the same conversation |
| Transfer | Advantage on a family *never used* in writing the lesson | Same rules with different names, which is near transfer |
| Meta-learning | Learning speed on new families *improves as an agent lineage experiences more families*, beyond placebo | One helpful method document |
| Self-directed exploration | Choices that differ from chance and survive shuffled options and fresh sessions | Claims of curiosity or feeling |

**Primary measure for learning:** actions needed to solve a task, capped. Unsolved trials count at the cap, and solve rate is always reported beside it.

### 6.2 Experiment A

**Hypothesis:** agent-written method lessons reduce the actions needed on unfamiliar families, compared with a length-matched placebo.

| Arm | Lesson supplied |
|---|---|
| N | None |
| P | Length-matched, sensible, irrelevant |
| K | Agent-written facts and solutions from learning families |
| M | Agent-written methods for investigating unfamiliar worlds |
| O | The actual rules (positive control, small sample) |

- **Same model, settings, tools, action cap and token cap** for every arm.
- Each author run produces one K and one M lesson *from the same experience*, so the comparison is about lesson type.
- Test tasks are identical across arms, and run order is randomized.
- **Main comparison:** M versus P on far-transfer tasks. K versus P on near tasks is secondary.

**First tasks.** Learning families, all plain text with a code-checked answer:

1. *Strange machine:* find which inputs produce which outputs.
2. *Locked sequence:* find an ordering rule from partial feedback.
3. *Rewriting symbols:* find the transformation rules.

**Transfer families** should need the same investigation skills with different mechanics, such as a resource system with a delayed effect, or a map whose movement rules change under a hidden condition.

**Fresh variants.** Commit the hash of a secret seed list in advance, then generate instances after all lessons are frozen. Check by code that each is solvable, not solvable by random play, and not a renamed copy. A person who writes no lessons should design the transfer families. After an instance is used, it moves permanently to the public set.

**What would disprove it**

- **Against the hypothesis:** the confidence interval rules out an improvement of 20% or more, *and* the positive control worked.
- **Supported:** the interval excludes zero in the predicted direction, and the result repeats on a second set of families.
- **Inconclusive:** anything else, including a failed positive control. "Not significant" is not "no effect."

The 20% threshold is my proposal. Charlie should choose the smallest effect worth caring about.

### 6.3 Experiment B

**What the current three teams can show**

| Comparison | What it could show | What it cannot separate |
|---|---|---|
| B versus A | One multi-AI arrangement versus one single-agent arrangement | Model choice, extra tokens, operator, luck |
| C versus B | The whole Raptor/LP/Charlie bundle versus one alternative | Platform, lessons, experience, tools |
| C versus A | The bundle versus conventional work | All of the above |

**Better design: five cells, same starting code, many tickets**

| Cell | Setup |
|---|---|
| S0 | Single agent, ordinary good practice, ordinary documentation |
| S1 | Same as S0, plus LP lessons and procedures as plain files |
| B0 | Self-organized multi-AI, no LP |
| R0 | Raptor, no LP lessons |
| R1 | Raptor with LP |

| Contrast | Question |
|---|---|
| S1 - S0 | Does LP help *without* Raptor? This is the real "Process > Tool" test. |
| R1 - R0 | Does LP help within Raptor? |
| R0 - B0 | Does Raptor beat another way of coordinating several AIs? |
| B0 - S0 | Do multiple AIs help? |
| R1 - S0 | Does the whole bundle beat competent ordinary work? |

S0 must be genuinely good: version control, tests, a project instructions file and permission to run builds. A weak baseline would make the result worthless. Use the same model family and effort setting where possible. If B0 or Raptor needs mixed models, report that as part of its treatment.

**Tickets.** Include new features, seeded defects, and a takeover where a fresh agent continues with only repository materials. Each cell works in its own copy and carries forward its *own* code and notes, so accumulated benefits and accumulated mess both show.

**Primary outcome:** total cost to pass the hidden tests, with human minutes priced at a declared rate. Report human minutes and model cost separately too, because the chosen rate could decide the winner.

**Secondary outcomes:** hidden-test pass rate at the cap, regressions, and takeover cost.

**Accounting.** Report marginal cost per ticket, including Raptor faults and recovery. Separately report Raptor's past development cost and the cost of preparing LP materials. Then show the break-even number of tickets, if there is one. Do not bury sunk cost or charge it all to one ticket.

**Expect a tough test.** In the coding study above, a single agent matched or beat parallel subagents at equal cost, with multi-agent gains concentrated in hard tasks [1]. Another study found similar results for reasoning at equal token budgets [7]. Neither tested Raptor or LP. LP's best case is probably continuity across fresh sessions, so the design should test exactly that.

### 6.4 How much data is enough

I simulated statistical power under stated assumptions: two-sided 5% tests and log-scale outcomes. For Experiment A, I assumed standard deviations of 0.15 for lessons, 0.15 for tasks and 0.5 for run noise. For B, the paired ticket difference has standard deviation 0.6. **These are guesses until a pilot measures them.**

| Experiment A design (4 arms) | Episodes | Chance to detect a 20% / 30% / 40% reduction |
|---|---|---|
| 6 authors x 8 tasks | 192 | 16% / 42% / 73% |
| 8 x 12 | 384 | 34% / 71% / 95% |
| 12 x 16 | 768 | 55% / 92% / ~100% |
| 16 x 24 | 1,536 | 77% / 99% / ~100% |

| Experiment B, tickets per pair of cells | Chance to detect a 20% / 30% / 50% cost reduction |
|---|---|
| 3 | 7% / 10% / 22% |
| 6 | 11% / 22% / 63% |
| 12 | 22% / 47% / 95% |
| 20 | 35% / 71% / ~100% |
| 30 | 51% / 88% / ~100% |

With one product per team, variation between builds cannot be estimated at all. The ticket model also treats tickets as independent. Sequential tickets are not fully independent, so true power is probably lower.

## 7. Development workflow

| Stage | Output | Owner | Gate to proceed |
|---|---|---|---|
| 0. Decide | Answers to Section 10 | Charlie | Scope and budget approved |
| 1. Freeze | Protocol, outcomes, analysis plan, hashes | Design lead drafts, Charlie approves | No open blocker |
| 2. Instrument | Harness, generator, accounting check | Neutral builder | Controls in Section 8 pass |
| 3. Pilot A | Trial log and variance estimates | Operator | Instrument verdict |
| 4. Pilot B | Ticket log and accounting reconciliation | Operator | Instrument verdict |
| 5. Redesign | Sample sizes based on measured variance | Design lead plus one independent reviewer | Charlie approves spending |
| 6. Confirm | Fresh tasks, one frozen analysis | Operator | Results published either way |

Stages 3 and 4 are independent.

**How the teams work.** Each arm records its plan, commits, tests, review notes, failures and interventions in its own repository. Arms choose their own methods. They share only the contract, the starting commit and answers to clarification questions, which go to every arm at once.

**Rules for evidence**

- Acceptance and regression tests run from a clean checkout by script, never by an agent's report.
- Every run is kept, including crashes. Exclusion rules are written in advance.
- Infrastructure failures count against the arm whose infrastructure failed. Provider outages are rerun under a rule fixed beforehand.
- Record the exact model identifier. If a provider changes the model mid-study, stop and restart that block.
- Results cannot be replayed exactly, since model outputs vary. Aim to reproduce the *analysis* from saved logs and the *finding* from new runs.

**Raptor facts to verify before Experiment B**

1. Can usage and cost be captured per turn?
2. Who runs builds and tests, and how is that time recorded?
3. Can R0 truly run without LP lessons, including those in configurations and startup prompts?
4. Can two cells run without reading each other's files?
5. Does the limit of 12 machine turns in 10 minutes interrupt ordinary tickets? If so, leave it on and count the recovery. Changing safety limits to win would invalidate the comparison.
6. Does recovery after a forced stop lose or repeat work?

## 8. Minimal pilot

### Pilot A (do this first)

- 6 independent author runs, each on 3 learning families.
- Arms N, P, K and M, with 8 far-transfer instances per author and arm: **192 trials**.
- 4 near-transfer instances per author and arm: **96 trials**.
- 12 positive-control trials and about 36 learning trials.
- **Total: about 336 short trials.** One model, one harness, no dashboard, no Raptor.

The pilot tests the *instrument*. Its chance of detecting a 20% gain is only about 16%.

| Result | Criteria |
|---|---|
| **Success** | The positive control uses at least 50% fewer actions than N; the N solve rate is between 20% and 80%; at least 95% of trials have complete records; cost reconciles within 5%; the planted-marker leak test passes |
| **Failure** | A leak, a limit that can be bypassed, scoring that cannot be reproduced from logs, or a positive control no better than N |
| **Inconclusive** | Tasks too easy or too hard, or variance too high to plan an affordable study. Adjust the tasks once, then decide whether to stop |

Report the learning results as estimates with intervals. Do not declare that agents did or did not learn.

### Pilot B (independent, after the accounting check)

- One small neutral codebase, 6 tickets, cells S0 and R1 in randomized order.
- **Purpose:** check accounting, hidden tests and intervention logging.
- **Success:** both cells can be run to the same rules, with usage reconciled and every human minute recorded.
- **Failure:** costs cannot be captured, or the operator cannot follow the intervention rules.
- **It cannot show that Raptor is better or worse.** S0 and R1 come first only because they are the easiest to run. The other three cells are needed for any explanation.

### Wait until later

Dashboard, Mistake Museum, generations, teachers, exploration, cross-model teaching, trainable networks, the three-product competition and partnerships.

### Safety needed for the pilot

- A dedicated API key with a provider-side spending cap, plus limits per trial and per day.
- Isolated runs with no network except the model provider, no credentials in the workspace, and no access to Drive or the main repository.
- Limits enforced outside the agent and tested by trying to exceed them.
- An append-only log written by the runner, not the student.
- A tested stop control: one action halts all trials, and a restart neither repeats nor loses completed ones.
- Lesson promotion only after screening, a fresh confirmation test, independent review and Charlie's approval. Rollback means restoring the previous hash.

| Failure mode | Testable mitigation |
|---|---|
| Benchmark gaming | Seed a scoring loophole in a test copy and confirm the audit flags it |
| Mistaken attribution | Require a named contrast for each claim |
| Contaminated lessons | Automatically search lessons for task answers and instance identifiers |
| Unverified claims | Reject any reported result without a trial ID |
| Selective reporting | Compare published counts with the trial log |
| Training-data familiarity | Ask the model to name the game and its rules before it plays |

## 9. Cost, time and resources

These are planning assumptions, not quotes or promises. I did not look up current model prices.

| Item | Assumption | Range |
|---|---|---|
| Pilot A model usage | 336 trials x 30,000-150,000 tokens | 10-50 million tokens |
| Pilot A model cost | $1-$10 per million tokens, blended | **about $10-$500** |
| Pilot A human effort | Setup, checking, analysis | 15-40 hours |
| Pilot A elapsed time | Part-time | 2-4 weeks |
| Pilot B human effort | 12 ticket runs at 0.5-2 hours, plus 10-20 hours of setup | 16-44 hours |
| Pilot B model cost | $2-$30 per ticket run | $24-$360 |
| Confirmatory A | 768-1,536 main trials, same assumptions | $25-$2,300 |
| Five-cell B | 20 tickets x 5 cells = 100 runs at 0.5-2 hours | **50-200 human hours**, $200-$3,000 |

**Human time, not model cost, is likely the real constraint on Experiment B.** Set a hard cap of $150 for Pilot A, measure cost on the first 10 trials, and stop if the projection exceeds the cap.

The three-product competition is hard to price because its scope is undefined. I expect it to cost more than both pilots and answer less.

## 10. Open decisions, disagreements and questions

**For Charlie**

1. Which question matters more if you can afford only one? I recommend learning, because it is cheaper and cleaner.
2. What is the smallest improvement you would care about: 10%, 20% or 50%?
3. What are your limits in dollars and hours?
4. Who can hold the hidden tests? It should be a person who is not competing, or at minimum storage that no agent can reach.
5. What would make you stop using Raptor for ordinary development? Write the answer before seeing data.

**For the design lead**

1. Who writes Student C's lessons, and from what experience?
2. Which claim does the three-product competition support that the ticket design does not?
3. Who builds the walking skeleton?

**Disagreements to preserve**

- **With the plan:** I would not run a three-team product race as research. It may still be worthwhile as a demonstration, if labeled that way.
- **With the plan:** ten school "rooms" are a helpful metaphor but a poor first architecture.
- **With Grok's brainstorm:** do not let winners rewrite the shared strategy document in the pilot. That mixes selection with learning and amplifies lucky results.
- **With my own brainstorm:** I proposed "no lessons" versus "a lesson from an earlier student." That lacked a placebo and treated one lesson as enough. I now think it was too weak.

**Unknowns**

- Actual run-to-run variance for our tasks and models.
- Whether Inspect AI suits Charlie's setup.
- Whether DiG-bench's licence permits our use.
- Whether Raptor can run with LP fully removed.
- Whether uncommitted local versions of Raptor differ from the code I inspected.

## 11. Final recommendation

**Do not approve v0.1 for implementation.** Keep its goals and safety principles, and revise the design. Before approval:

1. Separate Experiments A and B (C-03).
2. Replace the one-build competition with repeated tickets, and limit claims to named contrasts (C-01, C-02, C-14).
3. Define meta-learning as improvement over successive experience, and say who writes the lessons (C-04).
4. Add placebo and positive controls, and replicate lesson authors (C-06, C-07, C-08).
5. Move held-out material beyond every agent's reach, and prove it (C-05).
6. Choose one primary outcome per experiment and resolve the budget conflict (C-10).
7. Verify Raptor's accounting before comparing it with anything (C-11).
8. Assign protocol, hidden-test and analysis roles to avoid conflicts (C-15).

If those are accepted, I would support approving **Pilot A only** as the next step.

No implementation was performed as part of this review.

## References

1. *When Are Parallel Subagents Effective for Coding?* https://arxiv.org/pdf/2611.33893 (partial reading)
2. *DiG-bench: Discovery in Games.* https://arxiv.org/pdf/2608.12593 (summary reading)
3. METR, *Measuring the Impact of Early-2025 AI on Experienced Open-Source Developer Productivity.* https://arxiv.org/pdf/2507.09089 (search extract)
4. *SkillEvolBench.* https://arxiv.org/html/2605.24117 (partial reading)
5. Inspect AI documentation. https://inspect.aisi.org.uk (search extract)
6. *ARC-AGI-3.* https://arxiv.org/abs/2603.24621 and launch results at https://datacamp.com/blog/arc-agi-3 (search extracts)
7. Tran and Kiela, *Single-Agent LLMs Outperform Multi-Agent Systems on Multi-Hop Reasoning Under Equal Thinking Token Budgets.* https://arxiv.org/abs/2604.02460 (search extract)
8. HurleyRaptorAI, commit `c9155b4`. https://github.com/hurley-garage/HurleyRaptorAI (code inspection only)
