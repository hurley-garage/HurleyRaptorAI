# AgentSchool — R01 Review Dispositions and R02 Assignment
Date: 2027-01-01
Status: DESIGN REVIEW ONLY; no implementation, queueing, repository work, spending or experiments authorized.
Lead: ChatGPT. Approval authority: Charlie Hurley.

## 1. Evidence and interpretation

Original v0.1 and brainstorming preserved. Three R01 reports are present in the Artifacts folder and were read in full. Claude and Gemini recommend REWORK REQUIRED; Grok recommends ACCEPT WITH CHANGES. The opinions are critiques, not empirical evidence. Claude self-identifies as the previously unattributed third brainstorm contributor; prior artifact not modified.

R01 source IDs (as listed in the folder):
- Claude: 1PF1AVOXmWp9XmdfKtXIeWD_APD7GenCF, 30,229 bytes.
- Gemini: 1vcPFBYFdiF3wOuzxTPyZeTe9kWuOoFcy, 40,612 bytes.
- Grok: 1clOVJbbC4FcesNtD1Fi_ZWSjnXoKeUb1, 16,723 bytes; Drive SHA-256 643f5f6f62393a8d802d4b19ed77523579058efbd80681f42c59473fd3783804.
Drive did not expose SHA-256 for Claude or Gemini in metadata; their content reads and identities are verified, not byte-level hashes. R01 cited studies, provider versions, and code findings are reported by reviewers, not independently verified by the design lead.

Disposition labels:
- Incorporated: design revision contains the specified change (not execution proof).
- Modified: concern accepted, but alternative design or scope selected; reasons stated.
- Deferred: explicitly scheduled for later research, not a prerequisite for instrument pilot.
All items remain **pending R02 validation**. Tests, budget approvals, role appointments and capability evidence are gates, not completed work.

## 2. Claude — 21 findings

| ID | Severity | Disposition | Resolution in v0.2 / evidence still required |
|---|---|---|---|
| C-01 | BLOCKER | Modified | §4: optional micro-greenfield case, six-ticket measurement pilot, repeated matched sequential tickets and independent replication for confirmation. No case-study superiority. Actual power calculation after measured variance, before confirmation; pilot expressly not powered. |
| C-02 | BLOCKER | Incorporated | §4.2 five cells S0/S1/B0/R0/R1; named contrasts; omit R0 if LP cannot be separated safely. Claims restricted to bundles where necessary. |
| C-03 | BLOCKER | Incorporated | §§1,3,5: A neutral harness independent of B; separate gates. |
| C-04 | BLOCKER | Incorporated | §3 distinguishes agent-authored M from human static S and actual longitudinal D strategy revision. No claim of meta-learning from a helpful prompt. |
| C-05 | BLOCKER | Incorporated | §§2.1,5 independent inaccessible evaluator account/storage, opaque references, planted marker test from every relevant account, hash commitment. Hidden materials never in shared Drive or repo. |
| C-06 | MAJOR | Incorporated | §3.2 P placebo and S static controls, size within 10% for artifact arms. |
| C-07 | MAJOR | Incorporated | §3.2 O known-rules positive control, measured before interpretation, threshold and calibration gate. |
| C-08 | MAJOR | Incorporated | §3.2 six independent authors, author block analysis; §3.3 ≥12 authors for confirmation with power-based increase. |
| C-09 | MAJOR | Incorporated | §2.2 validation then confirmation, predeclared candidate count, multiplicity correction, seeded negative candidate check §5. Numerical promotion threshold and false-pass allowance freeze at G1 before tests. |
| C-10 | MAJOR | Incorporated | §3 primary capped actions with success; §4 primary cost-to-quality gate under caps, failures censored, three secondary outcomes, price sensitivity. |
| C-11 | MAJOR | Incorporated | §4.4 accounting audit, provider reconciliation tolerance 5%, manual test relay tracked; no Raptor dynamics assumed. |
| C-12 | MAJOR | Incorporated | §4.3 counterbalance, time interventions, freeze clarifications, second operator for stronger study. |
| C-13 | MAJOR | Modified | §4 B maintenance begins same neutral commit. Greenfield case retained separately from maintenance and separate from A harness because Charlie explicitly wants from-scratch comparison. |
| C-14 | MAJOR | Incorporated | §4.2 ≥10 sequential before accumulation claim; propose ≥20 per cell, independent project/lineage replication and power plan. Six-ticket pilot only instrumentation. |
| C-15 | MAJOR | Incorporated | §5 Charlie freezes protocol, neutral builder and separate hidden-test holder, independent analysis; specific owners to be named at G1. |
| C-16 | MAJOR | Incorporated | §§2.1–2.2,5 treat lesson text as untrusted, enforce permissions externally, malicious input test. |
| C-17 | MAJOR | Deferred | §3.3 raw trajectory arm in confirmatory stage, compare compression with simply preserving experience. |
| C-18 | MINOR | Incorporated | §7 explicitly corrects Tic-Tac-Toe description to persistence demonstration, not transfer proof. |
| C-19 | MINOR | Deferred | §§3.1,7 shuffled choices, chance comparison and preference stability after pilot. |
| C-20 | MINOR | Incorporated | §1 records actual sequence and review exposure; no consensus-as-proof claim. |
| C-21 | MINOR | Incorporated | §2 four core primitives and independent analysis script; rooms deferred. |

## 3. Gemini — 9 findings

| ID | Severity | Disposition | Resolution in v0.2 / evidence still required |
|---|---|---|---|
| F-01 | BLOCKER | Incorporated | §§1,4.3 separate research pilots, explicit confound matrix, counterbalanced maintenance and setup accounting. B does not depend on A learning signal. |
| F-02 | BLOCKER | Modified | §3 defines five constructs, N/P/K/M/S/O controls, 6 author blocks and 418 scheduled episodes, concrete caps and instrument thresholds, S vs M, D lineage experiment later. Do not make underpowered pilot a learning hypothesis verdict. Confirmatory power, thresholds and preregistration required. |
| F-03 | BLOCKER | Incorporated | §2 four primitive CLI/JSON harness, no GUI; compatibility spike and timebox §6. One-week build not guaranteed, stop if approved envelope exhausted. |
| F-04 | MAJOR | Incorporated | §§2.1,3.2,5 private secret seed commitments and generated tasks, deny-access tests, leakage scans; no predictable seed ranges or public oracle. Procedural novelty reduces but does not prove absence of pretraining leakage. |
| F-05 | MAJOR | Incorporated | §4.4 mandatory evidence-based capability audit before B, explicit telemetry/reset/automation/retry/accounting checks; output still pending authorization and execution. |
| F-06 | MAJOR | Incorporated | §§2,5 OS isolation/allowlisted action boundary, independent budgets, proposal lifecycle with screening and confirmation, authenticated human approval (hash alone not authority), adversarial tests. |
| F-07 | MAJOR | Incorporated | §6 proposed hard resource envelopes, pre-run projection and stop-loss, independent B gate. Actual cap approval pending Charlie. |
| F-08 | MINOR | Deferred | §§3.1,7 play and exploration deferred, randomized behavioral metrics. |
| F-09 | MINOR | Incorporated | §1 provenance corrected, actual chronology and review blindness disclosures. |

## 4. Grok — 9 findings

| ID | Severity | Disposition | Resolution in v0.2 / evidence still required |
|---|---|---|---|
| F1 | BLOCKER | Incorporated | §4 pilot two-track measurement, optional three-track case, five-cell confirmation, full accounting and attribution limits. |
| F2 | BLOCKER | Incorporated | §§2,3,5 inaccessible evaluation materials, candidate promotion with independent validation and fresh confirmation; frozen experimental artifacts are not promoted on test scores. |
| F3 | MAJOR | Modified | §2 minimal four primitives and analysis, human-readable report rather than dashboard. No separate classroom or UI. |
| F4 | MAJOR | Incorporated | §§2.2,4,5 shared behavioral interface, independent acceptance suite frozen and validated on correct/broken examples, restart and cost/safety checks. |
| F5 | MAJOR | Modified | §§3,4 pilot operational metrics and calibration thresholds; no inferential winner decision at low power. Confirmatory practical target and interval rules, sample size based on pilot variance. |
| F6 | MAJOR | Incorporated | §§2,5 technical boundary, trusted audit, budgets, hold/recover, externally enforced human gates and acceptance tests. |
| F7 | MINOR | Incorporated | §1 explicitly preserves original independent recommendations and review exposure; no retroactive blindness. |
| F8 | MINOR | Incorporated | §6 ranges from each review separated, staged proposed budgets and re-estimation. |
| F9 | MINOR | Deferred | §7 unstructured exploration after controlled instrument pilot; not a success condition. |

39 findings total (21 Claude + 9 Gemini + 9 Grok); 10 blockers (5 Claude + 3 Gemini + 2 Grok). No finding discarded. No blocker marked empirically closed.

## 5. Material design choices and unresolved disagreement

- Claude argues A and B must be independent, while Gemini recommends gating B on A's success; adopt independence, schedule A first by default for cost, but do not make a positive learning result prerequisite for a valid software process study.
- Claude recommends dropping a product race; Grok and Gemini retain a scoped build/maintenance comparison. Charlie wants independently building from scratch tested. Preserve optional micro-greenfield case plus neutral starting code for stronger maintenance comparison. No winner/generalizable conclusion from case study.
- Gemini proposes four-arm learning pilot with static meta-prompt and dynamic strategy-revising arm; Claude emphasizes placebo, independently authored artifacts, positive control and author replication. Pilot first measures the instrument with N/P/K/M/S/O. D and true lineage improvement are later gated; inherited strategies and meta-learning are distinct. Cross-model teaching and raw transcript comparisons delayed until primary instrument works.
- Gemini proposes significance thresholds on a small number of heldout seeds; Claude warns of low power and clustered variation. Adopt instrument-only pilot with descriptive uncertainty, no failure-by-nonsignificance. Confirmatory sample size based on measured variance. Numerical thresholds, schedules, human-time/spend caps are lead proposals subject to R02 and Charlie's approval.
- Claude's reported code inspection is not an executable capability audit. No assumption Raptor can already provide all required features. Do not authorize a patch as part of design review.
- Full meta-learning school ambitions remain in §7; no need to build a dashboard, new framework, train a network, or partner before first evidence.
- Key open approvals: actual resource limits and order, precise model/provider, isolation mechanism, independent custodian, role owners, price for human-time sensitivity, meaningful effect thresholds, promotion test criterion, specific neutral fixtures & secure seed ownership. Resolve before the relevant protocol freeze. A/B implementation remains unapproved.

---

## 6. R02 review assignment — all reviewers

Read:
1. AgentSchool_Research_Development_Master_Plan_v0.2_20270101.md (SHA-256 d6078f317af770a52215813ec9ca5ed8517f8b666aecec0677ea8241213ee72b)
2. This disposition and assignment.
3. Your own R01 review, and original v0.1 if needed. You may consult other R01 reviews for disagreements after checking your own findings; do not read other R02 outputs before writing yours.

Location:
```
G:\My Drive\RaptorCollaboration\Brain\Experiments\AgentSchool\Artifacts
```

Targeted verification, not a fresh unconstrained brainstorm:
- Verify each of your R01 finding IDs: RESOLVED_IN_DESIGN / PARTIALLY_RESOLVED / UNRESOLVED / DEFERRED_ACCEPTABLY. Cite v0.2 section, concrete deficiency if any, minimal proposed change, and what remains an execution gate. Do not mistake a proposed test for passed evidence.
- Challenge the separate instrument pilot, budgets and workload arithmetic (including authorship and validation), selection of N/P/K/M/S/O, scope of meta-learning claims and sufficient positive control, caps, clustering, variable attribution, leakage, approval enforcement, and B greenfield/maintenance fairness.
- Review confirmatory design for falsifiability, constraints and independence. Distinguish what must be fixed in the design now from detailed implementation/protocol choices that can safely remain explicit gates.
- Identify only new substantive blockers/major defects; propose targeted changes, not a larger architecture without justification.
- Give verdict: ACCEPT FOR HUMAN DESIGN APPROVAL / ACCEPT WITH SPECIFIC CHANGES / REWORK REQUIRED. Conditional acceptance must name exact conditions. No implementation is authorized.
- Include your model/version if known, file read status, disclosure of prior exposure, and a final prioritized list of decisions Charlie must make. Separate design verdict from actual execution readiness.

Save your one independent report in the same folder, preserving existing files:
- AgentSchool_Design_Review_Claude_R02.md
- AgentSchool_Design_Review_Gemini_R02.md
- AgentSchool_Design_Review_Grok_R02.md

If direct writing unavailable, supply Markdown for Charlie to save. Do not modify any prior files, Raptor, LP, Git, queues, permissions or other assets. Report exact filename, verdict and Drive ID or checksum if verified.

Lead will reconcile R02, revise only where justified, and present a concise approval package to Charlie. No spending or implementation until explicit human authorization.
