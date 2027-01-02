# The Wondertank — M6: Happy's First Class
2027-01-01 Eastern | R01 | DRAFT FOR INDEPENDENT DESIGN REVIEW ONLY
Steward: Charlie | Lead: ChatGPT | Builder candidate: Claude | Independent reviewer: Gemini

## 1. Purpose and boundary
Use the existing AgentSchool-PilotA Classroom 001 infrastructure to investigate whether real Happy can extract and reuse a durable lesson across fresh sessions, including an unseen related challenge. Do not build another school or change Raptor. M5 demonstrated programmed mock mechanics only; no genuine AI learning, transfer, weight change, G1 freeze, or comparative LP benefit was proved. M6 is a small instrument/feasibility experiment, not the formal G1 calibration or later comparative study; it must not substitute for those protocols or silently waive their gates.

Baseline: M5 CLOSED — ACCEPT WITH DEFERRED CONDITIONS. Windows and clean Linux tests 115/115, checkpoint 70785f77b2618d47e34790d2e213bc86b03a72db. Existing school: C:\hurley-garage\AgentSchool-PilotA. Preserve all prior tests, artifacts and classroom functionality. No changes to Raptor, Git, public materials, active lessons, or real student execution authorized by this draft.

Read these controlling records from G:\My Drive\RaptorCollaboration\Brain\Experiments\AgentSchool\Artifacts:
- AgentSchool_M5_Closure_20270101.md (Drive ID 1WLuxEZZ5x1gcW8MV3amCToBrBUq_RQ5b)
- AgentSchool_G1_Pilot_Protocol_and_Contract_Draft_20270101.md (ID 1eC64VueBdQq3TJLEn20D465SPx3TgE-Y)
- M4 closure and review (all deferred gates remain open).
Fresh-chat handoff: G:\My Drive\RaptorCollaboration\Downloads\Wondertank_M5_Fresh_Chat_Handoff_20270101.md.

## 2. Smallest proposed class
1. Privately commit a deterministic training task and an unseen related task before any student exposure. Use the existing classroom task family if a non-public, uncontaminated variant is feasible; otherwise choose a small new opaque variant without rewriting the classroom. Custodian holds tasks, answers and evaluator under an actual separate access boundary; no hidden material in shared Drive or student context.
2. Happy receives a bounded training attempt without the experimental lesson. Record outcome regardless of success. A baseline success is valid (possible ceiling); do not engineer a failure or replace the task after seeing results.
3. Teacher demonstrates a solution/strategy on the training instance only. Happy proposes its own reusable strategy lesson from that bounded transcript. Freeze the exact bytes/hash as a proposed experiment-only artifact; review for answer leakage, permission overrides and task-specific memorization. Charlie authorizes that hash for the lesson arm only. No active-memory promotion.
4. Independently start four truly fresh evaluations of the same verified Happy configuration, with only the assigned context and no previous transcript, other arm, hidden data or tools beyond the permitted observation/action interface. Two training-instance replays and two unseen-instance attempts; one with the approved lesson, one without. Precommit execution order (balanced or randomized with recorded seed), equal caps and scoring. No feedback from one evaluation reaches another.
5. Record and independently rescore every attempt (including failures, timeouts, budget stops and missing results). Compare the two arms on each task. If leakage or integrity fails, stop and label INVALID; do not claim a benefit.

| Evaluation | With lesson | Without lesson |
|---|---|---|
| Same instance | Fresh L1 | Fresh N1 |
| Unseen related instance | Fresh L2 | Fresh N2 |

This is one training attempt, one bounded lesson-authoring session and four evaluation episodes (teacher demonstration separately bounded and logged). It is a minimal proposed design, not statistically persuasive evidence. No placebo/equal-length context arm in this feasibility run; a gain may be attributable to additional guidance or context length rather than an LP-specific effect. Same-instance gain could be recall. Only unseen-task gain under isolation is preliminary evidence of applying the lesson; it does not prove general transfer. If neither arm solves, both solve, or lesson arm performs worse, report that honestly. No selective reruns. Repeat/expand only under a later approved protocol.

## 3. Scoring and evidence
Precommit exact task grammar and truth-scoring rules before trial. Independent deterministic evaluator scores solved/unsolved; incomplete status remains explicit rather than optimized away. Report correctness, actions, wrong answers, model calls including retries, elapsed time, usage (including reasoning/cache if provided), actual/reconciled or unknown cost, interventions and stop reason for every episode. Primary feasibility finding: whether real Happy can run through the full controlled classroom workflow with independently reproducible scores. Report paired descriptive differences, not significance or a learning verdict across populations.
Capture actual returned provider/model identifier, settings digest, clean-session ID, exact authorized lesson hash or null, sanitized input/output and action evidence, hidden task commitments, run manifest, signed/otherwise trusted external evidence anchor, and cap/reservation/reconciliation status. Verify fresh requests actually omit previous context and other arms; a new label is not freshness. Publish no secrets/private fixtures. Independent reviewer reproduces score from appropriately isolated evidence; lead verifies acceptance receipts, source integrity and regression suite.

## 4. Preconditions — no live calls until accepted and separately authorized
- Identify real Happy: exact provider/account availability, model identifier/version and configured reasoning, identity manifest and drift handling. No key in shared artifacts; no substituting mock or convenient provider. Decide how to retain Happy's legitimate baseline persona/setup identically across arms without contamination. If Happy cannot operate under the boundary, stop.
- Real adapter: versioned observation/action and stop-reason contract, real vs mock labels; only bounded allowlisted JSON actions. No arbitrary code, file paths, external endpoints or student access to credentials/hidden tasks. Demonstrate denials using actual OS/tool/provider access boundaries with planted markers and negative cases. Separate fresh provider sessions/requests and custody. A shared folder or prompt instruction is not isolation.
- Demonstrate operator authentication, exact hash-bound approval, no promotion, trusted external anchor/rollback and interrupted/power-loss recovery; do not silently waive the M4/M5 deferred conditions. Hold/stop prevents new work; track in-flight status honestly, reconcile ambiguous charges/results without replay; verify provider timeout/cancel behavior. Budget reservations and failure tests before any paid call; unknown accounting fails closed.
- Actual cap proposal for review only: no more than 12 task actions and 16 model calls per evaluation episode (from G1 draft), 5-minute wall cap; separate bounded training, teacher and author caps. Provisional total ceiling $2.00 including all real calls, retries, teacher/author work and conservative reservation; prior G1 episode ceiling $0.25 is provisional, not an entitlement. These are maxima for design review, not authorization, not verified affordability. Before any call freeze exact enforceable per-phase action/call/token/wall/spend bounds and prices, with an aggregate reservation that cannot exceed the approved amount; reduce caps or abort if impossible. Reject overshoot before dispatch, include cache and reasoning charges, and reconcile recorded provider usage/bill under the G1 rules. No paid calls on an account whose maximum cost cannot be bounded, and no retry to exceed the ceiling.
- Verify no leakage from previously public/mock tasks, private hidden-family custody and committed answer/evaluator integrity. Precommit evidence/analysis and controls. G1 remains draft; actual freeze and broader calibration remain separate.
- Claude/Gemini identify any missing gate or non-implementable requirement. If any real-run prerequisite cannot be demonstrated, remain offline and seek new approval for a specific corrective scope; do not treat review acceptance as implementation or execution authorization.

## 5. Proposed sequence and acceptance
A. Design review now: Claude and Gemini independently review this same R01 against the existing implementation evidence and controlling records. No code/build, dispatch, paid API, hidden fixture generation, or other modifications.
B. Lead verifies actual review files and reconciles material objections into one R02 or explicit decision record. Charlie approves the resulting exact scope, then (only then) one bounded offline adapter/safeguards assignment to Claude. Preserve existing app and all 115 tests; new negative tests must catch deliberately broken cases. Gemini independently reviews; lead validates executable evidence.
C. Separate explicit decision on real Happy, private task custody, true isolation, observed provider/model and cap/price/identity receipts, all applicable gate results and exact authorized run manifest. No live execution unless Charlie specifically approves it after verification.
D. If authorized, one class run/report using existing classroom; no instructor intervention except approved stop/hold. Retain raw/private and sanitized evidence appropriately. Independent Gemini scoring review and lead independent validation. Close only at evidenced scope with every agreed step complete; lesson/closure, hashes and scoped Git checkpoint only if authorized, then handoff. Null result is acceptable; failed safety gate is not a successful experiment.

## 6. Review assignments (independent, no implementation)
Both reviewers: read this entire R01 and controlling records. Evaluate whether the smallest experiment is scientifically honest, technically feasible using existing M5 classroom, preserves G1/M4/M5 gates, controls leakage, identity, session isolation, spending and recovery, and keeps human work minimal. State any conflict with controlling protocol, required pre-run corrections and concrete smallest solution; distinguish blockers from optional later enhancements. Do not make changes, build, run, spend, create hidden challenges, or authorize M6. Do not read the other review until both have been delivered.

Claude: focus on feasibility, minimal change set, truthful real adapter boundaries and testable safeguards; review as prospective builder, not independent acceptance tester. Save only your review to:
G:\My Drive\RaptorCollaboration\Brain\Experiments\AgentSchool\Artifacts\AgentSchool_M6_Claude_Design_Review_R01_20270101.md

Gemini: independent scientific, security, acceptance and evidence review; challenge confounding, leakage, session isolation, budgets, stop/recovery and every deferred gate; verify scope against M5/G1. Save only your review to:
G:\My Drive\RaptorCollaboration\Brain\Experiments\AgentSchool\Artifacts\AgentSchool_M6_Gemini_Design_Review_R01_20270101.md

For each: report ACCEPT / ACCEPT WITH REQUIRED CHANGES / REJECT (design only), severity and specific correction for each finding, ready/not ready for offline build, exact saved path and Drive ID if available. Preserve originals. Use established G: paths (not Google Docs URLs for Markdown); do not assume file access failure or substitute a workflow without reporting actual observed issue. Charlie need not move files between chats. Lead will verify exact delivered files, distinguish duplicates by ID, reconcile and seek Charlie's authorization.

STATUS: Review-only draft. No G1 freeze, M6 build, real Happy execution, lesson promotion, spending, or Git/public change authorization.
