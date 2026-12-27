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
