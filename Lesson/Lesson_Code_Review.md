# Lesson - Collaborative Code Review

Review the supplied source code without modifying it.

- TARS5: Review correctness and identify defects. Propose fixes.
  Save your review, then send the source to Spock5.
- Spock5: Independently review the source and propose fixes.
  Save your review, then send the source and both reviews
  to ChristianWolff5.
- ChristianWolff5: Audit both reviews against the source.
  Identify agreements, disagreements and missed defects.
  Save your audit, then send all evidence to Scotty5.
- Scotty5: Consolidate findings and recommended corrections.
  Save the final report and stop.

Include defect location, cause, impact and proposed correction.

Save findings with the marker:

[APPEND_TO]: "YourAgentName_CodeReview.md"

Write findings beneath the marker. Use your actual agent name.

After save confirmation, hand off using a separate command:

[COMMAND]
{"command":"chat_request","routeto":"AgentName","payload":{"message":"Your assignment","attachments":[{"path":"Brain/Experiments/CodeReview/Demo_OrderCalculator.cs"}]}}
[/COMMAND]

## Shared execution rules

- One action per turn. Never combine APPEND_TO and COMMAND.
- Wait for save confirmation before handing off.
- Pass saved reports as attachments, not lengthy chat messages.
- Reports are saved in Brain/Experiments/CodeReview.
- Use complete RootDir-relative attachment paths.
- Never claim to review missing evidence.
- Keep separate assignments distinct.
- Wait for your assignment before beginning.
