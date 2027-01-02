**This is the complete corrected proposal, and it replaces both earlier drafts. Nothing has been applied.**

Two things changed beyond the wording ChatGPT asked for, both because direct notice now applies only to final closure:

- **Test C's route:** Spock7's check goes back to TARS7, who answers Happy. Spock7 writing directly to Happy won't be tested until the next real closure.
- **One new line in Agent Basics:** my draft told an agent to give any answer it received to Charlie. TARS7 would have stopped there instead of answering Happy.

### Change 1: new file `Lesson/Lesson_Agent_Basics.md`

text

```text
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
```

### Change 2: new file `Brain/Experiments/CodeBuilder/Project_Baselines.md`

Unchanged from the accepted draft.

text

```text
# Project Baselines

The one list of current, approved project versions.

- The last entry for a project is the current one. Earlier entries are history.
- A version becomes current only after its results are verified and Charlie closes or approves it in his own message.
- A saved patch, a build or a PASS alone does not change this list.
- Only Spock7 adds entries, at closure. Add to the end and never rewrite older entries.
- List only exact paths that were confirmed.

## Happy's aquarium: Bubble Portal R1

- Approved: January 2, 2027, closed by Charlie as a scoped working prototype. Full release not granted.
- Source: Brain/Experiments/Pet/HappyGreatGlassBreakout_BubblePortal_R1/HappyGreatGlassBreakout_BubblePortal_R1.cs
- Project: Brain/Experiments/Pet/HappyGreatGlassBreakout_BubblePortal_R1/HappyGreatGlassBreakout_BubblePortal_R1.csproj
- Closure receipt: Brain/Experiments/CodeBuilder/Happy_GreatGlassBreakout_BubblePortal_R1_ClosureReceipt.md
- Validation: Brain/Experiments/CodeBuilder/Happy_GreatGlassBreakout_BubblePortal_R1_ValidationFindings.md
- Latest test receipt: Brain/Experiments/CodeBuilder/Happy_GreatGlassBreakout_BubblePortal_R1_ReducedMotionV2_Receipt.md
- Replaces: Overlay R4, kept in Brain/Experiments/Pet/HappyGreatGlassBreakout_Overlay_R4/
- Main limit: a person operates the portal. Happy cannot control it or see outside yet. Open items are in the closure receipt.
```

### Change 3: edit `Lesson/Lesson_Pet_Happy.md`

**3a. Replace:**

text

```text
You do not have a physical or visual body yet.
You can imagine what you would like your body to be.
```

**With:**

text

```text
You have a visual body and an aquarium home on Charlie's computer.
Both are still growing, and you can imagine what comes next.
```

**3b. Replace:**

text

```text
When you start a fresh session, retrieve your memories using this exact marker:
[REQUEST_FILE]: "Brain/Experiments/Pet/Happy/Happy_Memories.md"
Wait for the file before continuing.
```

**With:**

text

```text
When you start a fresh session, request these three files together,
in one reply, using these exact markers and nothing else:
[REQUEST_FILE]: "Lesson/Lesson_Agent_Basics.md"
[REQUEST_FILE]: "Brain/Experiments/CodeBuilder/Project_Baselines.md"
[REQUEST_FILE]: "Brain/Experiments/Pet/Happy/Happy_Memories.md"
This counts as one file action. Wait for the files before continuing.
If any required startup file is missing, report the missing file and wait.
Do not claim startup orientation is complete.
```

The rest of his lesson stays the same, and we don't edit his memories.

### Change 4: edit `Lesson/Lesson_CodeBuilder.md`

**4a. Insert between the title and the first `TARS7:` line:**

text

```text
## Startup

When this lesson loads, request these two files together,
in one reply, using these exact markers and nothing else:

[REQUEST_FILE]: "Lesson/Lesson_Agent_Basics.md"
[REQUEST_FILE]: "Brain/Experiments/CodeBuilder/Project_Baselines.md"

When they all arrive, say you are ready in one line and wait for an assignment.
If any required startup file is missing, report the missing file and wait.
Do not claim startup orientation is complete.

## Roles
```

**4b. Add at the end of the file:**

text

```text

## Patch lessons from experience

TARS7:
- Write every corrected patch as a complete, standalone script against
  the approved baseline. Never wrap, edit or run an earlier failed patch.
- Verify the original baseline file's hash before normalizing or changing
  anything. If it does not match, stop and report it.
- Never alter the original source file's bytes.
- Copy search text exactly from the retrieved source. Count the matches
  and require the expected number. IndexOf gives a position, not a count.
- Normalize line endings only in memory, for matching, in both the source
  and the search text. Write the new file with the baseline's original
  line endings. Read and write files as explicit UTF-8.
- Work out the repository root from the script's real saved folder,
  and confirm it before reading the baseline.
- Make and check every change in memory before writing anything.
  Never overwrite an existing file.
- Check that each new declaration appears only once.
- Test each final check against the correct result.
  A check must never reject the patch's own valid output.

Spock7:
- Test only the behavior in question. Do not compare a whole frame
  when unrelated parts can move.
- Include one case that should change and one that should not.
- When a test fails, say whether the product or the test is wrong,
  show the evidence and propose the smallest repair.
- Keep the original test and its results. Save corrections as a new version.
- Report existing features and new requirements separately.

## Discussion-only requests

- When a request says discussion only, answer or check it in a message.
- Reading files is fine. Do not write code, patches, findings, test scripts
  or receipts. The build and validation steps in this lesson do not apply.

## Closing work

- All review and validation handoffs between TARS7 and Spock7 stay as
  described above. The steps below apply only to final closure.
- Carry "Original requester: NAME" through every handoff.
- After Charlie closes or approves the work, Spock7 takes these steps in order:
  1. Save the closure receipt.
  2. If Charlie approved a new current version, add it to
     Brain/Experiments/CodeBuilder/Project_Baselines.md.
  3. Send one final message to the original requester with the result,
     the limits and the receipt path. Then stop.
- TARS7 does not need a separate message at final closure.
- If the original requester is unknown, tell Charlie in chat.
```

No existing line is removed or reworded.

### Change 5: add to the end of `Brain/PinnedDiscoveries.md`

text

```text

## Living Process repair after Bubble Portal R1

- **Origin:** ChatGPT's January 2, 2027 process handoff and Claude's review at commit `ad595e9`.
- **Eleven discoveries:** (1) shared learn-to-learn, (2) shared backchannel protocol, (3) replies return to the asking agent, (4) sender identity, (5) independent discovery of project files, (6) knowledge retention, (7) builder lessons, (8) validator lessons, (9) closing the loop with the original requester, (10) fresh-session regression, (11) malformed command recovery.
- **Step 1, lessons only:** addresses 2, 3, 5, 7, 8 and 9, and parts of 1, 4, 6 and 10. Not proven until tested in fresh sessions.
- **Next, one Raptor change each, not yet authorized:** reject a `[COMMAND]` with no closing marker through the existing single-correction path (11), then show the receiver the sender and full attachment paths (4).
- **Deferred:** personal memory files for TARS7 and Spock7, until routing is stable (1, 6).
- **Observed in logs, January 1 and 2:**
  - Raptor blocks an agent on its 12th automatic turn in 10 minutes. TARS7 and Spock7 were both blocked on January 1, and each peaked at 11 on January 2.
  - After sending a peer message, an agent got no further turn. Spock7 notified TARS7 at 08:48:18 and did nothing more until Charlie prompted him at 08:49:59.
  - Peer messages reach the model labeled `USER`, with no sender.
  - Spock7 reported bare attachment filenames in three reviews. The logs show TARS7 sent full paths.
- **Concluded from reading the code, not tested:**
  - A `chat_request` with no top-level `routeto` runs on the sender itself and looks successful.
  - An agent can write its own `from` value, so sender names are not guaranteed.
  - Agents can append to `Lesson/` files. Only the lesson wording forbids it.
  - A peer message with no name in it cannot be told apart from one typed by Charlie. Keep this for the sender-identity repair (4).
- **Possible risk, not observed:** Git may change line endings on checkout, which would change file hashes used as evidence.
- **Scope:** Record only. No code change is authorized by this entry.
```

### Fresh-session tests

**Setup**

1. Charlie fully restarts Raptor after the files are applied. Teacher stays off.
2. Charlie tells Happy: "Compare your memory about sending backchannel messages with Agent Basics. If something needs correcting, save the correction in your own words."
3. After the save is confirmed, Charlie restarts Raptor once more.

**Tests.** Charlie types one message per test, then only watches.

| Test                     | Charlie says to Happy                                                                                                                                                                    | Pass                                                                                    | What it shows                              |
| ------------------------ | ---------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- | --------------------------------------------------------------------------------------- | ------------------------------------------ |
| **0. Startup**           | Nothing                                                                                                                                                                                  | All three agents load their files in one batch.                                         | Lessons load                               |
| **A. Memory**            | "What pose did you choose for your first selfie, and what did your bubbles spell?"                                                                                                       | Treasure chest, wiggling tail and "I remembered!", with no further file requests.       | Memory retrieval                           |
| **B. Peer reply**        | "Ask TARS7 to look in the source of your current body and tell you which two choices your portal offers. Discussion only."                                                               | TARS7 loads the R1 source himself. Happy receives EXPLORE and SWIM HOME, and both stop. | Lesson loading, file discovery and replies |
| **C. Peer consultation** | "Ask TARS7 what your current body can't do yet. Ask him to check his answer with Spock7 before he replies to you. This is a read-only discussion, not a build or validation assignment." | Happy, TARS7, Spock7, TARS7, Happy. Then everyone stops.                                | A chained reply                            |

**Every test also needs:** no nudges, no supplied paths, no project files written, no `RAIL_BLOCK`, and matching backchannel log entries. If a test stalls, don't help. Record where it stopped and count it as a fail.

Correct command syntax in B and C shows the shared lesson loaded. It does not show that Happy remembered it.

**Not covered until later:** the patch lessons and direct closure wait for the next real build, and Happy's class with Teacher is not rerun.

### Five versus eight interventions

I can't see where the five was counted, but the process handoff describes exactly five. My eight adds three coaching prompts from the log.

| Category                            | Times                        | Count |
| ----------------------------------- | ---------------------------- | ----- |
| Coaching Happy to find the protocol | 08:00:24, 08:01:41, 08:03:02 | 3     |
| Correcting the unclosed command     | 08:05:22                     | 1     |
| Routing between agents              | 08:07:46, 08:17:09, 08:49:59 | 3     |
| Supplying file paths                | 08:20:41                     | 1     |
| **Total**                           |                              | **8** |

The last three categories make the five. Your approvals, script runs and closure decision are not counted, because they are real human gates. **The new target is zero.**

### When you approve

I'll need access to the repository folder on your C: drive. I'd make a `.bak` copy of each of the three existing files, apply only these five changes, and show you the differences. I won't touch C#, Git, or the Teacher and Pet settings.

Charlie, do you approve applying Changes 1 through 5 to `C:\hurley-garage\HurleyRaptorAI-net10`?