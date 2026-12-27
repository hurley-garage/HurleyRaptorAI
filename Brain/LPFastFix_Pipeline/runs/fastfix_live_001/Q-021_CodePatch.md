# Q-021 Minimal `replace_file` Feedback Patch Proposal

## Status

- **Application source mutation:** Not performed
- **Target source:** `Dashboard/Engines/AgentBackchannelCommandHandler.cs`
- **Artifact scope:** `replace_file` feedback only
- **Reference behavior:** Existing `append_file` acknowledgment
- **Deferred:** Generalized receipts, routing, queue, authorization, and application-source changes

## Final-review requirements incorporated

- The existing backup-cleanup block remains unchanged.
- Every existing replacement failure classification is preserved.
- Primary classified failure feedback is emitted only after the `finally` cleanup handling completes.
- Logging failures and agent-acknowledgment failures are independently contained.
- No replacement content or exception details are logged.
- Q-013 staged-file retention is preserved: after `replacementStarted` becomes true, a failed replacement does not delete the staged temporary file.
- Failure feedback does not invite automatic retry.
- Success feedback is informational and does not grant new authorization.

## Exact proposed code

Add these helpers immediately before `HandleReplaceFileCommandAsync`:

```csharp
private async Task TryLogReplaceFeedbackAsync(string tag, string message)
{
    try
    {
        await LogAsync(tag, message);
    }
    catch (Exception)
    {
        // Do not expose exception details or replacement content. The primary
        // replace result must not be changed by a logging failure.
        try
        {
            _agentEngine.AppendBackchannelLog(
                "REPLACE_FEEDBACK_LOG_FAILED",
                "replace_file feedback logging failed.");
        }
        catch (Exception)
        {
            // Diagnostic logging is best effort and must not escape.
        }
    }
}

private async Task TrySendReplaceAcknowledgmentAsync(string message)
{
    try
    {
        await _sendMessage(message, false);
    }
    catch (Exception)
    {
        // Acknowledgment failure is separate from persistence failure. Do not
        // expose exception details or change the already-determined result.
        try
        {
            _agentEngine.AppendBackchannelLog(
                "REPLACE_ACK_FAILED",
                "replace_file agent acknowledgment failed.");
        }
        catch (Exception)
        {
            // Diagnostic logging is best effort and must not escape.
        }
    }
}

private async Task ReportReplaceFailureAsync(string relativePath, string failureCode)
{
    var failureMessage =
        $"replace_file failed for '{relativePath}': {failureCode}. " +
        "No automatic retry was performed.";

    await TryLogReplaceFeedbackAsync(
        "REPLACE_FILE",
        $"Failed for '{relativePath}': {failureCode}.");

    await TrySendReplaceAcknowledgmentAsync(failureMessage);
}
```

Replace only `HandleReplaceFileCommandAsync` with:

```csharp
private async Task HandleReplaceFileCommandAsync(string rootDir, BackchannelCommand cmd)
{
    const string logTag = "REPLACE_FILE";

    ReplaceTarget? target = null;
    string? temporaryPath = null;
    var replacementStarted = false;
    string? failureCode = null;

    try
    {
        if (cmd.Payload is null ||
            cmd.Payload.Value.ValueKind != JsonValueKind.Object ||
            !cmd.Payload.Value.TryGetProperty("path", out var pathEl) ||
            pathEl.ValueKind != JsonValueKind.String ||
            !cmd.Payload.Value.TryGetProperty("content", out var contentEl) ||
            contentEl.ValueKind != JsonValueKind.String)
        {
            failureCode = "invalid_payload";
        }
        else
        {
            var requestedPath = pathEl.GetString();
            var content = contentEl.GetString();

            if (string.IsNullOrWhiteSpace(requestedPath) || content is null)
            {
                failureCode = "invalid_payload";
            }
            else
            {
                target = ResolveReplaceTarget(rootDir, requestedPath);

                if (string.Equals(
                        Path.GetExtension(target.FullPath),
                        ".json",
                        StringComparison.OrdinalIgnoreCase))
                {
                    try
                    {
                        using var _ = JsonDocument.Parse(content);
                    }
                    catch (JsonException)
                    {
                        failureCode = "invalid_json";
                    }
                }

                if (failureCode is null)
                {
                    temporaryPath = CreateReplaceTemporaryPath(target);

                    using (var stream = new FileStream(
                        temporaryPath,
                        FileMode.CreateNew,
                        FileAccess.Write,
                        FileShare.None,
                        4096,
                        FileOptions.SequentialScan))
                    {
                        using var writer = new StreamWriter(
                            stream,
                            new UTF8Encoding(false),
                            4096,
                            leaveOpen: true);

                        writer.Write(content);
                        writer.Flush();
                        stream.Flush(flushToDisk: true);
                    }

                    ValidateTemporaryPath(rootDir, target, temporaryPath);

                    // Preserve Q-013 recovery behavior. Once replacement has
                    // started, a later replacement failure retains the staged
                    // temporary file for recovery inspection.
                    replacementStarted = true;

                    var recoveryBackupPath =
                        AtomicReplaceExistingFile(temporaryPath, target.FullPath);

                    // The atomic operation consumed the temporary path.
                    temporaryPath = null;

                    // Preserve the existing backup-cleanup behavior unchanged.
                    if (!string.IsNullOrWhiteSpace(recoveryBackupPath))
                    {
                        try
                        {
                            if (File.Exists(recoveryBackupPath))
                                File.Delete(recoveryBackupPath);
                        }
                        catch (Exception)
                        {
                        }
                    }
                }
            }
        }
    }
    catch (ReplacePathException ex)
    {
        failureCode = ex.Code;
    }
    catch (DirectoryNotFoundException)
    {
        failureCode = "not_found";
    }
    catch (FileNotFoundException)
    {
        failureCode = "not_found";
    }
    catch (UnauthorizedAccessException)
    {
        failureCode = "access_denied";
    }
    catch (IOException)
    {
        failureCode = "replace_failed";
    }
    catch (Exception)
    {
        failureCode = "replace_failed";
    }
    finally
    {
        // Preserve the existing Q-013 cleanup boundary exactly:
        // - before replacement starts, remove an unused temporary file;
        // - after replacement starts, retain the staged file on failure.
        if (!replacementStarted && !string.IsNullOrWhiteSpace(temporaryPath))
        {
            try
            {
                if (File.Exists(temporaryPath))
                    File.Delete(temporaryPath);
            }
            catch (Exception)
            {
                await TryLogReplaceFeedbackAsync(
                    logTag,
                    $"Cleanup failed for '{target?.RelativePath ?? "<unresolved>"}': " +
                    "temp_cleanup_failed.");
            }
        }
    }

    // Failure feedback is intentionally after finally cleanup handling.
    // It contains only the established classification, never exception details.
    if (failureCode is not null)
    {
        await ReportReplaceFailureAsync(
            target?.RelativePath ?? "<unresolved>",
            failureCode);
        return;
    }

    var successMessage =
        $"Replaced '{target!.RelativePath}' successfully. " +
        "Continue only with your next action under the existing authorization; " +
        "this acknowledgment grants no new authorization.";

    await TryLogReplaceFeedbackAsync(
        logTag,
        $"Replaced '{target.RelativePath}' successfully.");

    await TrySendReplaceAcknowledgmentAsync(successMessage);
}
```

## Required unchanged code

The following safety and replacement code remains unchanged:

- `ResolveReplaceTarget`
- `CreateReplaceTemporaryPath`
- `ValidateTemporaryPath`
- `AtomicReplaceExistingFile`
- `CreateReplaceBackupPath`
- `ValidateDirectoryChainWithinRoot`
- `IsWithinRoot`
- Reparse-point checks
- Root-boundary checks
- The existing recovery-backup cleanup block inside `HandleReplaceFileCommandAsync`

## Behavior and failure semantics

### Success

After atomic replacement succeeds and the existing backup-cleanup attempt completes:

1. A success log is attempted.
2. A non-empty success acknowledgment is attempted.
3. Logging and acknowledgment failures are contained independently.
4. The file remains replaced if either feedback channel fails.
5. The acknowledgment permits only already-authorized continuation.
6. No follow-up command is parsed or executed.

The success acknowledgment contains the relative path but no replacement content, exception details, new authorization, retry instruction, routing instruction, queue instruction, or completion approval.

### Failure

The existing classifications are preserved exactly:

- `invalid_payload`
- `path_denied`
- `not_found`
- `not_regular`
- `invalid_json`
- `write_failed`
- `replace_failed`
- `access_denied`

The exception mapping remains:

- `ReplacePathException` → its existing `Code`
- `DirectoryNotFoundException` → `not_found`
- `FileNotFoundException` → `not_found`
- `UnauthorizedAccessException` → `access_denied`
- `IOException` → `replace_failed`
- Other exceptions → `replace_failed`

The primary classified failure is reported only after the `finally` cleanup handling. Failure feedback states that no automatic retry was performed. It does not invite continuation or retry.

Logging and acknowledgment failures are not persistence classifications. They are contained and recorded only with fixed, non-sensitive diagnostic messages:

- `REPLACE_FEEDBACK_LOG_FAILED`
- `REPLACE_ACK_FAILED`

No exception type, exception message, replacement content, or sensitive details are emitted by the proposed feedback code.

### Q-013 recovery behavior

The `replacementStarted` boundary is retained:

- Before replacement starts, an unused temporary file is cleaned up.
- After replacement starts, a failed replacement retains the staged temporary file.
- Existing backup cleanup remains unchanged.
- No rollback, new cleanup, retry, or recovery behavior is introduced.

## Authorization semantics

Feedback is informational only. It does not grant or expand authorization, approve acceptance or completion, alter queue state, change routing, execute a command, or authorize a retry.

The success message permits continuation only within the authorization already governing the command. Failure feedback explicitly states that no automatic retry was performed.

## Focused tests

1. **Successful replacement**
   - Target content is replaced using the existing atomic path.
   - Existing backup-cleanup behavior is unchanged.
   - Success logging and one success acknowledgment are attempted after persistence and cleanup handling.

2. **Invalid payload**
   - No file mutation occurs.
   - `invalid_payload` is reported after cleanup handling.
   - No success acknowledgment or retry invitation is sent.

3. **Invalid JSON**
   - Existing target remains unchanged.
   - `invalid_json` is reported after cleanup handling.

4. **Path, target, access, write, and replacement failures**
   - Existing safety behavior and classifications remain unchanged.
   - No success acknowledgment is sent.
   - Failure feedback contains only the relative path and established classification.

5. **Replacement failure after `replacementStarted`**
   - Q-013 staged temporary-file retention is preserved.
   - Failure feedback is emitted only after the `finally` cleanup handling.
   - No automatic retry occurs.

6. **Logging failure after successful replacement**
   - File remains replaced.
   - `REPLACE_FEEDBACK_LOG_FAILED` is recorded without exception details.
   - Persistence is not downgraded.

7. **Agent acknowledgment failure after successful replacement**
   - File remains replaced.
   - `REPLACE_ACK_FAILED` is recorded without exception details.
   - Persistence is not downgraded.

8. **Failure acknowledgment failure**
   - Original persistence classification remains authoritative.
   - Acknowledgment failure is separate.
   - No success state or automatic retry is emitted.

9. **Cleanup logging failure**
   - Cleanup handling remains best effort.
   - The primary classified failure is still emitted after `finally` completes.
   - No exception details are logged.

10. **Sensitive-data boundary**
    - Replacement content never appears in feedback or diagnostics.
    - Exception messages and exception details never appear in feedback or diagnostics.
    - Only established failure codes, safe relative paths, and fixed diagnostic tags are emitted.

11. **Authorization containment**
    - Success feedback does not authorize out-of-scope continuation.
    - Failure feedback does not invite retry.
    - No queue, routing, acceptance, completion, or authorization state changes occur.

12. **Scope containment**
    - `append_file`, `chat_request`, routing, and other handlers are unchanged.
    - No generalized receipt framework is introduced.
    - No application source is modified by this proposal artifact.

## Final independent review request

Spock2 must independently review this exact revised artifact and verify:

- Existing backup cleanup is unchanged.
- Every existing failure classification is preserved.
- Classified failure feedback occurs only after cleanup handling.
- Logging and agent acknowledgment failures cannot mask the replacement outcome.
- No replacement content or sensitive exception details are logged.
- Q-013 staged-file retention remains intact.
- Success feedback does not expand authorization.
- Failure feedback does not invite automatic retries.
- The proposal remains limited to `replace_file` feedback.
