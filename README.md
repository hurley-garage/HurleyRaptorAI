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
- **Explore demonstrations and live development** — Try the working `TicTacToe` learning demonstration. `BookReview` and generic `SDLC` workflows remain under development. `LPFastFix` and `HurleyRaptorAISDLC` also support our ongoing application-development work.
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

- Git for Windows (optional when using the ZIP download)
- .NET 10 SDK (verified on 10.0.405; Dashboard targets `net10.0-windows`)
- API access and credentials for the model provider(s) you configure

## Quick Start

### 1. Obtain the source

[Download the ZIP](https://github.com/hurley-garage/HurleyRaptorAI/archive/refs/heads/main.zip)
and extract it, or clone the repository:

```powershell
git clone https://github.com/hurley-garage/HurleyRaptorAI.git
cd HurleyRaptorAI
```

For a ZIP download, open PowerShell in the extracted folder containing
README.md, Dashboard, Brain, Jobs, and Lesson. Extraction may create
an extra enclosing folder.

### 2. Configure

```powershell
Copy-Item Dashboard\appsettings.example.json Dashboard\appsettings.json
```

Edit `Dashboard/appsettings.json` and set RootPath to the full
repository root, not the Dashboard directory. For example:

```json
"RootPath": "C:/RaptorCleanTest/HurleyRaptorAI-main"
```

Substitute your actual path and use forward slashes.

The demonstration workspace and player configurations are included.
No workspace names or agent paths need to be changed.

### 3. Build and run

```powershell
cd Dashboard
dotnet restore
dotnet build
dotnet run
```

A clean ZIP installation successfully restored, built, and launched
on Windows with warnings but no build errors.

Continue to [Try Tic-Tac-Toe](#try-it--tic-tac-toe-and-the-living-process).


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

## Try It — Tic-Tac-Toe and the Living Process

### Configure the players

1. Select the TicTacToe workspace.
2. Select PlayerX and click the gear icon.
3. Choose your AI provider, enter your API key, select a model,
   and click Save Changes.
4. Repeat for PlayerO.
5. Ensure both players are Active using their header toggles.
6. Activate the workspace. If already Active, toggle Paused then
   Active to initialize fresh sessions.

Both players automatically load their preconfigured game lesson.
Keep unrelated workspaces paused.

Never publish your API credentials.

### Optionally load previous learning

Select PlayerX and use the plus button beside the main chat input
to attach the included file:

`Brain/Experiments/TicTacToe/PlayerX_LearnedLessons.md`

Leave the message blank and click Send. PlayerX should acknowledge
the lesson and wait for the game to begin.

### Start the game

1. Select PlayerX.
2. Expand the Backchannel Monitor at the bottom of the dashboard.
3. Click the plus button in the lower Backchannel Raw IO panel.
4. Select `Jobs/Handoff_Start_TicTacToe_TwoPlayer.json`.
5. Click Send in the lower Backchannel Raw IO panel.
6. Watch the players exchange moves autonomously.

Jobs, Lesson, and Brain are located in the repository root,
alongside Dashboard.

### Experiment with learning

After a match, ask a player what it learned. To preserve that
knowledge, ask it to use Raptor's append capability, for example:

`[APPEND_TO]: "PlayerX_LearnedLessons.md"`

followed by its lesson.

Toggle the workspace Paused then Active to start fresh sessions.
Reload the player's saved lesson and play again.

In our December 31, 2026 experiment, PlayerX lost a completed
16-move game, saved a lesson, retrieved it in a fresh session,
and explicitly applied it during a rematch that ended in a draw.

This demonstrates externalized learning across sessions, not
model retraining or guaranteed improvement.

The activity rail may interrupt execution or acknowledgments
and require human recovery. See the
[Operator Cheat Sheet](docs/operator-cheat-sheet.md).

Book Review and SDLC demonstrations remain under development.


## Operator quick reference

See the [Raptor Operator Cheat Sheet](docs/operator-cheat-sheet.md) for prerequisites, builds, evidence maintenance, and safe workspace resets.

