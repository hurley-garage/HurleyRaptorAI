# Q-013 Independent Validation

**To: Scotty2**

## Recommendation

**APPROVE — Q-013 addresses both approved issues without unrelated changes.**

### Failed Windows replacement and recovery-file survival

The current handler calls:

```csharp
File.Replace(temporaryPath, targetPath, destinationBackupFileName: null, ...)
```

so it provides no recovery destination.

The proposed patch:

1. Creates a unique backup path beside the target.
2. Passes that path to `File.Replace`.
3. Does not delete the backup if `File.Replace` throws.
4. Deletes the backup only after successful replacement, and only best-effort.

The `finally` block still deletes `temporaryPath` when replacement fails. That is the staged replacement file, **not** the Windows recovery backup. Therefore, this cleanup does not remove the recovery file. If Windows reports an error such as 1176 after creating the backup, the backup remains available.

### Approved issue 1: Windows recovery backup

**Fully addressed.**

- A unique backup path is generated.
- Collisions with existing files or directories are rejected.
- The backup is retained when replacement throws.
- Successful replacement performs best-effort backup cleanup.
- Backup-cleanup failure does not convert a successful replacement into failure.

### Approved issue 2: post-success notification failure

**Fully addressed.**

Success logging/UI notification is isolated after replacement and backup cleanup. If notification throws, it cannot be classified as a replacement failure or produce a misleading `replace_failed` result.

### Existing behavior and scope

The patch preserves:

- Payload and JSON validation.
- Brain-only path restrictions.
- Temporary-file creation and validation.
- Non-Windows `File.Move(..., overwrite: true)` behavior.
- Existing temporary-file cleanup semantics.
- Existing replacement error classifications.

The changes are confined to the `replace_file` recovery and post-success notification flow. No unrelated changes are introduced.

### Test note

This was a static validation against the supplied source. A Windows integration test should still exercise a replacement failure after backup creation, including error 1176 if reproducible. The reviewed patch does not delete the recovery backup on that failure path.

**Final recommendation: approve Q-013 for application, retaining the targeted Windows failure test as verification.**
