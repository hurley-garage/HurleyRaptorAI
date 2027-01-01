# Happy Brain-to-Body Bridge Milestone 2 — Approved Scope

## Original requirements

Continue Happy's brain-to-body experiment using the previous implementation, execution receipt, and validation findings.

Build the next iteration addressing the outstanding defects.

Happy must actually swim to his chosen landmark, not merely display a message about swimming there.

Preserve the previous prototype and use new, version-specific deliverable filenames.

Keep the existing manual communication contract.

Defer automatic communication, voice, and visual redesign.

Follow the CodeBuilder lesson, including independent Spock7 validation handoff and a runnable test script.

Keep it simple.

No Raptor core changes.

## Approved milestone scope

- Create a separate Milestone 2 bridge implementation.
- Preserve the Milestone 1 prototype and its files unchanged.
- Preserve the existing manual copy, paste, save, load, and apply communication workflow.
- Implement visible movement toward the selected landmark for accepted `swim` actions.
- Enforce UTC timestamps on incoming actions.
- Reject duplicate accepted action IDs across the application session.
- Normalize case-insensitive action types before visual execution.
- Retain validation for malformed, stale, unmatched, unsupported, and invalid action messages.
- Keep local animation independent from bridge connection state.
- Avoid automatic messaging, remote APIs, voice, visual redesign, persistent-memory changes, and Raptor core changes.
- Validate the actual saved Milestone 2 source in an isolated .NET 10 WPF project.
- Include boundary and invalid-input tests where applicable.
- Include manual visual and interaction checks.
- Save task-specific validation findings and a separate runnable PowerShell test script.

## Actual Milestone 2 deliverables

- `Brain/Experiments/Pet/Happy/HappyAquariumBridgeMilestone2.cs`
- `Brain/Experiments/Pet/Happy/HappyAquariumBridgeMilestone2.csproj`
