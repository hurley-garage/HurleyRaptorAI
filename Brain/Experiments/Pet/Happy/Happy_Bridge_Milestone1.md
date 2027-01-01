# Happy - Brain-to-Body Milestone 1

## Objective

Prove one genuine round trip between Happy's aquarium and
his existing Raptor-hosted AI agent.

## First experiment

1. Aquarium generates one greeting event containing an
   unexpected observation.
2. Charlie manually delivers the event to Happy.
3. Happy independently chooses a response.
4. Charlie transfers the resulting action JSON to the aquarium.
5. Aquarium visibly expresses Happy's chosen response.

No automatic API calls.

## Transport-independent message contract

Event fields:
- version
- id
- source
- target
- type
- time
- data

Action fields:
- version
- id
- replyTo
- source
- target
- type
- time
- data

Use version "1.0", unique message IDs and UTC timestamps.
Action replyTo must match the pending event ID.

Keep transport details and filesystem paths outside the payloads.

## Initial capabilities

Happy may choose:
- Swim toward a named landmark.
- Express a simple mood.
- Display a speech bubble.
- Remain quiet or continue swimming.

Events are observations, not mandatory instructions.
Do not hardcode Happy's response.

## Receiving rules

- Ignore duplicate, stale, unmatched and unsupported messages.
- Accept only known actions and landmarks.
- Continue normal local animation without an answer.
- Allow Charlie to pause or stop the connection.
- Isolate communication file I/O from rendering and animation.

## Future direction

1. Local Raptor connection.
2. Authenticated remote Raptor connection.
3. Independent operation through shared agent capabilities.

Preserve Happy's identity and memories.
Only one active brain may write to his persistent memories.

## Deferred

- Automatic event delivery.
- Internet messaging.
- Shared agent-library refactoring.
- Voice integration.
- Full Treasure Chest Mystery adventure.
- Continuous sensing and autonomous API calls.

Voice and treasure exploration remain next-stage priorities.

## Acceptance

- One unexpected observation reaches Happy.
- Happy produces an independent, correlated response.
- The aquarium visibly performs the response.
- Duplicate or invalid actions do not execute.
- Without a response, the aquarium continues normally.

Preserve the existing working aquarium before implementing.
No Raptor core changes in this milestone.
