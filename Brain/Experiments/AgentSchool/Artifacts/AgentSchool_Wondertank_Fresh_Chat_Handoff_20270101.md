# The Wondertank / AgentSchool — M0–M4 closeout and fresh-chat handoff
Date: 2027-01-01 Eastern
Decision: STOP this iteration at M4; resume M5 in a fresh ChatGPT conversation only.
Steward: Charlie Hurley. Design lead: ChatGPT. Builder: Claude. Independent static reviewer: Gemini.

## 1. Human direction and checkpoint
Charlie explicitly instructed: close out what exists under our normal process, generate a handoff, and start a new chat for M5. He is dissatisfied that the visible school has not materialized and the lead has allowed handoff friction and infrastructure work to consume the evening. Respect this stop. No M5 implementation, assignment dispatch, further tests, installation, Git commit, queue change, publication or paid calls in this closeout. The existing formal M4 closure is authoritative; this handoff indexes it, records the current direction and preserves context. M5 scope is to be proposed and confirmed in the new chat, not treated as already approved for implementation.

**M4 ACCEPTED WITH DEFERRED CONDITIONS.** M0–M3 are closed at their respective offline milestone scopes. Pilot A is not yet complete; G1 is a draft, not frozen. No actual agent learning, production safety, or Raptor/LP comparative advantage has been established. Grok final design closure remains pending due to usage limits; material findings would reopen affected scope.

## 2. Locations and exact baseline
Local Windows project: C:\hurley-garage\AgentSchool-PilotA
Shared artifacts: G:\My Drive\RaptorCollaboration\Brain\Experiments\AgentSchool\Artifacts
Drive folder: https://drive.google.com/drive/folders/1ksaif_fIUfAkmbWczcb-u0mZZr-UUNxp
Keep engineering names and paths AgentSchool for compatibility; creative/public-facing name is The Wondertank. No renames or migration now.

The following four M4 files were rechecked in Drive at closeout; each exact filename appeared once, each was in the authoritative parent folder, and each provider SHA-256 matched the previously recorded hash. No existing file was changed.

| Artifact | Drive ID | SHA-256 |
|---|---|---|
| AgentSchool_A2_M4_Closure_20270101.md | 1MgDQiYhSYYlXs0uV4FtmzNFts4PrQgFK | 3dd2b6b41b348c1d536a762a1f83db0614ade0e0f2ca9e0b88bf131576c6b3b7 |
| AgentSchool_A2_M4_Claude_Build_Receipt_20270101.md | 1XZY8eQMst8ds6LGzdpYM84Z7Q6jk6ZB_ | b570bc1e0cd4fad737cbc2f0a651f6849bf46b8ea1f2fc6f0f6acd2ce27128c2 |
| AgentSchool_A2_M4_Claude_Source_Evidence_20270101.zip | 1n9lSxb9jGeFQIx29z3bWloeYoc7K5LVF | 7d4290aa2d2cfd8d6a2ab6f57ca9035ca570ffb54c0e451452909a8e13003612 |
| AgentSchool_A2_M4_Gemini_Independent_Review_20270101.md | 1cY4zKGRXIXpxk75t_a91FJHmbqoGesfu | 9a4ffc78f0d1a34dfe78e4ae4426d0c95db15dcc4bc7c8ae7b34a6f94bc5d39d |

M4 closure: https://drive.google.com/file/d/1MgDQiYhSYYlXs0uV4FtmzNFts4PrQgFK/view
M4 ZIP: 157,994 bytes; 131 files, six empty directories; 72 unchanged from M3, 2 changed (README.md, run_local.cmd), 57 new, no deletions. All 65 earlier run files unchanged. Full prior verification in closure; no new runtime execution performed during this handoff.
Prior evidence, reviews, assignments and closures remain in the same folder. M3 review uses actual filename agentschool-a2-m3-independent-static-review.md (Drive ID 1lgjhVpToJIwgyAx52p-DDjWdyZf5aPDS); do not assume standardized filenames or create duplicates.

## 3. What exists
| Milestone | Scope | Builder test totals |
|---|---|---:|
| M0 | deterministic offline runner, fixture, bounded actions, evidence, refusal/replay rules | 24 |
| M1 | D1 evidence replay/cap validation, D2 reversed probe range refusal | 35 |
| M2 | immutable proposed lesson, explicit exact-hash registration, first-observation delivery vs no-lesson control; no promotion | 58 |
| M3 | control.py offline preset hold/stop/recover, checkpoint, lost-call ambiguity | 87 |
| M4 | live.py real separate local mock worker processes, durable live request decisions, OS writer lock, fail-closed interruption | 104 |

M4 Windows builder: Python 3.14.6, 104/104, exit 0, 31.717s; 17 new and 87 unchanged tests. Independent lead fresh Linux extraction: Python 3.12.16, 104/104, exit 0, 18.312s. Command: python -B -m unittest -v test_runner test_lessons test_control test_live. Prior tests retained, no chmod workaround; M3 packaging issue closed for M4. Gemini static ACCEPT WITH DEFERRED CONDITIONS. Independent lead checked 35 events, 3 request digests, scores/caps/lesson delivery and parity; 4 independently authored negative evidence tests denied altered/missing fields. Actual live hold/stop is between recorded calls; killing a mock worker during a call yields AMBIGUOUS, between calls INTERRUPTED; neither resumes. No in-flight provider cancellation proven.
M0–M4 builder reported no API/package spending; subscription usage unknown. Report elapsed time and human effort separately, do not claim zero total economic cost.

## 4. Outstanding boundaries (carry forward, do not silently declare resolved)
- M4 Gemini F1 concurrent MAX_REQUESTS threshold overflow may fail closed to INTERRUPTED; F2 orphan temp publish file on noncollision error. Deferred low severity in scoped offline demo.
- Local rollback with file access remains possible; trusted external anchor, real authenticated operator authorization, power-loss behavior unproven.
- Hold/stop may wait forever on a stuck call; provider cancellation and ambiguous charge reconciliation are unproven. Test-only barriers must not be exposed to actual learners.
- Actual account/tool isolation from secrets, hidden tasks, other arms, filesystem/network and credentials not proven. No arbitrary executable actions or web access for learners.
- Real time/token/spend reservations, reconciliation, actual live provider and hidden task custody not proven; T07 partial, T05/T09/T10 pending. G1 contract not frozen. No live learner or spending authorized.
- The M2 mock script scores identically with and without lesson; delivery is established, learning/transfer is not. D3 overwrite behavior and D4 accepted -0 were deferred as directed; see earlier closure. No automatic promotion.

## 5. Research purpose and source of truth
The project asks whether agents can improve how they acquire and transfer capabilities through experiments, feedback, lessons, teaching, forgetting and evidence, not merely store more text. Behavioral improvement on unseen tasks per unit experience is the key signal; lesson/control/placebo conditions, private near/far families, independent score reproduction, no leakage, held-out evaluation and fair comparison matter. The Living Process comparison remains a separate research stage: neutral reference instrument first, then comparable independently developed builds under the frozen common contract. Do not equate reference instrument with full school product; do not use this pilot's internal architecture as a mandated B-team blueprint.
Read these prior artifacts only as needed, in order:
- AgentSchool_Band_Brainstorm_20270101.md (1UNTbtTn4Yl_j4QgXM_vOvr8uWZunlxwe)
- AgentSchool_Research_Development_Master_Plan_v0.2_20270101.md (1XCEkcHkqgVi-YNd9f8KYX6qBZA5ODQ43)
- AgentSchool_Master_Plan_v0.2.1_R02_Amendment_20270101.md (1QVc1edyb-nkJg3UGQKgofi3zPR7C66pS)
- AgentSchool_G0_Human_Approval_Receipt_20270101.md (1JpUWgS0urMD7hpKlLeQy0DoNT3qEb7rx)
- AgentSchool_G1_Pilot_Protocol_and_Contract_Draft_20270101.md (1eC64VueBdQq3TJLEn20D465SPx3TgE-Y)
- M4 closure and builder receipt above.
G0 design v0.2.1 approved. Original G1 draft limits A2 to an offline reference CLI first; UI/full school outside original A2. Charlie now wants a tangible classroom. Reconcile that direction explicitly as a small separate offline demonstration or approved scope amendment, not a silent change to the experimental instrument. Calibration planning values (not authorizations): provisional 12 actions, 16 calls, $0.25, 5 minutes per episode; 36 calibration (24 N/12 O), first ten balanced, 330 later A3 episodes. No spend or real trials until separate approval. Time limits for resources and experiment budgets are not a stopwatch for the humans on Friday night.

## 6. Next chat: M5 — The Wondertank's first classroom (recommendation, not build assignment)
Charlie wants to see the school, not another long foundation-only iteration. Begin with one concise scope proposal: a tangible small offline classroom/playground, one deterministic challenge, a mock student and teacher/lesson, first attempt and fresh second attempt with explicit lesson vs no-lesson comparison, visible outcomes. Reuse the validated M4 code through a thin demonstration layer where feasible; preserve prior contracts, artifacts, tests, no real external calls. A deliberately programmed mock strategy change only demonstrates the classroom mechanics and scoring; label it as such, never as evidence of AI learning. A related unfamiliar task can demonstrate how the eventual transfer test will work, not establish actual model transfer. Favor smallest view that Charlie can experience; do not impose a new UI stack, web hosting, or rewrite. Confirm scope with Charlie, then drive one build/review/acceptance iteration and stop. Keep later real-learner safety gates intact, with their own narrowly scoped evidence. If there is a material conflict with frozen design or needed trust boundary, surface it once rather than silently moving goalposts.

Happy's creative name: **The Wondertank**.
Curiosity Currents, Discovery Reef, Peer Ponds, Deep End, Bubble Archive, and the Oops! Garden. These are creative directions, not a mandate to implement six features now.
Motto: "Swim curious. Share discoveries. Grow fins you didn’t know you had."
Welcome badge: "I came here knowing almost nothing. Excellent."
Let the project's fun be visible, but keep evidence claims grounded.

## 7. Process lessons — required for subsequent handoffs
Charlie asked ChatGPT to lead, Claude to build, Gemini to review. He wants to be a passenger except approval and necessary local steps; keep work clean, no clutter, no repeated hand operations. He is open to best-fit technology, not committed to C# or WPF. Windows Python 3.14.6 and dotnet present; WSL enabled pending restart, no distro at preflight, Docker not shown. No installation now. Known Windows local builder workflow: Claude places scoped code and single run_local.cmd, Charlie runs once when required, Claude reads receipt/logs and writes ZIP+MD directly to G:. Builder self-test is not acceptance. Lead checks hashes, reproduces runtime and independently checks evidence; reviewer does static review from readable text. Keep existing source/tests/evidence stable.

**Process defect: repeated Gemini handoffs.** The lead repeatedly used handoff workflows that did not match Gemini's actual available connector capabilities. Gemini reported Drive search/read failures and inconsistent write capability. Charlie had to manually attach and save multiple reviews despite explicitly requesting direct Drive file workflows. This harmed enjoyment and wasted time. It is not fixed merely by giving another prompt. For future Gemini reviews, use only existing proven read/write route, verify capability before assigning; no ZIP/binary hash/runtime requirements for Gemini. Use concise instructions: review named readable text for the assigned scope, save one Markdown review directly in designated shared folder, report verdict, stop. Do not ask Charlie to download/upload/attach/export on Gemini's behalf. If end-to-end direct delivery is unsupported, stop that route and propose one viable alternative reviewer/workflow for approval, not repeat the same failed instructions or claim solved. Never pretend a path is reachable. No retroactive modifications to reviews or evidence. This is process-comparison data, not a conclusion that LP is superior.

**Lead lesson: deliver the objective, not just infrastructure.** M0–M4 produced useful isolation-ready mechanics, but the user cannot yet see a school. Charlie asked for closeout and fresh chat because of this drift and the delivery friction. He approved resuming leadership only in the new chat. Maintain clear milestone done conditions, visible outcomes, time/cost/effort measurements, and a clean stop at each gate. No artificial urgency; quality and fun, no wasted time.

## 8. Fresh chat instruction
Read this handoff and the authoritative M4 closure; confirm the checkpoint without repeating already accepted tests or asking Charlie to retrieve existing files. Present the smallest M5 classroom scope and obtain approval before dispatching the builder. Do not start Raptor work, merge, publish, change Git, promote lessons, spend, or run actual AI learners as part of this offline proposal. Keep original artifact names and history. If M5 is approved, use the normal build/independent review/evidence acceptance sequence and stop.

**Final state of this conversation: M4 closed; M5 not started; no new work dispatched.**

