# Q-013 Corrected Complete C# Code Proposal

**Status:** Proposal only. No application source was modified. This artifact does not authorize implementation, RLH execution, INIT restart, or further dispatch.

**Target:** `AgentBackchannelCommandHandler.cs`

**Scope preserved:** Add only the reusable `replace_file` capability. Do not change `append_file`, completed artifacts, queue ownership, status-report behavior, or the deferred mandatory content-hash verification.

---

## 1. Required using directives

Add:

```csharp
using System.Runtime.InteropServices;
using System.Text;
```

The existing `System.IO`, `System.Linq`, `System.Text.Json`, and `System.Text.RegularExpressions` directives remain required.

---

## 2. Safe `LOCAL_EXEC` logging adjustment

Replace:

```csharp
await LogAsync("LOCAL_EXEC", $"Executing [{cmd.Command}] on {agentName}: {cmd.ToString()}");
```

with:

```csharp
await LogAsync("LOCAL_EXEC", FormatLocalExecutionLog(cmd, agentName));
```

Add these complete helpers:

```csharp
private static string FormatLocalExecutionLog(
    BackchannelCommand cmd,
    string agentName)
{
    if (!string.Equals(
            cmd.Command,
            "replace_file",
            StringComparison.OrdinalIgnoreCase))
    {
        return $"Executing [{cmd.Command}] on {agentName}: {cmd}";
    }

    var safePath = "<invalid>";

    if (cmd.Payload?.ValueKind == JsonValueKind.Object &&
        cmd.Payload.Value.TryGetProperty("path", out var pathElement) &&
        pathElement.ValueKind == JsonValueKind.String)
    {
        safePath = TryNormalizeSafeLogPath(pathElement.GetString())
            ?? "<invalid>";
    }

    return
        $"Executing [replace_file] on {agentName}: " +
        $"path='{safePath}', content=<redacted>";
}
```

```csharp
private static string? TryNormalizeSafeLogPath(string? requestedPath)
{
    if (string.IsNullOrWhiteSpace(requestedPath))
    {
        return null;
    }

    var normalized = requestedPath
        .Replace('\\', '/')
        .Trim();

    if (normalized.Length == 0 ||
        normalized.StartsWith("/", StringComparison.Ordinal) ||
        normalized.StartsWith("//", StringComparison.Ordinal) ||
        Path.IsPathRooted(normalized) ||
        Path.IsPathFullyQualified(normalized) ||
        Regex.IsMatch(
            normalized,
            @"^[A-Za-z]:",
            RegexOptions.CultureInvariant))
    {
        return null;
    }

    var segments = normalized.Split(
        '/',
        StringSplitOptions.RemoveEmptyEntries);

    if (segments.Length == 0 ||
        segments.Any(segment =>
            string.Equals(segment, ".", StringComparison.Ordinal) ||
            string.Equals(segment, "..", StringComparison.Ordinal)))
    {
        return null;
    }

    return string.Join("/", segments);
}
```

This ensures that `replace_file` logging:

- never calls `cmd.ToString()`;
- never logs replacement content;
- never logs an arbitrary absolute path;
- never logs a traversal path;
- never logs a drive-relative or volume-qualified path;
- logs only a normalized, root-relative-looking path or `<invalid>`.

Other command logging remains unchanged.

---

## 3. Command dispatch addition

Add this branch to the existing command switch:

```csharp
case "replace_file":
    await HandleReplaceFileCommandAsync(rootDir, cmd);
    break;
```

This branch must not call `HandleAppendFileCommandAsync` or `ResolveAppendPath`.

---

## 4. Complete replacement handler

Add:

```csharp
private async Task HandleReplaceFileCommandAsync(
    string rootDir,
    BackchannelCommand cmd)
{
    const string logTag = "REPLACE_FILE";

    if (cmd.Payload is null ||
        cmd.Payload.Value.ValueKind != JsonValueKind.Object)
    {
        await LogAsync(
            logTag,
            "Failed for '<unresolved>': invalid_payload.");
        return;
    }

    var payload = cmd.Payload.Value;

    if (!payload.TryGetProperty("path", out var pathElement) ||
        pathElement.ValueKind != JsonValueKind.String)
    {
        await LogAsync(
            logTag,
            "Failed for '<unresolved>': invalid_payload.");
        return;
    }

    if (!payload.TryGetProperty("content", out var contentElement) ||
        contentElement.ValueKind != JsonValueKind.String)
    {
        await LogAsync(
            logTag,
            "Failed for '<unresolved>': invalid_payload.");
        return;
    }

    var requestedPath = pathElement.GetString();
    var content = contentElement.GetString();

    if (string.IsNullOrWhiteSpace(requestedPath) ||
        content is null)
    {
        await LogAsync(
            logTag,
            "Failed for '<unresolved>': invalid_payload.");
        return;
    }

    ReplaceTarget? target = null;
    string? temporaryPath = null;

    try
    {
        target = ResolveReplaceTarget(rootDir, requestedPath);

        // JSON is validated before temporary-file creation and before any
        // operation that could touch the existing target.
        if (string.Equals(
                Path.GetExtension(target.FullPath),
                ".json",
                StringComparison.OrdinalIgnoreCase))
        {
            try
            {
                using var jsonDocument = JsonDocument.Parse(content);
            }
            catch (JsonException)
            {
                await LogAsync(
                    logTag,
                    $"Failed for '{target.RelativePath}': invalid_json.");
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
                new UTF8Encoding(
                    encoderShouldEmitUTF8Identifier: false),
                bufferSize: 4096,
                leaveOpen: true))
            {
                writer.Write(content);
                writer.Flush();
            }

            // Flush(true) requests data and metadata persistence before
            // replacement where the target framework/platform supports it.
            stream.Flush(flushToDisk: true);
        }

        ValidateTemporaryPath(
            rootDir,
            target,
            temporaryPath);

        AtomicReplaceExistingFile(
            temporaryPath,
            target.FullPath);

        // The atomic operation consumed the temporary path.
        temporaryPath = null;

        await LogAsync(
            logTag,
            $"Replaced '{target.RelativePath}' successfully.");
    }
    catch (ReplacePathException ex)
    {
        var relativePath = target?.RelativePath ?? "<unresolved>";

        await LogAsync(
            logTag,
            $"Failed for '{relativePath}': {ex.Code}.");
    }
    catch (DirectoryNotFoundException)
    {
        var relativePath = target?.RelativePath ?? "<unresolved>";

        await LogAsync(
            logTag,
            $"Failed for '{relativePath}': not_found.");
    }
    catch (FileNotFoundException)
    {
        var relativePath = target?.RelativePath ?? "<unresolved>";

        await LogAsync(
            logTag,
            $"Failed for '{relativePath}': not_found.");
    }
    catch (UnauthorizedAccessException)
    {
        var relativePath = target?.RelativePath ?? "<unresolved>";

        await LogAsync(
            logTag,
            $"Failed for '{relativePath}': access_denied.");
    }
    catch (IOException)
    {
        var relativePath = target?.RelativePath ?? "<unresolved>";

        await LogAsync(
            logTag,
            $"Failed for '{relativePath}': replace_failed.");
    }
    catch (Exception)
    {
        var relativePath = target?.RelativePath ?? "<unresolved>";

        await LogAsync(
            logTag,
            $"Failed for '{relativePath}': replace_failed.");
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

                await LogAsync(
                    logTag,
                    $"Cleanup failed for '{relativePath}': " +
                    "temp_cleanup_failed.");
            }
        }
    }
}
```

---

## 5. Target and path types

Add:

```csharp
private sealed record ReplaceTarget(
    string FullPath,
    string RelativePath,
    string ParentDirectory);
```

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

---

## 6. Root-relative and volume-safe target resolution

Add:

```csharp
private static ReplaceTarget ResolveReplaceTarget(
    string rootDir,
    string requestedPath)
{
    if (string.IsNullOrWhiteSpace(rootDir) ||
        string.IsNullOrWhiteSpace(requestedPath))
    {
        throw new ReplacePathException("path_denied");
    }

    var normalizedRelativePath = requestedPath
        .Replace('\\', '/')
        .Trim();

    if (normalizedRelativePath.Length == 0 ||
        normalizedRelativePath.StartsWith("/", StringComparison.Ordinal) ||
        normalizedRelativePath.StartsWith("//", StringComparison.Ordinal) ||
        Path.IsPathRooted(normalizedRelativePath) ||
        Path.IsPathFullyQualified(normalizedRelativePath) ||
        Regex.IsMatch(
            normalizedRelativePath,
            @"^[A-Za-z]:",
            RegexOptions.CultureInvariant))
    {
        throw new ReplacePathException("path_denied");
    }

    var segments = normalizedRelativePath.Split(
        '/',
        StringSplitOptions.RemoveEmptyEntries);

    // Bare filenames are rejected. This prevents ActiveDirectory-style
    // remapping and requires an application-root-relative path such as
    // Brain/LPFastFix_Pipeline/queue.json.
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

    if (!rootInfo.Exists ||
        IsReparsePoint(rootInfo))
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

    ValidateDirectoryChainWithinRoot(
        rootFullPath,
        parentDirectory);

    var safeRelativePath = NormalizeRelativeForLog(
        rootFullPath,
        targetFullPath);

    return new ReplaceTarget(
        targetFullPath,
        safeRelativePath,
        parentDirectory);
}
```

Add:

```csharp
private static bool IsWithinRoot(
    string rootFullPath,
    string candidateFullPath)
{
    var normalizedRoot = Path.GetFullPath(rootFullPath)
        .TrimEnd(
            Path.DirectorySeparatorChar,
            Path.AltDirectorySeparatorChar);

    var normalizedCandidate = Path.GetFullPath(candidateFullPath)
        .TrimEnd(
            Path.DirectorySeparatorChar,
            Path.AltDirectorySeparatorChar);

    // The root itself is valid. This is required when the directory-chain
    // validation walks upward and reaches the application root.
    if (string.Equals(
            normalizedRoot,
            normalizedCandidate,
            StringComparison.OrdinalIgnoreCase))
    {
        return true;
    }

    var rootWithSeparator =
        normalizedRoot + Path.DirectorySeparatorChar;

    return normalizedCandidate.StartsWith(
        rootWithSeparator,
        StringComparison.OrdinalIgnoreCase);
}
```

Add:

```csharp
private static string NormalizeRelativeForLog(
    string rootFullPath,
    string fullPath)
{
    var relative = Path.GetRelativePath(
        rootFullPath,
        fullPath);

    if (relative == "." ||
        relative.StartsWith(
            ".." + Path.DirectorySeparatorChar,
            StringComparison.Ordinal) ||
        string.Equals(
            relative,
            "..",
            StringComparison.Ordinal) ||
        Path.IsPathRooted(relative) ||
        Path.IsPathFullyQualified(relative))
    {
        throw new ReplacePathException("path_denied");
    }

    return relative.Replace('\\', '/');
}
```

Add:

```csharp
private static bool IsReparsePoint(
    FileSystemInfo fileSystemInfo)
{
    return (fileSystemInfo.Attributes &
            FileAttributes.ReparsePoint) != 0;
}
```

Add:

```csharp
private static void ValidateDirectoryChainWithinRoot(
    string rootFullPath,
    string directoryPath)
{
    var normalizedRoot = Path.GetFullPath(rootFullPath);
    var current = new DirectoryInfo(
        Path.GetFullPath(directoryPath));

    while (current is not null)
    {
        if (!IsWithinRoot(
                normalizedRoot,
                current.FullName))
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
                normalizedRoot.TrimEnd(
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

The `IsWithinRoot` equality case is required. Without it, the directory-chain walk rejects the normal root directory when it reaches it.

---

## 7. Temporary-file creation and post-creation validation

Add:

```csharp
private static string CreateReplaceTemporaryPath(
    ReplaceTarget target)
{
    for (var attempt = 0; attempt < 10; attempt++)
    {
        var fileName =
            $".{Path.GetFileName(target.FullPath)}." +
            $"{Guid.NewGuid():N}.replace_tmp";

        var candidate = Path.Combine(
            target.ParentDirectory,
            fileName);

        if (File.Exists(candidate) ||
            Directory.Exists(candidate))
        {
            continue;
        }

        return candidate;
    }

    throw new ReplacePathException("write_failed");
}
```

Add the corrected validator:

```csharp
private static void ValidateTemporaryPath(
    string rootDir,
    ReplaceTarget target,
    string temporaryPath)
{
    var rootFullPath = Path.GetFullPath(rootDir);
    var temporaryFullPath = Path.GetFullPath(temporaryPath);

    if (!IsWithinRoot(
            rootFullPath,
            temporaryFullPath))
    {
        throw new ReplacePathException("path_denied");
    }

    var temporaryParent =
        Path.GetDirectoryName(temporaryFullPath);

    if (string.IsNullOrWhiteSpace(temporaryParent) ||
        !string.Equals(
            Path.GetFullPath(temporaryParent),
            Path.GetFullPath(target.ParentDirectory),
            StringComparison.OrdinalIgnoreCase))
    {
        throw new ReplacePathException("path_denied");
    }

    ValidateDirectoryChainWithinRoot(
        rootFullPath,
        temporaryParent);

    // The temporary file is expected to exist at this point because it was
    // created and written immediately before this validation.
    if (!File.Exists(temporaryFullPath))
    {
        throw new ReplacePathException("write_failed");
    }

    var temporaryInfo = new FileInfo(temporaryFullPath);

    if ((temporaryInfo.Attributes & FileAttributes.Directory) != 0)
    {
        throw new ReplacePathException("write_failed");
    }

    if (IsReparsePoint(temporaryInfo))
    {
        throw new ReplacePathException("path_denied");
    }
}
```

This intentionally requires the expected temporary file to exist. It does not reject normal operation merely because the temporary file has already been created.

---

## 8. Atomic replacement

Add:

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

    if (RuntimeInformation.IsOSPlatform(
            OSPlatform.Windows))
    {
        // Replaces an existing file without deleting it first.
        // No delete/recreate fallback is permitted.
        File.Replace(
            temporaryPath,
            targetPath,
            destinationBackupFileName: null,
            ignoreMetadataErrors: true);

        return;
    }

    // The temporary file is in the target's same directory, so this is an
    // overwrite rename within the same filesystem on Unix-like platforms.
    // There is intentionally no delete/recreate fallback.
    File.Move(
        temporaryPath,
        targetPath,
        overwrite: true);
}
```

If the atomic operation fails, the handler logs `replace_failed` and does not delete or recreate the original target.

---

## 9. Successful Brain queue execution trace

For the first acceptance target:

```text
Brain/LPFastFix_Pipeline/queue.json
```

the successful path is:

1. `ExecuteCommandAsync` receives a command whose command name is `replace_file`.
2. The new switch branch calls `HandleReplaceFileCommandAsync(rootDir, cmd)`.
3. `rootDir` is the existing value obtained from `AgentEngine.GetRootDirectory()`.
4. The handler requires an object payload.
5. The handler requires string `path` and `content` properties.
6. The path is normalized from backslashes to forward slashes.
7. `Brain/LPFastFix_Pipeline/queue.json` is accepted as non-rooted, non-volume-qualified, non-traversal, and non-bare.
8. `ResolveReplaceTarget` resolves the target beneath the application root.
9. `IsWithinRoot` accepts the descendant target because it is either the normalized root itself or begins with the root plus a directory separator.
10. The root directory and every parent directory are checked for existence, confinement, and reparse points.
11. The target is required to exist, be a regular file, and not be a reparse point.
12. Because the target extension is `.json`, `JsonDocument.Parse(content)` runs before temporary-file creation and before touching the existing target.
13. A uniquely named temporary path is created in the target’s exact parent directory.
14. The complete content is written to the temporary file using UTF-8 without a BOM.
15. The stream is flushed with `Flush(true)` to request data and metadata persistence where supported.
16. `ValidateTemporaryPath` confirms that the expected temporary file exists, remains in the validated parent, is regular, and is not a reparse point.
17. `AtomicReplaceExistingFile` replaces the existing queue file using the platform-appropriate same-filesystem atomic operation.
18. No delete/recreate fallback is used.
19. The temporary path is cleared after successful replacement; otherwise the `finally` block removes it.
20. `REPLACE_FILE` logs the safe relative path and success result without logging content.
21. The caller supplies the complete queue document and changes only the approved existing item’s `status` and `next_action`; the generic handler performs no queue-specific mutation or ownership logic.

Failure at JSON validation, path validation, target validation, temporary creation, writing, flushing, post-creation validation, or atomic replacement leaves the original queue file untouched. Temporary cleanup is attempted on every path after temporary creation.

---

## 10. Focused acceptance requirements

Acceptance must verify:

- successful replacement of `Brain/LPFastFix_Pipeline/queue.json`;
- only the intended existing `status` and `next_action` values differ;
- unrelated queue content is preserved as supplied;
- invalid JSON preserves the original byte-for-byte;
- absolute paths are rejected;
- UNC/device/volume-qualified paths are rejected;
- drive-relative forms such as `C:foo` are rejected;
- `..` and `.` traversal segments are rejected;
- bare filenames are rejected;
- ActiveDirectory remapping is not performed;
- root, target, parent, and temporary reparse points are rejected;
- missing targets and directory targets are rejected;
- temporary write and flush failures preserve the original;
- atomic replacement failure preserves the original;
- temporary files are removed after success and failure;
- `LOCAL_EXEC` never exposes replacement content or unsafe raw paths;
- `REPLACE_FILE` logs only safe relative paths and stable result codes;
- `append_file` behavior remains unchanged;
- completed review artifacts remain unchanged;
- queue/status ownership remains with `Scotty2`;
- no status-report or unrelated artifact changes are introduced.

Mandatory content-hash verification remains deferred.

---

## 11. Stable result codes

The implementation uses these stable result categories:

```text
invalid_payload
path_denied
not_found
not_regular
access_denied
invalid_json
write_failed
replace_failed
temp_cleanup_failed
```

No content hash is accepted, calculated, or required by this proposal.

---

## 12. Explicit boundaries

This corrected artifact does not authorize:

- application source modification;
- C# or XAML edits;
- RLH execution;
- implementation;
- content-hash verification;
- concurrency/version handling;
- generalized JSON patching;
- queue-specific commands;
- status-report changes;
- completed-artifact changes;
- deletion and recreation of the original file;
- further dispatch.
