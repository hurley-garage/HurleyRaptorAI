# Q-013 Complete C# Code Proposal

**Proposal only.** This artifact contains code for review and does not modify application source, authorize implementation, authorize RLH execution, restart INIT, or dispatch work.

**Target:** `AgentBackchannelCommandHandler.cs`  
**Scope:** Add the reusable `replace_file` capability only. Preserve `append_file`, queue ownership, completed artifacts, and the deferred mandatory content-hash verification.

---

## 1. Required using changes

Add these using directives:

```csharp
using System.Runtime.InteropServices;
using System.Text;
```

The existing `System.IO`, `System.Linq`, and `System.Text.Json` directives remain required.

---

## 2. Replace the existing `LOCAL_EXEC` log call

Replace:

```csharp
await LogAsync("LOCAL_EXEC", $"Executing [{cmd.Command}] on {agentName}: {cmd.ToString()}");
```

with:

```csharp
await LogAsync("LOCAL_EXEC", FormatLocalExecutionLog(cmd, agentName));
```

Add this complete helper to the class:

```csharp
private static string FormatLocalExecutionLog(BackchannelCommand cmd, string agentName)
{
    if (!string.Equals(cmd.Command, "replace_file", StringComparison.OrdinalIgnoreCase))
    {
        return $"Executing [{cmd.Command}] on {agentName}: {cmd}";
    }

    var path = "<invalid>";

    if (cmd.Payload?.ValueKind == JsonValueKind.Object &&
        cmd.Payload.Value.TryGetProperty("path", out var pathElement) &&
        pathElement.ValueKind == JsonValueKind.String)
    {
        path = pathElement.GetString() ?? "<invalid>";
    }

    return $"Executing [replace_file] on {agentName}: path='{path}', content=<redacted>";
}
```

This preserves existing logging for all other commands while preventing replacement content from being rendered through `BackchannelCommand.ToString()`.

---

## 3. Add the command dispatch branch

In the existing `switch (cmd.Command.ToLowerInvariant())`, add:

```csharp
case "replace_file":
    await HandleReplaceFileCommandAsync(rootDir, cmd);
    break;
```

The branch must not call `HandleAppendFileCommandAsync` or `ResolveAppendPath`.

---

## 4. Add the replacement handler

Add this complete method to the class:

```csharp
private async Task HandleReplaceFileCommandAsync(string rootDir, BackchannelCommand cmd)
{
    const string logTag = "REPLACE_FILE";

    if (cmd.Payload is null || cmd.Payload.Value.ValueKind != JsonValueKind.Object)
    {
        await LogAsync(logTag, "Failed for '<unresolved>': invalid_payload.");
        return;
    }

    var payload = cmd.Payload.Value;

    if (!payload.TryGetProperty("path", out var pathElement) ||
        pathElement.ValueKind != JsonValueKind.String)
    {
        await LogAsync(logTag, "Failed for '<unresolved>': invalid_payload.");
        return;
    }

    if (!payload.TryGetProperty("content", out var contentElement) ||
        contentElement.ValueKind != JsonValueKind.String)
    {
        await LogAsync(logTag, "Failed for '<unresolved>': invalid_payload.");
        return;
    }

    var requestedPath = pathElement.GetString();
    var content = contentElement.GetString();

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
            try
            {
                using var jsonDocument = JsonDocument.Parse(content);
            }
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
            bufferSize: 4096,
            options: FileOptions.SequentialScan))
        {
            using (var writer = new StreamWriter(
                stream,
                new UTF8Encoding(encoderShouldEmitUTF8Identifier: false),
                bufferSize: 4096,
                leaveOpen: true))
            {
                writer.Write(content);
                writer.Flush();
            }

            // Flush(true) requests the operating system to flush the file data
            // and metadata before the original is replaced.
            stream.Flush(flushToDisk: true);
        }

        ValidateTemporaryPath(rootDir, target, temporaryPath);

        AtomicReplaceExistingFile(temporaryPath, target.FullPath);
        temporaryPath = null;

        await LogAsync(logTag, $"Replaced '{target.RelativePath}' successfully.");
    }
    catch (ReplacePathException ex)
    {
        var relativePath = target?.RelativePath ?? "<unresolved>";
        await LogAsync(logTag, $"Failed for '{relativePath}': {ex.Code}.");
    }
    catch (DirectoryNotFoundException)
    {
        var relativePath = target?.RelativePath ?? "<unresolved>";
        await LogAsync(logTag, $"Failed for '{relativePath}': not_found.");
    }
    catch (FileNotFoundException)
    {
        var relativePath = target?.RelativePath ?? "<unresolved>";
        await LogAsync(logTag, $"Failed for '{relativePath}': not_found.");
    }
    catch (UnauthorizedAccessException)
    {
        var relativePath = target?.RelativePath ?? "<unresolved>";
        await LogAsync(logTag, $"Failed for '{relativePath}': access_denied.");
    }
    catch (IOException)
    {
        var relativePath = target?.RelativePath ?? "<unresolved>";
        await LogAsync(logTag, $"Failed for '{relativePath}': replace_failed.");
    }
    catch (Exception)
    {
        var relativePath = target?.RelativePath ?? "<unresolved>";
        await LogAsync(logTag, $"Failed for '{relativePath}': replace_failed.");
    }
    finally
    {
        if (!string.IsNullOrWhiteSpace(temporaryPath))
        {
            try
            {
                if (File.Exists(temporaryPath))
                {
                    File.Delete(temporaryPath);
                }
            }
            catch (Exception)
            {
                var relativePath = target?.RelativePath ?? "<unresolved>";
                await LogAsync(logTag, $"Cleanup failed for '{relativePath}': temp_cleanup_failed.");
            }
        }
    }
}
```

The handler:

- requires an object payload;
- requires string `path` and `content` properties;
- permits an empty content string;
- rejects invalid JSON before creating a temporary file;
- never opens the original for writing;
- logs only safe relative paths and stable result codes;
- cleans up the temporary file on all post-creation paths;
- does not perform content-hash verification.

---

## 5. Add the target-resolution helpers

Add this complete result type:

```csharp
private sealed record ReplaceTarget(
    string FullPath,
    string RelativePath,
    string ParentDirectory);
```

Add this complete exception type:

```csharp
private sealed class ReplacePathException : IOException
{
    public ReplacePathException(string code)
        : base(code)
    {
        Code = code;
    }

    public string Code { get; }
}
```

Add this complete target resolver:

```csharp
private static ReplaceTarget ResolveReplaceTarget(string rootDir, string requestedPath)
{
    if (string.IsNullOrWhiteSpace(rootDir))
    {
        throw new ReplacePathException("path_denied");
    }

    if (string.IsNullOrWhiteSpace(requestedPath))
    {
        throw new ReplacePathException("path_denied");
    }

    var normalizedRelativePath = requestedPath
        .Replace('\\', '/')
        .Trim();

    if (normalizedRelativePath.Length == 0 ||
        Path.IsPathRooted(normalizedRelativePath))
    {
        throw new ReplacePathException("path_denied");
    }

    var segments = normalizedRelativePath.Split(
        '/',
        StringSplitOptions.RemoveEmptyEntries);

    // Bare filenames are rejected. replace_file accepts application-root-relative
    // paths such as Brain/LPFastFix_Pipeline/queue.json, not ActiveDirectory-relative
    // or silently remapped filenames.
    if (segments.Length < 2)
    {
        throw new ReplacePathException("path_denied");
    }

    if (segments.Any(segment =>
        string.Equals(segment, ".", StringComparison.Ordinal) ||
        string.Equals(segment, "..", StringComparison.Ordinal)))
    {
        throw new ReplacePathException("path_denied");
    }

    var rootFullPath = Path.GetFullPath(rootDir);
    var rootInfo = new DirectoryInfo(rootFullPath);

    if (!rootInfo.Exists || IsReparsePoint(rootInfo))
    {
        throw new ReplacePathException("path_denied");
    }

    var targetFullPath = Path.GetFullPath(
        Path.Combine(rootFullPath, normalizedRelativePath));

    if (!IsWithinRoot(rootFullPath, targetFullPath))
    {
        throw new ReplacePathException("path_denied");
    }

    var targetInfo = new FileInfo(targetFullPath);

    if (!targetInfo.Exists)
    {
        throw new ReplacePathException("not_found");
    }

    if ((targetInfo.Attributes & FileAttributes.Directory) != 0)
    {
        throw new ReplacePathException("not_regular");
    }

    if (IsReparsePoint(targetInfo))
    {
        throw new ReplacePathException("path_denied");
    }

    var parentDirectory = targetInfo.DirectoryName;

    if (string.IsNullOrWhiteSpace(parentDirectory))
    {
        throw new ReplacePathException("path_denied");
    }

    ValidateDirectoryChainWithinRoot(rootFullPath, parentDirectory);

    var safeRelativePath = NormalizeRelativeForLog(
        rootFullPath,
        targetFullPath);

    return new ReplaceTarget(
        targetFullPath,
        safeRelativePath,
        parentDirectory);
}
```

Add these complete path helpers:

```csharp
private static bool IsWithinRoot(string rootFullPath, string candidateFullPath)
{
    var rootWithSeparator = EnsureTrailingDirectorySeparator(
        Path.GetFullPath(rootFullPath));

    var candidate = Path.GetFullPath(candidateFullPath);

    return candidate.StartsWith(
        rootWithSeparator,
        StringComparison.OrdinalIgnoreCase);
}
```

```csharp
private static string EnsureTrailingDirectorySeparator(string path)
{
    if (path.EndsWith(Path.DirectorySeparatorChar) ||
        path.EndsWith(Path.AltDirectorySeparatorChar))
    {
        return path;
    }

    return path + Path.DirectorySeparatorChar;
}
```

```csharp
private static string NormalizeRelativeForLog(
    string rootFullPath,
    string fullPath)
{
    var relative = Path.GetRelativePath(rootFullPath, fullPath);

    if (relative == "." ||
        relative.StartsWith(".." + Path.DirectorySeparatorChar, StringComparison.Ordinal) ||
        string.Equals(relative, "..", StringComparison.Ordinal) ||
        Path.IsPathRooted(relative))
    {
        throw new ReplacePathException("path_denied");
    }

    return relative.Replace('\\', '/');
}
```

```csharp
private static bool IsReparsePoint(FileSystemInfo fileSystemInfo)
{
    return (fileSystemInfo.Attributes & FileAttributes.ReparsePoint) != 0;
}
```

Add this complete directory-chain validator:

```csharp
private static void ValidateDirectoryChainWithinRoot(
    string rootFullPath,
    string directoryPath)
{
    var root = Path.GetFullPath(rootFullPath);
    var current = new DirectoryInfo(Path.GetFullPath(directoryPath));

    while (current is not null)
    {
        if (!IsWithinRoot(root, current.FullName))
        {
            throw new ReplacePathException("path_denied");
        }

        if (IsReparsePoint(current))
        {
            throw new ReplacePathException("path_denied");
        }

        if (string.Equals(
                current.FullName.TrimEnd(
                    Path.DirectorySeparatorChar,
                    Path.AltDirectorySeparatorChar),
                root.TrimEnd(
                    Path.DirectorySeparatorChar,
                    Path.AltDirectorySeparatorChar),
                StringComparison.OrdinalIgnoreCase))
        {
            return;
        }

        current = current.Parent;
    }

    throw new ReplacePathException("path_denied");
}
```

This rejects:

- absolute paths;
- `.` and `..` path segments;
- traversal outside the application root;
- bare filenames;
- missing targets;
- directories;
- target reparse points;
- reparse points in the target’s parent chain;
- root paths that are themselves reparse points.

`append_file` continues using its existing `ResolveAppendPath` behavior and is not affected.

---

## 6. Add temporary-path creation and validation

Add this complete temporary-path creator:

```csharp
private static string CreateReplaceTemporaryPath(ReplaceTarget target)
{
    for (var attempt = 0; attempt < 10; attempt++)
    {
        var fileName =
            $".{Path.GetFileName(target.FullPath)}." +
            $"{Guid.NewGuid():N}.replace_tmp";

        var candidate = Path.Combine(target.ParentDirectory, fileName);

        if (File.Exists(candidate) || Directory.Exists(candidate))
        {
            continue;
        }

        return candidate;
    }

    throw new ReplacePathException("write_failed");
}
```

Add this complete temporary-path validator:

```csharp
private static void ValidateTemporaryPath(
    string rootDir,
    ReplaceTarget target,
    string temporaryPath)
{
    var rootFullPath = Path.GetFullPath(rootDir);
    var temporaryFullPath = Path.GetFullPath(temporaryPath);

    if (!IsWithinRoot(rootFullPath, temporaryFullPath))
    {
        throw new ReplacePathException("path_denied");
    }

    var temporaryParent = Path.GetDirectoryName(temporaryFullPath);

    if (string.IsNullOrWhiteSpace(temporaryParent) ||
        !string.Equals(
            Path.GetFullPath(temporaryParent),
            Path.GetFullPath(target.ParentDirectory),
            StringComparison.OrdinalIgnoreCase))
    {
        throw new ReplacePathException("path_denied");
    }

    ValidateDirectoryChainWithinRoot(rootFullPath, temporaryParent);

    if (File.Exists(temporaryFullPath) ||
        Directory.Exists(temporaryFullPath))
    {
        throw new ReplacePathException("write_failed");
    }
}
```

The temporary file is created with `FileMode.CreateNew`, so an unexpected collision fails rather than overwriting another file.

---

## 7. Add the atomic replacement helper

Add this complete method:

```csharp
private static void AtomicReplaceExistingFile(
    string temporaryPath,
    string targetPath)
{
    if (!File.Exists(temporaryPath))
    {
        throw new ReplacePathException("replace_failed");
    }

    if (!File.Exists(targetPath))
    {
        throw new ReplacePathException("not_found");
    }

    if (RuntimeInformation.IsOSPlatform(OSPlatform.Windows))
    {
        // File.Replace performs an existing-file replacement without first
        // deleting the original. No delete/recreate fallback is permitted.
        File.Replace(
            temporaryPath,
            targetPath,
            destinationBackupFileName: null,
            ignoreMetadataErrors: true);

        return;
    }

    // On Unix-like systems, File.Move with overwrite maps to an overwrite
    // rename within the same directory/filesystem. The temporary file and
    // target are deliberately created in the same directory.
    File.Move(
        temporaryPath,
        targetPath,
        overwrite: true);
}
```

This method has no delete-and-recreate fallback. If the platform operation fails, the caller logs `replace_failed`, and the original target remains the responsibility of the platform atomic operation; no application code removes it first.

---

## 8. Complete proposed insertion location

The additions are limited to:

1. Two `using` directives.
2. One `LOCAL_EXEC` call replacement.
3. One `replace_file` switch branch.
4. The following private members:
   - `FormatLocalExecutionLog`
   - `HandleReplaceFileCommandAsync`
   - `ReplaceTarget`
   - `ReplacePathException`
   - `ResolveReplaceTarget`
   - `IsWithinRoot`
   - `EnsureTrailingDirectorySeparator`
   - `NormalizeRelativeForLog`
   - `IsReparsePoint`
   - `ValidateDirectoryChainWithinRoot`
   - `CreateReplaceTemporaryPath`
   - `ValidateTemporaryPath`
   - `AtomicReplaceExistingFile`

No existing `append_file`, `chat_request`, staging, promotion, job, boot, queue, or status-report code is changed.

---

## 9. Focused Brain queue acceptance

The first acceptance path is:

```text
Brain/LPFastFix_Pipeline/queue.json
```

The caller supplies the complete replacement document:

```json
{
  "path": "Brain/LPFastFix_Pipeline/queue.json",
  "content": "<complete queue.json document>"
}
```

The caller must prepare that document so that only the approved existing queue item’s `status` and `next_action` values differ. The generic handler does not parse queue semantics and does not become a queue-specific command.

Acceptance must verify:

- valid replacement succeeds;
- only the intended `status` and `next_action` values differ;
- unrelated queue content remains as supplied;
- invalid JSON leaves the original byte-for-byte unchanged;
- absolute paths are rejected;
- bare filenames are rejected;
- ActiveDirectory-relative paths are not remapped;
- traversal is rejected;
- target and parent reparse points are rejected;
- missing and directory targets are rejected;
- temporary write or flush failure leaves the original unchanged;
- atomic replacement failure leaves the original unchanged;
- temporary files are removed after success and failure;
- `LOCAL_EXEC` never contains replacement content;
- `REPLACE_FILE` logs only safe relative paths and stable outcomes;
- `append_file` behavior is unchanged;
- no queue ownership or status-report behavior changes.

Mandatory content-hash verification remains deferred.

---

## 10. Explicit implementation boundary

This is a complete code proposal only. It does not authorize:

- application source modification;
- C# or XAML edits;
- RLH execution;
- content-hash verification;
- concurrency/version handling;
- generalized JSON patching;
- queue-specific commands;
- status-report changes;
- completed-artifact changes;
- further dispatch.
