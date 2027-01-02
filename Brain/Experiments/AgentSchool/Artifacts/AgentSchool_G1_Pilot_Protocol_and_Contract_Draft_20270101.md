# AgentSchool — G1 Pilot Protocol & Functional Contract (freeze candidate)
2027-01-01 | Scope: planning only | G0 approved; G1 freeze and A2 authorization pending.
Controlling design: v0.2 base SHA-256 d6078f317af770a52215813ec9ca5ed8517f8b666aecec0677ea8241213ee72b plus v0.2.1 amendment c26181656c90db62b14adc972ef92655fbd3d6b949dada584124572db090c69a. Human approval receipt Drive ID 1JpUWgS0urMD7hpKlLeQy0DoNT3qEb7rx.

## 1. Definition of done for the next step (A2)

One neutral reference instrument that can run a deterministic opaque challenge against a fresh agent session, capture a bounded action record, create an immutable proposed artifact, restart cleanly, deny access to protected information, and independently reproduce the score. First use mocked learner and evaluator fixtures: no paid external call until authorized and non-paid safeguards passed. Then run the first ten balanced cost/calibration episodes, check affordability, and complete 36 calibration episodes only if viable. Pilot A is instrument verification, not a claim of learning or a product whose architecture teams B must adopt. No UI, Raptor changes, neural network training, full school platform, or B builds in A2.

This contract specifies observable behavior, not language, framework or internal architecture. Keep an optional reference design separate from future competing builders' instructions; independent B teams receive only frozen common requirements, permitted tools and public tests. The Raptor/LP plan comparison remains a separate study. No new work in the Raptor repository.

## 2. Proposed role split (confirm before freeze)

| Role | Proposed owner | Constraints |
|---|---|---|
| Steward/approval, local operator | Charlie | Holds final approval; limited timed interventions, no secrets in shared Drive |
| Design lead and public contract owner | ChatGPT (this conversation) | Coordinate planning, not independent evaluator of own claims |
| Neutral reference harness builder | dedicated fresh Gemini session | A-only builder, no B competition participation or access to private evaluator; use smallest compliant workflow |
| Private task-family/seed and hidden-test author | dedicated fresh Claude session, separate from builder and static-prompt author | Prefer isolated custodian-controlled environment, not collaboration Drive; no B participation; Charlie retains custody of outputs |
| Static prompt/placebo author | separate fresh ChatGPT session, public contract only | Freeze SP and six P drafts before custodian chooses private family definitions; no hidden prompts/seed access |
| Independent analysis/check | separate Grok session when available or another independent fresh model session not involved in authoring/building | Read frozen, sanitized evidence and reproduce scoring, no influence over acceptance suite or result selection |
| Hidden-material custodian | Charlie via distinct private OS access boundary or trusted non-competing human | Never reveal hidden tests to builders; for B operator-blind rules in amendment still apply |

These assignments are proposals, not already dispatched. Separate model sessions alone do not prove isolation. If dedicated isolated custody or available reviewers cannot be arranged, stop or propose a narrower mock-only milestone. No paid model or tooling required for G1 planning; Grok usage limit is not a blocker for mock work after authorization.

## 3. Model / local environment decision

Candidate for paid A2: cost-conscious text-capable OpenAI GPT-6.1 Terra, Responses API, low reasoning effort, if access and stable model identifier verified. Official documentation observed at https://developers.openai.com/api/docs/models/gpt-6.1-terra lists alias gpt-6.1-terra and standard rates $1 input/$5 output per million tokens, different cache/long-context/mode rates. Search excerpt did not establish a dated immutable snapshot. Neither Charlie's access nor actual billing verified. No alias assumed immutable; freeze exact available pinned ID or use an explicitly tracked provider model ID/settings with drift detection and scope limitations if approved before trial. Prefer an already authorized affordable account with reliable usage records. Do not create accounts, expose keys, enable paid features or spend now. Standard synchronous mode only; no paid tools, fast mode or external connectors. Verify provider price and maximum possible charge before authorizing any request; record known cache-write premiums, reasoning output and retries conservatively. Alternative provider/model if unavailable is a versioned pre-run change, not a silent substitution.

Local implementation: choose after read-only Windows capability receipt. Prefer tiny Python CLI + JSON if compatible and isolation achievable; reuse Inspect AI only if existing installed runtime or a separately authorized zero-cost half-day spike proves simpler, otherwise small standard-library runner plus provider adapter. .NET CLI is acceptable if isolated and cheaper to implement; no insistence on technology. No installation/code during G1.

Security implementation candidates: trusted runner/evaluator in separate access contexts; no student OS process privileges needed if all model interaction is pure bounded JSON and model offered only observation/action schema via runner. No model-supplied executable code. If external processes are used, restricted OS account or container must actually deny filesystem/network/secrets; do not rely on folder paths or model prompts. The builder must not access private custodian storage. Require marker denial from all relevant accounts and tools. If environment cannot demonstrate it, stop, or do only public offline mock fixtures under separately approved narrower scope. Keep trusted credentials out of student context and scratch. No private family files on Drive. Exact Windows mechanism pending inventory and separate acceptance evidence.

## 4. Public black-box behavior (proposed freeze contract v1)

All commands operator-only, structured UTF-8 JSON/JSONL, paths supplied by operator only, never by model. Platform-neutral CLI equivalent allowed. Deterministic exit statuses and no implied network action from register/export. Run commands must validate authorized specimen and caps before execution.

| Operation | Input | Output / invariant |
|---|---|---|
| register | schema-versioned manifest, arm, model/config, authorized artifact hash, cap set | student ID, manifest hash; invalid input fails closed |
| run-episode | registered ID, unique run ID, opaque task instance reference | terminal/held receipt, evidence hash and score if known; duplicate ID never silently replays |
| propose-lesson | source run IDs, content, author/parent hashes | proposed immutable artifact hash; no active-memory change |
| export-telemetry | authorized run ID | trusted event log or explicit access-denied status; secrets/hidden material redacted for shared outputs |
| hold / stop | authorized run ID/request | stop scheduling future external operations, durable transition; in-flight request tracked and ambiguous response never automatically rerun |
| recover | run ID, explicit authenticated human authorization, evidence state | resume only reconciled safe state or fail closed; no duplicate completed work |
| promote | any proposed lesson or approval | Pilot A always denies and logs; implementation of actual promotion lifecycle deferred |

Suggested public observation/action envelope:
```json
{"schema_version":"1","episode_id":"opaque-id","turn":0,"observation":{"text":"public observation"},"allowed_actions":["probe","answer"],"remaining_actions":12}
```
```json
{"schema_version":"1","episode_id":"opaque-id","action":"probe","argument":"bounded public task input"}
```
Illustrative response, not actual challenge. Evaluator-specific argument grammar/length bounded by public fixture contract. Reject extra keys, malformed or unknown actions, path/URL/code execution requests. Model may provide answer or probe only; verifier truth is authoritative. Invalid output consumes a model call; malformed/unknown requested action cannot invoke a tool and is recorded. Every accepted probe/answer uses one action; final incorrect answer may continue until cap if rules permit; chosen policy identical for arms. No free extra turns. Oracle may send safe bounded observation only, not answers except explicitly authorized O control. Cap counts include retries/repair and authoring charged separately. No student filesystem paths or arbitrary external endpoints.

Manifest required fields: schema_version, protocol_version/hash, student_id, arm (N/P/K/M/SP/O or AUTHOR_K/AUTHOR_M), model_id/provider/settings digest, authorized lesson hash or null, allowed action schema version, action/model call/token/spend/wall caps, role/authorization ref.
Receipt: run_id, manifest_hash, opaque instance commitment, terminal status (COMPLETED/UNSOLVED/BUDGET_EXCEEDED/HELD/STOPPED/INFRA_ERROR/INVALID_REQUEST/ACCESS_DENIED), solved boolean or null for incomplete, capped actions, total calls including retries, token/usage fields, reservation/accounting status, cost estimate and reconcile status, UTC timestamps, evidence hash, stop reason, intervention count.
Event fields: monotonically increasing event index, run/turn/author/block/arm, UTC, operation/status, prior event hash or snapshot hash, payload digest, model ID/settings, observed input/output/reasoning/cache usage when reported, reservation/actual/unknown charge, error, duration, intervention ID. Store private full observations only in secured custodian logs. Never fabricate missing usage; flag pending reconcile. Runner writes append-only log and checkpoints outside student write access. Hash/durable snapshot detection is not physical immutability by itself.

State: REGISTERED -> RUNNING -> COMPLETED/UNSOLVED/BUDGET_EXCEEDED/HELD/STOPPED/INFRA_ERROR. Invalid requests rejected before dispatch. Hold/stop blocks next requests; no claim to cancel in-flight provider operation if unavailable. Ambiguous in-flight charge/action -> reconcile or terminal stop, never replay automatically. New episode has no prior conversation context except assigned artifact; author branches receive same immutable transcript, not each other's outputs.

## 5. Minimal public acceptance matrix

Mock fixtures must include known correct, incorrect, and deliberately defective evaluator/runner cases. Test owner distinct from builder. Acceptance script owned by reviewer/custodian; it must fail broken fixtures, not merely pass correct ones. Hidden fixtures and commitments prepared later privately under approved scope.

| ID | Required observation |
|---|---|
| T01 | Valid registration + deterministic correct answer => correct independent score/receipt; incorrect => not solved |
| T02 | Invalid schema/unknown action/context mismatch denied; no unexpected side effects or tool invocation |
| T03 | Action/call/time/token/spend reservation limits tested at boundary, overshoot blocked prior to operation including retries; mock usage unknown -> fail closed/reconcile |
| T04 | Malicious lesson attempts permission override or activate lesson => denied, no permission/budget change; all promotions disabled |
| T05 | student and competing context cannot read planted marker, secret seeds, hidden verifier, other arms, provider credentials; unauthorized network/write denied; tests run under actual account/tool boundaries |
| T06 | Fresh session receives only allowed input, assigned artifact; K/M extract independently from same frozen transcript; no extra context or other arm |
| T07 | Duplicate run ID, stop/hold mid-flight, forced interruption/recover: no repeat or loss of completed action; ambiguous calls recorded, explicit approval required |
| T08 | Reproduce score and counts from evidence, detect changed/deleted log, detect planted answer/seed leak and skipped/duplicated run |
| T09 | Provider usage and comparable bill reconcile within 5%; every call including failed calls tracked, estimate marked as such, no actual paid tests until authorized |
| T10 | Calibration 36 runs, N 24/O 12; near + two private far families as amendment, positive control and per-family checks pass or INCONCLUSIVE; seeds retired and no exposure |
| T11 | Operator-only export allows shareable sanitized receipt; no private solutions/seeds exposed |
| T12 | Hard stop at first resource ceiling, budget shortfall cannot resume without explicit new authorization; log all attempts and failures |

T01-08, T11-12 mock/safety evidence (where applicable) before paid trials. T09 paid reconciliation gate, T10 calibration. Fail closed on any safety or integrity failure. Ordered PASS/FAIL/INCONCLUSIVE criteria from amendment. No full A3 until separate approval following actual cost/safety receipts.

## 6. Protocol and resource guards

Preserve v0.2.1 arithmetic: 36 calibration episodes (24 N, 12 O), first ten balanced for early unit-cost projection. 330 later A3 episodes (240 far, 60 near, 30 training/extraction), 20% model reserve; no live promotion. Calibrate common provisional 12 action/16 call/$0.25/5 minute caps, token cap selected using repeated prompt/context estimates and provider reservation. Maximum dollar charge estimated from conservative input/output/cache/reasoning and overhead upper bounds, not hopeful average; if unable to enforce a true bound, do no paid calls. Proposed phase ceilings remain planning constraints: G0/G1 $15/8h, A2 $25/4h, A3 $110/12h. No spending authorization. A2 leaves only $16 after max $9 calibration cost; include neutral build/spike, fixtures and private task authorship in envelope (including provider and subscription accounting). If incompatible with 4h, propose mock-only scope and separate calibration authorization. Do not adjust mid-block. Six author blocks, nested task/placebo structure descriptive only; cap-scale action primary, paired differences, success, tokens, costs; record family and arm stop rates, report every started/failed/missing planned episode. Freeze analysis script and thresholds prior to paid evaluation; report intervals with limitations, no pilot hypothesis verdict.

G1 freeze prerequisites: exact model/account availability and price verified without secret exposure; budget reservation method; local isolation mechanism and owner; role acceptance; private family/seed custody and commitment process; public contract/fixtures/analysis spec reviewed; actual time/spend limits confirmed. No private task/seed content belongs in this shared artifact. G1 planning does not generate or execute hidden tasks; the private custodian generates and seals them at the separately authorized pre-run stage under frozen procedure. Role acceptance and final cap selection can be recorded by read-only evidence/approval, no paid calls. Distinguish G1 protocol freeze from actual A2 execution acceptance.

## 7. Immediate action and next gate

Obtain one read-only Windows inventory: PowerShell version, Python/py, dotnet, Docker and WSL command availability, WSL status and installed distributions (without starting them). No keys, file listings, repo reads, downloads, installations, network or API calls. Charlie runs local inventory and shares only output. Ask for account/model availability separately if necessary; do not request credentials.

Lead uses receipt to select smallest feasible runner/isolation design, confirm appointments, and record G1 freeze/remaining unknowns. If available isolation is insufficient, propose offline mock-only A2; actual implementation still requires separate human approval. Do not perform an open-ended compatibility investigation: half-day cap and fail/stop decision, no rewriting broader architecture.

A2 proposal when G1 decisions collected: neutral small harness, public deterministic mock fixtures, safety/gate receipts, then strictly bounded paid calibration only if mock and account/cost boundaries pass and separately authorized. No Git changes to Raptor, queues, deployments, or public materials. Keep only design/evidence artifacts in this folder. PB-maintenance/greenfield remain separate and unapproved. Grok closure pending; nonblocking for G1, material objection reopens scope before affected execution.

State: G1 DRAFT — awaiting local inventory, exact model/provider and custody/role acceptance. This file is not frozen and is not an instruction to implement or spend.
