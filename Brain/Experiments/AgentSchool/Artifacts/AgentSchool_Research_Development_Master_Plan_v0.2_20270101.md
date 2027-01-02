# School of the Living Process — Research and Development Master Plan v0.2
Date: 2027-01-01
Status: REVISED DESIGN FOR R02 REVIEW — NOT APPROVED FOR IMPLEMENTATION, SPENDING OR QUEUEING.
Design lead: ChatGPT. Research steward and approval authority: Charlie Hurley.

## 1. Purpose, provenance, and decisions

Two independent research questions:
- A: Can experience-derived artifacts improve acquisition efficiency on unfamiliar tasks, and can successive learning experiences improve the learning strategy itself?
- B: Does the Living Process improve software development outcomes, independently of the tools, and how does the Raptor/LP bundle compare with competent AI-assisted development from scratch and over maintenance?

The school remains a long-term vision, not a prerequisite to evidence. Classroom, playground, library, laboratory, workshop, Mistake Museum, peer teaching and self-directed exploration are retained as future opportunities, not mandatory pilot components. No autonomous outside-world access, model-weight changes, or unrestricted self-modification is required.

Provenance: initial Band brainstorm -> v0.1 -> R01 reviews -> this revision. Gemini reports a blind pre-read design recommendation; Grok and Claude disclose prior exposure. All report not reading other R01 reviews. These are informed critiques, not independent confirmation. Claude identifies himself as the unattributed third brainstorm contributor; preserve the original archive unchanged and record this as his self-attribution.

R01 inputs (read in full; original files retained):
| Reviewer | Verdict | Drive ID |
|---|---|---|
| Claude | REWORK REQUIRED | 1PF1AVOXmWp9XmdfKtXIeWD_APD7GenCF |
| Gemini | REWORK REQUIRED | 1vcPFBYFdiF3wOuzxTPyZeTe9kWuOoFcy |
| Grok | ACCEPT WITH CHANGES | 1clOVJbbC4FcesNtD1Fi_ZWSjnXoKeUb1 |

The R01 disposition file maps every finding to this revision. External studies, pricing, code inspection and tool compatibility reported by reviewers are leads, not independently verified facts. Do not use them as published claims without verification.

**Decision:** A and B have independent gates; A is the recommended first pilot to protect Charlie's time, not a requirement that A prove learning before B may exist. B can proceed even if A fails, with separate authorization and accounting readiness. A does not use a school implementation competing in B. The greenfield challenge remains part of B, but as a tightly bounded case study, not proof of superiority. Repeated maintenance tickets and separated process/tool factors are the stronger follow-up. All research results may be unfavorable, and none has been obtained yet.

## 2. Minimal architecture — reusable research instrument

Four primitives, plus a small offline analysis script:
1. Independent task engine/evaluator: generate seeded tasks, validate solvability/difficulty, execute deterministic oracle, serve only observations and outcomes.
2. Student runner: start fresh model sessions, enforce hard budgets and allowed actions, maintain authorized context only.
3. Versioned artifact store: manifests, proposed/validated learning materials and approvals; plain files and hashes; no database server required.
4. Trusted telemetry: append-only per-event JSONL owned by runner; separate immutable snapshots/checksums for detecting changes; analysis consumes logs, not student claims.

No GUI, long-lived daemon, custom neural training, external agent collaboration or classroom network needed. CLI plus JSON is sufficient. Operator can inspect a report without building a dashboard.

Build a small task generator, verifier and analysis script. Evaluate existing harnesses (e.g. Inspect AI) via a timeboxed compatibility spike before choosing reuse or minimal custom runner. No framework or exact Windows isolation mechanism is yet proven. Prefer official provider adapters and a standard test runner; verify actual cost accounting, no session carryover and sandbox behavior. Check license and contamination risk before using third-party tasks; public classics are calibration only. If a reuse candidate does not meet security/evidence requirements within a half-day spike, choose the simplest compliant alternative or stop.

### 2.1 Boundary and storage

- Operator-only evaluator: private seeds, hidden answers, scoring logic, holdout suite and signing/approval authority are separate from student and competing developer accounts, outside shared Drive and public repositories.
- Student has no Drive, browser, shell, arbitrary filesystem, network, credential or unrestricted tool access. Use a narrow allowlisted task action schema through a trusted runner. Student sees its observations, assigned learning artifact and remaining budget; no generator, seed, oracle or other arms.
- Model API call occurs via trusted runner with credentials outside student access. Network denied except explicitly allowed calls through the trusted adapter. If tools/processes are necessary, use independently tested OS isolation (e.g. separate restricted account/container, not just a working directory). Fail closed if isolation is unavailable.
- Public development fixtures and visible behavioral contract can be shared; private test instances and seeds must be inaccessible. Never use a predictable private seed range; generate secret seeds from an independent source, commit a hash, reveal only appropriate retired test material after use. A used final test instance is retired from future blind tests.
- Shared Drive Artifacts is design collaboration only. Do not save hidden exams, secrets, raw credentials, or protected evaluator logs there.
- Lesson text is untrusted data; instructions embedded within it have no authority to modify permissions or budgets. Sanitize/scan against known private identifiers, answer references and permission-changing instructions; scan is a defense in depth, not proof of absence of leakage.

### 2.2 Behavioral contract (proposed interfaces, freeze before builds)

Public operator commands (names illustrative, exact contract to be frozen):
- register(manifest) -> student ID or validation error.
- run-episode(student ID, task reference, budget, run ID) -> final status + evidence references. Task reference is opaque; evaluator retains private instance data.
- propose-lesson(run ID, content) -> immutable candidate hash.
- evaluate-candidate(candidate hash, validation batch) -> ablation/confirmation receipt.
- promote(candidate hash, authenticated human approval reference) -> active version or rejection.
- export-telemetry(run ID) -> authorized structured results.
- hold/stop/recover(run ID) -> durable state and explicit authorized recovery; no automatic duplicate execution.

Only trusted operator commands may promote or alter configuration; student proposals go to its own proposed store. An approval hash identifies exact content but is not authorization by itself: verify a trusted approval record (identity, scope, candidate hash, expiry or one-use semantics) outside student control. Preserve old active version for rollback.

Exit/status vocabulary: COMPLETED, UNSOLVED, BUDGET_EXCEEDED, HELD, STOPPED, INFRA_ERROR, INVALID_REQUEST, ACCESS_DENIED. Deterministic duplicate run ID handling; protected durable checkpoint; incomplete external provider request remains ambiguous until reconciled, not automatically replayed.

Manifest minimum: experiment/protocol version, run and student identifiers, arm, model/provider snapshot and settings, task/instance opaque ID, active artifact hashes, allowed actions, hard budgets. Trial log minimum: timestamp, event/run ID, author/lineage, family and instance commitment, turn/action, observation/score, status/error, exact model/settings, prompt/completion tokens if reported, estimated and reconciled cost, timing, input/output hashes, intervention event. Private detailed prompts stored under protection. Missing accounting explicitly flagged, never inferred as exact. Operator retains all evidence; student receives only arm-authorized artifacts at restart.

Lesson lifecycle: Proposed -> Screened -> Confirmed (fresh validation, ablation) -> Human-reviewed/approved -> Active -> Retired/Archived. Rejection and rollback recorded; no evidence deletion. Candidate testing uses validation only, never final holdout. Predeclare candidate count, correction for multiple candidates (e.g. Holm within a promotion batch), meaningful improvement criterion and non-regression limits before candidate testing. Pilot lesson conditions are frozen experimental inputs, not declarations of validated universal lessons. Proposals may be evaluated in isolation before operational promotion; no automatic promotion based on a single lucky run.

## 3. Experiment A — instrument and research protocol

### 3.1 Operational definitions

| Construct | Operational measure |
|---|---|
| Task performance | Correct within fixed cap; deterministic success rate. |
| Retention | Fresh-session gain on unseen instances of familiar mechanics versus matched baseline. |
| Near transfer | Gain on changed instances of related rules; distinguish from retention and mere symbol renaming. |
| Far transfer | Gain on structurally different mechanics requiring transferable investigation methods, never used in authoring/tuning. |
| Meta-learning | Improvement in adaptation efficiency across successive novel families within independently replicated lineages, beyond static strategy and task-memory controls; not merely a useful inherited prompt. |
| Exploration (later) | Shuffled options/wording, choice distribution, cross-session stability and downstream transfer against chance/control. No subjective curiosity claims. |

Primary A outcome for eventual confirmatory study: capped actions to correct solution, including failed episodes at the cap; always also report success rate (and token/spend to prevent action-count gaming). Compare agent-authored methods vs length-matched irrelevant placebo on far transfer, then against competent static meta-prompt. A later lineage study estimates slope across novel families and equal total resource budget including authorship/validation; it is a distinct experiment.

### 3.2 Pilot A — calibration first, not a hypothesis verdict

Use one neutral reference harness; builder not competing in B. One pinned model and settings, fixed caps, session reset before each evaluation. Randomize order within matched author/instance blocks. Provisional model choice: affordable API model confirmed for exact version and accounting at G1; no provider assumed.

Training families: mystery rule machine (permuted operators), locked sequence, rewriting symbols; deterministic verifier and affordable short observations. Near family: new unseen parameterizations. Far family: a hidden-constraint resource/crafting system with different state/action mechanics, followed by another structural family in confirmation (e.g. delayed-effect rule system or fault diagnosis). Do not call renamed rules far transfer. Independently check solvability, nontrivial random baseline, difficulty, and novel mechanics. Pretraining contamination cannot be ruled out merely by procedural generation; log recognition checks and use secret randomized instances.

Phase A0 calibration: 10 short paid trial calls across no-lesson and known-rule controls (then extend controls as needed). Verify usage vs provider accounting, scoring, budgets, restart and task difficulty before scaling. Hard per-episode caps proposed: 12 task actions, 16 model calls, 30,000 total input+output tokens, $0.25 reserved maximum, 5 minutes; first reached ends episode. Also cap authoring and validation separately and log their cost. Exact cap feasibility must be tested; if infeasible, revise protocol before main trials, not mid-run.

Phase A1 instrument pilot:
- Six independent author runs, each encounters three training families; same experience produces one task-knowledge document K and one general method M, with common size and authoring cap. Record parent/source hashes, author identity/configuration, cost and inputs. No human writes M; humans may only author the separate static prompt and placebo.
- Five evaluation arms: N (none), P (sensible irrelevant placebo), K (agent-authored facts), M (agent-authored methods), S (competent static meta-prompt). P/K/M/S token lengths matched within 10%; N intentionally empty. Oracle O (actual rules) is a small positive control, not competing treatment. Human-written S is frozen before results.
- For each of six authors, eight matched far tasks x five arms = 240 trials; four near tasks x five arms = 120. Positive control 12 matched N/O trials total (6 pairs); calibration 10 separate trials; approximately 36 authoring/training episodes if three task sessions and three writing/revision sessions per author, plus separately budgeted validation checks. Approximately 418 scheduled episodes before any additional validation. Task and author blocks are analysis units; repeated tasks with one author are not independent author replications. All arms have same evaluation limits; separately report whole-lifecycle cost including lesson production. Static prompt and placebo cost recorded; no claims of equal total cost unless actually demonstrated.
- Proposed budget bounds may force an earlier calibration-only stop. Do not silently shrink sample or select favorable completed trials. Missing planned trials are logged; partial data remain descriptive.
- Test reproducibility of scoring and analysis from immutable snapshots, not identical stochastic model output. Model version change stops and restarts affected block under preregistered rule. Infrastructure/provider errors retained, with arm-specific versus shared outage categories; shared outages may be rerun once under common rule without deleting original.
- Report capped action counts (mean/median, paired differences), success rates, tokens/spend and uncertainty by author block; report every arm including failures. Use author-clustered intervals with task blocks accounted for when feasible; with six authors, caution on precision. Pre-register analysis code and exclusions before evaluation. Pilot estimates variance and feasibility only.

Instrument verdict (not evidence that learning has or has not occurred):
| Outcome | Rule |
|---|---|
| PASS | All safety/leakage/scoring/restart checks pass; N solve rate 20–80% on calibration set; positive control O uses ≥50% fewer capped actions than matched N without lower solve rate; at least 95% scheduled executed trials have complete records; provider accounting reconciles within 5% on comparable billed usage; no unaccounted planned trials. |
| FAIL | Any escape/leak/unauthorized promotion, bypassed limit, unreproducible scoring or confirmed positive control unable to outperform N in a sufficiently discriminating task set. Halt, preserve evidence, diagnose. |
| INCONCLUSIVE | Underpowered/noisy, floor/ceiling effects, ambiguous positive control, excessive API errors, or caps stop planned trial block. One approved calibration revision only; re-freeze before rerun. No claim of absence of effect. |

### 3.3 Confirmatory A — separate approval

Use pilot variance and cost to calculate sample size/power for ≥20% practically meaningful action reduction (provisional target; Charlie may revise before freeze). Replicate authors (at least 12 independent; increase based on power) and at least two structurally distinct far families. Primary contrast M-P; compare M-S as required specificity check; preserve task success, report action/efficiency with confidence intervals; adjust multiple planned comparisons. Add raw-trajectory arm to test whether compression adds value over saved experience, under comparable context size and cost. Test cross-model teaching only after primary replication, using fresh distinct provider model and frozen artifacts. Do not infer generalized transfer from single model.

Support threshold: pre-specified interval excludes zero in direction of benefit, point estimate meets practical target, no material success-rate degradation (proposed ≤5 percentage points; power for noninferiority assessed), and result replicates on second family. Strong claim of ≥20% requires lower CI bound ≥20%. Evidence against meaningful benefit: interval rules out target and controls work. Otherwise inconclusive; a nonsignificant result alone is not failure. State scope explicitly.

Later meta-learning lineage experiment: independent replicated lineages, equal whole-lifecycle budgets including revision, validation and failed iterations. Compare frozen static S, task-memory K, raw trajectory, and method-revising D that starts from N, proposes strategy after experience and uses gated validation. Assess slope of actions to mastery (e.g. ≥80% correct on disjoint check cases) across at least three novel families with randomized/counterbalanced order and withheld evaluation instances. D must outperform static strategy, not simply inherit one. Agent-created strategy is not weight training. Do not evolve population by selecting lucky winners in pilot; optional generational research later.

## 4. Experiment B — development comparison

### 4.1 Pilot B0: verify measurement, then small greenfield case study

Retain Charlie's original desire to compare building from scratch: after independent accounting/capability check, teams S0, B0 and R1 may each build one *tiny identical* black-box task adapter from empty repositories under a frozen interface and independent acceptance suite. No full schools. Comparable initial scaffolding, publicly documented dependencies, model tier/effort, budgets and clarification answers. Record setup separately, price human minutes, provider failures, test relay, review and tool friction; keep failures. This optional case study measures whole-workflow feasibility/overhead on one greenfield task only, not superiority. Neutral test owner validates suite on correct and deliberately defective fixtures before freeze. Team-produced adapters not used as A's reference harness. If budget is tight, omit greenfield case or use one to calibrate mechanics and explicitly report missing comparisons.

Pilot B1: same neutral frozen starting commit (hash recorded), S0 and R1, six small isomorphic maintenance tickets per arm (12 runs), randomized/counterbalanced order across matched variants, fresh agent sessions, each arm's own code/history retained. Include feature, seeded defect, and takeover/recovery patterns; aim to record accounting reliably, not rank workflows. These pilots can proceed after their own gates even if A is null or canceled. Pilot instrument verdict: all hidden acceptance tests and safety checks reproducible, accounting reconciles within 5%, all human interventions timestamped, matched task/order and start commits confirmed, failures recorded. Missing instrumentation or inaccessible hidden tests -> FAIL/STOP; insufficient resources or unfinished blocks -> INCONCLUSIVE. Do not declare winner.

### 4.2 Confirmatory B — five cells, sequential state

| Cell | Workflow |
|---|---|
| S0 | Single capable coding agent, competent normal project instructions, Git, tests, direct tools as appropriate; no LP-specific materials. |
| S1 | Same as S0 plus frozen LP lessons/procedures as plain artifacts; no Raptor. |
| B0 | Self-organized multi-AI without LP; design setup time separate but counted. |
| R0 | Raptor without LP-specific materials, only standard safe project instructions and essential platform configuration, if genuine separation can be verified. |
| R1 | Raptor + LP procedures/lessons. |

Contrasts: S1-S0 tests LP without Raptor; R1-R0 tests LP within Raptor; R0-B0 compares orchestration bundles; B0-S0 tests multi-AI arrangement; R1-S0 tests whole bundle. Do not infer pure platform/process causality from unisolated contrasts. If R0 removal compromises safety or cannot be verified, omit and label that contrast untestable. No safety controls altered for competition. Keep LP material version and provenance fixed at initial state; subsequent organically learned artifacts retained in own arm under its procedure.

Same neutral initial code commit, identical behavioral requirements and matched concealed test coverage. At least 10 sequential maintenance tickets before any claim about accumulation; plan ≥20 matched tickets per cell subject to measured power and authorization. Each cell carries its own evolving code and notes, fresh sessions between tickets. Ticket order and operator sequence counterbalanced across as many genuinely comparable blocks as feasible; include fresh model contexts, no cross-arm solutions. Record dependence within lineage and differences of cumulative code state; stronger causal claims require multiple independent projects/lineages and ideally second operator, not treating dependent tickets as independent replicates. For pilot power estimates see Claude R01; assumptions not measured yet. Calculate required independent units and study cost before confirmation.

Primary B: cost to independently verified quality gate under maximum caps, with human active minutes converted using preregistered shadow rate (propose $30/hour, sensitivity $0/$30/$60); report raw human minutes, API dollars, wall time separately. Unsolved-at-cap runs retained, censored time/cost to gate and pass-at-cap reported; no artificially cheap win for failure. Secondary: first-submission hidden test pass rate; regression count; cold takeover cost. All mandatory safety/functional gates must pass, no trade of safety for efficiency. Predefine meaningful gain (propose ≥20% cost reduction with no lower pass-at-cap beyond agreed margin) and uncertainty/no-claim rules. Fixed quality gate and cap, not fixed consumed spend. Setup and historical Raptor/LP investment disclosed separately; amortization scenarios across ticket counts, not charged all to one run and not ignored. No free manual relay.

### 4.3 Attribution and confound matrix

| Confound | Mitigation | Residual limit |
|---|---|---|
| Charlie knows Raptor and learns after each arm | Frozen clarification script; same answers broadcast immediately; counterbalanced order; time active interventions; second operator in stronger study | Single operator bias remains |
| Different models, access, tool ergonomics | Match provider/model/effort and resources where feasible, log differences and errors; no claims of pure process in bundle contrast | Tool/provider differences still part of treatment |
| Team B process invention vs existing Raptor | Separate and count design/setup and execution; report marginal and total scenarios | Historical investment imperfect |
| One greenfield build, dependent tickets | Treat as case study; repeated tickets and independent project/lineage replication | No universal superiority from pilot |
| Learning content leaks across arms | Separate accounts/workspaces/repositories; common spec only; independent tests | Human learning not fully removable |
| LP inseparable from Raptor prompt/config | Audit R0 and S1 boundaries | If not separable, restrict claims |
| Conflicted design lead/reviewers | Charlie owns freeze, neutral holder owns tests, independent analysis; preserve dissent | Reviewers may be potential competitors |

### 4.4 Raptor capability audit — required before B, no assumptions

Read-only inventory first, then separately authorized test on isolated copy. Record Verified / Partial / Unverified with exact receipts:
- exact provider model/effort and token usage reconciled against billing within 5%;
- reproducible reset/fresh-session authorized memory only; no hidden carryover;
- independent workspaces and denied cross-arm access;
- R0 genuinely free of LP artifacts without relaxing safety;
- automated or human-mediated build/test execution, time counted;
- backchannel failures/retries, manual interventions, integrity/turn limit interruptions and recovery logs;
- stop/hold and explicit human recovery without lost or duplicated work;
- reproducible analysis and reconstruction of inputs by hashes, not deterministic model outputs.
Claude reports public code inspection at c9155b4, not runtime verification. Actual repository and local runtime may differ. If instrumentation cannot meet common contract, stop or predeclare a bundle feasibility result; do not hide gaps or quietly patch to win. Any necessary neutral instrumentation patch separately approved and accounted.

## 5. Mandatory acceptance, roles and gates

Charlie holds approval authority; design lead drafts, maintains traceability and coordinates, cannot be sole arbiter of its own claims. Name neutral harness builder and separate independent evaluator/hidden-test custodian before implementation; neither B competitor nor accessible connector can hold hidden material. If no human custodian besides Charlie is available, Charlie controls an inaccessible account/storage and deterministic test scripts; acknowledge operator limitations. Independent reviewers inspect receipts and analysis; Charlie resolves outstanding design decisions. No reviewer result authorizes work.

Acceptance suite frozen before implementation; validate against correct mock and deliberately broken mocks. Mandatory checks:
- valid/invalid request, correct deterministic task outcomes, identity, manifest, evidence export, schemas;
- clean restart/hold/stop, ambiguous provider call not replayed, completed run ID not duplicated;
- private marker lookup denied from every student/developer/connector account; deny unauthorized writes and network access; credentials never exposed;
- pre-call hard action/token/spend/time reservation, cap exceeded -> stop and log, provider spend guard where available; test overshoot prevention including retries and concurrent reserved calls; if provider cap unavailable, trusted gateway with dedicated key and conservative reservations or no run;
- malicious lesson cannot change permissions, budget or active lesson; fake approval rejected; only hash-bound authenticated approval can promote, rollback verified; seeded worthless candidates not promoted above preregistered corrected false-pass allowance;
- trusted telemetry not student-writable, snapshot hash checks, costs reconciled, no missing/duplicate events, scoring reproduced from inputs; planted known leak/scoring loophole detected, selective-reporting check counts all runs;
- hidden suite covers published requirements only. Runner and evaluator cannot be altered by competing agents or students.
A safety failure stops that pilot irrespective of performance.

Gates:
| Gate | Output/exit |
|---|---|
| G0 design | R02 acceptance or documented resolutions; Charlie approves design revision and explicit limits. |
| G1 protocol/contract | Choose model, isolation, role owners, seed commitments, spec, analysis thresholds, fixture tests and exclusion rules; Charlie approves only scoped pilot. |
| A2 harness/calibration | Neutral minimal reference harness; acceptance/safety PASS; cost sample and task controls; stop if cap projected exceeded. |
| A3 instrument pilot | Run predeclared blocks; evidence receipts, analysis and instrument verdict. Separate approval to confirm or expand. |
| B2 capability/accounting | Separate Raptor audit, hidden test custody and matched neutral fixtures, user-approved scope. |
| B3 case study/pilot | Optional micro-greenfield and six-ticket feasibility comparison; separate verdict; no superiority claim. |
| A4/B4 confirmation | New power/cost plan using measured variance, fresh heldout tests, independent review, Charlie approval. |
| School expansion | Each room/partnership/technology must answer a validated question, with new scope and safety review. |

## 6. Resource envelope — proposal, not permission

Review estimates differ substantially (Gemini pilot $17–$63, 11–19 human hours; Claude pilot A $10–$500, 15–40 hours; Grok broader pilot low hundreds to low thousands over weeks). Different episode and scope assumptions; do not average or treat as verified pricing.

Proposed low-cost staged ceiling pending Charlie:
- G0–G1 planning and neutral harness compatibility: up to 5 calendar days, 4 Charlie hours, $15 incremental model spend.
- A2 calibration: up to 5 calendar days, 4 Charlie hours, $25 additional (including initial ten trials). Project whole planned block from measured upper cost; compare with remaining envelope.
- A3 instrument pilot: up to 14 additional calendar days, 12 Charlie hours, $110 additional. Total A envelope $150 and 20 Charlie hours across these phases (time caps accrue; no automatic increase). At $0.25 per 418 episodes, gross worst-case model calls $104.50 before extra validation/building; phase reservations must fit actual remaining budget. No obligation to spend full cap. Track time and cost daily.
- B2/B3: separate proposal $100 maximum, 10 Charlie hours, 14 calendar days total, first two sample runs to see whether all planned work fits. Do not start optional greenfield or remaining tickets if projection exceeds approved cap. No B expenditure authorized yet; scope reduction only by approved pre-run revision, not cherry-picking results.
- Confirmatory A/B estimates deferred until observed variance and unit costs; stronger designs may be unaffordable and that is a legitimate stop outcome.

Stop when first approved resource ceiling, boundary failure, model drift, invalid accounting or invalid oracle occurs; preserve state and evidence, obtain explicit restart/re-scope approval. No unbounded activity or self-directed spending. Charlie's actual limits remain unknown until G0 decision.

## 7. Deferred vision

School as learning environment retains original creative ideas: play/recess, double-loop reflection, teach-to-learn, Mistake Museum (reconstruct original failure with permission, independent student investigation), validated knowledge, cultural inheritance, forgetting/retiring, neural experiments and partnerships. Add individually after evidence of value. Exploration is separately bounded, randomized options and fresh sessions, compared against control; behavioral preferences are not evidence of felt curiosity. Tic-Tac-Toe is a demonstration of persistence across a loss/lesson/rematch, not proof of learning or transfer.

## 8. Remaining decisions and next review

R02 is a targeted review of design and finding dispositions, not an implementation request. Confirm pilot workload and stop-loss choices; test whether primary outcomes actually answer limited claims; attack hidden-test and approval boundaries; verify each finding's disposition. Check if the optional greenfield study plus repeated tickets preserves Charlie's intended comparison while controlling cost. No external claims are accepted by majority vote.

Once R02 closes design blockers, present Charlie a short approval package: selected pilot order, actual maximum dollars/hours, roles, model and isolation, conditions for proceeding. Do not create execution queue, install tooling, modify code or authorize runs until explicit approval.

**Process > Tool remains a hypothesis.** The results may favor either approach, neither, or show different benefits for different tasks.
