# Q-013_RecoveryPatch.md

## Target

`AgentBackchannelCommandHandler.cs`

## Scope

This patch changes only the `replace_file` replacement/recovery flow:

1. Windows replacement uses a unique backup path instead of passing `null` to `File.Replace`.
2. The backup is retained when replacement throws, including Windows error 1176 scenarios.
3. A backup created by a successful replacement is cleaned up without turning cleanup failure into replacement failure.
4. Exceptions from the success log/UI notification are isolated so a completed replacement is not reported as failed.

Existing JSON validation, Brain-only path restriction, temporary-file validation, replacement behavior, and temporary-file cleanup semantics remain unchanged.

---

## 1. Replace `HandleReplaceFileCommandAsync` with

```csharp
private async Task HandleReplaceFileCommandAsync(string rootDir, BackchannelCommand cmd)
{
    const string logTag = "REPLACE_FILE";
    if (cmd.Payload is null || cmd.Payload.Value.ValueKind != JsonValueKind.Object ||
        !cmd.Payload.Value.TryGetProperty("path", out var pathEl) || pathEl.ValueKind != JsonValueKind.String ||
        !cmd.Payload.Value.TryGetProperty("content", out var contentEl) || contentEl.ValueKind != JsonValueKind.String)
    {
        await LogAsync(logTag, "Failed for '<unresolved>': invalid_payload.");
        return;
    }

    var requestedPath = pathEl.GetString();
    var content = contentEl.GetString();
    if (string.IsNullOrWhiteSpace(requestedPath) || content is null)
    {
        await LogAsync(logTag, "Failed for '<unresolved>': invalid_payload.");
        return;
    }

    ReplaceTarget? target = null;
    string? temporaryPath = null;
    try
    {
        target = ResolveReplaceTarget(rootDir, requestedPath);
        if (string.Equals(Path.GetExtension(target.FullPath), ".json", StringComparison.OrdinalIgnoreCase))
        {
            try { using var _ = JsonDocument.Parse(content); }
            catch (JsonException)
            {
                await LogAsync(logTag, $"Failed for '{target.RelativePath}': invalid_json.");
                return;
            }
        }

        temporaryPath = CreateReplaceTemporaryPath(target);
        using (var stream = new FileStream(
            temporaryPath,
            FileMode.CreateNew,
            FileAccess.Write,
            FileShare.None,
            4096,
            FileOptions.SequentialScan))
        {
            using var writer = new StreamWriter(stream, new UTF8Encoding(false), 4096, leaveOpen: true);
            writer.Write(content);
            writer.Flush();
            stream.Flush(flushToDisk: true);
        }

        ValidateTemporaryPath(rootDir, target, temporaryPath);

        // On Windows, this creates a recovery copy of the original destination.
        // If File.Replace fails, this method does not return and the backup is
        // intentionally not cleaned up.
        var recoveryBackupPath = AtomicReplaceExistingFile(temporaryPath, target.FullPath);
        temporaryPath = null;

        // The replacement has completed successfully. Backup cleanup is best-effort;
        // failure here must not convert a successful replacement into a failed one.
        if (!string.IsNullOrWhiteSpace(recoveryBackupPath))
        {
            try
            {
                if (File.Exists(recoveryBackupPath))
                    File.Delete(recoveryBackupPath);
            }
            catch (Exception)
            {
                // Retain the recovery file if it cannot be removed.
            }
        }

        // Notification/logging occurs after replacement success. An exception here
        // must not be handled as a replacement failure.
        try
        {
            await LogAsync(logTag, $"Replaced '{target.RelativePath}' successfully.");
        }
        catch (Exception)
        {
            // The file replacement already succeeded. Do not report it as failed.
        }

        return;
    }
    catch (ReplacePathException ex)
    {
        await LogAsync(logTag, $"Failed for '{target?.RelativePath ?? "<unresolved>"}': {ex.Code}.");
    }
    catch (DirectoryNotFoundException)
    {
        await LogAsync(logTag, $"Failed for '{target?.RelativePath ?? "<unresolved>"}': not_found.");
    }
    catch (FileNotFoundException)
    {
        await LogAsync(logTag, $"Failed for '{target?.RelativePath ?? "<unresolved>"}': not_found.");
    }
    catch (UnauthorizedAccessException)
    {
        await LogAsync(logTag, $"Failed for '{target?.RelativePath ?? "<unresolved>"}': access_denied.");
    }
    catch (IOException)
    {
        await LogAsync(logTag, $"Failed for '{target?.RelativePath ?? "<unresolved>"}': replace_failed.");
    }
    catch (Exception)
    {
        await LogAsync(logTag, $"Failed for '{target?.RelativePath ?? "<unresolved>"}': replace_failed.");
    }
    finally
    {
        if (!string.IsNullOrWhiteSpace(temporaryPath))
        {
            try
            {
                if (File.Exists(temporaryPath))
                    File.Delete(temporaryPath);
            }
            catch (Exception)
            {
                await LogAsync(
                    logTag,
                    $"Cleanup failed for '{target?.RelativePath ?? "<unresolved>"}': temp_cleanup_failed.");
            }
        }
    }
}
```

---

## 2. Add this helper immediately after `CreateReplaceTemporaryPath`

```csharp
private static string CreateReplaceBackupPath(string targetPath)
{
    var parentDirectory = Path.GetDirectoryName(targetPath);
    if (string.IsNullOrWhiteSpace(parentDirectory))
        throw new ReplacePathException("replace_failed");

    for (var i = 0; i < 10; i++)
    {
        var candidate = Path.Combine(
            parentDirectory,
            $".{Path.GetFileName(targetPath)}.{Guid.NewGuid():N}.replace_backup");

        if (!File.Exists(candidate) && !Directory.Exists(candidate))
            return candidate;
    }

    throw new ReplacePathException("replace_failed");
}
```

---

## 3. Replace `AtomicReplaceExistingFile` with

```csharp
private static string? AtomicReplaceExistingFile(string temporaryPath, string targetPath)
{
    if (!File.Exists(temporaryPath))
        throw new ReplacePathException("replace_failed");

    if (!File.Exists(targetPath))
        throw new ReplacePathException("not_found");

    if (RuntimeInformation.IsOSPlatform(OSPlatform.Windows))
    {
        var recoveryBackupPath = CreateReplaceBackupPath(targetPath);

        // Do not delete recoveryBackupPath if File.Replace throws. Windows may
        // have created the backup before reporting an error such as 1176, and
        // the backup may then be the only remaining copy of the original file.
        File.Replace(
            temporaryPath,
            targetPath,
            destinationBackupFileName: recoveryBackupPath,
            ignoreMetadataErrors: true);

        return recoveryBackupPath;
    }

    File.Move(temporaryPath, targetPath, overwrite: true);
    return null;
}
```

---

## Expected behavior

- Invalid JSON and invalid payload handling are unchanged.
- Brain-only path validation is unchanged.
- Temporary-file creation and validation are unchanged.
- Windows replacement now supplies a unique backup path.
- If Windows replacement fails after creating the backup, the backup remains available for recovery.
- If replacement succeeds, the backup is removed best-effort.
- If backup cleanup fails, the backup remains and the replacement is still successful.
- If success logging or UI notification throws after replacement, no `Failed ... replace_failed` result is emitted.
- Temporary-file cleanup remains unchanged for replacement failures.
