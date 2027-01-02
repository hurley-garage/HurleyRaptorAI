# AgentSchool: Independent Design Review R02 (Claude)

Date: 2027-01-01
Scope: targeted verification of Master Plan v0.2. Design review only. Nothing here authorizes implementation or spending.

## 1. Reviewer, inputs and disclosures

**Reviewer:** Claude Opus 5.6 (model ID `claude-opus-5-6`), in the Claude app.

| Input | Status |
|---|---|
| `AgentSchool_Research_Development_Master_Plan_v0.2_20270101.md` | Read in full. SHA-256 matches the assignment (`d6078f31...ee72b`). |
| `AgentSchool_R01_Disposition_and_R02_Assignment_20270101.md` | Read in full. No hash supplied. |
| `AgentSchool_Design_Review_Claude_R01.md` | My own report, written earlier in this same conversation. |
| Master Plan v0.1 and the brainstorm | Read in full for R01. |
| Gemini and Grok R01 reports | Not opened. I know them only through the disposition file. |
| Other R02 reports | None seen. |

- My review is not blind. I am checking how the plan handled my own findings, so I may favor my own ideas.
- Claude could be a tool or competitor in Experiment B.
- The numbers in Section 4 come from calculations and simulations based on assumptions I state there. They are not pilot data.

## 2. Verdict

### Design: ACCEPT WITH SPECIFIC CHANGES

v0.2 fixes the structure I objected to. A and B are independent, claims are tied to named comparisons, and the pilot tests the instrument and not the hypothesis. I see no remaining reason to rework the overall design.

Seven changes are needed before Charlie approves it. Most are wording or number changes, and none adds a component:

1. Fix the mismatch between the action cap and the 20% target (R2-01).
2. Stop the token cap from treating arms unequally (R2-02).
3. Move lesson-promotion tests out of Pilot A's mandatory checks (R2-03).
4. Use two far families, six placebos, and a static-prompt author who has not seen the far tasks (R2-04, R2-05).
5. Repair the calibration and positive-control rules (R2-06).
6. Repair the confirmatory support rule (R2-07).
7. Make B's pilot fit its budget, and define its confirmatory unit as the project lineage (R2-08, R2-09).

### Execution readiness: NOT READY

No model, isolation method, evaluator account, role owner, seed commitment or spending limit has been settled, and no safety or accounting check has been run.

## 3. Status of my R01 findings

"Resolved" means resolved *in the design*. It does not mean anything has been tested.

| ID | Status | v0.2 section | Remaining deficiency and minimal change | Execution gate |
|---|---|---|---|---|
| C-01 | PARTIALLY_RESOLVED | 4.1, 4.2 | Independent lineages are recommended, but not required for "confirmatory." See R2-09. | Power calculation from measured variance |
| C-02 | RESOLVED_IN_DESIGN | 4.2, 4.3 | None. The rule to omit R0 if LP cannot be removed is right. | Audit of R0 and S1 boundaries |
| C-03 | RESOLVED_IN_DESIGN | 1, 3.2, 5 | None. | Neutral builder named |
| C-04 | RESOLVED_IN_DESIGN | 3.1, 3.3 | Later detail: the claim needs D's *improvement over time* to exceed the static arm's. Merely scoring higher is not enough. | Separate lineage protocol |
| C-05 | PARTIALLY_RESOLVED | 2.1, 5 | Seeds are protected, but the shared plan names the far family. See R2-05. | Marker test from every account, including tools on Charlie's computer |
| C-06 | PARTIALLY_RESOLVED | 3.2 | One placebo text is a sample of one. See R2-04. | Length check |
| C-07 | PARTIALLY_RESOLVED | 3.2 | The positive-control threshold may be unreachable with a 12-action cap. See R2-06. | Control passes calibration |
| C-08 | RESOLVED_IN_DESIGN | 3.2, 3.3 | None for K and M. | Author-level analysis frozen |
| C-09 | PARTIALLY_RESOLVED | 2.2, 5 | The false-pass check is mandatory but cannot fit the pilot. See R2-03. | Threshold frozen before any promotion |
| C-10 | PARTIALLY_RESOLVED | 3.1, 4.2 | One primary outcome each, as requested. A's target needs rescaling (R2-01). B must state the cost assigned to a failed run (R2-10). | Outcomes frozen |
| C-11 | RESOLVED_IN_DESIGN | 4.4 | None. | Audit actually passes |
| C-12 | RESOLVED_IN_DESIGN | 4.2, 4.3 | None. Residual bias is stated honestly. | Second operator for stronger claims |
| C-13 | RESOLVED_IN_DESIGN | 4.1, 4.2 | Keeping the greenfield case separate is a reasonable modification. See R2-08 on timing. | Start commit hash recorded |
| C-14 | RESOLVED_IN_DESIGN | 4.2 | None beyond R2-09. | At least 10 sequential tickets |
| C-15 | RESOLVED_IN_DESIGN | 5 | If Charlie is custodian, he should agree not to read hidden tests while operating. | Roles named |
| C-16 | RESOLVED_IN_DESIGN | 2.1, 2.2, 5 | None. | Malicious-lesson test passes |
| C-17 | DEFERRED_ACCEPTABLY | 3.3 | None. | Included at confirmation |
| C-18 | RESOLVED_IN_DESIGN | 7 | None. | None |
| C-19 | DEFERRED_ACCEPTABLY | 3.1, 7 | None. | Separate protocol |
| C-20 | RESOLVED_IN_DESIGN | 1 | None. | None |
| C-21 | RESOLVED_IN_DESIGN | 2 | None. | None |

**Totals:** 13 resolved, 6 partially resolved, 2 acceptably deferred, 0 unresolved.

## 4. New substantive findings

None is a blocker to the overall direction. Each MAJOR item should be corrected in the text before G0 approval.

### R2-01 (MAJOR): the action cap hides the effect the study is looking for

**Sections 3.1, 3.2, 3.3.** The primary outcome counts failures at a 12-action cap, and the target is a 20% reduction. Capping shrinks a real improvement before it is measured.

My simulation assumed uncapped actions are log-normal with standard deviation 0.7:

| Solve rate without a lesson | Real 20% reduction appears as | Real 30% appears as | Real 40% appears as |
|---|---|---|---|
| 20% | 4% | 7% | 11% |
| 50% | 8% | 14% | 21% |
| 80% | 13% | 21% | 30% |

At a 50% solve rate, an agent would need to be nearly 40% more efficient to show a 20% gain.

**Change:** state the target *on the capped scale*, and choose it after seeing the pilot. Say what it implies for real efficiency. Narrow the desired no-lesson solve rate from 20-80% to 50-80%. Treat 12 actions as provisional.

**Correction to my R01:** my power table ignored this effect, so it was too optimistic for capped outcomes. Section 4.2's pointer to it should carry that warning.

### R2-02 (MAJOR): the token cap is probably too small and is unfair to lesson arms

**Section 3.2.** A cap of 30,000 tokens over 16 calls averages 1,875 per call, *including* all repeated history. If history is resent each turn, 16 calls could use:

| Starting prompt | Added per turn | Total, with 150 output tokens per call |
|---|---|---|
| 800 | 150 | about 33,000 |
| 1,500 | 300 | about 62,000 |
| 2,500 | 300 | about 78,000 |

A lesson is also resent each time. A 500-token lesson uses about 8,000 tokens over 16 calls, or 27% of the cap. N has no lesson, so it would get more room to work than every other arm.

**Change:** make the *action cap* the limit that normally ends an episode. Set the token cap high enough to be only a safety stop, and report how often it triggers in each arm. If it ends more than 5% of calibration episodes, revise it before the main run. Keep the dollar cap.

### R2-03 (MAJOR): a mandatory check cannot be completed in Pilot A

**Section 5.** All listed checks are mandatory, including that worthless lessons are not promoted above the allowed false-pass rate. Showing that a rate is 5% or lower with 95% confidence takes at least **59 worthless candidates with zero passes**. At eight paired tests each, that is about 944 episodes, more than twice the whole pilot.

Pilot A does not need this. Section 2.2 already says its lessons are frozen inputs, not promotions.

**Change:** split Section 5 into two lists.

- **Required for Pilot A:** isolation, leakage, hard limits, stop and recovery, accounting, logging, reproducible scoring, and the malicious-lesson test.
- **Required before any lesson promotion:** approval records, rollback and the false-pass test. Estimate the false-pass rate by simulation first, then with a smaller live check.

In Pilot A, disable promotion completely and test that it is disabled. This also shrinks the first build.

### R2-04 (MAJOR): several "replicated" conditions are not replicated

**Section 3.2.**

- **One far family.** Eight instances of a single resource system show transfer to *that system*. The pilot also cannot estimate how much results vary between families, which the confirmatory calculation needs.
- **One placebo.** If that text happens to help or confuse, every M-versus-P comparison inherits the accident.
- **Authors apply only to K and M.** N, P and S have no author, so "author blocks" for those arms are just repeated runs.

**Change, with no additional episodes:** use two far families with four instances each. Write six placebo texts, one per block. State that the same test instances are shared by all arms and blocks. Describe S as one specific prompt, not "static prompting" in general.

### R2-05 (MAJOR): the far task is already known to people who may write the prompts

**Sections 2.1, 3.2.** The shared plan names the far family, a hidden-constraint resource system, and two likely follow-ups. Student sessions cannot see this, but the author of S could, and could tune the prompt toward it without meaning to. I contributed to this by naming similar examples in R01.

**Change:** treat the named families as public examples. The custodian privately chooses or materially alters the real far families at G1. Write and hash S and the placebos first, by someone who has not seen the final far families. Publish only the hash of the family specifications.

### R2-06 (MAJOR): the calibration rules cannot support a reliable PASS

**Section 3.2.**

- **Too few trials.** If half of the 10 calibration calls are no-lesson runs, the 20-80% rule rests on five results. A family that is really 90% solvable would pass that check 41% of the time.
- **The control threshold may be unreachable.** The known-rules control must use 50% fewer actions. With an 80% no-lesson solve rate, the no-lesson average is about 7.5 actions, so the control must average 3.8 or fewer. If solving normally takes four actions even when the rules are known, my simulation passes this check only 16% of the time. A working test would be labeled a failure.
- **Overlapping verdicts.** "Underpowered/noisy" means INCONCLUSIVE, yet the pilot is underpowered by design. Any PASS could be challenged.

**Change:**

1. Calibrate with 24 N and 12 O trials, covering near and far tasks. These replace the 10 calibration trials and the 12 later N/O trials. The pilot becomes **432 episodes**, not 418.
2. Require that a player who knows the rules *can* finish within one quarter of the cap.
3. PASS the control if O solves at least 11 of 12 and uses at least 40% fewer capped actions than N.
4. Apply verdicts in order: any safety or integrity failure is FAIL; otherwise incomplete or uncalibrated is INCONCLUSIVE; otherwise PASS. Remove "underpowered" as a pilot criterion.

Calibration instances must not be reused in the main trials.

### R2-07 (MAJOR): the confirmatory rule rejects true successes

**Section 3.3.** Support requires the *point estimate* to reach 20%. If the true effect is exactly 20%, the estimate falls short about half the time, whatever the sample size. Requiring this in two families makes it worse. Using my R01 variance assumptions, without capping:

| Design | True 20% effect passes in both families | True 30% passes in both |
|---|---|---|
| 12 authors, 16 tasks per family | 29% | 84% |
| 20 authors, 24 tasks per family | 33% | 94% |
| 40 authors, 40 tasks per family | 32% | 99% |

The separate limit of a 5-point loss in success rate is also expensive to prove. It needs roughly **1,000 or more trials per arm** under simple unpaired assumptions, and pairing would reduce that by an unknown amount.

**Change:**

- **Evidence of benefit:** the interval excludes zero, and both families point the same way.
- **Evidence of meaningful benefit:** the lower bound reaches the target.
- **Evidence against meaningful benefit:** the interval rules out the target and the controls worked.
- Report the success rate always, but make the 5-point margin descriptive. Failures are already penalized in the primary outcome.
- Calculate power for the *whole* rule, not only the first test.

### R2-08 (MAJOR): B's pilot does not fit its envelope

**Sections 4.1, 6.** The proposed limit is $100 and 10 Charlie hours for the capability audit, hidden-test custody, 12 ticket runs and possibly three greenfield builds. At my R01 assumption of 0.5-2 hours per run, the 12 tickets alone take 6-24 hours. The likely outcome is INCONCLUSIVE because time ran out.

**Change:** run **three tickets per arm**, one feature, one defect and one takeover, for six runs in total. This is enough to test accounting, and six per arm was never enough to compare workflows. My R01 suggestion of six was larger than the purpose needed. Give the greenfield case its own later approval and budget.

**On Charlie's from-scratch comparison:** keeping it as an optional case study is fair, but a tiny build is a poor test of LP. It pays the overhead and gives little chance for continuity to help. Write this rule in advance: *the greenfield result may not be cited for or against any workflow.* A more meaningful later version would have each team maintain what it built from scratch.

Experiment A also lacks a budget line for *building* the harness. State who builds it, and whether that work uses an existing subscription or the $150 envelope.

### R2-09 (MAJOR): 20 tickets in one project are still one project

**Section 4.2.** The plan correctly says sequential tickets are dependent and that independent lineages are needed for "stronger causal claims." But a study could still be called confirmatory with one lineage per cell.

**Change:** require independently repeated lineages before using the word "confirmatory." Decide the number from a power calculation. One lineage per cell should be labeled a longitudinal case study.

**A cheaper order:** make **S1 versus S0** the first confirmatory B comparison. It directly tests Process > Tool, needs no Raptor changes, and may be runnable with little manual relay. Independent repeats would then be much more affordable than in the five-cell study. Add Raptor cells only after that.

### R2-10 (MINOR): failed tickets need an assigned cost

**Section 4.2.** Say that a ticket failing at the cap is charged the full cap in the primary cost measure. Otherwise, giving up early looks cheap. Report pass rate beside it.

### R2-11 (MINOR): labels collide

"B0" is both a pilot and a multi-AI cell, and "S" and "S0" mean different things. Rename the pilots, for example `PB-greenfield` and `PB-maintenance`, and call the static prompt arm `SP`.

## 5. Workload and budget check

| Item | v0.2 | My check |
|---|---|---|
| Episodes: 240 + 120 + 12 + 10 + 36 | 418 | Correct |
| 418 x $0.25 | $104.50 | Correct |
| Phase total | $150, 20 hours | Correct |
| Reserve in the $110 pilot phase | Not stated | Only **$8** after 408 episodes at full cap |
| Validation, extra revision and rerun costs | Separate, unquantified | Must fit in that $8 unless actual costs are below the cap |
| With R2-06: 36 calibration + 396 pilot = 432 | Not applicable | Calibration $9 of $25. Pilot $99 of $110, leaving $11 |

The model budget is workable *if* typical episodes cost well below $0.25. The 20 hours are optimistic: my R01 range was 15-40. That is acceptable, because stopping at the limit is a planned outcome.

## 6. Fix now, or leave as a gate

| Fix in the design now | Leave for G1 or later |
|---|---|
| Capped-scale target (R2-01) | Exact cap and model |
| Token cap as a safety stop only (R2-02) | Exact token number |
| Separate pilot and promotion checks (R2-03) | Promotion threshold and correction method |
| Two far families, six placebos, blind S author (R2-04, R2-05) | The actual far families, kept private |
| Calibration and verdict rules (R2-06) | Exclusion rules and analysis code |
| Support rule (R2-07) | Final target and sample size |
| Three-ticket pilot, greenfield separate (R2-08) | Ticket contents and hidden tests |
| Lineage as the confirmatory unit (R2-09) | Number of lineages |

**On the main disagreements:** I support v0.2's choice to keep A and B independent. I also support keeping the greenfield study as a labeled case study. I accept deferring D, raw transcripts and cross-model teaching. N, P, K, M, S and O are all worth keeping in the pilot. If money forces a cut, drop K first, since the main comparison is M versus P.

## 7. Decisions for Charlie, in priority order

1. **Approve the order?** I recommend Pilot A first, with no money committed to B yet.
2. **What are your real limits?** v0.2 proposes $150 and 20 hours for A. Be honest about the hours, since they are the scarcer resource.
3. **Who holds the hidden tasks?** A trusted person is best. If it is you, use a separate account and agree not to look.
4. **Who builds the neutral harness, and who pays for it?** The builder should not compete in B.
5. **What improvement is worth caring about?** Choose the real-world size. The protocol can convert it to the capped scale.
6. **Will you accept S1 versus S0 as the first serious Process > Tool test, before Raptor?**
7. **Is the greenfield case worth separate time**, knowing it cannot show which approach is better?
8. **What result would make you change how you work?** Write this before seeing data.

## 8. Final recommendation

Make the seven changes in Section 2. If they are incorporated as described, I consider the design ready for Charlie's approval, and **I do not need another full review round**. A short check of the changed passages would be enough.

That approval should cover G0 and G1 planning only. Pilot A should still need its own authorization after the model, isolation, custodian, caps and seed commitments are fixed, and Experiment B should remain unauthorized.

No implementation was performed as part of this review.
