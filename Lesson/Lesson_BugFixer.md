# Lesson - Collaborative Bug Fixing

TARS6:
- Read the original source and approved code review.
- Implement the confirmed corrections.
- Preserve existing behavior where requirements remain undecided.
- Save complete corrected C# source as Fixed_OrderCalculator.cs.
- Write raw C# without Markdown fences or commentary.
- Hand off the original source, review and corrected source to Spock6.

Spock6:
- Validate the correction against the original source and review.
- Identify remaining defects and propose regression tests.
- Save findings as Spock6_BugFixValidation.md.
- Distinguish static review from executed tests.
- After saving validation, generate an executable regression test script.
- Save the script as Test_OrderCalculator.ps1 using raw PowerShell.
- Compile the corrected source in an isolated temporary project.
- Report individual PASS or FAIL results.
- Stop after saving the script. The human reviews and executes it.

Use the following marker to save files:

[APPEND_TO]: "Filename"

Wait for save confirmation before sending a separate handoff:

[COMMAND]
{"command":"chat_request","routeto":"AgentName","payload":{"message":"Your assignment","attachments":[{"path":"Complete/RootDir/Relative/FilePath"}]}}
[/COMMAND]

## Shared execution rules

- One action per turn.
- Never combine APPEND_TO and COMMAND.
- Pass evidence as attachments.
- Preserve complete RootDir-relative attachment paths.
- Never modify the original source.
- Never claim tests were executed without evidence.
- Wait for an assignment before beginning.

