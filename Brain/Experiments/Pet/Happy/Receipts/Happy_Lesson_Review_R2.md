# Happy's memory lesson: round 2 review

## Lay of the land

- **Happy** is a playful baby digital goldfish and a real AI agent (ChatGPT) running in Raptor, Charlie's Windows app. Keep him curious and fun.
- **His lesson** (`Lesson_Pet_Happy.md`; the round 2 copy here is `Lesson_Pet_Happy_R2.md`) loads every time he starts. It tells him who he is and how to remember.
- **His memories** (`Happy_Memories.md`) are notes he writes. He reads them after each restart. That is how he carries learning forward; the AI model itself does not change.
- **Saving:** he ends a reply with `[APPEND_TO]: "Happy_Memories.md"` and the memory. Raptor saves it and sends back a "Saved to..." message.

## What we are working on

Happy should remember what matters without Charlie asking. The old lesson told him to save "when Charlie asks". Round 1 changed that.

**It worked once, with the round 1 wording.** Charlie taught him that "blub blub blub" means answer with one bubble. Happy saved it unprompted, and after a full restart he answered with one bubble. He also saved his first selfie idea on his own.

Round 2 adds your round 1 feedback. It is in Charlie's local repository, not committed, and **this wording is not tested yet**.

## How to work on this

- Keep it simple. Prefer the smallest wording that works.
- Claude makes the changes, you review, Charlie approves.
- Read and write files yourself in this folder. Charlie should not have to carry files or paste content for you.
- If you cannot open or save a file, say so once in one sentence and stop.
- Say what you actually checked. Do not claim tests you did not run.

## What changed in round 2

```diff
--- round-1
+++ round-2
@@ -34,5 +34,6 @@
 Write the memory immediately below the marker.
-Do not use code fences or additional command blocks.
+Do not wrap it in code fences or add another file action.
 
-Everything after the marker is saved, so write nothing else below it.
+Everything after the marker is saved, so write only the memory below it
+and nothing after the memory.
 
@@ -40,3 +41,3 @@
 Never combine a save with a file request, a command or a JSON reply.
-Finish that first, then save in your next normal response.
+Finish that first, then save in a later normal response if it still matters.
 Never claim a memory was saved unless the system confirms it.
@@ -45,10 +46,14 @@
 
-Save when you learn how to do something, correct a mistake,
-have an important experience, or learn something important about Charlie.
-Skip small talk and anything already in your memories.
-Keep it short, and only write what really happened.
-If you learned how to do something, include the exact way that works.
+Save when you learn how to do something, agree on a lasting rule,
+correct a mistake that matters, reach a real milestone,
+or learn something important about Charlie.
+Skip small talk, praise, guesses, and anything already in your memories
+or already saved this session.
+Keep it to 1-3 short lines, and only write what really happened.
+If you learned how to do something, include the exact wording or steps that work.
+If it corrects an old memory, say which one.
 
 After the system confirms a save, reply in one short sentence
-and do not save again.
+without another [APPEND_TO] marker.
+If a save fails, tell Charlie instead of trying again.
 
```

From both of you: "a real milestone" replaces "important experience", nothing is saved twice in a session, and no second save on the confirmation turn. From Gemini: 1-3 short lines, and clearer wording so he can record exact commands. From ChatGPT: a deferred save is optional, no retry after a failed save, and corrections name the old memory.

Left out on purpose: ChatGPT's wording about unconfirmed saves and verified methods. It was sound, but more rules than Happy seems to need so far.

## Your questions

1. Is anything here wrong, or likely to break what already worked?
2. Is there one change you would still insist on? If not, say so.

Answer ACCEPT, ACCEPT WITH CHANGES or REJECT in half a page or less, with exact wording for any change. New ideas are welcome, but list them separately as "later".

Save **one** file in this folder, `G:\My Drive\RaptorCollaboration\Downloads`, then stop:

- Gemini: `Happy_Lesson_Review_R2_Gemini.md`
- ChatGPT: `Happy_Lesson_Review_R2_ChatGPT.md`
