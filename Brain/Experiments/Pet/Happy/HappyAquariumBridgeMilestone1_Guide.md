# Happy Aquarium Bridge Milestone 1 Guide

## Deliverables

The V2 prototype remains unchanged:

- `Brain/Experiments/Pet/Happy/HappyAquariumPrototypeV2.cs`
- `Brain/Experiments/Pet/Happy/HappyAquariumPrototypeV2.csproj`

The bridge-enabled milestone is separate:

- `Brain/Experiments/Pet/Happy/HappyAquariumBridgeMilestone1.cs`
- `Brain/Experiments/Pet/Happy/HappyAquariumBridgeMilestone1.csproj`

## Build and run

From the repository root:

    dotnet build Brain/Experiments/Pet/Happy/HappyAquariumBridgeMilestone1.csproj
    dotnet run --project Brain/Experiments/Pet/Happy/HappyAquariumBridgeMilestone1.csproj

This is a Windows WPF desktop application targeting .NET 10. No Raptor core changes are required. The application makes no automatic API calls.

## Manual round trip

1. Start the bridge-enabled aquarium.
2. Select `Generate unexpected observation`.
3. The aquarium creates one event and displays its JSON.
4. Charlie selects `Copy event` and manually delivers the JSON to Happy.
5. Happy independently chooses an action using the event's `id` as `replyTo`.
6. Charlie pastes the resulting action JSON into the `ACTION JSON` box.
7. Select `Apply action`.
8. The aquarium validates the action and visibly expresses the accepted response.
9. If Happy does not answer, the aquarium continues its normal local animation.
10. `Pause / resume connection` pauses or resumes bridge processing without stopping local animation.
11. `Stop connection` clears the pending event and leaves local animation running.

The `Save event` and `Load action` buttons are optional manual file handoff helpers. They do not perform delivery, networking, or API calls.

## Event contract

Every event is a JSON object with exactly these contract fields:

    {
      "version": "1.0",
      "id": "unique-event-id",
      "source": "happy-aquarium",
      "target": "happy",
      "type": "observation",
      "time": "UTC timestamp in round-trip O format",
      "data": {
        "observation": "The treasure chest is glowing unexpectedly.",
        "landmark": "treasure chest"
      }
    }

The generated event uses a new GUID without hyphens for `id` and `DateTimeOffset.UtcNow` for `time`.

Events are observations, not commands. Happy is free to remain quiet, continue swimming, or choose another supported response.

## Action contract

Every action is a JSON object with exactly these contract fields:

    {
      "version": "1.0",
      "id": "unique-action-id",
      "replyTo": "the-pending-event-id",
      "source": "happy",
      "target": "happy-aquarium",
      "type": "speech",
      "time": "UTC timestamp in round-trip O format",
      "data": {
        "text": "That chest is sparkling! I want to investigate."
      }
    }

The action `replyTo` must exactly match the pending event's `id`.

The action must use:

- `version`: `"1.0"`
- `source`: `"happy"`
- `target`: `"happy-aquarium"`
- A unique non-empty `id`
- A valid UTC timestamp in the accepted time window

## Supported action formats

### Swim toward a landmark

    {
      "version": "1.0",
      "id": "unique-action-id",
      "replyTo": "pending-event-id",
      "source": "happy",
      "target": "happy-aquarium",
      "type": "swim",
      "time": "2026-01-01T12:00:00.0000000+00:00",
      "data": {
        "landmark": "treasure chest"
      }
    }

Accepted landmarks are:

- `"castle"`
- `"treasure chest"`
- `"treasureChest"`
- `"plants"`
- `"name sign"`

### Express a mood

    {
      "version": "1.0",
      "id": "unique-action-id",
      "replyTo": "pending-event-id",
      "source": "happy",
      "target": "happy-aquarium",
      "type": "mood",
      "time": "2026-01-01T12:00:00.0000000+00:00",
      "data": {
        "mood": "excited"
      }
    }

The mood text is non-empty and is displayed by the aquarium.

### Display a speech bubble

    {
      "version": "1.0",
      "id": "unique-action-id",
      "replyTo": "pending-event-id",
      "source": "happy",
      "target": "happy-aquarium",
      "type": "speech",
      "time": "2026-01-01T12:00:00.0000000+00:00",
      "data": {
        "text": "The glowing chest is a wonderful surprise!"
      }
    }

Speech text must be non-empty and no longer than 160 characters.

### Remain quiet

    {
      "version": "1.0",
      "id": "unique-action-id",
      "replyTo": "pending-event-id",
      "source": "happy",
      "target": "happy-aquarium",
      "type": "quiet",
      "time": "2026-01-01T12:00:00.0000000+00:00",
      "data": {}
    }

### Continue swimming

    {
      "version": "1.0",
      "id": "unique-action-id",
      "replyTo": "pending-event-id",
      "source": "happy",
      "target": "happy-aquarium",
      "type": "continue",
      "time": "2026-01-01T12:00:00.0000000+00:00",
      "data": {}
    }

## Rejected messages

The aquarium ignores an action when it is:

- Malformed JSON
- Missing or empty
- Not version `"1.0"`
- Missing an action ID
- Correlated to a different event
- From an unexpected source
- Directed to an unexpected target
- An unsupported action type
- Stale or invalidly timestamped
- Missing valid action data
- Using an unknown landmark
- Using an overlong or empty speech string
- Reusing a consumed event after a response was accepted

Invalid actions do not change Happy's visual state.

## Scope boundary

Included in this milestone:

- One manually initiated unexpected observation
- Explicit event and action JSON contracts
- Correlated manual round trip
- Local validation of supported actions
- Visible aquarium response
- Duplicate, stale, unmatched, and unsupported action rejection
- Pause and stop controls
- Isolated manual communication file I/O

Deferred:

- Automatic event delivery
- Internet messaging
- Raptor core changes
- Automatic API calls
- Shared agent-library refactoring
- Voice integration
- Continuous sensing
- Full Treasure Chest Mystery adventure
- Persistent-memory changes or multi-brain memory writes
