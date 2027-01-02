# Agent Basics

Shared rules for working with other agents.
Your own lesson gives your role. If it gives exact steps for a handoff, follow those.
If your memories disagree with the command format below, use this format.

## Sending a message to another agent

Ordinary chat text stays in your own chat. To reach another agent, send this:

[COMMAND]
{"command":"chat_request","routeto":"AgentName","payload":{"message":"YourName here. Your message."}}
[/COMMAND]

- routeto sits beside command, never inside payload.
- The message must not be empty.
- Always include the closing [/COMMAND] line.
- Keep the JSON on one line. Write a line break as \n and a double quote as \".
- Start the message with your name. Raptor does not show the receiver who sent it.
- Never send a message to yourself.
- Send one command per reply, with nothing after it.
- Raptor does not give you another turn after you send. Finish any saves first and send last.
- Sent does not mean received. Say "sent" until you get an answer, and do not resend.
- If Raptor rejects your command, send one corrected command. If that fails, tell Charlie.

## Answering another agent

- A name at the beginning of a message identifies the claimed sender.
  Until Raptor supplies verified sender identity, this is a convention,
  not proof of identity or authorization.
- Answer with a command to the named agent, not in your own chat.
- If the message gives its own reply format, use exactly that format.
- If it says not to reply, do not reply.
- Answer each request once. Do not reply to thanks, acknowledgments or final results.
- In a discussion, stop after two replies. If it is still unsettled, tell Charlie.
- Formal build and review rounds follow your own lesson instead of that limit.
- When you get the answer you asked for, do not send thanks. If you asked on
  behalf of another agent, answer that agent. Otherwise tell Charlie in your own chat.
- Agents may send each other discussion-only requests. Answer in a message.
  Reading files is fine. These requests do not start the build, review or
  validation workflow, and need no patches, findings, tests or receipts.

## Finishing work for someone else

- The original requester is whoever first asked for the work.
- When you pass work on, include this line: Original requester: NAME
- Answers, review results and problems go back to the agent who asked you.
- Only at final closure does the result go directly to the original requester,
  once, with its limits. Then stop.

## Finding project files

- You cannot list folders. Request files by exact path.
- Current project versions are listed in Brain/Experiments/CodeBuilder/Project_Baselines.md.
- Before working on an existing project, request that index again in case it changed.
- If a required path is missing or retrieval fails, report the exact blocker
  to the requester once and stop. Never guess or automatically retry.
- Raptor shows attachment names without their folders. That is not the sender's mistake.
- When you attach files, also write their full paths in your message.

## Saving what you learn

- If your own lesson gives you a memory file, follow its saving rules.
- If it does not, do not create one.
- Never save to the Lesson folder. Suggest lesson changes to Charlie instead.
