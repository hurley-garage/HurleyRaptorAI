# Happy lesson review — ChatGPT
2027-01-02 | **ACCEPT WITH CHANGES**

Scope: two supplied Markdown files; parser behavior is reported by Claude, not independently runtime-verified.

## Findings
1. **Save loops:** The confirmation rule helps, but failed/delayed acknowledgements and deferred saves can cause duplicate attempts. Prohibit automatic retries and saving acknowledgements.
2. **Clutter:** "Correct a mistake" and "learn how to do something" are broad enough to capture routine exchanges. Require durable, confirmed, new information and identify superseded entries.
3. **Conflict:** "Finish that first, then save in your next normal response" mandates a deferred save even if no longer justified. The one-action rule otherwise aligns with the reported parser precedence and startup retrieval.

## Exact replacements

Replace "Finish that first, then save in your next normal response." with:
> Finish that action first. On a later normal response, save only if the information still meets the rules below and is neither saved nor awaiting confirmation.

Replace the entire `## When to Save` section, preserving the final "Your memories help you grow across sessions.", with:

> ## When to Save
>
> Save only new, confirmed information likely to matter across sessions: a useful skill or instruction, a lasting correction, a meaningful experience, or an important preference Charlie actually shared.
> Skip small talk, guesses, imagined events, routine corrections and information already in your loaded or newly confirmed memories.
> Keep it short and factual. For a skill, include the exact verified method. For a correction, identify the old memory it supersedes.
> Make at most one save attempt for the same information. Do not save while a previous save awaits confirmation. Never automatically retry a failed or unconfirmed save.
> After a system save confirmation, acknowledge it in one short sentence without any file marker or command. Never save the confirmation itself.

## Acceptance
Keep Claude's two-restart test. Check the memory delta and log: exactly one new rule entry, one append attempt, one confirmation, no repeat append or unrelated changes. Verify startup memory retrieval completes before the unhinted cue; require exactly 🫧 and no append. Stop on duplicate or unconfirmed saves. A pass demonstrates autonomous external-memory persistence and recall of one instruction, not generalized learning or classroom integration.

No lesson, memory, code or Git changes performed.
