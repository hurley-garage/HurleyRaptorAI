# Q-023 — Final Focused Cleanup-Diagnostic Correction

**Status:** Proposal only; not applied  
**Base:** `Q-023_CodePatch_Corrected.md`  
**Scope:** One focused correction only  
**Review:** Scotty2 handoff for Spock2 review  
**Deferred:** Q-014 authorization enforcement and external-writer protection

All code and design in `Q-023_CodePatch_Corrected.md` remains unchanged except for the replacement-result and post-lock cleanup-diagnostic correction below. No architecture changes are introduced.

## Required replacement-result correction

Replace the prior result record with:

```csharp
private sealed record ReplacementResult(
    bool Succeeded,
    string Code,
    bool RecoveryArtifactRetained,
    bool CleanupFailure);
```

`CleanupFailure` reports that deletion of an unused temporary file failed before replacement began. It does not alter the primary replacement classification.

## Complete corrected `ReplaceExistingFileCore`

Replace the prior `ReplaceExistingFileCore` method with this complete method:

```csharp
private ReplacementResult ReplaceExistingFileCore(
    string rootDir,
    ReplaceTarget target,
    string content,
    bool validateJsonSyntax)
{
    string? temporaryPath = null;
    var replacementStarted = false;
    var failureCode = (string?)null;
    var recoveryArtifactRetained = false;
    var cleanupFailure = false;

    try
    {
        // Ordinary replace_file keeps its existing syntax-only JSON validation.
        // queue_transition enters with already validated generated JSON.
        if (validateJsonSyntax &&
            string.Equals(
                Path.GetExtension(target.FullPath),
                ".json",
                StringComparison.OrdinalIgnoreCase))
        {
            try
            {
                using var parsed = JsonDocument.Parse(content);
            }
            catch (JsonException)
            {
                failureCode = "invalid_json";
            }
        }

        if (failureCode is null)
        {
            temporaryPath = CreateReplaceTemporaryPath(target);

            // Preserve the original synchronous write and disk flush.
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

            ValidateTemporaryPath(
                rootDir,
                target,
                temporaryPath);

            // Preserve the existing recovery boundary. Once replacement
            // starts, a later failure retains the staged temporary file.
            replacementStarted = true;

            string? recoveryBackupPath;

            try
            {
                recoveryBackupPath =
                    AtomicReplaceExistingFile(
                        temporaryPath,
                        target.FullPath);
            }
            catch (ReplacePathException ex)
            {
                failureCode = ex.Code;
                recoveryArtifactRetained = true;
                recoveryBackupPath = null;
            }
            catch (DirectoryNotFoundException)
            {
                failureCode = "not_found";
                recoveryArtifactRetained = true;
                recoveryBackupPath = null;
            }
            catch (FileNotFoundException)
            {
                failureCode = "not_found";
                recoveryArtifactRetained = true;
                recoveryBackupPath = null;
            }
            catch (UnauthorizedAccessException)
            {
                failureCode = "access_denied";
                recoveryArtifactRetained = true;
                recoveryBackupPath = null;
            }
            catch (IOException)
            {
                failureCode = "replace_failed";
                recoveryArtifactRetained = true;
                recoveryBackupPath = null;
            }

            if (failureCode is null)
            {
                // File.Replace/File.Move consumed the temporary path.
                temporaryPath = null;

                // Preserve existing backup cleanup behavior. Cleanup failure
                // does not change a completed replacement into a failure.
                if (!string.IsNullOrWhiteSpace(recoveryBackupPath))
                {
                    try
                    {
                        if (File.Exists(recoveryBackupPath))
                            File.Delete(recoveryBackupPath);
                    }
                    catch
                    {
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
        failureCode = "replace_started_io_failure";
        recoveryArtifactRetained = replacementStarted;
    }
    catch (JsonException)
    {
        failureCode = "invalid_json";
    }
    catch
    {
        failureCode = "replace_failed";
        recoveryArtifactRetained = replacementStarted;
    }
    finally
    {
        // Preserve the existing cleanup boundary. Capture, rather than log,
        // cleanup failure so callers can log after releasing their lock.
        if (!replacementStarted &&
            !string.IsNullOrWhiteSpace(temporaryPath))
        {
            try
            {
                if (File.Exists(temporaryPath))
                    File.Delete(temporaryPath);
            }
            catch
            {
                cleanupFailure = true;
            }
        }
    }

    return new ReplacementResult(
        Succeeded: failureCode is null,
        Code: failureCode ?? "replaced",
        RecoveryArtifactRetained: recoveryArtifactRetained,
        CleanupFailure: cleanupFailure);
}
```

The existing `IOException` classification should remain `replace_failed` if the current implementation maps all post-write I/O failures to that code. The `replace_started_io_failure` label above is not a new required classification; it must be changed to `replace_failed` to retain existing behavior:

```csharp
catch (IOException)
{
    failureCode = "replace_failed";
    recoveryArtifactRetained = replacementStarted;
}
```

The final implementation therefore uses `replace_failed`, not `replace_started_io_failure`.

## Required post-lock diagnostic in `HandleReplaceFileCommandAsync`

After the replacement lock is released and before existing success/failure feedback, add:

```csharp
if (result.CleanupFailure)
{
    await TryLogReplaceFeedbackAsync(
        "REPLACE_FILE",
        $"Cleanup failed for '{target?.RelativePath ?? "<unresolved>"}': " +
        "temp_cleanup_failed.");
}
```

The placement must be after the existing `finally` that releases `replacementLock`.

Retain the existing success wording exactly:

```csharp
var successMessage =
    $"Replaced '{target!.RelativePath}' successfully. " +
    "Continue only with your next action under the existing authorization; " +
    "this acknowledgment grants no new authorization.";
```

Then continue using:

```csharp
await TryLogReplaceFeedbackAsync(
    "REPLACE_FILE",
    $"Replaced '{target.RelativePath}' successfully.");

await TrySendReplaceAcknowledgmentAsync(
    successMessage);
```

For failure, retain:

```csharp
await ReportReplaceFailureAsync(
    target?.RelativePath ?? "<unresolved>",
    result.Code);
```

The cleanup diagnostic is additional diagnostic logging only; it must not cause an automatic retry or replace the primary failure classification.

## Required post-lock diagnostic in `HandleQueueTransitionCommandAsync`

After its lock-release `finally` and before queue-specific feedback, add:

```csharp
if (replacementCleanupFailure)
{
    await TryLogReplaceFeedbackAsync(
        "QUEUE_TRANSITION",
        $"Cleanup failed for '{target?.RelativePath ?? "<unresolved>"}': " +
        "temp_cleanup_failed.");
}
```

The handler must retain the result fields before releasing the lock:

```csharp
var succeeded = false;
var resultCode = "replace_failed";
var recoveryArtifactRetained = false;
var replacementCleanupFailure = false;
```

After `ReplaceExistingFileCore` returns, assign:

```csharp
succeeded = replacement.Succeeded;
resultCode = replacement.Code;
recoveryArtifactRetained =
    replacement.RecoveryArtifactRetained;
replacementCleanupFailure =
    replacement.CleanupFailure;
```

Then release the lock in `finally` before either diagnostic or normal feedback:

```csharp
finally
{
    if (lockHeld)
        replacementLock!.Release();
}

if (replacementCleanupFailure)
{
    await TryLogReplaceFeedbackAsync(
        "QUEUE_TRANSITION",
        $"Cleanup failed for '{target?.RelativePath ?? "<unresolved>"}': " +
        "temp_cleanup_failed.");
}

await ReportQueueTransitionResultAsync(
    target?.RelativePath ?? "<unresolved>",
    resultCode,
    succeeded,
    recoveryArtifactRetained);
```

`ReportQueueTransitionResultAsync` remains unchanged and continues to use the existing feedback path. No new authorization wording is introduced for queue transitions; Q-014 remains the authorization boundary.

## Required caller/result invariants

- `ReplaceExistingFileCore` emits no feedback.
- Cleanup failure is returned as data.
- All callers release their per-path lock before logging it.
- Ordinary `replace_file` retains its existing JSON syntax-only validation.
- The original synchronous write, `Flush()`, and `Flush(flushToDisk: true)` remain.
- Existing exception classifications remain unchanged.
- Existing recovery behavior remains unchanged.
- No `already_applied` behavior is added.
- No external-writer or cross-process guarantee is added.
- No additional architecture, persistence mechanism, or authorization mechanism is introduced.

## Verification

Spock2 should specifically verify:

1. temp-file deletion failure produces `temp_cleanup_failed` diagnostic logging;
2. the diagnostic is emitted only after lock release;
3. ordinary replacement success still contains the no-new-authorization wording;
4. primary failure classification is unchanged;
5. a cleanup diagnostic failure does not change the replacement result;
6. no duplicate feedback is emitted;
7. no application, configuration, or queue changes are applied by this proposal.

`Q-023_CodePatch_Final.md` was prepared and saved as a proposal only. It applies the focused cleanup-diagnostic correction:

- returns cleanup-failure information from the replacement helper;
- preserves `temp_cleanup_failed`;
- logs diagnostics after lock release;
- retains existing synchronous writes, classifications, recovery behavior, feedback helpers, and no-new-authorization wording.

No application, configuration, or queue changes were applied. The separate Scotty2 handoff is next.
