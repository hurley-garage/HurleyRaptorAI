# AgentSchool — Independent Design Review R02 (Grok)

**Reviewer identity:** Grok (xAI)  
**Model/version:** Grok 4 (session dated 2027-01-01)  
**Files read:**
- `AgentSchool_R01_Disposition_and_R02_Assignment_20270101.md` (full)
- `AgentSchool_Research_Development_Master_Plan_v0.2_20270101.md` (full; SHA-256 cited in assignment: d6078f317af770a52215813ec9ca5ed8517f8b666aecec0677ea8241213ee72b)
- Own R01 review (`AgentSchool_Design_Review_Grok_R01.md`)
- Original v0.1 and Band Brainstorm consulted as needed for context

**Disclosure:** Prior exposure to v0.1 and my own R01 findings is acknowledged. I have not read other R02 reviews. This is a targeted verification of dispositions against v0.2, not a fresh unconstrained redesign.

**Status of this review:** Design review only. No implementation, spending, queueing, or experiments authorized.

---

## 1. Status of my R01 findings

| R01 ID | Severity | Disposition claimed in R01 map | My R02 verification | Notes / remaining gate |
|--------|----------|--------------------------------|---------------------|------------------------|
| F1 | BLOCKER | Incorporated | **RESOLVED_IN_DESIGN** | §4 now uses pilot two-track measurement, optional three-track / five-cell confirmation, full accounting, and explicit attribution limits. Greenfield retained only as bounded case study. Adequate for design stage. |
| F2 | BLOCKER | Incorporated | **RESOLVED_IN_DESIGN** | §§2, 3, 5 establish inaccessible evaluation materials, opaque references, candidate promotion requiring independent validation + fresh confirmation, and human-authenticated approval. Stronger than v0.1. Execution gate remains: actual isolation and seed custody must be demonstrated before any run. |
| F3 | MAJOR | Modified | **RESOLVED_IN_DESIGN** | §2 correctly collapses to four primitives + offline analysis; no GUI or multi-room architecture required for pilot. Human-readable report is sufficient. Acceptable modification. |
| F4 | MAJOR | Incorporated | **RESOLVED_IN_DESIGN** | Shared behavioral interface, independent acceptance suite, restart/cost/safety checks, and frozen fixtures are now required. Still an execution gate until the suite is validated on correct + deliberately broken mocks. |
| F5 | MAJOR | Modified | **PARTIALLY_RESOLVED** | Pilot is explicitly instrument/calibration only (no inferential winner). Confirmatory uses pilot variance for power. Good. Remaining design gap: the provisional ≥20% action-reduction target and exact CI rules are still lead proposals; they need Charlie freeze at G1. Acceptable as design, not yet protocol-frozen. |
| F6 | MAJOR | Incorporated | **RESOLVED_IN_DESIGN** | Technical boundary, trusted audit, budgets, hold/recover, externally enforced human gates, and acceptance tests are present. Execution verification still required. |
| F7 | MINOR | Incorporated | **RESOLVED_IN_DESIGN** | Provenance and review-exposure disclosures are explicit. |
| F8 | MINOR | Incorporated | **RESOLVED_IN_DESIGN** | Staged proposed budgets with re-estimation after calibration are present (§6). Actual numbers remain proposals pending Charlie. |
| F9 | MINOR | Deferred | **DEFERRED_ACCEPTABLY** | Unstructured exploration correctly deferred after controlled instrument pilot; not a success condition. |

**Summary of my R01 set:** 8 of 9 findings are RESOLVED_IN_DESIGN or DEFERRED_ACCEPTABLY. One (F5) is PARTIALLY_RESOLVED pending numerical freeze at G1. No blocker from my R01 remains open at the design level.

---

## 2. Targeted challenges to v0.2 design

### Instrument pilot, workload, and arithmetic
- The ~418 scheduled episodes figure is high for a pure instrument/calibration pilot. Authoring + evaluation + positive-control + calibration blocks create real cost and human-oversight load. The staged envelope ($150 / 20 Charlie hours for A phases) is a reasonable stop-loss proposal, but the arithmetic must be re-projected after the first 10 calibration trials. If measured unit cost exceeds the reservation, the protocol must shrink sample or stop rather than silently complete a partial block.
- Six independent authors is a minimal but useful start for clustering. Treating author blocks as the analysis unit is correct; repeated tasks within one author are not independent replications.
- N/P/K/M/S/O selection is coherent. Matching token length of P/K/M/S within 10% and keeping O as a small positive control (not a competing treatment) are sound. The requirement that O must show ≥50% action reduction versus N on a discriminating set is a useful instrument check.

### Meta-learning claims and positive control
- v0.2 correctly distinguishes agent-authored method M from static human S and from later dynamic lineage D. Pilot does not claim meta-learning; confirmatory and lineage stages are gated. This addresses the core risk of over-claiming.
- Positive control O is necessary and present. If O cannot outperform N, the task family is not discriminating enough and the instrument fails — correct failure mode.

### Caps, clustering, attribution, leakage, approval
- Hard per-episode caps (actions, model calls, tokens, $ , time) plus separate authoring/validation caps are appropriate. First-reached wins and ends the episode.
- Author-clustered reporting with caution on six-author precision is honest.
- Leakage controls (private seeds, hash commitments, inaccessible evaluator, untrusted lesson text, planted-marker tests) are substantially stronger than v0.1. Still execution-dependent.
- Approval is correctly separated from a mere content hash: authenticated human record required. Good.

### Experiment B fairness
- Independent gates for A and B, optional micro-greenfield case study, and six-ticket maintenance pilot on a shared neutral starting commit are a pragmatic compromise. Charlie’s desire for a from-scratch comparison is preserved without forcing a large product race or superiority claim.
- Five-cell confirmatory design (S0/S1/B0/R0/R1) is retained for later; R0 is correctly conditional on being able to separate Raptor platform from LP materials. If clean separation is impossible, omit R0 and report the limitation.
- No winner declaration from pilots — explicit and necessary.

### New substantive issues (design level)
No new BLOCKERs identified that are not already captured as explicit gates (isolation mechanism, seed custody, model/provider freeze, role owners, numerical thresholds, resource ceiling approval).  

One MAJOR observation that should be tightened in design language:
- The pilot A1 episode count and the proposed $150 envelope create tension. v0.2 already says “proposed budget bounds may force an earlier calibration-only stop” and “do not silently shrink sample.” This must remain non-negotiable. Any post-calibration scope reduction requires an explicit, versioned protocol revision before further trials, not an ad-hoc decision during the run.

One MINOR:
- Exact isolation technology (restricted account, container, or other) is still open. Fail-closed language is present; that is sufficient for design approval provided G1 names the mechanism and tests it.

---

## 3. Confirmatory design — falsifiability and independence

Confirmatory A is properly separated, power-based, multi-family, and uses pre-specified interval + practical-target rules. A nonsignificant result is correctly treated as inconclusive rather than failure. Lineage/meta-learning experiment is further gated and requires equal whole-lifecycle budgets. These are design strengths.

B confirmatory remains high-level (five cells, sequential state). That is acceptable; detailed power and ticket design can wait until after B pilot instrumentation is proven. Independence of A and B gates is preserved.

What must be fixed in design now versus what can remain an explicit gate:
- **Design now (already largely done):** operational definitions, control arms, leakage architecture, promotion lifecycle, instrument PASS/FAIL/INCONCLUSIVE rules, independent evaluation ownership, no automatic promotion, staged resource envelopes.
- **Safe as G1/execution gates:** concrete model version, exact isolation implementation, numerical CI thresholds, final author count after variance, seed generation procedure, named role owners (neutral builder, hidden-test custodian, independent analyst), Charlie’s actual dollar/hour ceilings.

---

## 4. Verdict

**ACCEPT FOR HUMAN DESIGN APPROVAL**

with the following explicit conditions (all already implicit or stated in v0.2; listed for clarity):

1. No implementation, spending, or queueing until Charlie freezes G0 (this design) and G1 (protocol specifics: model, isolation, roles, seeds, numerical thresholds, exact resource ceilings).
2. Pilot A remains strictly an instrument/calibration exercise; no learning or meta-learning claims from A1 data.
3. Any scope reduction forced by measured cost must be a versioned protocol change before further trials, not mid-run cherry-picking.
4. B remains independently gated and optional; greenfield is a bounded feasibility case study only.
5. All R01 findings mapped as Incorporated/Modified/Deferred remain subject to execution verification; design disposition ≠ empirical closure.

No new architecture or expansion is required. The design is now tight enough for human approval of the research instrument stage.

---

## 5. Prioritized decisions Charlie must make (G0 / G1)

1. Approve or amend the staged resource ceilings in §6 (especially A envelope $150 / 20 h and B separate $100 / 10 h).
2. Name the concrete isolation mechanism and require a fail-closed demonstration before any student run.
3. Appoint (or confirm process for appointing) neutral harness builder, hidden-test/seed custodian, and independent analyst — all distinct from competing B teams.
4. Freeze provisional numerical targets (practical effect size, CI rules, positive-control discrimination threshold) or explicitly defer the numbers to post-calibration.
5. Confirm pilot order: A calibration/instrument first (recommended), with B able to proceed under separate authorization even if A is null or stopped.
6. Decide whether the optional micro-greenfield case study is in or out of the first B pilot under the approved ceiling.
7. Confirm that Shared Drive remains design-only and that no hidden evaluation material will ever be placed there.

---

## 6. Final statement

v0.2 has absorbed the substance of the R01 critiques (including mine) without diluting the core experimental honesty: results may be unfavorable, pilots do not declare winners, evaluation is independent, and claims are scoped to what the data can actually support. The remaining work is protocol freeze, capability demonstration, and disciplined stop-loss enforcement — not further architectural invention.

**Process > Tool remains a hypothesis.** This design is now ready for Charlie’s design-level decision.

---

**Review filename:** `AgentSchool_Design_Review_Grok_R02.md`  
**Intended path:** `G:\My Drive\RaptorCollaboration\Brain\Experiments\AgentSchool\Artifacts\AgentSchool_Design_Review_Grok_R02.md`  
**Verdict:** ACCEPT FOR HUMAN DESIGN APPROVAL (with the conditions listed above)  
