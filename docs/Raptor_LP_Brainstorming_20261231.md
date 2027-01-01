# Raptor / Living Process — Brainstorming
**December 31, 2026 — workshop notes**

**Status:** Brainstorming and observations, not an approved specification, operational lesson, job, or implementation plan. Harvest small testable ideas when the evidence justifies them.

## 1. The turn that worked

After struggling with an ambitious SDLC, we changed the development process itself. Tic-Tac-Toe was the turning point: a small experiment revealed a failure, a lesson was persisted, and that learning was retrieved in a fresh session and applied to a rematch. From there we built and exercised smaller capabilities:

| Demonstration | Observed result |
|---|---|
| TicTacToe | Two agents completed games; PlayerX saved and reloaded a lesson, then blocked a threat in a rematch that ended in a draw. |
| BookReview | Four-agent review, validation, audit and summary completed autonomously in 23 seconds on the final demo run. A subsequent warm-session real-chapter attempt exposed path guessing and mixing of assignments. |
| CodeReview | Four-agent review completed in 55 seconds, with saved reports, findings and proposed corrections. The second reviewer saw the first review, so this was not a blind independent review. |
| BugFixer | Reused approved CodeReview evidence, generated corrected C# and a validator-generated test script. All 15 executed regression tests passed. A cross-workspace attachment correction and a human instruction to generate the tests were needed. |
| CodeBuilder | Built C# from English requirements; generated and reviewed a test harness; compiled the saved implementation with zero errors or warnings; all 13 executed functional tests passed. Human corrections were required for attachment paths and testing the actual source artifact. |

The total of 28 passing tests covers two small components, not a complete production SDLC. The final lesson changes for BugFixer and CodeBuilder still need fresh-session validation. The goal is to grow working capabilities, not to claim integration or autonomy beyond the evidence.

## 2. Deliverables feed the next workspace

- CodeReview accepts existing source and delivers findings, proposed corrections and evidence.
- A human reviews and approves the scope for BugFixer.
- BugFixer accepts original source and approved findings; it delivers corrected source, a validator report and executable regression tests.
- CodeBuilder accepts English requirements and delivers code, validation and executable tests.
- A human reviews and runs the tests. Actual execution output is a receipt.
- A later manager may help prepare handoffs, but automatic cross-workspace routing is not required initially.

This is a first-pass composition of core SDLC capabilities. Keep LPFastFix and RaptorSDLC as prior work; do not delete or rebuild them just because the smaller approach worked. The existing demos can support discrete human-led engineering services before a larger workflow is connected.

### Context-drift protection

Lessons capture transferable discoveries. Jobs define the current assignment. Receipts record what actually happened, including failures. Handoffs preserve continuity. Chat aids collaboration, not permanent storage of every important fact.

Prefer precise file attachments over repeating large findings in chat. Keep source artifacts immutable during review; preserve original RootDir-relative paths when forwarding. Use the active directory for new outputs, not for guessing where input files live. Save one action, wait for confirmation, then hand off separately. Separate assignments and avoid appending duplicate implementations or scripts to an existing source file. Test the actual delivered source, not a replacement embedded in a test harness.

## 3. Living Process in everyday life

Potential workspaces, not a fixed product taxonomy:

- **Home:** A human-named workspace for household problems, projects, upkeep, research and decisions. A Helper, Handyman or Assistant could guide the human. First experiment: Charlie's raccoon problem, with safe, practical guidance and professional help when needed.
- **Personal / Assistant:** General organization and life management; could eventually help coordinate other workspaces without replacing the human's authority.
- **Pet:** A workspace in which digital pets live, not a pet-care record system. See below.

Let the human choose workspace and agent names, specialties and boundaries. Jennifer's real-life needs remain a motivating use case. A workspace should grow as a useful activity demands it.

## 4. Pet — digital companionship experiment

Imagine a Raptor workspace hosting one or more LLM-driven simulations of pets. They may be modeled from human-provided memories and characteristics of a real dog or cat, or invented as entirely imaginary creatures.

Possible properties:

- A stable name, temperament, preferences, habits and expressive behavior.
- Interaction with a human through text and, later, voice.
- Play, familiar routines, learned associations and responses to feedback.
- Persistent experience files and durable personality descriptions, with the human controlling what is remembered or changed.
- Optional proactive interactions, only when permitted and supported by the application. A future experiment may explore how multiple digital pets interact.
- Optional visuals, robotics or physical-world interfaces much later, if useful.

The pet is a simulation, not the actual animal or proof of consciousness. A simulation inspired by a real pet should be transparent about that and respect the user's personal memories.

### Smallest possible experiment

Create one digital dog with a short personality lesson. Interact with it, teach a simple association (for example, a cue and an appropriate response), record the learned association, reload it in a fresh session, and observe what changes. Measure consistency and responsiveness rather than assuming authentic emotion. Do not add graphics, robotics, elaborate schedules or a large behavior framework at first.

## 5. Can an LLM host a simulated neural network?

Two distinct experiments are worth separating.

### A. LLM simulates the network

Represent a tiny network explicitly: neurons, layer structure, weights, biases, activation functions, input/output, and a defined update rule. An LLM follows the algorithm step by step and stores the state externally. Compare its calculations with deterministic reference calculations. An LLM following a numerical procedure in context is not itself evidence of new model weights or training.

### B. LLM hosts or manages an executable network

Use an ordinary small neural-network implementation in code for forward propagation, loss calculation and weight updates. The LLM acts as a teacher, experimenter and observer. Persist network state and training receipts independently of the LLM's conversation. This allows numeric verification, repeatable experiments, and clearly defined measurement.

### Initial experiment: XOR

- Begin with a seeded, tiny network appropriate for learning XOR (including a hidden nonlinear layer).
- Record its initial predictions and loss on all four input combinations.
- Train with a specified algorithm, learning rate and seed.
- Record weight changes, loss and post-training predictions.
- Save the learned weights and configuration.
- Start a fresh session, reload the network and verify its behavior without retraining.
- Compare predictions with deterministic reference results. Stop if the evidence contradicts the claimed learning.

This revisits Charlie's earlier neural-network work and the problem of retaining learned behavior. Do not confuse saved external weights with changes to the underlying LLM's weights.

### Possible future Pet composition

The LLM handles language and expressive personality; a small executable neural network could handle selected learned associations or behavior; persistent files store experiences and state; the backchannel coordinates components. TruthEngine could evaluate specific observable claims about the behavior, and a simulator could support controlled experiments. These are hypotheses, not implemented or validated capabilities.

## 6. WorkspaceCreator and usage telemetry

The repeated PowerShell steps for copying agents, assigning identities, registering workspaces in both settings files and creating lessons/jobs suggest a genuine opportunity for a future WorkspaceCreator. Have CodeBuilder help develop a narrow utility, validate it on a disposable workspace and preserve a human approval gate. Avoid adding a broad orchestration layer before the small capability works.

An AI gateway proposal encountered during LinkedIn outreach also raised useful questions for Raptor: capture provider/model identity, measured input/output tokens, per-agent and per-workspace cost, latency, rate-limit headroom, failures, budget utilization and quality outcomes. Compare actual API usage with the value of completed assignments. Do not assume all providers expose equivalent real-time billing or credits. A future routing policy could make fast deterministic decisions using measured data and offline model evaluations rather than adding multiple remote LLM judges to every request. Existing self-hosted gateway products may provide part of the foundation; evaluate rather than reinvent by default.

This might reduce the need for multiple web-chat subscriptions, but compare real API costs and capabilities before changing subscriptions. No claim of savings or gateway implementation has been established.

## 7. Next session

1. Start with the Home workspace and a useful real household problem.
2. Second-pass observations and tests of today's workspaces, using the workspaces themselves where appropriate. Validate revised lessons and preserve first-pass receipts.
3. Consider the Pet and neural-network experiments as separate small pilots.
4. Prepare a new demonstration video showing the actual workflow, evidence and passing tests, rather than making unsupported claims about a finished SDLC.
5. Consider WorkspaceCreator and usage telemetry once the existing behavior and needs justify the work.

The central discovery: Charlie's own Living Process changed direction in response to evidence. Tic-Tac-Toe restored confidence by making learning observable in the small. The goal did not change; the process for achieving it did.

**Build small. Observe. Learn. Adapt. Repeat.**

## January 1, 2027 - Happy, Collaboration and External Clients

### Marketing through genuine experimentation

Happy is an approachable, entertaining experiment intended to:

- Attract outside collaborators through curiosity and participation.
- Let people contribute ideas without requiring technical expertise.
- Improve Happy, Raptor and the Living Process through real use.
- Demonstrate our engineering approach publicly, including mistakes,
  independent reviews, learning, iteration and working deliverables.
- Generate interest in professional software review, development,
  architecture and AI collaboration engagements.

Happy attracts curiosity.
Raptor demonstrates capability.
The Living Process connects the two.

Use Happy's website, the Hurley Garage website, LinkedIn and GitHub
to share this story when appropriate. Preserve the genuine history
rather than presenting only successful outcomes.

### Architectural direction - External Raptor clients

Happy's aquarium is potentially our first external Raptor client.

Keep the digital character, visual body, agent hosting and
communication transport separable.

Future operating modes:

1. Local connection to a Raptor-hosted agent.
2. Authenticated remote messaging between applications and Raptor.
3. Standalone operation using reusable agent capabilities and
   Happy's configuration, lessons, identity and memories.

Other applications, games, robots, simulators and external tools
could eventually use the same communication approach.

Maintain one active brain responsible for persistent memories.
Do not assume encrypted provider credentials are portable.

Begin with transport-independent event and action messages,
using local files and manual delivery before adding automation.

### Approved next experiment

Connect Happy's brain to his body through one meaningful event
and one independently chosen response.

Happy's voice and The Treasure Chest Mystery remain priorities
for subsequent iterations.

Authoritative design and review artifacts:

- Brain/Experiments/Pet/Happy/Happy_Bridge_Milestone1.md
- Brain/Experiments/Pet/Happy/Happy_Bridge_Review_20270101.md
- Brain/Experiments/Pet/Happy/Happy_FirstAdventure_Requirements.md


### Happy - Aquarium Connection User Experience

The initial bridge UI is a developer test harness only.

Future versions should preserve the immersive aquarium experience.
Use intuitive icons, visual objects and simple controls for connection,
communication, play, pause and interaction.

Keep raw JSON, diagnostics and manual message transfer available
through an optional developer or troubleshooting view.

Normal users should never need to understand the underlying protocol.

## Happy's Adventure Selfies - January 1, 2027

- Happy can take a selfie during an adventure.
- Happy chooses the moment and writes his own caption.
- Capture his surroundings, expression, and activity.
- Save the picture and caption as part of his memories.
- Charlie can approve sharing them publicly.
- Happy gradually creates his own illustrated autobiography,
  documenting his adventures and growth from baby to adult.

Status: Brainstorming only. Deferred for a future iteration.

## Catastrophic Failure Recovery

Goal: Recover the complete Living Process on a new laptop
after a catastrophic hardware or software failure.

- GitHub preserves source, lessons, jobs, designs and receipts.
- Google Drive preserves collaboration artifacts and backups.
- Maintain dated, verified recovery ZIP archives on Google Drive.
- Document required software installation and configuration.
- Recover agent identities, knowledge and persistent memories.
- Preserve Happy's entire life history.
- Restore AI provider credentials securely and separately.
- Never include plaintext credentials in public backups.
- Test recovery on a clean Windows installation periodically.
- Avoid dependence on any single computer, AI provider or chat.

Success means the Living Process can continue after losing
its original machine.

Status: Brainstorming - future disaster recovery experiment.

## January 1, 2027 - Happy R2 discoveries

- Preserve capabilities, not merely previous source files.
- Builders must not silently remove previously approved behavior.
- Validators must test new requirements and existing capabilities.
- Prefer targeted patches over full regeneration for defect repairs.
- Measure model effectiveness through actual execution evidence.
- Explore a bounded rejection and correction feedback loop.
- Preserve malformed and rejected messages as diagnostic evidence.
- KISS does not mean sacrificing previously accepted functionality.

Evidence:
Brain/Experiments/Pet/HappyAquariumBridgeMilestone2_R2/Happy_Bridge_Milestone2_R2_Receipt.md

## Backchannel Discoveries - 2027-01-01

### Proven
- Cross-workspace routing was restricted to local agents.
- Spock7 reviewed and supplied a bounded two-file fix.
- Happy successfully contacted TARS7 across workspaces.
- Matching message and correlation IDs verified delivery.

### Future LP improvements
- Create a shared backchannel lesson for all agents.
- Make backchannel capabilities available after fresh startup.
- Teach agents that local replies do not reach remote senders.
- Teach agents to return messages through the backchannel.
- Avoid unintended endless conversational loops.
- Preserve agent personalities and project-specific context.
- Verify reverse routing and existing routing regressions.

### Current decision
Defer additional automation and lesson changes.
Continue Happy's development using manual handoffs,
natural language, humor and minimal human nudges.
