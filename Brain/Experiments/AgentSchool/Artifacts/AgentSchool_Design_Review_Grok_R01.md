# AgentSchool — Independent Design Review R01 (Grok)

**Reviewer identity:** Grok (xAI)  
**Model/version:** Grok 4 (as of 2027-01-01 session)  
**Reviewed inputs:**
- `AgentSchool_Research_Development_Master_Plan_v0.1_20270101.md` (read in full; SHA-256 from assignment: 00241f295182827b40ead39b9f4bdcdd294c25a7cd4c49d13f3c58117437b378)
- `AgentSchool_Band_Brainstorm_20270101.md` (read; contains ChatGPT, Gemini, and Grok brainstorm responses)

**Read status:** Both named source files were accessible and read.  
**Disclosure:** I previously contributed the Grok brainstorm response that appears in the Band Brainstorm document. I also saw the Master Plan draft before writing this review (it was provided in the same conversation flow). This review is therefore **not blind**. I have not read any other R01 reviewer findings.

---

## 2. Independent recommendation (recorded with disclosure of prior exposure)

Even with prior exposure, my independent stance remains:

The highest-value research target is **measurable improvement in sample-efficient transfer and meta-strategy selection**, not a large educational platform.  

Minimum viable research school:
- A small set of agents with identical base models and fixed resource budgets.
- Persistent, versioned, human-auditable memory and strategy documents.
- A sequence of held-out transfer challenges whose solutions are never visible to the student agents during training.
- Explicit cost accounting for every experience (tokens, tool calls, memory writes).
- A control group that receives no persistent lessons and a treatment group that receives only validated, transfer-tested lessons.
- Independent evaluation harness that the development teams cannot modify.

For the development comparison (Experiment B), three tracks are conceptually useful, but the comparison will be confounded by human experience, model choice, tooling familiarity, and prior Raptor investment. The only fair early comparison is a tightly scoped “walking skeleton + one maintenance challenge” with full cost and intervention logging. Do not claim process superiority from a single build.

Prefer extreme KISS: one challenge family first (e.g., variants of logic/strategy tasks or simple debugging), file-based persistence, independent acceptance tests owned outside the teams, and explicit failure criteria. Defer neural training, open-ended play, multi-room metaphors, and large curricula until the pilot produces transferable evidence.

---

## 3. Verdict

**ACCEPT WITH CHANGES**

The Master Plan is directionally strong, intellectually honest about wanting falsifiable results, and correctly refuses to predetermine that Raptor/LP must win. The three-team structure and emphasis on transfer, retention, and maintenance are valuable. However, several design elements remain under-specified for experimental validity, cost control, and isolation of variables. Changes are required before design approval and any implementation authorization.

---

## 4. Findings table

| ID | Severity | Plan section | Issue / Evidence | Proposed change | Verification / Acceptance criterion |
|----|----------|--------------|------------------|-----------------|-------------------------------------|
| F1 | BLOCKER | §2 Competing approaches, §5 Measurement | Three-way comparison cannot cleanly isolate “Raptor/LP value” from multi-agent collaboration, human familiarity with Raptor, prior sunk cost in Raptor infrastructure, model selection, and tool access. Existing Raptor development costs are acknowledged but the protocol for equalizing them is vague. | Explicitly treat the comparison as exploratory and multi-factor. Require full cost accounting (human hours, model $ , infra overhead, recovery time) and pre-register which variables will be treated as confounds vs. primary outcomes. Consider a 2-track pilot first (Conventional vs Raptor) before full 3-track. | Pre-registered analysis plan that lists confounds and states that superiority claims require repeated trials and maintenance-phase data. |
| F2 | BLOCKER | §6 First school term, §7 Educational process | Insufficient specification of how “meta-learning group” lessons are validated before inheritance, how leakage of challenge solutions is prevented, and what constitutes a held-out transfer task. Risk of contaminated lessons and circular evaluation. | Require that all lessons promoted to the meta-learning group must pass independent transfer tests on held-out variants before any student inherits them. Evaluation materials must live outside student-accessible storage. | Written protocol for lesson promotion + independent evaluation harness that development teams cannot edit. |
| F3 | MAJOR | §3 Architecture concepts | “Classroom / Playground / Laboratory / Library / Mistake Museum / Workshop” is a useful conceptual map but risks premature architecture if treated as required components. Increases surface area without proven necessity for the pilot. | Treat the rooms as optional metaphors. For the pilot, collapse to: Student registry, Challenge presenter, Attempt recorder, Lesson store (proposed vs validated), Evaluation runner, Research dashboard (human-only). | Pilot scope document lists only the minimal components above as required. |
| F4 | MAJOR | §4 How we build it, Phase 2–3 | “Walking skeleton” is correct, but the plan does not define concrete first functional requirements or acceptance tests with enough precision for three independent teams to implement comparably. | Freeze a short, versioned functional specification + independent acceptance test suite before any team begins coding. Include persistence across restart, permission boundaries, and cost logging as acceptance criteria. | Signed-off requirements + acceptance tests exist and are inaccessible to modification by the three teams. |
| F5 | MAJOR | §5 Measurement table | Metrics are sensible but lack operational definitions, sample sizes, statistical thresholds, or rules for “inconclusive.” Risk of post-hoc interpretation. | Add operational definitions, minimum number of repeated trials, and explicit success / failure / inconclusive thresholds for both Experiment A and B. | Pre-registered thresholds included in the research agreement. |
| F6 | MAJOR | §10 Safety | Safety principles are correct and non-negotiable, but the plan does not yet specify the concrete isolation mechanism, budget enforcement, or audit log format that all three teams must satisfy. | Require a shared safety contract (sandbox boundaries, hard budget counters, immutable audit logs, human authorization gates) that is part of the acceptance tests. | Safety contract is versioned and verified by independent tests before school term begins. |
| F7 | MINOR | §1 & §12 | The plan correctly wants independent proposals first, yet the Master Plan already contains a fairly detailed recommended process. This creates mild anchoring risk. | Keep the independent-proposal phase strict; the current Master Plan should be treated as one input among others, not the default. | Reviewer reports and original independent proposals are archived before any reconciliation. |
| F8 | MINOR | Overall | Cost, elapsed time, and human effort estimates are largely absent. Without ranges, prioritization and go/no-go decisions remain vague. | Add rough order-of-magnitude estimates (see Section 9 of this review) and update after the pilot design is frozen. | Cost/time section present in the revised plan. |
| F9 | MINOR | §9 Independent exploration | Unstructured play is interesting but secondary. Including it in the first term risks diluting the core transfer/meta-learning measurement. | Defer open-ended interest/play experiments until after the controlled learning groups produce baseline evidence. | Pilot success criteria do not depend on unstructured exploration results. |

---

## 5. Recommended architecture and build-versus-reuse decisions

**Minimum end-to-end research school (pilot):**

- Student identity + configuration + versioned memory store (file-based or lightweight DB; must survive process restart).
- Challenge interface that can present a problem, accept an attempt, and return observable outcome + cost.
- Lesson store with two clear states: Proposed and Validated (validation requires independent transfer evidence).
- Evaluation harness owned outside the development teams; can inject held-out challenges and measure retention/transfer.
- Human research dashboard that shows costs, interventions, lesson promotion history, and raw evidence.
- Hard resource budgets per student (tokens, tool calls, wall time) that are enforced and logged.

**Build vs reuse:**
- Reuse existing Raptor backchannel, job, lesson, and append/replace mechanisms **only inside Team C** and only after verifying the specific capabilities needed (persistence across fresh sessions, cost logging, isolation). Do not assume unverified Raptor behaviors.
- Prefer simple file-system or SQLite persistence over new frameworks for the pilot.
- Reuse existing evaluation ideas from the Tic-Tac-Toe experiment as a warm-up, then move to held-out variants and new domains.
- Avoid building a multi-room UI, neural training loop, or large curriculum for the pilot.
- Optional later: Gymnasium-style or other standard environments if the first challenge family needs them; do not make them prerequisites.

Identical functional requirements + independently owned acceptance tests are mandatory across all teams.

---

## 6. Research protocol and fair development comparison

**Experiment A (Agent Learning) – core distinctions:**
- Task performance: success on the current challenge.
- Retention: performance after session restart with memory restored.
- Transfer: performance on held-out variants or new domains never seen during the learning phase.
- Meta-learning: measurable improvement in sample efficiency or strategy selection across successive unfamiliar tasks.
- Self-directed exploration: secondary; observe but do not let it dominate the primary metrics.

Baselines: identical model, identical tool access, identical budget, control group with no inherited lessons.  
Repeated trials required.  
Leakage prevention: evaluation challenges and solutions live outside student-writable storage; promotion of lessons requires independent re-testing.  
Failure criteria: no statistically detectable transfer advantage after a pre-registered number of trials and budget; or lessons that improve training performance but degrade transfer.

**Experiment B (Development comparison):**
What can be attributed is limited. Raptor’s prior investment, the human steward’s familiarity, and any difference in model or tool access are confounds.  
Fairer initial design: tightly scoped walking skeleton + one defect + one new requirement + one “fresh agent/developer takeover.” Log every human intervention and every infrastructure failure. Treat results as exploratory evidence, not definitive ranking.  
A pure 3-team race on a larger system will be hard to interpret; prefer staged comparison.

---

## 7. Proposed development workflow, evidence artifacts, gates, and responsibilities

1. **Freeze research agreement** (requirements, acceptance tests, safety contract, measurement definitions, cost accounting rules). Human steward signs.
2. **Walking skeleton** built once (or by each team under the same frozen spec) and independently accepted.
3. **Three tracks** implement remaining scope under identical external tests. Full history captured.
4. **Independent acceptance** (functional, persistence, recovery, safety, cost logging).
5. **First school term** with pre-registered student groups and challenges.
6. **Maintenance challenge** and takeover test.
7. **Research review** by independent Band members; disposition of every finding.

**Artifacts that must exist:**
- Versioned requirements + acceptance tests.
- Per-team development log (interventions, failures, costs).
- Lesson promotion records with evidence links.
- Raw evaluation results (not just summaries).
- Final comparison table with confounds explicitly listed.

**Gates:** No progression to school term until acceptance tests and safety contract pass. No lesson inheritance until transfer evidence exists.

Raptor/LP workflow itself becomes one of the subjects under test, not the assumed superior method.

---

## 8. Minimal pilot and concrete success / failure / inconclusive criteria

**Pilot scope:**
- One challenge family (recommend: progressive logic/strategy or simple multi-step debugging tasks with clear held-out variants).
- 3–6 student instances (control / knowledge / meta-learning) with identical base model and budget.
- 5–10 learning episodes + 3–5 held-out transfer challenges.
- Walking-skeleton school with the minimal components listed in Section 5.
- Full cost and intervention logging.
- One maintenance/takeover test after the term.

**Success (Experiment A):** Pre-registered transfer or sample-efficiency advantage for the meta-learning group that survives independent re-evaluation and is not explained by leakage or budget differences.

**Failure:** No detectable advantage, or advantage that disappears on true held-out tasks, or systematic contamination of lessons.

**Inconclusive:** Effect sizes within noise, insufficient statistical power, or confounding by model stochasticity that cannot be averaged out with the chosen trial count.

**Success (Experiment B):** Clear, logged differences in human intervention time, recovery cost, or maintenance velocity that can be inspected by outsiders. Do not declare overall superiority from one pilot.

---

## 9. Cost, time and resource estimates (assumptions, not promises)

Assumptions: small team (Charlie + 1–2 AI specialists part-time), existing Raptor already running, modest model usage, no new large compute cluster.

- Design freeze + independent reviews: 1–2 weeks calendar, low model cost.
- Walking skeleton (shared or per-team): 1–3 weeks, moderate model + human hours.
- Full pilot implementation + first school term + maintenance challenge: 4–8 weeks calendar.
- Model spend (rough): low hundreds to low thousands of dollars depending on model choice and number of trials; enforce hard budgets.
- Human effort: highest during requirements freeze, acceptance testing, and research review; lower during autonomous student runs.

These are order-of-magnitude only. Re-estimate after the functional specification is frozen.

---

## 10. Open decisions, disagreements and questions for Charlie or the design lead

1. Will the pilot use a single shared walking skeleton or force each team to build its own from the frozen specification?
2. What is the concrete first challenge family, and who owns generation of held-out variants?
3. How will prior Raptor infrastructure cost be amortized or excluded so the comparison remains interpretable?
4. Is a 2-track (Conventional vs Raptor) pilot acceptable before committing to the full 3-track design?
5. What hard budget (tokens / $ / wall time) per student will be enforced in the first term?
6. Who has final authority to promote a lesson from Proposed to Validated, and what evidence threshold is required?
7. Should unstructured “recess” / interest observation be completely deferred from the pilot?

Disagreement with the draft: the conceptual multi-room architecture and the ambition of the first school term are larger than necessary for the first falsifiable evidence. Prefer radical reduction of surface area.

---

## 11. Final recommendation

**Changes required before design approval:**

- Add operational definitions, leakage controls, and pre-registered success/failure/inconclusive criteria.
- Reduce pilot architecture to the minimal components that can collect transfer and cost evidence.
- Strengthen isolation of evaluation materials and lesson validation.
- Explicitly treat the three-way development comparison as exploratory and multi-factor; consider a smaller first comparison.
- Add rough cost/time ranges and a concrete safety contract that becomes part of acceptance.
- Keep the independent-proposal spirit: do not let the current Master Plan become the unexamined default.

No implementation is authorized by this review. The plan is promising precisely because it is willing to be wrong about Raptor and about agent meta-learning. Preserve that willingness, tighten the experimental controls, and start smaller than the current draft implies.

---

**Review filename:** `AgentSchool_Design_Review_Grok_R01.md`  
**Intended path:** `G:\My Drive\RaptorCollaboration\Brain\Experiments\AgentSchool\Artifacts\AgentSchool_Design_Review_Grok_R01.md`  
**Verdict:** ACCEPT WITH CHANGES  
