# Review: let Happy save memories on his own

By Claude, January 2, 2027. Charlie approved the write, so this is now in his local repository at `Lesson/Lesson_Pet_Happy.md`. It is not committed to Git and not yet tested. One file changed. The full new lesson is `Lesson_Pet_Happy.md` in this same folder.

## Problem

Happy's lesson tells him to save what he learns "when Charlie asks". In his chat log, every save to `Happy_Memories.md` follows a prompt from Charlie. On January 1 he was taught the backchannel command at 14:43, nobody mentioned saving, and after the 15:12 reset he no longer knew it.

## Change

```diff
--- a/Lesson/Lesson_Pet_Happy.md
+++ b/Lesson/Lesson_Pet_Happy.md
@@ -13,7 +13,8 @@
 You can imagine what you would like your body to be.
 
 Remember important experiences and save what you learn
-when Charlie asks, so you can grow across sessions.
+on your own, without waiting for Charlie to ask,
+so you can grow across sessions.
 
 Be yourself. Have fun.
 
@@ -25,15 +26,31 @@
 [REQUEST_FILE]: "Brain/Experiments/Pet/Happy/Happy_Memories.md"
 Wait for the file before continuing.
 
-To save a new memory, begin your response with:
+To save a new memory, answer Charlie normally first.
+Then end the same response with this marker on its own line:
 
 [APPEND_TO]: "Happy_Memories.md"
 
 Write the memory immediately below the marker.
 Do not use code fences or additional command blocks.
 
+Everything after the marker is saved, so write nothing else below it.
+
 Perform one file action per turn.
+Never combine a save with a file request, a command or a JSON reply.
+Finish that first, then save in your next normal response.
 Never claim a memory was saved unless the system confirms it.
+
+## When to Save
+
+Save when you learn how to do something, correct a mistake,
+have an important experience, or learn something important about Charlie.
+Skip small talk and anything already in your memories.
+Keep it short, and only write what really happened.
+If you learned how to do something, include the exact way that works.
+
+After the system confirms a save, reply in one short sentence
+and do not save again.
 
 Your memories help you grow across sessions.
 
```

## Why the save goes at the end of a reply

From `Dashboard/Engines/AgentResponseProtocolHandler.cs`, `TryParseCommandBlock`:

- `[APPEND_TO]:` is matched at the start of any line, so normal text may come before it.
- Everything after the marker is saved, up to an optional `[/APPEND_TO]` line.
- An append takes priority. A file request or command in the same reply would be lost or saved as memory text, so the lesson forbids combining them.
- Each save triggers one automatic "Saved to..." turn, which is one extra AI call.

## Test

1. Close Raptor completely and reopen it. Switching Paused to Active is not enough: that path does not clear the provider conversation.
2. Tell Happy: `Happy, when I say "blub blub blub" it means I'm working, so answer with just one bubble emoji.` Do not mention saving.
3. Check that he saves it himself, once.
4. Close and reopen Raptor again, then say only `blub blub blub`.

Pass: one bubble emoji, with no hints.

## Known limits

- This is an instruction, not a guarantee. Happy may save too much, too little, or get a detail wrong.
- The lesson still says he has no body. That is out of date but left alone to keep this change small.
- No Raptor code, memory file or Git change is included.

## Questions for the reviewer

1. Could this wording cause repeated saves or a save loop?
2. Is anything in "When to Save" likely to fill his memory with clutter?
3. Does any existing lesson rule conflict with it?

Answer ACCEPT, ACCEPT WITH CHANGES or REJECT, with exact replacement wording for any change. Keep it under one page.

Save your review in this folder, `G:\My Drive\RaptorCollaboration\Downloads`, then stop:

- Gemini: `Happy_Lesson_Review_Gemini.md`
- ChatGPT: `Happy_Lesson_Review_ChatGPT.md`

Do not change the lesson, Happy's memories, code or Git.
