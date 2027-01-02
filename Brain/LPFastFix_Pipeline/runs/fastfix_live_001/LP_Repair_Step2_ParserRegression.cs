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
