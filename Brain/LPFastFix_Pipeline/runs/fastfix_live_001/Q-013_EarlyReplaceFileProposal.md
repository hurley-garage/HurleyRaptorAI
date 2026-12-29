**Smallest implementation proposal — Q-013 `replace_file`**

Implement one reusable command without modifying completed review artifacts or restarting initialization.

### Command contract

**Request**

```json
{
  "command": "replace_file",
  "path": "relative/path/from/application/root",
  "content": "complete replacement content"
}
```

- `path` and `content` are required.
- `content` is the complete replacement file content.
- The target must already exist.
- No content-hash field or mandatory hash verification is required in this first implementation.

**Success**

```json
{
  "ok": true,
  "command": "replace_file",
  "path": "relative/path/from/application/root"
}
```

**Failure**

```json
{
  "ok": false,
  "command": "replace_file",
  "path": "relative/path/from/application/root",
  "error": "stable_error_code"
}
```

Suggested stable errors: `invalid_request`, `path_denied`, `not_found`, `not_regular_file`, `invalid_json`, `write_failed`, and `replace_failed`.

### Path confinement

- Resolve the configured application root once.
- Accept only paths relative to that root.
- Reject absolute paths, empty paths, traversal escaping the root, and resolved paths outside the root.
- Reject symlinked targets or paths resolving outside the root.
- Permit replacement only of an existing regular file.
- Do not create target files or parent directories.

### Safe replacement

1. Validate the request and confined target path.
2. For `.json` targets, parse and validate the proposed content before replacement.
3. Create a temporary file in the target’s same directory.
4. Write the complete content and flush it; use `fsync` where supported.
5. Atomically replace the target with the same-filesystem replace operation.
6. Remove the temporary file on all failure paths.

The original file must remain unchanged if validation, temporary-file creation, writing, flushing, or replacement fails.

### JSON validation

- Require valid JSON for `.json` targets.
- Reject parse failures before changing the original.
- Do not impose unrelated schema changes in the generic command.
- For Q-013, verify that only the existing `status` and `next_action` fields change in `queue.json`.

Non-JSON files require only successful writing and replacement.

### Logging

Log one structured entry per attempt containing:

- command name
- confined relative path
- result: `success` or `failure`
- failure code when applicable

Do not log file contents, secrets, or unnecessary absolute paths.

### Focused Q-013 acceptance checks

- Replace `queue.json` with only `status` and `next_action` changed.
- Invalid JSON leaves the original unchanged.
- Absolute and traversal paths are rejected.
- Failed write or replacement leaves the original unchanged.
- Successful replacement exposes the complete new file.
- Logs identify the path and outcome.
- Mandatory content-hash verification remains deferred as approved.
