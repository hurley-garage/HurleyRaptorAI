# AgentSchool — Master Plan v0.2.1 (R02 targeted amendment)
Date: 2027-01-01
Status: PROPOSED DESIGN FOR SHORT CLOSURE CHECK AND HUMAN G0 APPROVAL. Not authorized to implement, spend, queue, install, or run.

## 1. Version and evidence

This amendment plus the unchanged Master Plan v0.2 constitute the complete v0.2.1 design. Where they conflict, this amendment controls. All other v0.2 provisions remain in force. Base:
- AgentSchool_Research_Development_Master_Plan_v0.2_20270101.md
- SHA-256 d6078f317af770a52215813ec9ca5ed8517f8b666aecec0677ea8241213ee72b
- AgentSchool_R01_Disposition_and_R02_Assignment_20270101.md remains the full R01 traceability record.

R02 sources, read in full from Drive, preserved unchanged:
| Source | Drive ID | Size | Verdict |
|---|---|---:|---|
| Claude | 1jupQkfcSKmT2Y0W_dFLfns0dnCVc3GvM | 17,990 bytes | ACCEPT WITH SPECIFIC CHANGES |
| Gemini (earlier listing, 23:03:37 UTC) | 13ex3WKZdELwhwipiEfKG_Ozq3PZ0uxDy | 16,294 bytes | ACCEPT WITH SPECIFIC CHANGES |
| Gemini (later listing, 23:03:55 UTC) | 13bJhCmLkjuI_t24R__YTxBa88AF9uHIu | 21,216 bytes | ACCEPT WITH SPECIFIC CHANGES |
| Grok | 1r66HvCcq4sRVHMqiXem0uM3JuC0Yp2lk | 11,185 bytes | ACCEPT FOR HUMAN DESIGN APPROVAL, with conditions |

There are two different Gemini reports under the same filename; the same reviewer is not counted twice. No authoritative version inferred from timestamp alone, no file deleted or overwritten. Both sets of findings are addressed by source ID and local finding ID. Reviewer calculations and reported external findings are assumptions or reviewer estimates, not pilot data. All reviews agree execution is not ready. No structural redesign is required. Changes below address the conditional findings; closure verification remains outstanding.

## 2. Amendment to v0.2 §§3.1–3.3: Experiment A

### 2.1 Measurement and claims

Primary outcome remains capped actions to correct solution, failures assigned full action cap and success reported separately. Threshold is defined **on the capped outcome scale**, not as an equivalent real uncapped reduction. Pilot establishes attainable endpoints and relation to uncapped efficiency using explicit assumptions/sensitivity analysis; provisional 20% target is not frozen. Claude R01 power calculations ignored censoring/capping; treating them as final power estimates would be optimistic. Recalculate power for the full proposed decision rule using measured author/task variance, clustered data, cap effects and optimistic/conservative sensitivity ranges. Six authors are enough for instrument learning, not precise power or inference.

Action cap (provisional 12) is intended to be the normal limiting resource. The total token cap is a **safety stop**, not a second competing efficiency measure; 30,000 tokens is superseded as a fixed proposed value. G1 sets model-appropriate token cap based on maximum prompt, repeated history, artifact length, output and provider cost reservation. Also retain 16-call, $0.25 and 5-minute episode caps as provisional, subject to model and calibration fit. If token cap ends >5% of calibration episodes, or caps differ materially by arm, re-calibrate common caps before main trials. Log termination rates per arm and all input/output/cache tokens, dollars and whole-lifecycle usage. Never raise a cap during an evaluation block. If a safe sufficient common budget is unaffordable, stop. Fair matched action opportunities do not imply equal actual token consumption; explicitly distinguish resource constraint vs consumption.

### 2.2 Calibration — replacement for A0 and positive-control block in v0.2

Use 36 calibration episodes: 24 no-lesson N and 12 known-rules O; each of three private families (one near and two structurally different far) gets eight N and four O, with O paired to four of those eight N instances per family. Family identities are chosen privately by custodian; named examples in v0.2 are illustrative public examples, not real final families. No calibration instances used in A3. Before paid trials, verify via deterministic oracle that knowing the rules makes solution possible within one quarter of action cap, and random play is not trivially successful. The exact cap is frozen after permitted calibration.

Provisional calibration requirements:
- N solve rate 50–80% pooled, with per-family rates reported; obvious per-family floor/ceiling or control mismatch triggers INCONCLUSIVE pending calibration, not hidden by aggregate.
- O solves at least 11/12 and uses ≥40% fewer capped actions than its 12 matched N instances in aggregate; report family breakdown and matched N/O solve rates. Do not demand zero stochastic misses or a formal non-inferiority test from this sample. No result counts as PASS if a family is known nondiscriminating.
- Token safety stop does not terminate >5% of calibration episodes, no material differential arm stop pattern.
- The early cost sample is the first ten calibration episodes in a balanced schedule, not the entire calibration block. Complete remaining 26 only if within projected envelope. Calibrate cost for each arm including longest expected artifact/context using synthetic fixtures, not hidden test exposure.
- One permitted protocol revision and re-calibration with new seeds, when approved and budgeted. Stop if repeated control failure or unsafe/unaffordable. Calibration control failure is NOT a claim about student learning.

### 2.3 A3 instrument pilot — replacement counts and pairing

Six independent author blocks. For each, collect three training-family experiences in isolated sessions; freeze one raw transcript with source IDs/hash. Two **separate fresh-context extraction episodes** from exact identical transcript, same authoring token/turn/size caps: K task-specific knowledge, M transferable method. Neither sees the other artifact or final tasks. No extra reflection pass for one arm. No revisions within the pilot; five planned author/training episodes per block = 30. Record authorship and total cost; run each at fixed approved caps or stop. Protect transcripts and reject leaked test content.

Evaluation per author block:
- Eight far instances (four from each of two private structural far families) x five arms N/P/K/M/SP = 40.
- Two near instances x five arms = 10 (reduced proactively from four to protect budget).
- Across blocks use **disjoint task instances** (48 far, 12 near total). Within block all five arms receive identical matched instances and caps; randomize order. This adopts later Gemini's disjoint design over Claude's proposed sharing across blocks: broadens task sampling, avoids duplicate N/SP trials, but entangles author and instance variation within nested blocks. Document that limitation; confirmation should use crossed author/task replication with independent author lineages and task families as required for separable variance. Never count repeated observations as independent authors.
- P: six distinct plausible-but-irrelevant placebos, one per block; SP: one competent static meta-prompt; P/K/M/SP token lengths match within 10%. SP renamed from S to avoid confusion with B cells; N intentionally empty. SP and P written by a non-competing prompt author without access to actual final far families (including calibration families); freeze hashes before evaluator privately selects/ materially alters actual families and seeds. Record authorship and exposure. If artifact lengths fail matching, apply a preregistered common size procedure before evaluation, not per-outcome tweaks.
- Shared examples in plan do not constitute private holdout. Custodian commits unrevealed family/spec/seed hashes, verifies boundary; private tasks never given to prompt authors/builders and used instances retired. No hidden tests stored in Drive.

Episode arithmetic:
| Phase | Count | At $0.25 maximum per planned episode |
|---|---:|---:|
| A2 calibration, 24 N + 12 O | 36 | $9.00 |
| A3 far (6 x 8 x 5) | 240 | $60.00 |
| A3 near (6 x 2 x 5) | 60 | $15.00 |
| A3 training/extraction (6 x 5) | 30 | $7.50 |
| A3 planned subtotal | 330 | $82.50 |
| A3 reserve at 20% | equivalent 66 episode caps, not extra planned trials | $16.50 |
| A3 worst-case planned + reserve | | $99.00 |
| Base total | 366 planned | $91.50 |

No live candidate-promotion/ablation or expanded lineage runs in A3. Authoring episode costs may differ, so the $82.50 illustration only holds if every such episode is actually capped at $0.25 and needs fit that cap. Use actual pre-call reservations and separate measured cost estimates by episode type. Reserve 20% of projected A3 cost (inside $110) for allowed outage reruns and cost uncertainty. Require both projected 95th-percentile per-type estimate plus reserve and a conservative hard reservation schedule within the authorized phase budget. Include all paid A3 overhead in projection, not only student evaluation. If not feasible, stop or approve a versioned reduced protocol **before** A3 starts (e.g. omit near block or reduce task count preserving controls and at least two far families; never silently omit arms or completed failures). If further reduction impairs purpose, stop at calibration. No mid-block cherry-picking. No reruns except preregistered shared-outage rule; retain originals.

Instrument verdict priority:
1. FAIL: any reproducibility, safety, leakage, credential, accounting-integrity, or hard-limit failure. Stop and preserve evidence.
2. INCONCLUSIVE: calibration/controls do not discriminate, costs prevent completion, missing required records or tasks, excessive external errors, unexplained observations. Adjust only per authorized re-calibration rule. Report all partial observations.
3. PASS: mandatory instrument checks pass, calibration thresholds pass, all planned executed trial dispositions accounted for and ≥95% records complete, all primary analysis inputs sufficient and scoring reproducible, provider reconciliation within 5%, no boundary failures. Pilot is not intended to be powered for a hypothesis verdict; low power by design does not itself make an otherwise valid instrument INCONCLUSIVE.

### 2.4 Confirmatory A and lineage work — replace decision rule

Require separate authorized power-based design with independently replicated authors and two or more private structural far families, plus held-out validation. Predeclare alpha/interval procedures and multiple comparisons; calculate power for **the entire decision rule**, not only one test:
- Evidence of benefit: primary M-P interval excludes zero favoring M, both families point same way; assess M-SP as required specificity check and restrict conclusion to comparisons that succeed. If static SP performs similarly, may support inherited strategy usefulness but not advantage over static prompting.
- Evidence of meaningful benefit: lower bound reaches the preregistered capped-scale practical effect target.
- Evidence against meaningful benefit: upper bound excludes target with working controls and valid design. May still be evidence of a smaller benefit.
- Otherwise inconclusive. Publish success-rate difference as a separate descriptive outcome; a 5-point noninferiority claim requires its own power/interval and must not be asserted from underpowered data.
- Do not require point estimate ≥ target as condition for statistical evidence of any benefit. Preserve replication and report token/spend trade-offs.
- Raw trajectory, cross-model teaching and actual D longitudinal strategy improvement remain deferred to defined later protocols, no claim based on this instrument pilot. D improvement over successive novel families must exceed static comparator's improvement under equal whole-lifecycle resources, not just higher final score. Report both inference-only efficiency and amortized whole-lifecycle efficiency across task counts.

## 3. Amendment to §§2.2,5: scope of mandatory safety/lesson checks

For Pilot A promotion is **disabled entirely**, including operational promotion commands. Test that any attempted activation or fake approval is denied and logged, and artifact remains unchanged. Frozen K/M/P/SP are operator-assigned experimental materials, not validated learning materials promoted by agents. Run required isolation, leakage, limits, stop/recovery, reproducible scoring, credentials, malicious-lesson, log integrity and accounting checks before paid trials with trusted mocks where feasible. Test no permission elevation regardless of candidate text.

Before a later authorized promotion study: implement full lifecycle, authenticated human approval, rollback, screening and independent fresh confirmation. Test mechanics on synthetic fixtures where appropriate; plan multiplicity and false-pass-rate validation separately, simulation first and appropriately powered live test later. No claimed statistical false-pass bound based on a tiny synthetic test. Claude's R02 points out why demonstrating a low false-pass rate may dwarf the pilot budget; defer actual promotion study rather than weaken safeguards. Gates are not evidence of passing tests.

## 4. Amendment to §§4–5: Experiment B

Rename pilots PB-maintenance and PB-greenfield; B0 remains only the multi-AI comparative cell. Raptor capability/accounting audit B2 has its own envelope, read-only inventory before separately approved isolated runtime testing. Do not make changes to win or hide manual costs.

PB-maintenance: **three matched tickets per arm S0/R1 = six runs** (feature, defect, fresh takeover); same frozen neutral starting commit, counterbalanced operator order, state accumulated within arm, no cross-arm answer sharing. Purpose is instrumentation/accounting only. Test actual cost, intervention timing, hidden suite, safety and stop/recovery. Expand only after separate approval. No rankings.

PB-greenfield: retain Charlie's from-scratch goal as explicitly budgeted separate optional case study. Each S0/B0/R1 builds tiny adapter to common behavioral spec from empty repositories. Independently validated black-box tests and comparable limits. Include subsequent small maintenance/takeover on each team's own build if separately funded; report as longitudinal feasibility/overhead and observable outcomes, not evidence for or against overall methodology superiority. No use of one case as a proof or ranking. No funding assumed by PB-maintenance. This is postponed, NOT canceled.

Hidden-test custody: preferred separate non-competing custodian. If solo human operator Charlie, independent non-competing test-authoring session/script derives hidden tests from frozen published spec, validates correct/broken fixtures automatically, seals hidden assertions and seeds in evaluator-only account; Charlie does not inspect hidden content until all submissions sealed. Charlie may relay only predefined feedback and uniform clarification responses; logs any contrary exposure. If this cannot be done, either stop or explicitly approve a downgraded **agent-blind only, operator-not-blind** feasibility case; no interpretation as operator-blind evidence, no confirmatory claims. Hidden suite not in shared Drive or builder repos. Test isolation from all agents and actual connectors. No independent custodian appointed yet.

First serious B research contrast: S1-S0 (LP procedures as plain artifacts vs competent baseline, same tools, no Raptor). This tests process separate from tool economically; after independent replication, add B0/R0/R1 as independently budgeted, safe contrasts. Preserve complete five-cell plan; R0 omitted if safety or LP removal cannot be verified. **Confirmatory unit is independently repeated project lineage**, not individual sequential tickets. One lineage per cell, no matter ticket count, is only longitudinal case study. Determine number of independent lineages from pilot variation and power, at least two and likely more, with separate project/task families and ideally second operator. Keep ≥10 sequential tickets before measuring accumulation within lineage; sample sizing accounts for dependence and full decision rule. Do not imply 20 tickets are 20 independent projects.

Primary cost-to-quality: use full predeclared equivalent-cost cap for failed tickets in primary scoring (not actual lower spend), and report actual dollars/minutes and censored time separately, alongside pass-at-cap. Normalize common quality/safety requirements and matched caps, fix shadow rate before run with sensitivity. No cheap win from abandoned ticket.

## 5. Amendment to §6: proposed staged envelope

These are recommendations to Charlie; not an authorization or verified cost estimate.
| Phase | Incremental model/API ceiling | Charlie active hours | Calendar cap |
|---|---:|---:|---:|
| G0–G1 approval/planning/spec/compatibility planning | $15 | 8 | 5 days |
| A2 neutral harness build, mock safety/acceptance tests, compatibility spike, calibration | $25 | 4 | 5 days |
| A3 instrument run/analysis | $110 | 12 | 14 days |
| A total | $150 | 24 | 24 days |
| B2 independent capability/accounting audit | $15 | 4 | 5 days |
| PB-maintenance (B3) | $100 | 10 | 14 days |
| PB-greenfield | separate proposal | separate proposal | separate proposal |

All neutral builder costs, including model/API usage for harness building, are inside A2 ceiling; log existing subscription usage and usage allowance separately even if marginal billed cost zero. No assumed donated work or free model use. Neutral harness builder must not be a B competitor, appointment at G1; design lead coordinates but does not self-certify. If A2 workload/time/cost projection does not fit, use approved re-scope/re-budget or stop. Limits are hard stop-loss, not estimated guaranteed completion. B2 and PB-maintenance require separate approval; no B costs committed by approving A design. Reserve any contingency within approved phase cap. Actual provider prices, models, roles, Windows isolation, primary thresholds, and budget caps remain open G1/approval items. No work on the repo or runtime until authorized.

## 6. R02 traceability — all new findings

| Source finding | Resolution | Status |
|---|---|---|
| Claude R2-01 | §2.1 capped-scale target, 50–80% calibration, power caveat | incorporated |
| Claude R2-02 | §2.1 common action cap, token safety ceiling and trigger | incorporated |
| Claude R2-03 | §3 disables promotion during pilot; separate statistical validation | incorporated |
| Claude R2-04 | §2.3 two far families, six placebos, disjoint nested blocks vs proposed common tasks | modified, reason documented |
| Claude R2-05 | §§2.2–2.3 private real families, SP/P author blind and frozen | incorporated |
| Claude R2-06 | §§2.2–2.3 36 calibration episodes with paired N/O, feasible control, ordered verdicts | incorporated |
| Claude R2-07 | §2.4 separate benefit/meaningful/against-target, no underpowered noninferiority | incorporated |
| Claude R2-08 | §§4–5 three tickets per arm, separate greenfield budget, neutral build funding | incorporated |
| Claude R2-09 | §4 independently repeated lineages mandatory, S1/S0 first serious contrast | incorporated |
| Claude R2-10 | §4 full cap cost for failed tickets, report actual and pass rate | incorporated |
| Claude R2-11 | §§2.3,4 names SP, PB-maintenance/PB-greenfield | incorporated |
| Gemini earlier R02-01 | §2.3 separate K/M extraction from same transcript | incorporated |
| Gemini earlier R02-02 | §2.2 larger calibration and control, aggregate plus family checks; alternative 36 instead of two blocks | modified |
| Gemini earlier R02-03 | §4 blind custodian or explicit agent-blind downgrade, no confirmatory claims | incorporated |
| Gemini earlier R02-04 | §§2.3,5 smaller preregistered near block, 20% reserve, separate B2/B3/greenfield | incorporated |
| Gemini later R02-01 | §2.3 explicit disjoint task instances across blocks, nested limitation | incorporated |
| Gemini later R02-02 | §2.2 12 paired controls with 4 per private family, 40% threshold and 11/12 success vs proposed 10/50% | modified, adopts feasibility reasoning from Claude |
| Gemini later R02-03 | §§2.3,3 20% reserve, no live promotion/ablation | incorporated |
| Gemini later R02-04 | §2.3 separate fresh-context branches for K/M | incorporated |
| Gemini later R02-05 | §4 sealed neutral scripts/custodian plus disclosure and scope restriction if unavailable | incorporated |
| Gemini later R02-06 | §5 8-hour G0–G1; total A 24 hours | incorporated |
| Grok MAJOR budget/scaling | §§2.3,5 hard pre-run projection and versioned changes only | incorporated |
| Grok F5 / G1 conditions | §§2,5 numerical targets and decisions gated; exact isolation tested at G1/A2 | incorporated as gates |

R01 partials traced through R02: Claude C-01/R2-09, C-05/R2-05 and custody, C-06/R2-04, C-07/R2-06, C-09/R2-03, C-10/R2-01/R2-10; Gemini F-02/control, branching and block changes; F-07/budget; Grok F5/threshold freeze. No empirical finding closed or approval presumed.

## 7. Remaining gate and next action

A short independent closure check of changed passages is sufficient; no new full architectural review unless material unresolved objection appears. Then Charlie may approve **design and G1 planning scope only**. Separate approval required after G1 freezes protocol, exact costs, model/isolation and role/seed custody, before any compatibility installation, code, pilot runs or spending. R02 design acceptance is not runtime readiness. B independent and unapproved. Design remains in Drive, not in Git or execution queue.
