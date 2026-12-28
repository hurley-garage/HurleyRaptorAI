# Q-028 Corrected Exact C# Implementation Patch

**Authorization:** CMH  
**Status:** Patch artifact only. Application source is not modified. Q-028 state is unchanged.  
**Scope:** Remove filesystem resolution specifically for REQUEST_FILE/load_artifact paths, while preserving parser attachment behavior for unrelated commands and leaving ordinary chat_request attachment behavior unchanged.

This artifact contains exact replacement blocks with unique anchors. It contains no literal executable action-marker line. The escaped opening-bracket sequences in the parser block compile to the existing marker text at runtime.

## 1. AgentResponseProtocolHandler.cs — preserve unrelated parser attachment behavior

Inside `ParseEmbeddedCommand`, find the unique block beginning with `var trimmedLine = line.Trim();` and ending immediately before `var colonIndex = line.IndexOf(':');`. Replace only that block with:

```csharp
var trimmedLine = line.Trim();

var isRequestFileLine =
    trimmedLine.StartsWith(
        "\u005BREQUEST_FILE]:",
        StringComparison.OrdinalIgnoreCase);

// Keep parser-side attachment behavior for all unrelated command lines.
// REQUEST_FILE is metadata and is resolved only by load_artifact handling.
if (!isRequestFileLine &&
    TryExtractFilepath(trimmedLine, out var filePath) &&
    File.Exists(filePath))
{
    cmd.Attachments ??= new List<AttachmentItem>();
    if (!cmd.Attachments.Any(a =>
            string.Equals(
                a.FilePath,
                filePath,
                StringComparison.OrdinalIgnoreCase)))
    {
        cmd.Attachments.Add(AttachmentItem.FromFile(filePath));
    }
}

var colonIndex = line.IndexOf(':');
if (colonIndex <= 0) continue;
```

This preserves the existing parser attachment path for non-REQUEST_FILE lines. Only the REQUEST_FILE line is excluded from the process-current-directory filesystem probe.

## 2. AgentResponseProtocolHandler.cs — replace ParseFileAttachments completely

Find the complete method beginning with `internal static List<AttachmentItem> ParseFileAttachments(string response)` and replace that entire method with:

```csharp
internal static List<AttachmentItem> ParseFileAttachments(string response)
{
    var attachments = new List<AttachmentItem>();
    if (string.IsNullOrWhiteSpace(response)) return attachments;

    var lines = response.Split(
        new[] { "\r\n", "\r", "\n" },
        StringSplitOptions.None);

    foreach (var rawLine in lines)
    {
        var line = rawLine.Trim();
        if (string.IsNullOrEmpty(line)) continue;

        // REQUEST_FILE paths are metadata only. load_artifact handling owns
        // repository-root resolution and all read-boundary checks.
        if (line.StartsWith(
                "\u005BREQUEST_FILE]:",
                StringComparison.OrdinalIgnoreCase))
        {
            continue;
        }

        // Preserve existing parser attachment behavior for unrelated markers.
        if (line.StartsWith("\u005BBOARD]", StringComparison.OrdinalIgnoreCase) ||
            line.StartsWith("\u005BCOMMAND]", StringComparison.OrdinalIgnoreCase) ||
            line.StartsWith("\u005BPASS:", StringComparison.OrdinalIgnoreCase))
        {
            if (TryExtractFilepath(line, out var filePath) && File.Exists(filePath))
            {
                attachments.Add(AttachmentItem.FromFile(filePath));
            }
        }
    }

    return attachments;
}
```

This changes only REQUEST_FILE handling in the second parser path. BOARD, command, and PASS attachment behavior remains as it was.

## 3. AgentBackchannelCommandHandler.cs — insert the load_artifact-only repository resolver

Insert the following method immediately before the existing method whose signature is `private async Task HandleLoadArtifactCommandAsync(string rootDir, BackchannelCommand cmd)`.

```csharp
private static bool TryResolveRepositoryReadFile(
    string rootDir,
    string? requestedPath,
    out string fullPath,
    out string failureCode)
{
    fullPath = string.Empty;
    failureCode = "invalid_path";

    if (string.IsNullOrWhiteSpace(requestedPath))
        return false;

    var normalized = requestedPath
        .Replace('\\', '/')
        .Trim();

    // Reject every colon, not merely a drive prefix. On Windows,
    // file:stream is an alternate data stream and is not a repository file.
    if (normalized.IndexOf(':') >= 0 ||
        normalized.StartsWith("/", StringComparison.Ordinal) ||
        normalized.StartsWith("//", StringComparison.Ordinal) ||
        Path.IsPathRooted(normalized) ||
        Path.IsPathFullyQualified(normalized) ||
        Regex.IsMatch(
            normalized,
            @"^[A-Za-z]:",
            RegexOptions.CultureInvariant))
    {
        failureCode = "path_denied";
        return false;
    }

    var segments = normalized.Split(
        '/',
        StringSplitOptions.RemoveEmptyEntries);

    if (segments.Length == 0 ||
        segments.Any(segment => segment is "." or ".."))
    {
        failureCode = "path_denied";
        return false;
    }

    try
    {
        var rootFull = Path.GetFullPath(rootDir)
            .TrimEnd(
                Path.DirectorySeparatorChar,
                Path.AltDirectorySeparatorChar);

        var rootInfo = new DirectoryInfo(rootFull);
        if (!rootInfo.Exists || IsReparsePoint(rootInfo))
        {
            failureCode = "path_denied";
            return false;
        }

        var platformRelativePath = normalized.Replace(
            '/',
            Path.DirectorySeparatorChar);
        var candidateFull = Path.GetFullPath(
            Path.Combine(rootFull, platformRelativePath));

        if (!IsWithinRoot(rootFull, candidateFull))
        {
            failureCode = "path_denied";
            return false;
        }

        var info = new FileInfo(candidateFull);
        if (!info.Exists)
        {
            failureCode = "not_found";
            return false;
        }

        if ((info.Attributes & FileAttributes.Directory) != 0)
        {
            failureCode = "not_regular";
            return false;
        }

        if (IsReparsePoint(info))
        {
            failureCode = "path_denied";
            return false;
        }

        var parent = info.DirectoryName;
        if (string.IsNullOrWhiteSpace(parent))
        {
            failureCode = "path_denied";
            return false;
        }

        ValidateDirectoryChainWithinRoot(rootFull, parent);
        fullPath = candidateFull;
        failureCode = string.Empty;
        return true;
    }
    catch (ReplacePathException)
    {
        failureCode = "path_denied";
        return false;
    }
    catch (UnauthorizedAccessException)
    {
        failureCode = "access_denied";
        return false;
    }
    catch (FileNotFoundException)
    {
        failureCode = "not_found";
        return false;
    }
    catch (DirectoryNotFoundException)
    {
        failureCode = "not_found";
        return false;
    }
    catch (IOException)
    {
        failureCode = "path_denied";
        return false;
    }
    catch (ArgumentException)
    {
        failureCode = "invalid_path";
        return false;
    }
}
```

The resolver is used only by load_artifact. It rejects absolute paths, drive-qualified paths, UNC paths, traversal segments, repository escapes, reparse points, directories, missing files, and Windows alternate data streams. It does not change the ordinary chat_request attachment path.

## 4. AgentBackchannelCommandHandler.cs — replace HandleLoadArtifactCommandAsync only

Find the complete existing method beginning with `private async Task HandleLoadArtifactCommandAsync(string rootDir, BackchannelCommand cmd)` and ending immediately before `private async Task HandleLoadCurrentArtifactCommandAsync(string rootDir)`. Replace that entire method with:

```csharp
private async Task HandleLoadArtifactCommandAsync(
    string rootDir,
    BackchannelCommand cmd)
{
    var requestedPathFailures = new List<string>();
    var attachedCanonicalPaths = new HashSet<string>(
        StringComparer.OrdinalIgnoreCase);
    var attachedCount = 0;

    if (cmd.Payload?.TryGetProperty(
            "paths",
            out var pathsElem) != true ||
        pathsElem.ValueKind != JsonValueKind.Array)
    {
        const string invalidRequest =
            "No repository-relative file paths were supplied. " +
            "No automatic retry was performed.";

        await LogAsync("LOAD_ARTIFACT_FAILED", invalidRequest);
        await _sendMessage(invalidRequest, false);
        return;
    }

    foreach (var pathElem in pathsElem.EnumerateArray())
    {
        if (pathElem.ValueKind != JsonValueKind.String)
        {
            requestedPathFailures.Add(
                "<non-string path>: invalid_path");
            continue;
        }

        var requestedPath = pathElem.GetString();
        if (!TryResolveRepositoryReadFile(
                rootDir,
                requestedPath,
                out var fullPath,
                out var failureCode))
        {
            requestedPathFailures.Add(
                $"'{requestedPath ?? "<null>"}': {failureCode}");
            await LogAsync(
                "LOAD_ARTIFACT_FAILED",
                $"Rejected '{requestedPath ?? "<null>"}': {failureCode}.");
            continue;
        }

        var canonicalPath = Path.GetFullPath(fullPath);
        if (!attachedCanonicalPaths.Add(canonicalPath))
            continue;

        _attachFile(AttachmentItem.FromFile(fullPath));
        attachedCount++;
        await LogAsync("ATTACHED", $"Loaded '{fullPath}'");
    }

    var responseParts = new List<string>();
    if (requestedPathFailures.Count > 0)
    {
        responseParts.Add(
            "Rejected file requests: " +
            string.Join("; ", requestedPathFailures));
    }

    if (attachedCount == 0)
    {
        responseParts.Add("No requested files were attached");
    }

    responseParts.Add("No automatic retry was performed.");
    var response = string.Join(". ", responseParts);

    // Exactly one response is emitted for this load_artifact request,
    // including mixed valid and rejected path requests.
    await LogAsync(
        requestedPathFailures.Count == 0 && attachedCount > 0
            ? "LOAD_ARTIFACT"
            : "LOAD_ARTIFACT_FAILED",
        response);
    await _sendMessage(response, false);
}
```

This dedicated method resolves only load_artifact payload paths. It attaches every valid file, reports every rejected path in the same response, deduplicates valid paths, and calls `_sendMessage` exactly once.

## 5. AgentBackchannelCommandHandler.cs — leave ordinary chat_request unchanged

Do not replace, refactor, or add a payload-path branch to `HandleChatRequestCommandAsync`. The existing method must remain byte-for-byte unchanged by this proposal. In particular, ordinary payload attachments and prebuilt backchannel attachments retain their current path handling and message behavior.

The existing `HandleLoadArtifactCommandAsync` delegation is replaced instead of mutating the command to chat_request. This keeps repository-path resolution scoped to load_artifact and prevents a direct ordinary chat_request from acquiring the new resolver.

## 6. Preserved behavior and verification requirements

- Parser-side filesystem resolution is removed only for REQUEST_FILE lines.
- Parser attachment behavior for unrelated BOARD, command, and PASS lines is preserved.
- Repository-relative resolution occurs only in load_artifact handling.
- Absolute, UNC, drive-qualified, traversal, out-of-root, missing, directory, reparse-point, and alternate-data-stream paths are rejected.
- Multiple requested paths attach valid files and explicitly report rejected paths in one response.
- Duplicate requested paths attach once.
- Each load_artifact request produces exactly one response.
- Ordinary chat_request attachment behavior is unchanged.
- Specialist routing, unresolved-route rejection, self-routing, replace_file, queue_transition, and job behavior are unchanged.
- No automatic retry is generated.
- No application source was modified and Q-028 state remains unchanged.
