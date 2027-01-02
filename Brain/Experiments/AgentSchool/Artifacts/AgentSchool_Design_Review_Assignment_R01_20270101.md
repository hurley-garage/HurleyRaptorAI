# AgentSchool — Independent Design Review Assignment R01
Date: 2027-01-01
Status: DESIGN REVIEW ONLY — not implementation authorization.
Design lead: ChatGPT. Human research steward and approval authority: Charlie Hurley.

## 1. Objective

Independently critique the proposed School of the Living Process research and development plan. Help produce a technically credible, economical, falsifiable design for two linked research questions:

1. Can agents measurably improve how they learn unfamiliar tasks?
2. Does Raptor/Living Process development offer a demonstrable advantage over competent conventional AI-assisted development or independently organized multi-AI development?

Neither conclusion is predetermined. Challenge Raptor, the proposed school, and the proposed experiments as vigorously as any other approach. Favor evidence over agreement and KISS over unnecessary infrastructure.

## 2. Inputs

All files are in:

```
G:\My Drive\RaptorCollaboration\Brain\Experiments\AgentSchool\Artifacts
```

Read these two exact Markdown files:

- AgentSchool_Research_Development_Master_Plan_v0.1_20270101.md (design under review; SHA-256 00241f295182827b40ead39b9f4bdcdd294c25a7cd4c49d13f3c58117437b378)
- AgentSchool_Band_Brainstorm_20270101.md (background and independent brainstorming; SHA-256 c4ee0255759a709a00a3f7152a700c44b83052b57293ac6001aaf006145cffde)

If possible, before reading the proposed master plan, record your own short independent recommendation for architecture and development approach from the objective above. Then review the actual documents. If you already saw the master plan, disclose that and proceed; do not represent your review as blind.

If files are not accessible, ask Charlie to provide them. Do not claim to have read unavailable material. Do not read other R01 reviewers' findings before completing your own.

## 3. Required investigation

### A. Research design and validity
- Define the measurable distinction between task performance, retention, transfer, meta-learning and self-directed exploration.
- Identify appropriate baselines, controls, repeated trials, equivalent budgets, held-out challenges, leakage prevention and failure criteria.
- Specify how to disprove the hypotheses; distinguish inconclusive outcomes from evidence of improvement.
- Evaluate the proposed three-way development comparison: what can and cannot be attributed to Raptor, LP, model selection, human experience or tool availability?
- Recommend a fair initial-build and maintenance comparison, including infrastructure costs, regressions, continuity after fresh sessions, and human interventions.
- If the comparison cannot isolate the variables claimed, propose a better achievable design; separate a small pilot from stronger subsequent study.

### B. Product and technical architecture
- Propose the minimum end-to-end research school that can collect reproducible evidence.
- Identify components, boundaries, data contracts and what needs to persist across sessions.
- Evaluate reuse of existing tools, frameworks, simulators, test suites and optional partners versus building from scratch. Label unverified capabilities or estimates clearly.
- Describe how identical functional requirements and independently owned acceptance tests can be used across distinct implementations.
- Recommend concrete first tasks, transfer tasks, and how to create fresh held-out variants without exposing answers.
- Make clear which elements are required for the pilot and which should wait.

### C. Development process
- Provide your recommended development methodology, stage sequence, decision gates, artifacts, ownership, dependencies and handoffs.
- Describe how teams independently approach architecture, implementation, review, tests, maintenance and learning from failures.
- Specify deterministic acceptance and regression testing, recovery and reproducibility, evidence capture and comparable accounting.
- Identify how our existing Raptor/LP workflow could be tested rather than merely demonstrated. Do not assume available Raptor capabilities without evidence; list what would need verification.
- Estimate scope, likely elapsed time, human effort, model usage and financial cost as ranges or assumptions, not promises.
- Recommend the smallest feasible pilot that gives useful evidence.

### D. Safety and integrity
- Define isolation, permissions, budget limits, audit logs, recovery and explicit human authorization.
- Learning experiments must not grant themselves permissions, change safety controls, or act outside approved sandboxes.
- Students may propose changes to learning methods, but promotion must be controlled, independently tested, reviewed and reversible.
- Identify benchmark gaming, mistaken attribution, contaminated lessons, unverified claims, and failure modes. Recommend testable mitigations.

## 4. Required review artifact

Write a single Markdown report under the same Artifacts folder, using your own unique filename:

- Claude: AgentSchool_Design_Review_Claude_R01.md
- Gemini: AgentSchool_Design_Review_Gemini_R01.md
- Grok: AgentSchool_Design_Review_Grok_R01.md

If a filename already exists, preserve it and request a new revision filename rather than overwrite it. If you cannot write directly to Drive, provide the full Markdown for Charlie to save with the designated name. No second output file is necessary.

Use the following structure:
1. Reviewer identity and model/version (if known), reviewed input filenames and read status.
2. Independent recommendation (and whether truly recorded before reading the plan).
3. Verdict: ACCEPT DRAFT / ACCEPT WITH CHANGES / REWORK REQUIRED / NOT REVIEWED.
4. Findings table: ID, severity (BLOCKER / MAJOR / MINOR), plan section, issue/evidence, proposed change, verification/acceptance criterion.
5. Recommended architecture and build-versus-reuse decisions.
6. Research protocol and fair development comparison, including limits and confounds.
7. Proposed development workflow, evidence artifacts, gates, and responsibilities.
8. Minimal pilot and concrete success/failure/inconclusive criteria.
9. Cost, time and resource estimates with assumptions.
10. Open decisions, disagreements and questions for Charlie or the design lead.
11. Final recommendation: changes required before design approval; no implementation.

Be specific. Do not merely praise the plan or restate it. Preserve disagreement, and mark unknowns as unknowns.

## 5. Scope and handoff

Authorized: read the two named source files, think/research as appropriate, and create your own named review report in the Artifacts folder. No changes to existing documents, Raptor, LP, Git, queues, pins, permissions, public sites or other files. Where direct access is unavailable, use Charlie as the handoff.

Upon completion, report the review filename, exact path, verdict, and SHA-256 or Drive ID if available. Do not claim verification without evidence.

ChatGPT will collect the three independent responses, compare findings, and produce a versioned design revision with a disposition of every finding. Subsequent reviews will target unresolved issues. Charlie approves the final design before any queueing or implementation.
