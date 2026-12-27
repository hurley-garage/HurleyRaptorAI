# Q-013 Implementation Plan

## TARS2 Corrected Proposal

Add a new `replace_file` branch in `AgentBackchannelCommandHandler.ExecuteCommandAsync` with a dedicated handler. Do not change `append_file`, its ActiveDirectory mapping, or completed review artifacts.

Payload:

```json
{
  "path": "relative/path/from/application/root",
  "content": "complete replacement content"
}
```

Required behavior:

- Obtain the application root through `AgentEngine.GetRootDirectory()`.
- Require a non-empty root-relative path and complete content.
- Reject absolute paths, traversal, out-of-root paths, missing targets, non-regular files, and symlink/reparse-point escapes.
- Do not apply `append_file`’s ActiveDirectory or bare-name mapping.
- Validate `.json` content before touching the target.
- Write a uniquely named temporary file in the target’s directory.
- Flush and use fsync where supported.
- Replace the original through a platform-appropriate same-filesystem atomic operation.
- Preserve the original on validation, write, flush, or replacement failure.
- Clean up the temporary file on every failure path.
- Replace existing files only; do not create missing targets or parent directories.
- Log safe root-relative paths and stable success/failure reasons without content or unnecessary absolute paths.
- Q-013 supplies the complete `queue.json` document and changes only the existing target item’s `status` and `next_action`.
- Mandatory content-hash verification is deferred for the first implementation.

## Spock2 Validation

**Verdict:** Approve directionally, with implementation safeguards required. This validation does not authorize implementation.

The proposal is minimal and remains within the approved reusable capability. It does not require a queue-specific command, alter `append_file`, modify completed review artifacts, change queue ownership, or require content-hash verification.

Required safeguards:

1. Enforce root confinement after normalization with symlink/reparse-aware checks for the target, relevant parent, and temporary paths. Do not rely only on string-prefix checks or `File.Exists`.
2. Use same-directory atomic replacement; never delete and recreate the original as a fallback.
3. Flush/fsync the temporary file where supported.
4. Preserve the original byte-for-byte on invalid JSON, replacement failure, missing target, directory target, traversal, absolute path, symlink escape, or out-of-root rejection.
5. Ensure temporary-file cleanup on every failure path.
6. Address the existing `LOCAL_EXEC` logging path, which may render payload content through `cmd.ToString()`. Replacement content must not be exposed.
7. Reject bare or ActiveDirectory-relative paths rather than silently remapping them.
8. Keep `Brain/LPFastFix_Pipeline/queue.json` as the first acceptance target and verify that only the approved existing `status` and `next_action` fields change.
9. Use a focused diff to confirm unrelated queue content, `append_file`, review artifacts, and status ownership remain unchanged.

## Final Disposition

The design review is complete. The direction is conditionally acceptable for implementation planning, but implementation remains blocked until the logging leak, symlink-aware confinement, atomic failure preservation, and Brain-focused acceptance test are addressed.

Deferred concerns are preserved without expanding the current work:

- mandatory content-hash verification;
- broader concurrency handling;
- generalized JSON patching;
- queue-specific commands;
- unrelated status-report or artifact changes.

No application mutation, implementation, INIT restart, or further dispatch is authorized by this plan.
