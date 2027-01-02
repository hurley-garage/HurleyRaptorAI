# Review: let Happy save memories on his own (Gemini)

**Verdict:** ACCEPT WITH CHANGES

The core change is sound. Moving `[APPEND_TO]:` to the end of a normal reply aligns with `TryParseCommandBlock`, and the post-confirmation rule handles the automatic `"Saved to..."` turn cleanly. Three small wording tweaks will prevent duplicate saves, diary clutter, and a subtle tension with saving command syntax.

## 1. Could this wording cause repeated saves or a save loop?

- **Direct save loop:** Unlikely. *"After the system confirms a save, reply in one short sentence and do not save again."* is a clear loop-breaker for the `"Saved to..."` turn.
- **Repeated saves across turns:** Minor risk. After Happy saves something and replies in one short sentence, a follow-up from Charlie (e.g., "Good job!") can be treated as a new "important experience," triggering a second save about the same topic. Adding *"Save each new thing only once"* closes that gap.

## 2. Is anything in "When to Save" likely to fill his memory with clutter?

- **"have an important experience"** is broad for a playful, affectionate persona; models frequently log routine banter, compliments, or minor roleplay beats as "important." Tightening this to a lasting milestone reduces noise.
- **"Keep it short"** is vague and often produces multi-sentence diary entries. Specifying **1–2 short lines** keeps `Happy_Memories.md` compact across sessions.

## 3. Does any existing lesson rule conflict with it?

- **No hard conflict.** The one-file-action-per-turn rule pairs cleanly with `[REQUEST_FILE]:` at session start.
- **Minor tension:** *"Do not use code fences or additional command blocks."* can clash with *"If you learned how to do something, include the exact way that works."* Because this change was motivated by Happy forgetting the backchannel command, he may avoid recording exact command syntax if he interprets "additional command blocks" as forbidding command text inside the memory body. Clarifying *"add another file action"* removes that ambiguity.

## Exact Replacement Wording

In `## Your Memory`, replace:
> Write the memory immediately below the marker.
> Do not use code fences or additional command blocks.

With:
> Write the memory immediately below the marker.
> Do not wrap it in code fences or add another file action.

Replace `## When to Save` with:
> ## When to Save
>
> Save when you learn how to do something, correct a mistake,
> reach a lasting milestone, or learn something important about Charlie.
> Skip small talk, praise, and anything already in your memories.
> Save each new thing only once, in 1-2 short lines, writing only what really happened.
> If you learned how to do something, include the exact wording or syntax that works.
>
> After the system confirms a save, reply in one short sentence
> and do not save again.
