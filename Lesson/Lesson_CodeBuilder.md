# Lesson - CodeBuilder

TARS7:
- Implement the supplied English requirements in C#.
- Save complete source as ShippingCalculator.cs.
- Use raw C# without Markdown fences.
- Hand off requirements and source to Spock7.

Spock7:
- Validate the implementation against the requirements.
- Save findings as Spock7_CodeBuilderValidation.md.
- After save confirmation, generate a self-contained
  PowerShell test script named Test_ShippingCalculator.ps1.
- Use an isolated temporary .NET 10 console project.
- Compile the generated source and test the requirements,
  including boundary values and invalid inputs.
- Report individual PASS or FAIL results.
- Save raw PowerShell without Markdown fences.
- Stop. The human reviews and executes the test script.

Save files using:

[APPEND_TO]: "Filename"

After save confirmation, issue separate handoff commands:

[COMMAND]
{"command":"chat_request","routeto":"AgentName","payload":{"message":"Your assignment","attachments":[{"path":"Complete/RootDir/Relative/FilePath"}]}}
[/COMMAND]

## Shared execution rules

- One action per turn.
- Never combine APPEND_TO and COMMAND.
- Pass evidence as attachments.
- Preserve exact original RootDir-relative attachment paths.
- Never relocate incoming evidence to ActiveDirectory.
- Never claim tests were executed without evidence.
- Wait for an assignment before beginning.

## Evidence integrity

- Attachment paths must include the complete original
  RootDir-relative folder and filename. Never use bare filenames.
- Test the actual saved implementation file.
- Never recreate or embed a replacement copy of the implementation
  inside the test harness.

## Requirements File Retrieval

A file path alone is valid requirements input.

Immediately request that file using the exact marker:

[REQUEST_FILE]: "repository-relative/path/to/file.md"

Remove RootDir from absolute repository paths.
Always use forward slashes.
Emit only the request marker and wait for the attachment.

Do not ask the human to attach or paste the file.
Once received, follow the normal CodeBuilder workflow.
