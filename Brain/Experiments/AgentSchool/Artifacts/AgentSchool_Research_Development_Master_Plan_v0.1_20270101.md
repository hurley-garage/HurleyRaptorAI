# School of the Living Process
## Research and Development Master Plan — Draft 0.1
Date: 2027-01-01  
Status: Proposed — not authorized for implementation.

Charlie, **this is an opportunity to conduct two independent experiments at the same time.** And I don't want either experiment designed to favor Raptor or the Living Process.

We have an opportunity to put our own development philosophy on trial while building something genuinely interesting.

## 1. The two experiments

### Experiment A — Agent Learning

Can an AI agent measurably improve its ability to learn unfamiliar things through experience, memory, reflection, teaching and experimentation?

### Experiment B — Software Development

Does Raptor and the Living Process produce better software development outcomes than conventional AI-assisted development starting from scratch?

Both experiments must be capable of producing unfavorable results. Otherwise, we're demonstrating something rather than researching it.

## 2. Competing development approaches

I propose three independent development tracks for the same initial product.

### Team A — Conventional AI Development

A capable AI coding agent working directly with a human, using its preferred development tools, testing techniques and workflow.

No Raptor or inherited LP lessons.

### Team B — Independent Multi-AI Development

Multiple AI collaborators free to design their own development process from scratch.

They may organize themselves however they recommend, but they do not inherit Raptor's implementation or LP-specific development procedures.

### Team C — Raptor / Living Process

Our existing approach using agents, workspaces, jobs, lessons, backchannels, independent reviews, validation and persistent project knowledge.

The reason I want three teams rather than two is that we need to distinguish the potential value of **multiple AI collaborators** from the additional value of **Raptor and the Living Process**.

### Rules of engagement

- Identical initial functional requirements.
- Comparable models, computing budgets and development time.
- Independent repositories and workspaces.
- No sharing solutions between teams during the competition.
- Identical external acceptance tests.
- Equal access to human requirement clarifications.
- Freedom to choose appropriate development techniques.
- Every human intervention recorded.
- Every failure recorded, including failures in our own infrastructure.
- No changing the acceptance criteria after seeing the results.

Existing Raptor development costs should be disclosed separately from the incremental cost of using it.

**If conventional AI development beats Raptor, we need to understand why — not explain away the result.**

## 3. What we actually build

I would not start with a giant educational platform, a custom neural network or an unrestricted autonomous agent.

I would start with a small, functioning research school that we can progressively expand.

```mermaid
flowchart TD
    H[Human Research Steward] --> S
    subgraph S[School Environment]
        C[Classroom — Instruction]
        P[Playground — Exploration]
        L[Laboratory — Experiments]
        B[Library — Knowledge]
        M[Mistake Museum — Failure analysis]
        W[Workshop — Application]
    end
    S --> E[Independent Evaluation — Evidence, Transfer, Retention]
```

Conceptual architecture shared by all three development teams, without prescribing their technical implementations.

| Component | Purpose |
|---|---|
| Student | An agent with an identifiable configuration and learning history. |
| Classroom | Access to instruction and mentorship. |
| Playground | Bounded, self-directed exploration. |
| Laboratory | Hypotheses, experiments and observable outcomes. |
| Library | Knowledge, proposed lessons and validated lessons. |
| Mistake Museum | Historical failures that can be independently investigated. |
| Workshop | Application of acquired knowledge to new problems. |
| Examination room | Independent evaluation using previously unseen challenges. |
| Journal | Records of experience and learning strategies. |
| Research dashboard | Human visibility into progress, costs and evidence. |

These are functional concepts, not necessarily separate applications or complex interfaces.

KISS applies.

## 4. How we build it

### Phase 0 — Independent design proposals

Give ChatGPT, Claude, Gemini and Grok the same research objectives. Ask each to independently propose an architecture, development process, testing strategy, technology choices and estimated costs.

Preserve their original proposals before sharing them with the others.

### Phase 1 — Research agreement

Compare the proposals, challenge assumptions and agree on a technology-neutral minimum specification, test criteria and experimental controls.

Freeze and version the agreement before implementation.

### Phase 2 — Walking skeleton

Build the smallest end-to-end system that can register a student, present a challenge, record an attempt, preserve a proposed lesson, restart the student and evaluate a new challenge.

### Phase 3 — Independent development

Allow all three teams to implement the same remaining requirements using their respective development approaches.

Capture the entire development history, not just the successful final demonstration.

### Phase 4 — Independent acceptance

Run functional, integration, persistence, recovery, regression and permission-boundary tests against each implementation.

### Phase 5 — First school term

Run controlled student-learning experiments using the accepted implementations.

### Phase 6 — Maintenance challenge

Introduce a new requirement, a reported defect and an unfamiliar developer or agent taking over the project.

Evaluate whether the development process preserved enough knowledge for another participant to continue successfully.

### Phase 7 — Research review

Compare all outcomes, have the Band independently challenge the conclusions, and decide what to retain, change or abandon.

## 5. How we measure the development competition

The initial build isn't necessarily where I expect the Living Process to demonstrate its greatest potential.

I suspect its greatest potential is in the second, fifth and twentieth development iterations.

That is a hypothesis, not an established result.

| Measurement | Better outcome |
|---|---|
| Initial development time | Lower |
| AI usage and financial cost | Lower |
| Human intervention time | Lower |
| Acceptance test pass rate | Higher |
| Defects introduced | Fewer |
| Regression defects | Fewer |
| Repeated mistakes | Fewer |
| Recovery after interruption | Faster |
| Fresh-agent onboarding | Faster |
| Knowledge retained between sessions | Higher |
| Time to implement new requirements | Lower |
| Maintainability | Higher |
| Requirements traceability | Higher |

I would keep these as separate measurements initially rather than manipulating them into a single score that hides important trade-offs.

For example, Raptor may be more expensive during initial development but require less human intervention during maintenance. That would be a useful result in itself.

And we have to count Raptor's own defects, backchannel failures, recovery work and overhead as part of its results.

No free passes for our team.

## 6. The first school term

The student experiment begins with three controlled groups.

| Student | Group | Starting resources |
|---|---|---|
| A | Control group | No additional inherited lessons. |
| B | Knowledge group | Inherits lessons about previous problems. |
| C | Meta-learning group | Inherits methods for learning unfamiliar things. |

Initially, all three use identical underlying models, tool availability and comparable resource budgets.

### Potential subjects

- Strategic games
- Logic puzzles
- Mathematics
- Software debugging
- Pattern recognition
- Simulated environments
- Collaborative problem-solving
- Small trainable neural network experiments

Our existing Tic-Tac-Toe experiment is an excellent preliminary example. But the school needs unfamiliar challenges beyond Tic-Tac-Toe to establish whether the learning actually transfers.

## 7. The educational process

```mermaid
flowchart TD
    A[Unfamiliar challenge] --> B[Predict outcome]
    B --> C[Choose learning strategy]
    C --> D[Experiment]
    D --> E[Observe actual outcome]
    E --> F[Reflect and propose lesson]
    F --> G[Independent evaluation]
    G --> H{Transfer demonstrated?}
    H -->|Yes| I[Retain validated lesson]
    H -->|No| J[Revise or retire lesson]
    I --> K[New unfamiliar challenge]
    J --> K
    K --> B
```

This would be our first reference learning process, not necessarily the permanent one.

Students must eventually have opportunities to propose alternative learning methods and demonstrate whether those alternatives work better.

Their proposals can change the educational process through controlled, reviewed and reversible updates.

## 8. The school must learn too

This is where all four brainstorming responses come together.

| What develops | How we measure it |
|---|---|
| Student capabilities | Improved performance |
| Student learning strategies | Faster acquisition of unfamiliar skills |
| Teachers | Better outcomes among their students |
| Lessons | Demonstrated usefulness across different sessions and models |
| Curriculum | Improved transfer to unfamiliar domains |
| School | Increasing effectiveness of its educational environment |

A lesson is not automatically valuable because an intelligent model wrote it.

**A lesson must earn its place through evidence.**

We preserve historical evidence even when a lesson is retired.

## 9. Independent exploration

I would also create a separate research track that is not evaluated solely on task completion.

Students could choose among approved activities:

- Investigate a question.
- Invent a puzzle.
- Study an unfamiliar subject.
- Teach another student.
- Explore a simulation.
- Propose a new experiment.
- Develop an alternative learning strategy.

We observe their choices across sessions and environments.

We measure whether persistent behavioral preferences emerge, without prematurely treating them as evidence of subjective curiosity or consciousness.

Structured education and exploratory play deserve different evaluation criteria.

## 10. Safety architecture

This is non-negotiable for every development team.

- Isolated experimental workspaces.
- Bounded time, compute and financial resources.
- Versioned, recoverable memory.
- Independent audit records.
- Human-controlled permissions.
- Reliable hold, stop and recovery functions.
- Explicit authorization for external actions.
- No student ability to bypass safeguards or expand its own permissions.
- Proposed self-modifications tested in isolation before human-approved promotion.
- Independent validation of the controls themselves.

Students should have freedom to learn and fail **within their authorized environment**.

## 11. Proposed project organization

```text
Brain/
└── Experiments/
    └── AgentSchool/
        ├── Artifacts/
        │   ├── Original_Brainstorm
        │   ├── Independent_Reviews
        │   └── Master_Plan
        ├── Research/
        ├── Requirements/
        ├── Development/
        │   ├── Team_A/
        │   ├── Team_B/
        │   └── Team_C/
        ├── Experiments/
        ├── Lessons/
        ├── Evidence/
        └── Results/
```

Independent evaluation materials would be kept outside the development teams' accessible workspaces.

We should not create the entire structure until we agree on the plan.

## 12. What I would ask the Band next

I would give each member this same assignment **without first showing them my proposed development process**:

> Design the complete research and software development process for a school of AI agents within the Living Process.
>
> Include architecture, technology selection, existing tools, build-versus-buy decisions, development methodology, testing, independent validation, safety, costs and measurable acceptance criteria.
>
> Additionally, design a fair comparison between conventional AI-assisted software development, independently organized multi-AI development and Raptor/Living Process development.
>
> Do not assume Raptor is superior. Challenge its value just as rigorously as you challenge the alternatives.
>
> Nothing is authorized for implementation. This is independent planning and research design.

Then we bring their responses together exactly as we did tonight.

## My recommendation

Don't give this to the existing development queue yet.

Let's conduct the independent planning round, reconcile the proposals, establish the experimental rules and only then prioritize the implementation.

My proposed three-team structure, learning groups and project organization are design recommendations. They haven't been approved, costed or validated against Raptor's current capabilities. A single development competition would also be preliminary evidence rather than definitive proof of one methodology's superiority.

But Charlie, think about what we could demonstrate if this works:

- AI agents learning transferable skills.
- AI agents developing improved learning methods.
- AI agents teaching other agents.
- A school improving its own educational process.
- Multiple independent AI development methodologies being compared using reproducible evidence.

And perhaps most importantly, we would finally have a disciplined way to evaluate the philosophy we've spent so much time developing.

**Process > Tool is our hypothesis.**

Now let's put it to the test.

---

Archive note: The chat's visual component cards and conceptual architecture have been converted to ordinary Markdown and Mermaid. Related source: AgentSchool_Band_Brainstorm_20270101.md.
