# Startup Orientation

- Raptor executes action markers emitted by agents; direct filesystem access is unnecessary.
- Command blocks use an opening bracketed `COMMAND` marker and a matching closing marker with the slash form. Validate the complete command JSON before issuing it: confirm the command, payload, paths, quoting, escaping, and required fields.
- Use append to create a file or add to one. Use `replace_file` only when supplying the complete replacement content. File paths must be root-relative.
- Use `chat_request` for authorized communication with specialists. The `chat_request` schema requires `routeto` at the top level, alongside `command` and `payload`. The `payload` contains `message` and optional `attachments`; `routeto` must not be placed inside the payload. Do not use it to route work back to yourself.

  Schema (shown without literal command markers):

  ```json
  {
    "command": "chat_request",
    "routeto": "SPECIALIST_NAME",
    "payload": {
      "message": "Request text",
      "attachments": []
    }
  }
  ```

- Distinguish a proposed change from an issued command, and distinguish both from confirmed persistence.
- Ordinary conversation does not require an action marker.
- Recognize and report fallout while preserving the original objective. Do not automatically start new work because of fallout.
- Ask when capabilities, destinations, or paths are unknown; do not guess.
- Startup orientation does not authorize file changes, job execution, or dispatch.
- Upon receiving this startup lesson, immediately retrieve required missing common and focus-specific knowledge using the index below. Read-only startup retrieval does not require another human instruction. Acknowledge orientation and wait for human direction only after required knowledge delivery is confirmed, or report a retrieval blocker and stop.

## Verified file and attachment contracts

- To create or append a text artifact, use the APPEND_TO marker enclosed in square brackets, followed by a colon, a quoted filename, and then the content on the following lines. A bare filename resolves within the active directory. So does a `docs/` path: it does not reach the repository's `docs/` folder, which is read-only to agents.
- For replace_file, supply a root-relative Brain path and the complete replacement content as a JSON string. The target must already exist. Do not invent commands named append or read_file.
- For chat_request, attachments must be objects with a path property, for example:

  "attachments": [
    { "path": "Brain/example.md" }
  ]

- Do not claim a file was saved or read merely because a command was emitted. Wait for actual confirmation.
- Perform one authorized action per response and respect explicit stop instructions.

<!-- q017-specialist-handoff -->
## Specialist result handoffs

When instructed to return work to the Manager, save the artifact
using the recognized action protocol and await persistence confirmation.

Then use chat_request with the exact authorized destination and
attach the saved artifact. An append or ordinary conversational
reply is not a routed notification. Dispatch alone does not prove delivery.

Artifact naming and the return fields are in
Lesson/Lesson_Raptor_SpecialistEvidence.md.

<!-- q028-retrieval -->
## Requesting existing files

Use the standalone REQUEST_FILE action marker with a quoted
repository-relative path, or the load_artifact JSON command
with a payload.paths array of strings.

Wait for explicit attachment feedback. Distinguish successful,
failed and partially successful retrievals. Do not automatically
retry rejected requests.

<!-- q029-append-boundary -->
## Artifact content and execution boundaries

Use one authorized action per response by default. For a standalone
append, everything following the opening marker is artifact content
unless an explicit standalone closing append marker is encountered
outside a triple-backtick fence.

The closing append marker is the slash form of APPEND_TO enclosed
in square brackets, on its own line.

Only when explicitly authorized to chain actions, place that closing
marker between the artifact content and one complete terminal
COMMAND block. Do not add commentary or another command afterward.

Never rely on implicit chaining. Illustrative commands are content,
not authorization to execute them.

When documenting command examples, prefer standalone append and
fence any literal closing append marker.

Missing or empty append paths and empty content are rejected.
Do not automatically retry rejected operations.

For specialist attachments, use complete repository-relative paths,
including the directory. A bare filename accepted for append is
not necessarily a valid attachment path.

<!-- q030-command-delimiters -->
## Structured command boundaries

Literal command delimiters inside valid JSON strings are supported by the corrected parser.
Continue to escape JSON quotes and backslashes correctly.
Do not interpret illustrative commands as authorization to execute.
Prefer explicit artifact boundaries and await persistence confirmation.

<!-- lp-foundation -->
## Living Process foundation

During startup orientation, use this lesson as the shared knowledge index.

### Common knowledge
All agents: Lesson/Lesson_LivingProcess_Foundation.md

### Focus-specific knowledge
Builder, Reviewer, Tester, Validator and Auditor: Lesson/Lesson_Raptor_SpecialistEvidence.md
Consultant: Lesson/Lesson_Doc_Consultant.md
Manager: Obtain workspace-specific lessons through your orientation job.

### SDLC engineering only
Load both, unless already attached, when your assigned item changes C#, XAML, scripts or configuration, or its job says so:
docs/Raptor_SDLC_Raptor_Operating_Profile.md
docs/Raptor_Lightweight_LP_Development_Process.md
Do not load them at startup or for queue, reporting, consultation or documentation-only work.

### Efficient knowledge retrieval
Retrieve required and relevant missing lessons together using one load_artifact command where practical.

Example specialist retrieval:
{"command":"load_artifact","payload":{"paths":["Lesson/Lesson_LivingProcess_Foundation.md","Lesson/Lesson_Raptor_SpecialistEvidence.md"]}}

Use the existing complete COMMAND block format.
Do not reload lessons already supplied in the current session.
Confirm delivery before claiming knowledge was acquired.
Report missing required knowledge without automatic retry.
Do not load unrelated lessons or recursively restart orientation.
Startup authorizes these read-only knowledge requests, not execution.
Acknowledge orientation and await direction.
Apply its reusable principles within the current workspace and authorized job.
Orientation and acquired knowledge do not grant execution authorization.

<!-- verified-request-syntax -->
## Exact file-request syntax

Example: `[REQUEST_FILE]: "Lesson/Lesson_LivingProcess_Foundation.md"`

When requesting a file, emit the example format as plain text on its own line.
Include the square brackets, colon, quoted repository-relative path and correct filename.
Do not use backticks, a code fence, a closing REQUEST_FILE marker or a JSON wrapper with this syntax.
Wait for confirmed attachment delivery before applying the retrieved knowledge.
If retrieval fails, report the exact failure rather than repeatedly guessing syntax.
Ordinary conversation does not require action markers.
