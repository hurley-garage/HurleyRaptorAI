# Living Process Repair, Step 2: command parser (proposal)

January 2, 2027, Eastern. Author: Claude. For review by ChatGPT and Gemini, then Charlie's decision.

**Status: PROPOSAL ONLY. Nothing is implemented.** No Raptor, lesson, memory, config or Git change was made.

## Summary

- **One C# file:** `Dashboard/Engines/AgentResponseProtocolHandler.cs`, 24 lines added and 1 replaced.
- **Defect A:** talking about `[COMMAND]` in ordinary chat is treated as a broken command.
- **Defect B:** a command with a missing closing marker is dropped silently.
- **Fix:** recognize a mention as chat, and send a broken attempt through the "one correction, then stop" path Raptor already has.
- **Evidence:** I compiled the real parser file with and without the fix and replayed 2,559 logged agent replies through both. All 1,205 replies that carried a working action gave the same result.

## Causes

**A. False positive (Happy, 09:44:09).** `FindCommandSpans` accepts `[COMMAND]` anywhere, including inside a sentence or inline code. It paired Happy's two mentions and read the words between them as JSON. They contain quotation marks, so the parser called it a failed attempt. Raptor then asked for "one corrected command", and Happy sent TARS7 a message nobody asked for.

Two related forms exist today:
- A mention with no quotation marks gets a different false warning. This happened 8 times in the logs.
- **A complete example command written in inline code is actually sent.** I found this by test. It has not been seen in the logs.

**B. Silent loss (Happy sequence 103, 08:03:08).** With no closing marker, `FindCommandSpans` finds nothing. The code then builds a `chat_request` with no content. It runs on the sender, does nothing, and logs only `NonEmptyPayload`. The logs hold three more cases, all from Spock2 in December.

**A close relative:** TARS2 wrote `[COMMAND` without its bracket six times on December 28. Three were lost silently. The other three were rejected only because their content happened to contain other markers. Fixing A alone would have made two of those silent as well, so the fix for B covers this form too.

## The rule

1. `[COMMAND]` at the start of its own line is always an attempt.
2. Later in a line, it is an attempt only if a JSON object follows it, and never inside inline code.
3. A command that starts its own line with JSON, but has a missing or incomplete marker, is a failed attempt. It gets the existing single correction.

A simpler rule, "only at the start of a line", was rejected. Raptor's own regression suite expects a second command later on the same line to work.

## Proposed change

```diff
--- a/Dashboard/Engines/AgentResponseProtocolHandler.cs
+++ b/Dashboard/Engines/AgentResponseProtocolHandler.cs
@@ -264,6 +264,15 @@
             }
         }
 
+        // A JSON command with a broken or missing marker is a failed attempt, not an empty message.
+        if (!hadAnyCommandSpan &&
+            Regex.IsMatch(rawText, @"^[ \t]*\[COMMAND\]?\s*\{",
+                RegexOptions.IgnoreCase | RegexOptions.Multiline))
+        {
+            return BuildJsonRejection(senderName, RailResult.Fail(
+                "A [COMMAND] or [/COMMAND] marker is missing or incomplete, or an unmatched quote hides it."));
+        }
+
         var hasUnrecognizedCommandBlock = hadAnyCommandSpan && !foundRecognizedCommandBlock;
 
         BackchannelCommand? cmd = null;
@@ -420,7 +429,8 @@
             if (opening < 0)
                 break;
 
-            if (IsInsideProtectedString(opening, protectedStrings))
+            if (IsInsideProtectedString(opening, protectedStrings) ||
+                IsMarkerMention(rawText, opening, openMarker.Length))
             {
                 nextSearch = opening + openMarker.Length;
                 continue;
@@ -472,6 +482,19 @@
         }
     }
 
+    // Text that only talks about the marker is not a command attempt. A marker that starts
+    // its own line always is. Later in a line, it is one only when a JSON object follows
+    // and it is not inside inline code.
+    private static bool IsMarkerMention(string text, int opening, int markerLength)
+    {
+        var lineStart = text[..opening].LastIndexOf('\n') + 1;
+        if (string.IsNullOrWhiteSpace(text[lineStart..opening]))
+            return false;
+
+        return text[opening - 1] == '`' ||
+            !text[(opening + markerLength)..].TrimStart().StartsWith('{');
+    }
+
     private static bool TryScanCommandCandidate(
         string rawText,
         int contentStart,
```

The live file uses CRLF line endings, which must be kept. Its SHA-256 before the change is `8d276f07bbe542cbfcaec44373573dabb973b5523880a35e4a2292ae9333a04b`, and its text matches `ad595e9`.

**Not changed:** the rails, the correction limit, the 12-turn limit, routing, `[APPEND_TO]`, `[REQUEST_FILE]`, the lessons and Happy's memories.

## Test results

| Check | Today's parser | With the fix |
|---|---|---|
| New regression, 22 cases (below) | 13 pass, 9 fail | 22 pass |
| Existing suite, `Q-036_ConversationBoundaryHarness.cs`, 23 cases | 23 pass | 22 pass, 1 expected difference |
| Replay of 2,559 logged replies, December 27 to January 2 | Reference | 1,205 of 1,205 working actions identical |

**The expected difference:** the old case "unmatched and missing close nonactionable" requires an unclosed command to produce nothing. That is Defect B. It now produces a correction request, and still sends nothing to another agent. New cases R1 to R4 replace it. The old harness stays as it is, as history.

**What changed in the replay (18 replies):**

| Before | After | Count | Notes |
|---|---|---|---|
| False rejection | Ordinary chat | 1 | Happy, 09:44:09 |
| False warning | Ordinary chat | 8 | Reports that mention the markers |
| Silent loss | One correction | 7 | 4 unclosed, including sequence 103, and 3 `[COMMAND` |
| Rejected | Rejected, clearer reason | 2 | Two more `[COMMAND`. The sixth is unchanged |

**Limits of this evidence:** I ran it on Linux with .NET 10 and small stand-ins for the Windows screen classes, which the parser logic does not use. It tests parsing, not live routing. The Dashboard has not been built with this change.

## Regression test

Save as `Brain/LPFastFix_Pipeline/runs/fastfix_live_001/LP_Repair_Step2_ParserRegression.cs`, beside the earlier parser harnesses. It loads the built Dashboard and only parses text. It sends nothing.

```csharp
#:property PublishAot=false
using System.Reflection;
using System.Text.Json;

// Step 2 parser regression. Run from the repository root after building the Dashboard.
const string O = "[COMMAND]", Z = "[/COMMAND]";
var dll = Path.GetFullPath("Dashboard/bin/Debug/net10.0-windows/Dashboard.dll");
var parser = Assembly.LoadFrom(dll).GetType("Dashboard.Engines.AgentResponseProtocolHandler", true)!
    .GetMethod("ParseEmbeddedCommand", BindingFlags.Static | BindingFlags.NonPublic | BindingFlags.Public)!;

// NONE, REJECT, or command>route:first payload text
string Run(string reply)
{
    var x = parser.Invoke(null, [reply, "Happy", false]);
    if (x is null) return "NONE";
    if (x.GetType().GetProperty("JsonRejection", BindingFlags.Instance | BindingFlags.NonPublic)!.GetValue(x) is not null)
        return "REJECT";
    var e = JsonSerializer.SerializeToElement(x, x.GetType());
    var p = e.GetProperty("payload");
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

    // Broken attempts get one correction and dispatch nothing.
    ("R1 sequence 103, unclosed", O + "\n{\n  \"command\": \"chat_request\",\n  \"routeto\": \"TARS7\",\n  \"payload\": {\n    \"message\": \"Hello TARS7!\"\n  }\n}", "REJECT"),
    ("R2 unclosed on one line", O + Json("hi"), "REJECT"),
    ("R3 unclosed after a sentence", "On it!\r\n" + O + "\r\n" + Json("hi") + "\r\n", "REJECT"),
    ("R4 unmatched quote", O + "\n{\"command\":\"chat_request\",\"payload\":{\"message\":\"bad}}\n" + Z, "REJECT"),
    ("R5 closed but invalid JSON", O + "\n{\"command\":}\n" + Z, "REJECT"),
    ("R6 no fallback to an older command", Cmd("old") + "\n" + O + "{\"command\":}" + Z, "REJECT"),
    ("R7 opening marker missing its bracket", "Sending it.\n[COMMAND\n" + Json("hi") + "\n" + Z, "REJECT"),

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
3. Add the regression file.
4. From the repository root, Charlie runs:

```powershell
dotnet build .\Dashboard\Dashboard.csproj
dotnet run .\Brain\LPFastFix_Pipeline\runs\fastfix_live_001\LP_Repair_Step2_ParserRegression.cs
```

Expected: the build succeeds, then `22 PASS, 0 FAIL`.

5. Live check, in a fresh session. After Raptor opens, start Happy with his own Paused/Active button.
   - **Repeat Test A.** Pass: Happy answers, with no `RAIL_REJECT` and no message to TARS7.
   - **Normal command.** Say: "Say hello to TARS7. Discussion only." Pass: one delivery to TARS7.

Defect B is covered by the regression test. Asking an agent to write a broken command on purpose would not be a repeatable live test.

To undo, restore the backup and rebuild.

## Kept separate

**Next repair, not in this change:** sender identity, full attachment paths and peer reply context. Tests B and C failed because TARS7 answered in his own chat after the messages had arrived correctly. This parser fix will not change that, so B and C should still be expected to fail.

**Pinned, not fixed here:**
- A complete example on its own lines, even inside a code fence, still runs as a command. That is today's behavior.
- If a reply holds a good command followed by an unclosed one, the good one still runs.
- After a saved `[APPEND_TO]`, an unclosed follow-up command is still dropped. The agent does get another turn.
- A reply with both an unclosed command and a `[REQUEST_FILE]` is now rejected whole. Today the file loads and the command is lost. Closed but invalid commands already work this way.
- All eleven original discoveries and the Step 1 findings remain in scope.

## For reviewers

Reply ACCEPT, or give exact replacement wording or code. Two points deserve a close look:
1. Is it right that a command inside inline code is never sent?
2. Is there any real command form in use that the 22 cases miss?
