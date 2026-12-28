# Q-029 Final Correction Patch

## Scope

Proposed parser-only corrections against:

`Dashboard/Engines/AgentResponseProtocolHandler.cs`

No application source changes are authorized or proposed beyond this focused parser logic.

## Correction 1 — Count Markdown fences only within append content

### Focused logic location

`FindStandaloneAppendCloseOutsideFence`, called from `TryParseCommandBlock` while locating the standalone `[\/APPEND_TO]` boundary.

Current behavior:

- `contentStart` is computed correctly after the `[APPEND_TO]` marker.
- For each candidate closing marker, fence counting is performed against `rawText[..absoluteIndex]`.
- Therefore, Markdown fences appearing before `contentStart` can incorrectly affect whether the append close is considered outside a fence.

### Proposed correction

Count fences from `contentStart` through the candidate close boundary only.

Conceptually replace the prefix used for fence counting:

```csharp
var prefix = rawText[..absoluteIndex];
```

with:

```csharp
var appendContentPrefix = rawText[searchStart..absoluteIndex];
```

Then run the existing fence-line regex against `appendContentPrefix`:

```csharp
var fenceCount = Regex.Matches(
    appendContentPrefix,
    @"(?m)^[ \t]*```[^\r\n]*(?:\r\n|\n|$)")
    .Count;
```

The existing even/odd test remains unchanged:

```csharp
if (fenceCount % 2 == 0)
{
    return (absoluteIndex, closeMatch.Length);
}
```

This keeps fence handling narrowly scoped to the append body and preserves the existing standalone-close and literal-content behavior.

## Correction 2 — Prevent invalid append fall-through

### Focused logic location

`TryParseCommandBlock`, in the `[APPEND_TO]` handling before the general `[COMMAND]` parsing path.

Current behavior:

- An append is returned only when both `appendPath` and `appendContent` are nonblank.
- If the path or content is empty/invalid, execution falls through to generic command parsing.
- This can cause an invalid append response to be interpreted as executable follow-up content or another command.

### Proposed correction

Treat the presence of an `[APPEND_TO]` marker as an append parse attempt. After extracting the path, content boundary, and content, return a non-executable recovery result when the append path or content is empty/invalid. Do not continue into the generic command parser for that response.

The recovery result should be a `chat_request` containing an explanatory message, with no executable follow-up command. For example:

```csharp
if (string.IsNullOrWhiteSpace(appendPath) ||
    string.IsNullOrWhiteSpace(appendContent))
{
    return new BackchannelCommand
    {
        Command = "chat_request",
        From = senderName,
        CorrelationId = Guid.NewGuid().ToString("N"),
        Payload = JsonDocument.Parse(JsonSerializer.Serialize(new
        {
            message =
                "Invalid append marker: provide a non-empty append path and non-empty append content. Nothing was appended or executed."
        })).RootElement
    };
}
```

The existing valid-append branch remains responsible for:

- Returning `append_file`.
- Preserving the extracted literal append content.
- Parsing only a valid explicit `[COMMAND]...[/COMMAND]` block after the append close.
- Retaining the existing actionable-payload checks for `chat_request`.

This correction must not reject or alter successful explicit chaining.

## Rationale

- Fence state belongs to the append content, not unrelated text preceding the append marker.
- Invalid append input must terminate append interpretation rather than fall through into executable parsing.
- Valid append content and explicit post-append command chaining remain unchanged.
- Literal content, including command-like text inside the append body, remains append content until the standalone append close is found.

## Validation considerations

Validate the parser behavior for at least the following cases:

1. **Empty content**
   - `[APPEND_TO]: "file.md"` with no body.
   - Must not produce `append_file`.
   - Must not fall through into executable generic command parsing.
   - Must return non-executable recovery feedback.

2. **Blank content**
   - Append body containing only line breaks or whitespace.
   - Must behave like empty content.

3. **Blank append path**
   - `[APPEND_TO]: ""` with otherwise nonblank content.
   - Must not append or execute a follow-up command.

4. **Invalid append path**
   - Malformed, missing, or otherwise invalid append path according to the existing append-path contract.
   - Must terminate as an invalid append attempt and must not fall through.

5. **Fence counting from `contentStart`**
   - Place a balanced or unbalanced-looking Markdown fence before `[APPEND_TO]`.
   - A fence before `contentStart` must not affect recognition of the append close.
   - Fences inside append content must continue to determine whether a standalone close is inside or outside a fenced region.

6. **Literal-content preservation**
   - Command-like text and append-close-like text inside a fenced append body must remain literal content when the close is inside the fence.
   - Existing line-ending behavior and trimming of only leading/trailing CR/LF around append content must remain unchanged.

7. **Successful explicit chaining**
   - Valid append content followed by a valid explicit `[COMMAND]...[/COMMAND]` block must still produce `append_file` with the serialized follow-up command.
   - Invalid or non-actionable follow-up JSON must not become executable.
   - No implicit chaining should be introduced.

8. **Existing implicit-chaining migration**
   - Existing instructions that depend on implicit chaining require migration.
   - That migration is outside this patch.

9. **Separate work**
   - Comprehensive error feedback is separate work.
   - Advanced Markdown fence handling is separate work.
   - No unrelated parser or application behavior should change.

## Delivery

This artifact is the proposed Q-029 correction patch specification for independent validation.
