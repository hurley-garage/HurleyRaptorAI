# Gemini Review: Let Happy Save Memories on His Own

**Verdict:** ACCEPT WITH CHANGES

The diff is minimal, matches `AgentResponseProtocolHandler.cs` (`TryParseCommandBlock`), and directly fixes the Jan 1 failure where Happy forgot an unprompted rule after a reset. Two small wording tightenings in `## When to Save` will prevent diary clutter and remove a minor ambiguity in the loop-breaker line.

## Review Questions

### 1. Could this wording cause repeated saves or a save loop?
- **Save loop:** Low risk. Telling Happy not to save again after the system confirms a save breaks the immediate loop on the automatic `"Saved to..."` turn.
- **Ambiguity / repeat-save edge cases:**
  - `"and do not save again"` can be read literally as "never save again in this session" instead of "do not save again in that confirmation reply."
  - `"anything already in your memories"` does not explicitly cover facts saved earlier in the *current* session (before `Happy_Memories.md` is re-read). If Charlie follows up on the same topic, Happy could append a duplicate entry.

### 2. Is anything in "When to Save" likely to fill his memory with clutter?
- Yes: **`"have an important experience"`**. Combined with Happy's persona ("baby digital goldfish... curious, playful, affectionate"), an LLM will treat routine cute banter as an "important experience," triggering unnecessary saves and extra AI turns.
- **`"Keep it short"`** is open-ended; capping entries at 1–2 short lines keeps `Happy_Memories.md` scannable.

### 3. Does any existing lesson rule conflict with it?
- **No direct conflicts.** Putting `[APPEND_TO]` at the end of a normal reply is compatible with `"Perform one file action per turn"`, and the new rule explicitly forbids combining `[APPEND_TO]` with `[REQUEST_FILE]`, commands, or JSON replies.
- The only minor tension is `"do not save again"` (bottom) versus `"save what you learn on your own"` (top), fixed by scoping the restriction to the confirmation reply.

## Exact Replacement Wording

Replace the `## When to Save` section in `Lesson/Lesson_Pet_Happy.md`:

```markdown
## When to Save

Save when you learn how to do something, agree on a new rule,
correct a mistake, reach a real milestone, or learn something important about Charlie.
Skip small talk and anything already in your memories or already saved in this session.
Keep it to 1-2 short lines, and only write what really happened.
If you learned how to do something, include the exact way that works.

After the system confirms a save, reply in one short sentence
and do not include another [APPEND_TO] in that reply.
```
