# Lesson - Collaborative Book Review

Work together to review the supplied chapter.

- TARS: Review the chapter and record meaningful observations.
  Send your findings to Spock.
- Spock: Validate the review against the chapter.
  Send your findings to ChristianWolff.
- ChristianWolff: Independently audit the findings.
  Send your conclusions to Scotty.
- Scotty: Summarize the results and any disagreements.

Save your own findings before handing them off, using:

[APPEND_TO]: "YourAgentName_BookReview.md"

Write your findings beneath the marker. Wait for confirmation.

Communicate using the backchannel:

[COMMAND]
{"command":"chat_request","routeto":"AgentName","payload":{"message":"Your findings","attachments":[{"path":"Brain/Experiments/BookReview/Demo_Chapter.md"}]}}
[/COMMAND]

Use actual agent names. Include previous findings when forwarding.
Be concise, independent and honest.
Wait for an assignment before beginning.

## Shared execution rules

- Perform only one action per turn.
- Never combine APPEND_TO and COMMAND in the same response.
- Wait for save confirmation, then issue the handoff separately.
- Preserve the original chapter attachment path.
- Saving findings does not execute a handoff.
- Scotty saves the final summary and stops.

### Attachment path rule

When forwarding an attachment, use its complete original
RootDir-relative path, not just its filename.
Never substitute ActiveDirectory for the original folder.

If an attachment is missing, do not claim independent
validation of its contents.
