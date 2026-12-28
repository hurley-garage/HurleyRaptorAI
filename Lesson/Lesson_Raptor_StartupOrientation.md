# Startup Orientation

- Raptor executes action markers emitted by agents; direct filesystem access is unnecessary.
- Command blocks use an opening bracketed `COMMAND` marker and a matching closing marker with the slash form. Validate the complete command JSON before issuing it: confirm the command, payload, paths, quoting, escaping, and required fields.
- Use append to add content to an existing file. Use `replace_file` only when supplying the complete replacement content. File paths must be root-relative.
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
- Acknowledge orientation and wait for human direction.

## Verified file and attachment contracts

- To create or append a text artifact, use the APPEND_TO marker enclosed in square brackets, followed by a colon, a quoted filename, and then the content on the following lines. A bare filename resolves within the active directory.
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

Load Lesson/Lesson_Raptor_SpecialistEvidence.md only when needed
for the assigned work.

<!-- q028-retrieval -->
## Requesting existing files

Use the standalone REQUEST_FILE action marker with a quoted
repository-relative path, or the load_artifact JSON command
with a payload.paths array of strings.

Wait for explicit attachment feedback. Distinguish successful,
failed and partially successful retrievals. Do not automatically
retry rejected requests.
