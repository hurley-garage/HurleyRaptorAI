# Living Process Repair, Step 2: command parser (proposal R02)

January 2, 2027, Eastern. Author: Claude. For independent review by Gemini, then Charlie's decision.

**Status: PROPOSAL ONLY. Nothing is implemented.** This replaces `LP_Repair_Step2_Claude_Parser_Proposal_20270102.md` (R01), which is kept unchanged as history.

## Summary

- **One C# file:** `Dashboard/Engines/AgentResponseProtocolHandler.cs`, 32 lines added and 1 replaced, plus one regression test file.
- **Defect A:** talking about `[COMMAND]` in ordinary chat is treated as a broken command.
- **Defect B:** a command with a missing closing marker is dropped silently.
- **Fix:** recognize a mention as chat, and send a broken attempt through the "one correction, then stop" path Raptor already has.
- **Result:** 32 of 32 regression cases pass. All 1,205 working actions in the log replay are unchanged.

## ChatGPT's findings, all accepted

| Finding | R01 result when tested | R02 |
|---|---|---|
| 1. The inline code check looked only at the character before the marker | Confirmed. N5 and N6 both sent a message | It now checks for a real enclosing code span. N5 and N6 pass |
| 2. An unclosed command later in a line was still lost | Confirmed. R8 gave nothing | Complete and incomplete attempts now use the same rule. R8 passes |
| 3. Windows acceptance needs both harnesses, and each REJECT needs checking | Not covered | Steps are below. Every REJECT case now also checks that no destination is set and that the existing correction request is present |

Testing finding 1 showed a third hole in R01: an example in inline code that runs over several lines was also sent. N7 covers it.

## Causes

**A. False positive (Happy, 09:44:09).** `FindCommandSpans` accepts `[COMMAND]` anywhere. It paired Happy's two mentions and read the words between them as JSON. Raptor then asked for "one corrected command", and Happy sent TARS7 a message nobody asked for. Mentions without quotation marks get a different false warning, seen 8 times in the logs. A complete example in inline code is actually sent. That was found by test and has not been seen in the logs.

**B. Silent loss (Happy sequence 103, 08:03:08).** With no closing marker, `FindCommandSpans` finds nothing. The code builds a `chat_request` with no content, which does nothing. The logs hold three more cases from Spock2. TARS2 also wrote `[COMMAND` without its bracket six times on December 28, and three of those were lost silently.

## The rule

1. `[COMMAND]` at the start of its own line is always an attempt.
2. Later in a line, it is an attempt only if a JSON object follows it and it is not inside an inline code span.
3. An attempt with JSON but a missing or incomplete marker gets the existing single correction. This now applies wherever rule 1 or 2 accepts the marker.

## Proposed change

```diff
--- a/Dashboard/Engines/AgentResponseProtocolHandler.cs
+++ b/Dashboard/Engines/AgentResponseProtocolHandler.cs
@@ -280,6 +280,13 @@
             }
         }
 
+        // A JSON command with a broken or missing marker is a failed attempt, not chat or an empty message.
+        if (cmd == null && !hadAnyCommandSpan && HasUnfinishedCommand(rawText))
+        {
+            return BuildJsonRejection(senderName, RailResult.Fail(
+                "A [COMMAND] or [/COMMAND] marker is missing or incomplete, or an unmatched quote hides it."));
+        }
+
         // Conversation alone must not enter the legacy command parser.
         if (cmd == null && !hasUnrecognizedCommandBlock &&
             !Regex.IsMatch(rawText,
@@ -420,7 +427,8 @@
             if (opening < 0)
                 break;
 
-            if (IsInsideProtectedString(opening, protectedStrings))
+            if (IsInsideProtectedString(opening, protectedStrings) ||
+                IsMarkerMention(rawText, opening, openMarker.Length))
             {
                 nextSearch = opening + openMarker.Length;
                 continue;
@@ -472,6 +480,29 @@
         }
     }
 
+    // Text that only talks about the marker is not a command attempt. A marker that starts
+    // its own line always is. Later in a line, it is one only when a JSON object follows
+    // and it is not inside an inline code span.
+    private static bool IsMarkerMention(string text, int opening, int markerLength)
+    {
+        var lineStart = text[..opening].LastIndexOf('\n') + 1;
+        if (string.IsNullOrWhiteSpace(text[lineStart..opening]))
+            return false;
+
+        if (!text[(opening + markerLength)..].TrimStart().StartsWith('{'))
+            return true;
+
+        // An inline code span closes with the same number of backticks, before any blank line.
+        return Regex.Matches(text, @"(?<!`)(`+)(?!`)(?:(?!\n\s*\n)[\s\S])+?(?<!`)\1(?!`)")
+            .Any(span => span.Index < opening && opening < span.Index + span.Length);
+    }
+
+    // Also covers "[COMMAND" without its bracket, but only at the start of a line.
+    private static bool HasUnfinishedCommand(string text) =>
+        Regex.Matches(text, @"\[COMMAND\]\s*\{|^[ \t]*\[COMMAND\s*\{",
+                RegexOptions.IgnoreCase | RegexOptions.Multiline)
+            .Any(attempt => !IsMarkerMention(text, attempt.Index, "[COMMAND]".Length));
+
     private static bool TryScanCommandCandidate(
         string rawText,
         int contentStart,
```

The live file uses CRLF line endings, which must be kept. I rechecked it today: its SHA-256 is still `8d276f07bbe542cbfcaec44373573dabb973b5523880a35e4a2292ae9333a04b`, and its text matches `ad595e9`.

**Not changed:** routing, rails, the correction limit, the 12-turn limit, `[APPEND_TO]`, `[REQUEST_FILE]`, lessons, memories, Teacher and Pet settings, and Git.

## Test results

| Check | Today's parser | R01 | R02 |
|---|---|---|---|
| New regression, 32 cases | 19 pass, 13 fail | 28 pass, 4 fail | **32 pass** |
| Historical `Q-036_ConversationBoundaryHarness.cs`, unmodified, 23 cases | 23 pass | 22 pass, 1 expected | **22 pass, 1 expected** |
| Replay of 2,559 logged replies | Reference | 1,205 of 1,205 working actions identical | **1,205 of 1,205 identical** |

**The one expected difference** is "unmatched and missing close nonactionable". It requires an unclosed command to produce nothing, which is Defect B. No other historical difference is acceptable.

**Replay changes, 18 replies, the same as R01:**

| Before | After | Count |
|---|---|---|
| False rejection | Ordinary chat (Happy, 09:44:09) | 1 |
| False warning | Ordinary chat | 8 |
| Silent loss | One correction | 7 |
| Rejected | Rejected, clearer reason | 2 |

**Limits of this evidence**
- I ran the real parser file on Linux with .NET 10 and stand-ins for the Windows screen classes. The Dashboard has not been built with this change.
- These tests cover parsing only. They show that a correction request is created. They do not show that Raptor stops after a second failure. That logic is in `AgentViewModel.HandleJsonRejectionAsync`, which this change does not touch.

## Regression test

Save as `Brain/LPFastFix_Pipeline/runs/fastfix_live_001/LP_Repair_Step2_ParserRegression.cs`, beside the earlier harnesses. It only parses text and sends nothing.

```csharp
#:property PublishAot=false
using System.Reflection;
using System.Text.Json;

// Step 2 parser regression. Run from the repository root after building the Dashboard.
const string O = "[COMMAND]", Z = "[/COMMAND]";
var dll = Path.GetFullPath("Dashboard/bin/Debug/net10.0-windows/Dashboard.dll");
var parser = Assembly.LoadFrom(dll).GetType("Dashboard.Engines.AgentResponseProtocolHandler", true)!
    .GetMethod("ParseEmbeddedCommand", BindingFlags.Static | BindingFlags.NonPublic | BindingFlags.Public)!;

// NONE, REJECT, or command>route:first payload text.
// REJECT means no destination is set and the reply carries Raptor's existing correction request.
string Run(string reply)
{
    var x = parser.Invoke(null, [reply, "Happy", false]);
    if (x is null) return "NONE";
    var rejected = false;
    if (x.GetType().GetProperty("JsonRejection", BindingFlags.Instance | BindingFlags.NonPublic)!.GetValue(x) is not null)
        rejected = true;
    var e = JsonSerializer.SerializeToElement(x, x.GetType());
    var p = e.GetProperty("payload");
    if (rejected)
        return e.GetProperty("routeto").ValueKind == JsonValueKind.Null &&
            p.GetProperty("message").GetString()!.StartsWith("Raptor rejected a command before acceptance")
            ? "REJECT" : "REJECT WITH DESTINATION OR WITHOUT CORRECTION";
    string Text(string n) => p.ValueKind == JsonValueKind.Object && p.TryGetProperty(n, out var v) ? v.ToString() : "";
    return $"{e.GetProperty("command")}>{e.GetProperty("routeto")}:{Text("message")}{Text("paths")}{Text("content")}";
}

string Cmd(string msg, string to = "TARS7") => O + "\n" + Json(msg, to) + "\n" + Z;
string Json(string msg, string to = "TARS7") =>
    JsonSerializer.Serialize(new { command = "chat_request", routeto = to, payload = new { message = msg } });
var sent = "chat_request>TARS7:hi";

(string Name, string Reply, string Want)[] cases =
[
    // Talking about the protocol is not a command.
    ("N1 exact 09:44:09 reply",
        "I posed beside my treasure chest with my tail wiggling. My bubbles spelled **“I remembered!”**\n\n" +
        "I corrected that backchannel messages must use one `[COMMAND]` block with one-line JSON containing " +
        "`command:\"chat_request\"`, `routeto` beside `command`, and a nonempty `payload.message` beginning with " +
        "**“Happy”**. I must close with `[/COMMAND]`, send only one command, never message myself, and put nothing after it.", "NONE"),
    ("N2 plain mention", "Open with [COMMAND] and close with [/COMMAND].", "NONE"),
    ("N3 bulleted mention", "- `[COMMAND]` opens it, with \"routeto\"\n- `[/COMMAND]` closes it", "NONE"),
    ("N4 full example in inline code", "For example `" + O + Json("hi") + Z + "` sends a message.", "NONE"),
    ("N5 full example inside inline code after text", "For example `send " + O + Json("hi") + Z + "` documents syntax.", "NONE"),
    ("N6 full example inside double-backtick inline code after text", "For example ``send " + O + Json("hi") + Z + "`` documents syntax.", "NONE"),
    ("N7 inline code across lines", "For example `send " + O + "\n" + Json("hi") + "\n" + Z + "` documents syntax.", "NONE"),
    ("N8 unclosed example inside inline code", "Never send `" + O + Json("hi") + "` without closing it.", "NONE"),

    // Broken attempts get one correction and dispatch nothing.
    ("R1 sequence 103, unclosed", O + "\n{\n  \"command\": \"chat_request\",\n  \"routeto\": \"TARS7\",\n  \"payload\": {\n    \"message\": \"Hello TARS7!\"\n  }\n}", "REJECT"),
    ("R2 unclosed on one line", O + Json("hi"), "REJECT"),
    ("R3 unclosed after a sentence", "On it!\r\n" + O + "\r\n" + Json("hi") + "\r\n", "REJECT"),
    ("R4 unmatched quote", O + "\n{\"command\":\"chat_request\",\"payload\":{\"message\":\"bad}}\n" + Z, "REJECT"),
    ("R5 closed but invalid JSON", O + "\n{\"command\":}\n" + Z, "REJECT"),
    ("R6 no fallback to an older command", Cmd("old") + "\n" + O + "{\"command\":}" + Z, "REJECT"),
    ("R7 opening marker missing its bracket", "Sending it.\n[COMMAND\n" + Json("hi") + "\n" + Z, "REJECT"),

    ("R8 unclosed genuine command later in a line", "Asking him now: " + O + Json("hi"), "REJECT"),

    // Everything that works today still works.
    ("V1 normal command", Cmd("hi"), sent),
    ("V2 normal command, CRLF", Cmd("hi").Replace("\n", "\r\n"), sent),
    ("V3 one-line command", O + Json("hi") + Z, sent),
    ("V4 sentence, then command", "Asking him now.\n\n" + Cmd("hi"), sent),
    ("V5 command later in a line", "Asking him now: " + O + Json("hi") + Z, sent),
    ("V6 mention, then real command", "I will use a `[COMMAND]` block with \"routeto\".\n" + Cmd("hi"), sent),
    ("V7 markers inside the message", Cmd("use [COMMAND] and [/COMMAND]"), "chat_request>TARS7:use [COMMAND] and [/COMMAND]"),
    ("V8 recovery after an unclosed block", O + "{\"command\":\"x\"\n" + Cmd("hi"), sent),
    ("V9 three files in one batch", "[REQUEST_FILE]: \"a.md\"\n[REQUEST_FILE]: \"b.md\"\n[REQUEST_FILE]: \"c.md\"", "load_artifact>:[\"a.md\",\"b.md\",\"c.md\"]"),
    ("V10 marker examples in a saved note", "[APPEND_TO]: \"m.md\"\nUse `[COMMAND]` then `[/COMMAND]`.\n" + O + "{", "append_file>:Use `[COMMAND]` then `[/COMMAND]`.\n" + O + "{"),
    ("V11 ordinary chat", "Hi Charlie!", "NONE"),
    ("V12 inline example, then real command", "For example `send " + O + Json("example") + Z + "` works.\n" + Cmd("hi"), sent),
    ("V13 inline code before a real command on the line", "Using `chat_request` now: " + O + Json("hi") + Z, sent),
    ("V14 inline code inside the message", "Asking now: " + O + Json("read `a.md`") + Z, "chat_request>TARS7:read `a.md`"),
    ("V15 bare JSON command containing a marker", Json("write [COMMAND]{ first"), "chat_request>TARS7:write [COMMAND]{ first"),
    ("V16 fenced command, unchanged and pinned", "```\n" + Cmd("hi") + "\n```", sent),
];

var failed = 0;
foreach (var (name, reply, want) in cases)
{
    var got = Run(reply);
    var ok = got == want;
    if (!ok) failed++;
    Console.WriteLine($"{(ok ? "PASS" : "FAIL")} {name}{(ok ? "" : $" (got {got})")}");
}
Console.WriteLine($"{cases.Length - failed} PASS, {failed} FAIL");
return failed == 0 ? 0 : 1;
```

## If approved

1. Close Raptor. Save a backup of the parser file outside the repository.
2. Apply the change, keep CRLF, and confirm that only the lines above differ.
3. Add the regression file. Leave the historical harness untouched.
4. From the repository root on Windows, Charlie runs:

```powershell
dotnet build .\Dashboard\Dashboard.csproj
dotnet run .\Brain\LPFastFix_Pipeline\runs\fastfix_live_001\LP_Repair_Step2_ParserRegression.cs
dotnet run --property:PublishAot=false .\Brain\LPFastFix_Pipeline\runs\fastfix_live_001\Q-036_ConversationBoundaryHarness.cs
```

Expected: the build succeeds. The first harness ends with `32 PASS, 0 FAIL`. The second shows 22 PASS and one FAIL, "unmatched and missing close nonactionable". Any other FAIL stops the work. The implementation receipt records the build output and both summaries. The extra setting on the last command lets the old harness run as a single file without editing it.

5. Live check in a fresh session. After Raptor opens, start Happy with his own Paused/Active button.
   - **Repeat Test A.** Pass: Happy answers, with no `RAIL_REJECT` and no message to TARS7.
   - **Normal command.** Say: "Say hello to TARS7. Discussion only." Pass: one delivery to TARS7.

To undo, restore the backup and rebuild.

## Kept separate

**Next repair, not in this change:** sender identity, full attachment paths and peer reply context. Tests B and C are not fixed by this and should still be expected to fail.

**Behavior change to note:** a reply with both an unclosed command and a `[REQUEST_FILE]` is now rejected whole. Today the file loads and the command is lost. Closed but invalid commands already work this way.

**Known trade-off:** a command later in a line is read as chat if there is a stray backtick before it and another inside its message. None of the 2,559 logged replies do this. A command on its own line, which is what the lessons teach, is never affected.

**Pinned, unchanged:**
- A complete example on its own lines, even inside a code fence, still runs as a command. V16 records this.
- If a reply holds a good command followed by an unclosed one, the good one still runs.
- After a saved `[APPEND_TO]`, an unclosed follow-up command is still dropped. The agent does get another turn.
- All eleven original discoveries and the Step 1 findings remain in scope.

## For Gemini

Reply ACCEPT, or give exact replacement wording or code. Please check:
1. Is the inline code span pattern right, including double backticks and several lines?
2. Could the unclosed-command check reject anything that works today?
