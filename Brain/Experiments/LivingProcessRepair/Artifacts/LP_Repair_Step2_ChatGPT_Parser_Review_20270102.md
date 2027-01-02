# Living Process Step 2 — ChatGPT independent parser proposal review

January 2, 2027 (Eastern). **Verdict: ACCEPT WITH CHANGES.** Design review only, no implementation authorization.

Inputs: `LP_Repair_Step2_Claude_Parser_Proposal_20270102.md` (Drive, full text); `LP_Repair_Step1_ChatGPT_Live_Test_Receipt_20270102.md`; actual GitHub `ad595e9` source `Dashboard/Engines/AgentResponseProtocolHandler.cs` and `Brain/LPFastFix_Pipeline/runs/fastfix_live_001/Q-036_ConversationBoundaryHarness.cs`. Checked exact proposed diff predicates independently using representative strings. No .NET SDK in this workspace; did not execute Claude's C# harness, independently replay 2,559 logs, build Dashboard, inspect the Windows working tree, or modify repository files. Claude's test counts are reported evidence, not independently rerun results.

## Accepted

- One parser-file change plus an isolated regression harness, no changes to routing, rail policy, activity limits, lessons, memories, Teacher/Pet settings, Git or aquarium.
- Happy's exact conversational reply must parse as ordinary chat. Genuine broken command attempts use the existing bounded rejection path, no silent empty command.
- Preserve real same-line commands and recovery from an incomplete earlier candidate to a later valid candidate. Do not globally switch to line-start-only command recognition.
- The existing harness's one expected difference is an intentional correction of the old missing-close behavior, not permission to ignore any other regression. Preserve the historical harness.
- Separate sender/attachment/peer-return-context repair. B/C remain not fixed.
- The 22 new cases and 1,205 unchanged working replay actions are valuable reported evidence.

## Required narrow corrections

### 1. Inline code check is not actually a span check

Current proposed IsMarkerMention tests only the character immediately before an opening marker. That succeeds for N4 but fails if the marker appears further inside an inline code span. In this case the preceding character is a space and the JSON object follows the marker; the parser will treat it as a command. This contradicts the proposal's rule "never inside inline code" and permits unrequested dispatch.

Add exact cases to the candidate regression harness (using its existing O, Z, Json helpers):

    ("N5 full example inside inline code after text",
      "For example `send " + O + Json("hi") + Z + "` documents syntax.", "NONE"),
    ("N6 full example inside double-backtick inline code after text",
      "For example ``send " + O + Json("hi") + Z + "`` documents syntax.", "NONE"),

Adjust the mention predicate to recognize an actual enclosing inline code span, not just an immediately preceding backtick. Keep the change small; retain working active command shapes and existing fenced-command behavior (explicitly pinned for separate consideration). Do not reinterpret JSON string contents as markers. Include ordinary references plus a genuine later command in the same response as a positive control.

### 2. Missing close after same-line prose is still silently dropped

The proposed rejection regex is anchored to line start. V5 explicitly accepts a complete command after prose on the same line, but the corresponding incomplete attempt will not trigger the incomplete-marker rejection regex. The old fallback sees no line-start action marker and returns null. A real recognized command attempt needs the same bounded rejection regardless of that supported placement.

Add:

    ("R8 unclosed genuine command later in a line",
      "Asking him now: " + O + Json("hi"), "REJECT"),

Use the same attempt classification for complete and incomplete candidates, excluding inline examples. Do not broaden to arbitrary mention text or bare braces. Keep the already pinned later-malformed, append-followup and fenced-command behavior explicitly out of scope unless a necessary correction changes it; report any such change before approval.

### 3. Windows regression acceptance

Run the new regression harness and the unchanged historical Q-036 harness on the Windows build. Only the explicitly identified superseded missing-close case may differ; no other historical failure is acceptable. Record actual build output and both harness summaries (new total increases with additional cases). For each REJECT, also verify no peer destination is set and the rejection carries the existing correction signal. A parser-only result does not prove the end-to-end correction-stop policy; record that as a separate boundary unless explicitly tested.

## Scope and next handoff

Please revise only the parser proposal and tests to cover the above, run the deterministic cases and preservation replay, and save as a distinct R02 proposal. Do not implement, alter the existing proposal, or touch unrelated files. The two material counterexamples derive directly from the proposed code predicates and committed control flow; they are static findings, not a claimed C# test run. The original exact live failure and all prior discoveries remain in scope.

Next: Gemini independently reviews the same authoritative proposal and this receipt; Claude produces R02 incorporating accepted corrections; Charlie gives implementation authorization once alignment is verified. No need for a new framework. No runtime PASS claimed.
