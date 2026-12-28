# Q-028 Feedback Patch

## Proposed C# replacement

**Affected source:** `AgentBackchannelCommandHandler.cs`  
**Scoped method only:** `HandleLoadArtifactCommandAsync`

```csharp
private async Task HandleLoadArtifactCommandAsync(
    string rootDir,
    BackchannelCommand cmd)
{
    var requestedPathFailures = new List<string>();
    var attachedCanonicalPaths = new HashSet<string>(
        StringComparer.OrdinalIgnoreCase);
    var attachedRelativePaths = new List<string>();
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

        var repositoryRelativePath = Path
            .GetRelativePath(
                Path.GetFullPath(rootDir),
                fullPath)
            .Replace('\\', '/');

        attachedRelativePaths.Add(repositoryRelativePath);

        await LogAsync("ATTACHED", $"Loaded '{fullPath}'");
    }

    var responseParts = new List<string>();

    if (requestedPathFailures.Count > 0)
    {
        responseParts.Add(
            "Rejected file requests: " +
            string.Join("; ", requestedPathFailures));
    }

    if (attachedRelativePaths.Count > 0)
    {
        responseParts.Add(
            "Attached repository-relative files: " +
            string.Join(
                ", ",
                attachedRelativePaths.Select(path => $"'{path}'")));
    }

    if (attachedCount == 0)
    {
        responseParts.Add("No requested files were attached");
    }

    if (requestedPathFailures.Count > 0 || attachedCount == 0)
    {
        responseParts.Add("No automatic retry was performed.");
    }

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

## Scope

This proposed replacement changes only success and mixed-result reporting within `HandleLoadArtifactCommandAsync`.

- It lists only files successfully attached.
- Listed paths are repository-relative and normalized to `/`.
- Partial-success responses include both rejected request details and successfully attached files.
- The existing path-resolution and security checks remain unchanged.
- The existing attachment deduplication and unrelated behavior remain unchanged.
- The no-retry wording is emitted only for invalid, failure-only, or partially failed requests—not for a wholly successful request.
- This is a proposal only; no application source or queue file is modified.

## Explicit limitation

The correction supports only the currently observed `payload.paths` array form and its string entries. It does not infer, normalize, or add compatibility handling for unobserved legacy payload forms. Non-string entries and other unsupported payload shapes retain the existing rejection behavior.

## Cross-lane fallout

Repository-wide file-access security remains cross-lane fallout for `HurleyRaptorAISDLC` and is outside Q-028 scope. It is not addressed by this proposed patch.
