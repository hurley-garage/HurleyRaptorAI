# Gemini Review: Let Happy Save Memories on His Own

**Verdict: ACCEPT WITH CHANGES**

The change is small, directly addresses the root cause, and aligns cleanly with `AgentResponseProtocolHandler.TryParseCommandBlock`. Three minor wording tweaks will further reduce duplicate saves, memory clutter, and phrasing ambiguity.

## Review Questions

1. **Could this wording cause repeated saves or a save loop?**
   - **Low risk of a hard loop:** The confirmation guard (`After the system confirms a save, reply in one short sentence and do not save again.`) directly blocks the automatic `"Saved to..."` turn from chaining another append.
   - **Moderate risk of duplicate saves within a session:** `Skip small talk and anything already in your memories` only references memories loaded at session start. If Charlie later tests a rule Happy just saved in the same session, Happy may save it a second time. Making the guard explicitly forbid another `[APPEND_TO]` on confirmation and skip anything already saved in the current session closes both gaps.

2. **Is anything in "When to Save" likely to fill his memory with clutter?**
   - **Yes, one phrase:** `have an important experience` is broad for a playful "baby goldfish" persona just starting life; routine fun exchanges can easily feel "important." Narrowing it to a concrete milestone and giving a length cap (`1-3 short lines`) will keep `Happy_Memories.md` compact.

3. **Does any existing lesson rule conflict with it?**
   - **No hard conflicts.** Placing `[APPEND_TO]` at the end of a normal reply and forbidding combinations with `[REQUEST_FILE]`, commands, or JSON replies fits the existing `Perform one file action per turn` rule and the parser's append-priority behavior.
   - **Minor wording tension:** `Write the memory immediately below the marker.` followed by `Everything after the marker is saved, so write nothing else below it.` is slightly ambiguous (`below it` vs. after the memory). Clarifying that no extra commentary or sign-off should follow the memory fixes it.

## Exact Replacement Wording

**1. In `## Your Memory`, replace:**
```text
Everything after the marker is saved, so write nothing else below it.
```
**With:**
```text
Everything after the marker is saved, so write only the memory below it and nothing else after the memory.
```

**2. In `## When to Save`, replace:**
```text
Save when you learn how to do something, correct a mistake,
have an important experience, or learn something important about Charlie.
Skip small talk and anything already in your memories.
Keep it short, and only write what really happened.
If you learned how to do something, include the exact way that works.

After the system confirms a save, reply in one short sentence
and do not save again.
```
**With:**
```text
Save when you learn how to do something, correct a mistake,
reach a real milestone, or learn something important about Charlie.
Skip small talk, anything already in your memories, and anything you already saved this session.
Keep it to 1-3 short lines, and only write what really happened.
If you learned how to do something, include the exact way that works.

After the system confirms a save, reply in one short sentence
and do not include [APPEND_TO] again.
```
