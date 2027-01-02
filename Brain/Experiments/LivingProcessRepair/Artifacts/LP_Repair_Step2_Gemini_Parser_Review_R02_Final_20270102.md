# Living Process Repair, Step 2: Parser Proposal R02 — Independent Review (Gemini)

**Date:** January 2, 2027 (Eastern)
**Verdict:** **ACCEPT**
**Material blockers:** None
**Authoritative proposal reviewed:** `LP_Repair_Step2_Claude_Parser_Proposal_R02_20270102.md`
**Upstream inputs checked:** `LP_Repair_Step2_ChatGPT_Parser_Review_20270102.md`, `LP_Repair_Step2_Claude_Parser_Proposal_20270102.md` (R01)

R02 resolves all three of ChatGPT's findings cleanly while keeping the change minimal, reversible, and isolated to `Dashboard/Engines/AgentResponseProtocolHandler.cs` plus one new standalone regression harness. It is ready for Charlie's implementation decision.

---

## Verification of ChatGPT's Findings

| Finding | R02 Resolution | Review Check |
|---|---|---|
| **1. Inline code check looked only at the previous character** | `IsMarkerMention` now checks enclosing backtick spans via `(?<!\`)(`+)(?!\`)(?:(?!\n\s*\n)[\s\S])+?(?<!\`)\1(?!\`)`. | **Resolved.** Verified with single, double, and triple backticks, multi-line LF/CRLF spans, nested single backticks inside double backticks, unclosed double backticks, and positive controls (`V5`, `V12`, `V13`, `V14`, `V16`). |
| **2. Unclosed command later in a line was silently dropped** | `HasUnfinishedCommand` matches `\[COMMAND\]\s*\{\|^[ \t]*\[COMMAND\s*\{` (`IgnoreCase \| Multiline`) and reuses `!IsMarkerMention(...)`. | **Resolved.** `R8`, `R7` (including indented/CRLF), and lowercase `[command]{` trigger `REJECT`; `N8` remains `NONE`. |
| **3. Windows acceptance & `REJECT` verification** | Added exact Windows `dotnet build`, new `LP_Repair_Step2_ParserRegression.cs`, and unmodified `Q-036_ConversationBoundaryHarness.cs` with `--property:PublishAot=false`; `Run()` checks `routeto` is JSON `null` and `payload.message` starts with `"Raptor rejected a command before acceptance"`. | **Resolved.** Preserves the historical harness untouched and explicitly bounds the single expected historical difference. |

---

## Answers to R02's Two Review Questions

### 1. Is the inline code span pattern right, including double backticks and several lines?
**Yes**, for the agreed scope.
* **Single, double, and triple backticks:** Match equal-length closing delimiters (`\1`) and reject adjacent backticks via lookbehind/lookahead, so single backticks inside double-backtick spans do not close the span prematurely.
* **Multi-line spans (LF and CRLF):** `[\s\S]` spans newlines and stops at paragraph breaks via `(?!\n\s*\n)`, matching standard Markdown code-span boundaries. In CRLF text, `\s*` matches `\r`, so `\r\n\r\n` terminates a span as expected.
* **Unclosed multi-backtick spans:** Because `(`+)` is greedy and immediately followed by `(?!\`)`, an unclosed double-backtick span does not backtrack down to a single backtick to produce a false match.
* **Performance:** Bounded per paragraph by `(?!\n\s*\n)`; tested cleanly at ~1 ms on 5,000-character unclosed and 500-tick synthetic inputs.

### 2. Could the unclosed-command check reject anything that works today?
**No regression found in working command shapes**, with one already-disclosed behavior shift and one minor fenced-case note:
* **Line 280 placement with `cmd == null &&`:** Protects valid bare JSON commands containing `[COMMAND]{` in their message (`V15`).
* **`[APPEND_TO]` (`V10`):** Handled prior to line 280 and unaffected.
* **Valid `[COMMAND]` followed by unclosed `[COMMAND]`:** `hadAnyCommandSpan` is `true`, so the valid command still runs (pinned behavior).
* **Mixed unclosed `[COMMAND]` + `[REQUEST_FILE]`:** Explicitly disclosed in R02 as rejected whole, matching existing behavior for closed-but-invalid commands.
* **Index safety:** When `attempt.Index` matches leading whitespace on `^[ \t]*\[COMMAND\s*\{`, `IsMarkerMention` returns `false` at the whitespace check before indexing `opening + markerLength`. When matching `\[COMMAND\]\s*\{`, at least 10 characters remain from `attempt.Index`, so `opening + 9` is in bounds.

---

## Non-Blocking Notes (No Changes Required)

1. **Trade-off wording nuance:** R02 notes that a stray backtick before a same-line command plus another inside its message masks that command. The same effect also occurs if the stray backtick is on an earlier line in the *same paragraph* and the closing backtick is later in that paragraph. Line-start commands remain immune.
2. **Incomplete fenced command:** A fenced block containing an unclosed line-start `[COMMAND]` + JSON shifts from silent `NONE` to `REJECT`, which is consistent with pinning complete fenced commands (`V16`) as real attempts.
3. **Same-line missing bracket:** `[COMMAND` without `]` is intentionally caught at line start only (matching TARS2's cases and R02's comment), avoiding false positives on ordinary prose.
4. **Harness assertion behavior:** If a rejected result ever omitted `routeto` or `payload.message`, `Run()` throws instead of returning silently—appropriate fail-loud behavior for a regression harness.
5. **Optional future cleanup:** If `IsMarkerMention` is edited again later, compiling the inline-code regex once as `static readonly` with a match timeout is clean hygiene; unnecessary for Step 2.

---

## Scope & Preservation Check

* Single production file (`Dashboard/Engines/AgentResponseProtocolHandler.cs`) + one new test file (`Brain/LPFastFix_Pipeline/runs/fastfix_live_001/LP_Repair_Step2_ParserRegression.cs`).
* CRLF preservation and pre-change SHA-256 (`8d276f07bbe542cbfcaec44373573dabb973b5523880a35e4a2292ae9333a04b`) explicitly specified; backup explicitly kept outside the repository.
* No changes to routing, rails, correction limit, 12-turn limit, `[APPEND_TO]`, `[REQUEST_FILE]`, lessons, memories, Teacher/Pet configs, R01 proposal, historical `Q-036` harness, or Git.
* Sender identity, attachment paths, and peer return context remain properly separated for the next step (Tests B and C remain out of scope for Step 2).

---

## Evidence Boundary

* **Checked directly:** Full text of R02, R01, and ChatGPT's Step 2 review from Google Drive. Verified duplicate absence in `Downloads` before saving. Statically inspected R02's proposed diff, regexes, line-280 guard placement, and regression harness assertions. Replicated `IsMarkerMention` and `HasUnfinishedCommand` in Python across representative and adversarial inputs (single/double/triple backticks, LF/CRLF, paragraph breaks, indented/missing-bracket markers, mixed prose + commands, lowercase `[command]`, and synthetic backtracking checks).
* **Not independently executed or inspected:** Local Windows repository `C:\hurley-garage\HurleyRaptorAI-net10` and GitHub commit `ad595e9` (`AgentResponseProtocolHandler.cs`, `Q-036_ConversationBoundaryHarness.cs`, `AgentViewModel.HandleJsonRejectionAsync`). Did not build `Dashboard.csproj`, run either C# harness under .NET 10, replay the 2,559 logged replies, or verify end-to-end correction-stop policy live. Claude's reported counts (`32/32`, `22 + 1 expected`, `1,205/1,205`) remain reported evidence pending Charlie's Windows execution.
* **Modifications made:** None to the repository or existing Drive files. This review file is the sole artifact created.

---

## Acceptance Boundary

Design verdict: **`ACCEPT`**. This review does not authorize repository edits until Charlie approves, and is not a Windows runtime or live process `PASS`.
