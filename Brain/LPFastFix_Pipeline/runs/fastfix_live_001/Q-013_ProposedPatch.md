# Q-013 Proposed C# Patch Artifact

**Status:** Proposal only. No application source was modified, no RLH execution was performed, and no implementation is authorized by this artifact.

**Source target:** `AgentBackchannelCommandHandler.cs`  
**Approved scope:** Add the reusable `replace_file` capability only. Leave `append_file`, queue ownership, completed review artifacts, and mandatory content-hash verification unchanged.

## Proposed source changes

### 1. Add the command dispatch branch

In `ExecuteCommandAsync`, add one branch adjacent to the existing file commands:

```csharp
case "replace_file":
    await HandleReplaceFileCommandAsync(rootDir, cmd);
    break;
```

Do not reuse `HandleAppendFileCommandAsync`; `replace_file` must not apply `ResolveAppendPath`, ActiveDirectory fallback, or append behavior.

### 2. Prevent replacement content from entering `LOCAL_EXEC` logs

The current line:

```csharp
await LogAsync("LOCAL_EXEC", $"Executing [{cmd.Command}] on {agentName}: {cmd.ToString()}");
```

may expose the complete `content` payload if `BackchannelCommand.ToString()` renders payload data.

Replace this logging expression with a helper that redacts replacement content:

```csharp
private string FormatLocalExecutionLog(BackchannelCommand cmd, string agentName)
{
    if (!string.Equals(cmd.Command, "replace_file", StringComparison.OrdinalIgnoreCase))
        return $"Executing [{cmd.Command}] on {agentName}: {cmd}";

    var path = "(invalid)";
    if (cmd.Payload?.TryGetProperty("path", out var pathElem) == true &&
        pathElem.ValueKind == JsonValueKind.String)
    {
        path = pathElem.GetString() ?? "(invalid)";
    }

    return $"Executing [replace_file] on {agentName}: path='{path}', content=<redacted>";
}
```

Then call:

```csharp
await LogAsync("LOCAL_EXEC", FormatLocalExecutionLog(cmd, agentName));
```

The dedicated replacement result log must also exclude content and unnecessary absolute paths.

### 3. Add the dedicated handler

The handler should accept exactly this payload:

```json
{
  "path": "relative/path/from/application/root",
  "content": "complete replacement content"
}
```

Required checks:

- Payload exists and is a JSON object.
- `path` is a non-empty JSON string.
- `content` is a JSON string, including an intentionally empty string if empty files are permitted.
- Reject missing or wrong-type properties with a stable `REPLACE_FILE` failure log.
- Do not add a hash property or require content-hash verification in this scope.

Suggested handler shape:

```csharp
private async Task HandleReplaceFileCommandAsync(string rootDir, BackchannelCommand cmd)
{
    // Validate payload.
    // Resolve and confine target.
    // Validate JSON content where applicable.
    // Write same-directory temporary file.
    // Flush/fsync temporary file.
    // Atomically replace target.
    // Clean up temporary file in finally.
    // Log only safe relative path and stable result.
}
```

### 4. Enforce root-relative, symlink-aware path confinement

`replace_file` must not use `ResolveAppendPath`.

The proposed helper should:

1. Reject empty paths.
2. Reject `Path.IsPathRooted(path)`.
3. Normalize `\` to `/` for protocol handling.
4. Reject any path segment equal to `..`; do not silently trim or remap it.
5. Resolve the application root with `Path.GetFullPath(rootDir)`.
6. Resolve the candidate with `Path.GetFullPath(Path.Combine(rootFullPath, normalizedRelativePath))`.
7. Confirm the candidate remains inside the root using a directory-separator-aware comparison, not a simple string prefix.
8. Require that the target already exists and is a regular file.
9. Reject the target and relevant parent directories if they are symbolic links or Windows reparse points.
10. Apply the same confinement checks to the target’s parent directory, where the temporary file will be created.

The helper should return both:

- the full target path for I/O; and
- the normalized root-relative path for safe logging.

It must reject, rather than remap, bare filenames and ActiveDirectory-relative paths. The existing `ResolveAppendPath` behavior remains unchanged for `append_file`.

The target’s existence check must not be the only safety check. `File.Exists` returning false is insufficient to distinguish missing, inaccessible, or non-regular targets; the handler should separately reject missing and directory targets and convert filesystem failures into stable failure logs.

### 5. Validate JSON before touching the target

For a target whose extension is `.json`, case-insensitive:

```csharp
using var json = JsonDocument.Parse(content);
```

Perform this before creating a temporary file or opening the original for replacement.

On `JsonException`, log `invalid_json` with the safe relative path and return. The original must remain byte-for-byte unchanged.

No generic schema validation is proposed. The generic command receives the complete replacement document.

### 6. Same-directory temporary file and cleanup

Create a uniquely named temporary file in the already-validated target directory, for example using a random suffix and `FileMode.CreateNew`.

The temporary path must:

- remain in the target’s same directory;
- be independently checked against the confined root;
- not replace or delete the original;
- be opened with exclusive access where supported.

Write the complete supplied content using an explicit UTF-8 encoding consistent with the application’s existing file conventions. Flush the stream and call `Flush(true)` or the platform-equivalent fsync operation where supported.

Use a `finally` block to delete the temporary file if it still exists. Cleanup failures must be logged but must not cause deletion/recreation of the original target.

### 7. Atomic replacement and failure preservation

After the temporary file is fully written and flushed, replace the existing target using the platform-appropriate same-filesystem atomic replacement operation.

Requirements:

- Do not delete the original first.
- Do not fall back to copying, deleting, and recreating.
- Do not fall back to a non-atomic cross-directory move.
- Treat replacement failure as `replace_failed`.
- Leave the original untouched on write, flush, validation, confinement, or replacement failure.

The implementation should use the repository/runtime-supported atomic replace primitive, such as `File.Replace` where supported, or an equivalent same-directory overwrite rename that is verified for the target platform. The selected API must be confirmed during implementation and RLH testing; this proposal does not authorize that testing.

### 8. Logging contract

Use the existing asynchronous `LogAsync` method and safe root-relative paths.

Suggested outcomes:

```text
REPLACE_FILE: Replaced 'Brain/LPFastFix_Pipeline/queue.json' successfully.
REPLACE_FILE: Failed for 'Brain/.../queue.json': invalid_json.
REPLACE_FILE: Failed for 'Brain/.../queue.json': path_denied.
REPLACE_FILE: Failed for 'Brain/.../queue.json': write_failed.
REPLACE_FILE: Failed for 'Brain/.../queue.json': replace_failed.
```

Do not log:

- replacement content;
- `cmd.ToString()` for `replace_file`;
- unnecessary absolute paths;
- secrets or full exception messages containing filesystem details.

Stable failure categories should include at least:

- `invalid_payload`
- `path_denied`
- `not_found`
- `not_regular`
- `invalid_json`
- `write_failed`
- `flush_failed`
- `replace_failed`

### 9. Focused Brain queue acceptance behavior

The first acceptance target is:

```text
Brain/LPFastFix_Pipeline/queue.json
```

Acceptance should use a complete replacement document in the `replace_file` payload. The caller prepares that document by changing only the approved existing queue item’s:

- `status`
- `next_action`

The handler itself remains generic and must not introduce a queue-specific update command or queue ownership logic.

Focused checks:

1. A valid replacement changes only the intended existing `status` and `next_action` values.
2. All unrelated queue items, fields, ordering, and formatting required by the caller remain as supplied.
3. Invalid JSON leaves the original file unchanged.
4. Absolute paths, `..` traversal, bare/ActiveDirectory-relative paths, symlink escapes, and reparse-point escapes are rejected.
5. Missing targets and directory targets are rejected without creating files.
6. Temporary-file write or flush failure leaves the original unchanged.
7. Atomic replacement failure leaves the original unchanged.
8. Temporary files are removed after both success and failure.
9. `LOCAL_EXEC` and `REPLACE_FILE` logs contain the safe path and result but never replacement content.
10. `append_file` behavior and its ActiveDirectory mapping remain unchanged.
11. No queue/status-report ownership changes are made by this capability.

## Explicit non-scope

This proposal does not include:

- mandatory content-hash verification;
- a queue-specific command;
- generalized JSON patching;
- concurrency/version checks;
- status report changes;
- review artifact changes;
- fallback delete-and-recreate replacement;
- any C# or XAML implementation;
- RLH execution or approval.

**Proposed artifact location:** `Brain/LPFastFix_Pipeline/runs/fastfix_live_001/Q-013_ProposedPatch.md`
