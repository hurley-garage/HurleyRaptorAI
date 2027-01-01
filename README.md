# HurleyRaptorAI

A metadata-driven, multi-agent Command Deck built in .NET.

This isn't a finished product or a SaaS pitch. It's a working environment for orchestrating AI specialists across workspaces, exploring how they collaborate, inspecting what happens, and continually improving the process. It's released as-is to see what humans, AI, and future contributors can discover and build with it.

**Part of Hurley Garage:** [Visit the HurleyRaptorAI page](https://hurley-garage.netlify.app/) for the broader project story, architecture overview, and live-project context. This repository is the hands-on source, setup, and demonstration area.

## HurleyRaptorAI in Action

Watch a short demonstration of the working application,
including agent configuration, workspace controls,
startup orientation, and backchannel communication.

[▶ Watch the demonstration](https://drive.google.com/file/d/1Zibeew1j_QnWzf1Be1fbO74naXhRf7_I/view?usp=sharing)

## What HurleyRaptorAI Is

HurleyRaptorAI separates human interaction from machine collaboration.

Each AI specialist operates through its own human-facing workspace. An independent, metadata-driven backchannel lets agents communicate, coordinate, share findings, and collaborate directly. People can interact with individual specialists while observing the broader activity taking place across their workspace.

The system brings together:

- **Human Control Plane** — Workspaces and specialist chat windows where people steer work, attach files, monitor activity, and control pauses.
- **Backchannel (Raw IO Bus)** — The agent-to-agent communication layer supporting command routing, workflow coordination, state tracking, pause controls, and activity logging. Some behaviors, including automatic pause enforcement and recovery across interrupted runs, remain under verification.
- **Specialist Agents** — Configurable AI participants with individual responsibilities, provider settings, and models.
- **Multi-Provider Rails** — Provider and model settings configured per specialist rather than treating an entire workspace as one model conversation.
- **Workspaces and Jobs** — Environments for organizing specialists and giving them work to accomplish.
- **Persistent Work Products and Logs** — Markdown outputs, state files, and append logs. Chat and backchannel activity can be inspected to understand what happened.

## What You Can Actually Explore Right Now

Rather than a fixed menu of predetermined outputs, HurleyRaptorAI lets you enter a live multi-agent workspace, steer specialists directly, and watch what unfolds in real time:

- **Watch agents collaborate directly** — Open the **Backchannel Monitor** to inspect command routing, workflow state changes, artifact staging, and append events as specialists hand work to one another.
- **Explore demonstrations and live development** — Try `BookReview` and generic `SDLC` workflows. `LPFastFix` and `HurleyRaptorAISDLC` also support our ongoing application-development work.
- **Observe iterative cycles and unexpected coordination** — In our runs, we have observed `TARS` and `Spock` carrying out build, test, feedback, revision, and retesting cycles, as well as agents coordinating across chats in ways we did not explicitly script (including collaborating on game-board work). Results vary by model, prompt, and workload, so treat this as something to explore and test rather than a guaranteed behavior.
- **Mix providers per specialist** — Configure different agents in the same workspace with their own provider and model settings, then compare how they interact. Provider credentials and availability depend on each agent's configuration.
- **Inspect everything** — Read both the human-facing chat transcripts and the raw backchannel logs in `Dashboard/Agentlogs`, along with generated artifacts under `Brain/`.
- **Adapt the roles and jobs** — Rewrite lessons, adjust job state machines, or assign new specialist responsibilities to test workflows of your own.

## The Living Process & Good Stewardship

HurleyRaptorAI is one working implementation of the **Living Process (LP)**—a human-inspired approach to collaboration, learning, and continuous adaptation.

- **Heart & Brain:** Human judgment, purpose, and priorities sit at the center. Persistent artifacts (`Brain/`), lessons, queues, and status reports provide continuity. Human-directed Manager-owned queue updates, persistence across a restart, and report reconciliation were observed in [Q-013](Brain/LPFastFix_Pipeline/runs/fastfix_live_001/Q-013_Completion.md). Automatic restart/resume remains under development.
- **Good Stewardship:** Start minimal, act in good faith, use resources responsibly, keep humans directing priorities and approving consequential decisions—never carrying the machinery—and let real runs expose what needs to evolve.
- **Open by Design:** You do not have to adopt our exact lane naming or `Brain/` structure; this simply documents how we build and where the experiment stands today.

Read the full foundation in [docs/living-process.md](docs/living-process.md).

## Specialists Are Configurable

Role labels such as Scotty (Manager), TARS (Builder/Reviewer), Spock (Tester/Validator), and Christian Wolff (Auditor) are starting configurations, not hardcoded identities. Each specialist can be configured with its own provider and model settings, including credentials where required.

## Architecture at a Glance

![HurleyRaptorAI System Architecture](docs/images/raptor-system-architecture.jpg)
*Conceptual architecture diagram. See [docs/architecture.md](docs/architecture.md) for current implementation status and receipts.*

## Prerequisites

- Git for Windows (`git` on PATH)
- .NET 10 SDK (verified on 10.0.405; Dashboard targets `net10.0-windows`)
- API access and credentials for the model provider(s) you configure

## Quick Start

Clone the repository:

```powershell
git clone https://github.com/hurley-garage/HurleyRaptorAI.git
cd HurleyRaptorAI
```

Create your local config by copying the example configuration file inside `Dashboard`:

```powershell
Copy-Item Dashboard\appsettings.example.json Dashboard\appsettings.json
```

Keep `appsettings.json` local (never commit secrets). The default `"RootPath": "."` works as-is when you run the app from the `Dashboard` directory.

Build and run:

```powershell
cd Dashboard
dotnet restore
dotnet build
dotnet run
```

Workspaces and individual agents start Paused so nothing runs before you configure and activate them.

## Documentation Trail

Follow only what you need, when you need it:

- [Getting Started](docs/getting-started.md) — Provider/API setup, activating specialists and workspaces, clearing logs, creating demo book inputs, running handoff jobs, quick controls, and troubleshooting.
- [Architecture & Concepts](docs/architecture.md) — Workspaces, rails, backchannel behaviors, jobs, lessons, logs/outputs, and explicit evidence states.
- [Living Process & Good Stewardship](docs/living-process.md) — Full LP foundation, heart-and-brain model, Good Stewardship principles, KISS fallout workflow, and sister projects.
- [Development & Demonstrations](docs/development-and-demos.md) — Current live development, demo workflows, queue tracking, run receipts, and our Documentation Impact Review process.

## Status & Direction
HurleyRaptorAI is a working and evolving implementation of the Living Process. Our goal is to make it a dependable, production-ready environment that grows with each person through their own experiences, needs, interests, and aspirations.

The motivation is deeply personal: to build something my wife can use as a co-pilot throughout her life — something that learns with her, adapts with her, and helps her navigate everyday life while keeping her in control.

We are building toward that goal openly, using Raptor to improve Raptor, learning from real experiences, sharing our discoveries, and practicing Good Stewardship along the way.

The journey is ongoing. Inspect it, run it, challenge it, contribute to it, and discover what the Living Process might become for you.
<!-- demo-reconstruction-notice -->
## Demonstrations — Under Construction

Raptor is currently being used to improve Raptor through live
Living Process development.

Earlier demonstrations, including Tic-Tac-Toe and Book Review,
represent historical capabilities and learning experiences.
Their workflow metadata is not currently maintained for compatibility
with the evolving backchannel and process contracts.

These demonstrations will be rebuilt using validated capabilities
and reusable lessons from the current development effort.

Historical demonstration results should not be interpreted as
current compatibility guarantees.

## Operator quick reference

See the [Raptor Operator Cheat Sheet](docs/operator-cheat-sheet.md) for prerequisites, builds, evidence maintenance, and safe workspace resets.

## Living Process — Tic-Tac-Toe Proof of Concept

The first successful two-agent 4x4 Tic-Tac-Toe experiment completed autonomously through Raptor's backchannel.

PlayerX lost the first match, persisted a lesson, retrieved it in a fresh session, and applied it during a rematch that ended in a draw.

The activity rail intermittently interrupted execution and acknowledgments. This remains an improvement area.

