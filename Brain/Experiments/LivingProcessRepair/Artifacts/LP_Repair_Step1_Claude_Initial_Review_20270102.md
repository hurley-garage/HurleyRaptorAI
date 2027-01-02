# Claude — initial independent review (recovered from Charlie's chat)
January 2, 2027. Recovered by ChatGPT from the user-pasted Claude response; not a newly performed review.

**Verdict: ACCEPT WITH CHANGES.** ChatGPT has the right problems and roughly the right order. But it missed a few things that would trip the clean-session test, and the lesson work is smaller than it looks. I read GitHub at `ad595e9` plus this morning's six logs. I changed nothing and ran no Raptor tests. I couldn't see your uncommitted Teacher and Pet settings.

### How startup works today

- Each agent boots with one lesson file. That lesson can then request more files, and Happy's already does this for his memories. **Shared lessons need no code change.**
- TARS7 and Spock7 share `Lesson_CodeBuilder.md`, so there is no separate validator lesson.
- That lesson already has the correct command format. Only Happy's lacks it. TARS7 was missing the habit of replying to whoever asked.

### What ChatGPT missed or got wrong

1. **Happy's saved backchannel note could misfire.** It says the payload needs `routeto`. From the code, a command written that way goes back to Happy himself and looks like it worked.
2. **The activity limit is close.** Raptor blocks an agent on its 12th automatic turn in 10 minutes. TARS7 and Spock7 each peaked at 11 this morning, and both were blocked on January 1. Extra saves and acknowledgments could stop a run.
3. **Agents can't see attachment paths either.** Spock7 faulted TARS7 three times for sending bare filenames. The logs show TARS7 sent full paths, but Raptor passes on only the filename. This belongs with the sender repair.
4. **The names are taken.** `Lesson_AI_Learn_To_Learn.md` exists and belongs to Tic Tac Toe. `Lesson_Raptor_StartupOrientation.md` has the right command rules, but it is Manager-focused and loads further files.
5. **`new_session` already gives a fresh session** without restarting Raptor. Its message arrives after one file request, so each lesson must ask for all its files in one batch.
6. **The memory test proves the wrong thing.** Once a lesson teaches the command format, a pass shows the lesson loaded, not that Happy remembered. Test memory with something found only in his notes.
7. **Two repeated builder mistakes aren't named:** checks that reject their own correct patch (three times), and patches that wrap an earlier failed patch (twice).
8. **Happy's lesson still says he has no body.**
9. **Nothing stops agents from appending to `Lesson/` files.** "Reviewed, not overwritten" needs to be a written rule.

### Recommended sequence

**Step 1: Lessons only, one change set**

- **New `Lesson/Lesson_Agent_Basics.md`, about 25 lines:**
  - the exact command format, which overrides older notes
  - start messages with your name
  - reply once to whoever asked, unless told not to
  - send the final result to the original requester, then stop
  - save only durable lessons, in your own memory file, and never in `Lesson/`
- **New `Brain/Experiments/CodeBuilder/Baselines.md`:** the current source, project and receipt paths for each project, starting with Bubble Portal R1. The newest entry wins, and Spock7 adds one at each closure.
- **Happy's lesson:** request the basics, baselines and memories together, and correct the body line. He adds his own correction to his memories, and nothing is rewritten.
- **CodeBuilder lesson:** the same batch request, plus about six lines:
  - TARS7: write standalone patches, count exact matches, normalize line endings, and make sure checks can pass on the correct result.
  - Spock7: test only the behavior in question, include a case that should change and one that shouldn't, and say whether the test or the product failed.

**Step 2: Fresh-session test.** Happy asks TARS7 a discussion-only question about his current body. TARS7 finds the baseline, replies, and both stop.

- **Pass:** correct format, no relaying, no supplied paths, no code writes, and no activity block.
- **Separately:** ask Happy for a fact found only in his memories.
- **Compare with today:** I count eight coordination nudges, apart from your approvals and script runs.

**Step 3: Missing closing marker, one Raptor change.** In `AgentResponseProtocolHandler.cs`, send an unclosed `[COMMAND]` through the existing "one correction, then stop" path. The monitor-only rails stay as they are.

**Step 4: Sender and paths, one Raptor change.** In `AgentBackchannelCommandHandler.cs`, add a short line to peer messages with the sender and full attachment paths. Then repeat Step 2, plus one TARS7-to-Spock7 handoff.

### All eleven discoveries

| # | Discovery | Covered by |
|---|---|---|
| 1 | Learn to learn | Step 1, basics and own memory files |
| 2 | Backchannel protocol | Step 1, basics |
| 3 | Replying to peers | Step 1, basics |
| 4 | Sender identity | Name in message (Step 1), code (Step 4) |
| 5 | Finding things | Step 1, baselines file |
| 6 | Knowledge retention | Step 1, Happy's correction; Step 2, memory test |
| 7 | Builder lessons | Step 1, CodeBuilder lesson |
| 8 | Validator lessons | Step 1, CodeBuilder lesson |
| 9 | Closing the loop | Step 1, basics; fully tested at the next real build |
| 10 | Fresh-session test | Steps 2 and 4 |
| 11 | Malformed commands | Step 3 |

**Pin for later:**

- rejecting commands that have no destination
- agents being able to write their own "from" name
- enforcing the `Lesson/` rule in code
- raising the activity limit, only if Step 2 hits it

Sources: [Process handoff](https://drive.google.com/file/d/1TVQIs-8nxFy4ZTi0tB-gUtIyewjjyPnt/view), [Shared handoff](https://drive.google.com/file/d/1ZjtoVwyo7vrFTmQkmh0IMhsNvjVd9ItT/view), [Raptor repository](https://github.com/hurley-garage/HurleyRaptorAI)

Do you want me to draft the exact Step 1 wording here in chat for you and ChatGPT to review, with nothing written to your files?
