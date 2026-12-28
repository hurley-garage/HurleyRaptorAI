# Q-036 - Post-review corrective delta

Date: December 28, 2026
Previous review: Q-036_FinalReviewPackage.md
Repository baseline: 84f03de510f97b741c4dc37fcb64d4f2f2e29f61

Three AI reviews were received on the previous candidate.
Three additional conversation defects were reproduced.
Claude identified a dormant callback attachment-isolation risk.
Only the parser and view-model callback were subsequently changed.
Explicit protocol recognition is preserved; ordinary prose is not a command.
Shared views and monitoring-only rail enforcement remain unchanged.
Live peer forwarding and concurrent UI switching remain unproven.

## Current source hashes
```text
B51042763B5A27A37267316572D6033A92A9496527C90E4E0E031B05684529D5 C:\hurley-garage\HurleyRaptorAI-net10\Dashboard\Engines\AgentResponseProtocolHandler.cs
B48B77925EF4A95FB8AEEB6CF666762B00428304DEBD8949754986F8FC5BF648 C:\hurley-garage\HurleyRaptorAI-net10\Dashboard\ViewModels\AgentViewModel.cs
D3B0AE9DB48B15602DEA0974DC4D07AA0DBB2DFAEDD5CD81F104FC17148FD85A C:\hurley-garage\HurleyRaptorAI-net10\Dashboard\Engines\AgentBackchannelCommandHandler.cs
50D0F9C0ED0BF524BFAC5962AB6B0D57A7EEF116722BD46E69FED4C89B28C768 C:\hurley-garage\HurleyRaptorAI-net10\Dashboard\Engines\Rails\FlightDeckRails.cs
```

## Compiled Dashboard hash
```text
4ABD54D86914F0DDD48700C01F97B336DF031115CAA3536FEB4346DE0976B074 C:\hurley-garage\HurleyRaptorAI-net10\Dashboard\bin\Debug\net10.0-windows\Dashboard.dll
```

## Dashboard/Engines/AgentResponseProtocolHandler.cs
```diff
diff --git "a/C:\\Users\\CHARLI~1\\AppData\\Local\\Temp\\Q036_PostReview_b94ef69b44e34460a9bf85f122050e4e\\AgentResponseProtocolHandler.cs" b/Dashboard/Engines/AgentResponseProtocolHandler.cs
index 837ae2e..92fc4e0 100644
--- "a/C:\\Users\\CHARLI~1\\AppData\\Local\\Temp\\Q036_PostReview_b94ef69b44e34460a9bf85f122050e4e\\AgentResponseProtocolHandler.cs"
+++ b/Dashboard/Engines/AgentResponseProtocolHandler.cs
@@ -50,11 +50,11 @@ public sealed class AgentResponseProtocolHandler
 
         var commandFromBlock = TryParseCommandBlock(rawText, senderName, suppressMarkerRecoveryNudge);
         if (commandFromBlock != null)
             return commandFromBlock;
 
-        var passMatch = Regex.Match(rawText, @"\[PASS:\s*([A-Za-z0-9_-]+)\]", RegexOptions.IgnoreCase);
+        var passMatch = Regex.Match(rawText, @"(?m)^[ \t]*\[PASS:\s*([A-Za-z0-9_-]+)\]", RegexOptions.IgnoreCase);
         if (passMatch.Success)
         {
             var targetAgent = passMatch.Groups[1].Value.Trim();
             return new BackchannelCommand
             {
@@ -247,11 +247,18 @@ public sealed class AgentResponseProtocolHandler
         }
         catch (JsonException)
         {
         }
 
-        var isFallback = cmd == null;
+        // Conversation alone must not enter the legacy command parser.
+        if (cmd == null && !hasUnrecognizedCommandBlock &&
+            !Regex.IsMatch(rawText,
+                @"^[ \t]*\[(?:APPEND_TO\]:|REQUEST_FILE\]:|COMMAND\]|PASS:|BOARD\])",
+                RegexOptions.IgnoreCase | RegexOptions.Multiline))
+        {
+            return null;
+        }
         if (cmd == null)
         {
             cmd = new BackchannelCommand
             {
                 Command = "chat_request",
@@ -348,17 +355,10 @@ public sealed class AgentResponseProtocolHandler
         if (string.IsNullOrWhiteSpace(cmd.Command))
         {
             cmd.Command = "chat_request";
         }
 
-        // Ordinary conversation is not an executable command.
-        // Preserve explicit markers and attachment-only commands.
-        if (isFallback && cmd.Payload == null && cmd.Attachments.Count == 0 &&
-            !Regex.IsMatch(rawText, @"\[APPEND_TO\]:|\[REQUEST_FILE\]:|\[COMMAND\]|\[PASS:|\[BOARD\]", RegexOptions.IgnoreCase))
-        {
-            return null;
-        }
 
         return cmd;
     }
 
     private readonly record struct CommandSpan(
```

## Dashboard/ViewModels/AgentViewModel.cs
```diff
diff --git "a/C:\\Users\\CHARLI~1\\AppData\\Local\\Temp\\Q036_PostReview_b94ef69b44e34460a9bf85f122050e4e\\AgentViewModel.cs" b/Dashboard/ViewModels/AgentViewModel.cs
index 872fab6..6a4dcbe 100644
--- "a/C:\\Users\\CHARLI~1\\AppData\\Local\\Temp\\Q036_PostReview_b94ef69b44e34460a9bf85f122050e4e\\AgentViewModel.cs"
+++ b/Dashboard/ViewModels/AgentViewModel.cs
@@ -182,11 +182,11 @@ public sealed class AgentViewModel : INotifyPropertyChanged, IDisposable
     {
         _agentEngine = agentEngine ?? throw new ArgumentNullException(nameof(agentEngine));
 
         _protocolHandler = new AgentResponseProtocolHandler(
             attachFile: AddAttachment,
-            sendNextTurn: () => SendMessageAsync(string.Empty, waitForFollowUp: true)
+            sendNextTurn: () => SendMessageCoreAsync(string.Empty, true, Array.Empty<AttachmentItem>())
         );
 
         _commandHandler = new AgentBackchannelCommandHandler(
             agentEngine: _agentEngine,
             getAgentName: () => AgentName,
```

## Brain/LPFastFix_Pipeline/runs/fastfix_live_001/Q-036_ConversationBoundaryHarness.cs
```diff
diff --git a/Brain/LPFastFix_Pipeline/runs/fastfix_live_001/Q-036_Part1RegressionHarness.cs b/Brain/LPFastFix_Pipeline/runs/fastfix_live_001/Q-036_ConversationBoundaryHarness.cs
index 0224d2e..7d7c164 100644
--- a/Brain/LPFastFix_Pipeline/runs/fastfix_live_001/Q-036_Part1RegressionHarness.cs
+++ b/Brain/LPFastFix_Pipeline/runs/fastfix_live_001/Q-036_ConversationBoundaryHarness.cs
@@ -20,10 +20,27 @@ static void True(bool v,string n){if(!v)throw new Exception(n);}
 static void Cmd(JsonElement x,string c)=>Eq(S(x,"Command"),c,"command");
 static bool Actionable(JsonElement x){if(!TryG(x,"Payload",out var p)||p.ValueKind!=JsonValueKind.Object)return false;return p.EnumerateObject().Any(v=>(v.Name.Equals("message",StringComparison.OrdinalIgnoreCase)||v.Name.Equals("prompt",StringComparison.OrdinalIgnoreCase))&&v.Value.ValueKind==JsonValueKind.String&&!string.IsNullOrWhiteSpace(v.Value.GetString()))||p.EnumerateObject().Any(v=>(v.Name.Equals("paths",StringComparison.OrdinalIgnoreCase)||v.Name.Equals("attachments",StringComparison.OrdinalIgnoreCase))&&v.Value.ValueKind==JsonValueKind.Array&&v.Value.GetArrayLength()>0);}
 static void NoFollow(JsonElement x)=>True(G(G(x,"Payload"),"followUpCommand").ValueKind==JsonValueKind.Null,"unexpected follow-up");
 var nl=Environment.NewLine;var q=(char)34;var bs=(char)92;var dq=q.ToString()+q;
 var cases=new (string,Action)[]{
+ ("Q036 ordinary report mentioning existing file",()=>{
+     var path=Path.GetTempFileName();
+     try
+     {
+         var r=Run(parser,"I reviewed \""+path+"\". No action necessary.");
+         True(r.ValueKind==JsonValueKind.Undefined,"conversation became a command");
+     }
+     finally { File.Delete(path); }
+ }),
+ ("Q036 ordinary report mentioning command marker",()=>{
+     True(Run(parser,"The [COMMAND] marker is documented. No action necessary.")
+         .ValueKind==JsonValueKind.Undefined,"marker reference became a command");
+ }),
+ ("Q036 ordinary report mentioning pass marker",()=>{
+     True(Run(parser,"The [PASS:Doc] example is documented. No action necessary.")
+         .ValueKind==JsonValueKind.Undefined,"marker reference became a route");
+ }),
  ("Q036 short acknowledgment",()=>{
      True(Run(parser,"Acknowledged. Stopping.").ValueKind==JsonValueKind.Undefined,"unexpected command");
  }),
  ("Q036 long conversational report",()=>{
      True(Run(parser,new string('a',1000)).ValueKind==JsonValueKind.Undefined,"unexpected recovery");
@@ -60,5 +77,6 @@ var cases=new (string,Action)[]{
 ("terminal rejection matrix",()=>{var appendBase=A+": "+q+"tmp.md"+q+nl+"content"+nl+AC+nl;var tails=new[]{O+"{"+q+"command"+q+":"+Z,O+"{"+q+"command"+q+":"+q+"chat_request"+q+","+q+"payload"+q+":{"+q+"message"+q+":"+q+"bad"+Z,O+"{"+q+"command"+q+":"+Z+" "+B(new{command="chat_request",payload=new{message="later"}}),B(new{command="chat_request",payload=new{message="one"}})+" prose"};foreach(var tail in tails){var r=Run(parser,appendBase+tail);Cmd(r,"append_file");NoFollow(r);}}),
 ("invalid path variants",()=>{var paths=new[]{dq,q+"tmp.md","tmp.md"+q,string.Empty};foreach(var path in paths){var r=Run(parser,A+": "+path+nl+"content"+nl+AC);Cmd(r,"chat_request");True(S(G(r,"Payload"),"message").Contains("Invalid append marker"),"invalid path");}}),
 ("fenced close",()=>{var r=Run(parser,A+": "+q+"tmp.md"+q+nl+"```"+nl+AC+nl+"```"+nl+AC);Cmd(r,"append_file");True(S(G(r,"Payload"),"content").Contains(AC),"fence");})};
 var failures=0;foreach(var test in cases){try{test.Item2();Console.WriteLine("PASS "+test.Item1);}catch(Exception e){failures++;Console.WriteLine("FAIL "+test.Item1+": "+e.Message);}}Environment.ExitCode=failures==0?0:1;
 
+
```

## Brain/LPFastFix_Pipeline/runs/fastfix_live_001/Q-036_PostReviewIsolationHarness.cs
```diff
diff --git a/Brain/LPFastFix_Pipeline/runs/fastfix_live_001/Q-036_FinalIsolationHarness.cs b/Brain/LPFastFix_Pipeline/runs/fastfix_live_001/Q-036_PostReviewIsolationHarness.cs
index 9fec89c..d383011 100644
--- a/Brain/LPFastFix_Pipeline/runs/fastfix_live_001/Q-036_FinalIsolationHarness.cs
+++ b/Brain/LPFastFix_Pipeline/runs/fastfix_live_001/Q-036_PostReviewIsolationHarness.cs
@@ -12,11 +12,11 @@ static void Check(bool condition, string test)
 {
     if (!condition) throw new Exception("FAIL: " + test);
     Console.WriteLine("PASS: " + test);
 }
 
-var root = Path.Combine(AppContext.BaseDirectory, "DisposableRoot_Final");
+var root = Path.Combine(AppContext.BaseDirectory, "DisposableRoot_PostReview");
 Directory.CreateDirectory(root);
 File.WriteAllText(
     Path.Combine(AppContext.BaseDirectory, "appsettings.json"),
     JsonSerializer.Serialize(new { RootPath = root }));
 
@@ -174,11 +174,37 @@ Check(!rail.Evaluate(Context("replace_file", null, 1)).Passed,
       "Attachments do not bypass unrelated payload rail");
 
 Check(rail.Evaluate(Context("boot_identity", null, 0)).Passed,
       "Optional boot payload behavior preserved");
 
-Console.WriteLine("All thirteen isolation and rail checks passed. No external AI calls.");
+var protocol = (AgentResponseProtocolHandler)
+    typeof(AgentViewModel).GetField("_protocolHandler",
+        BindingFlags.Instance | BindingFlags.NonPublic)!
+        .GetValue(vm)!;
+
+Check(vm.PendingAttachments.Count == 1 &&
+      !vm.IsBusy,
+      "Dormant callback test preconditions established");
+
+var callsBefore = fake.Calls.Count;
+
+await protocol.ProcessResponseAsync(
+    "[COMMAND]" +
+    JsonSerializer.Serialize(new
+    {
+        command = "chat_request",
+        payload = new { message = "Disposable callback probe" }
+    }) +
+    "[/COMMAND]",
+    waitForFollowUp: true);
+
+Check(fake.Calls.Count == callsBefore &&
+      vm.PendingAttachments.Count == 1 &&
+      vm.PendingAttachments[0].FilePath == human,
+      "Dormant machine callback cannot consume human attachments");
+
+Console.WriteLine("All fifteen isolation and rail checks passed. No external AI calls.");
 
 sealed class FakeService : IAIService
 {
     public string ProviderName => "DisposableFake";
     public List<(string Text, string[] Files)> Calls { get; } = new();
@@ -204,5 +230,6 @@ sealed class FakeService : IAIService
     public void ClearHistory() { }
     public void Dispose() { }
 }
 
 
+
```

## Q-036_ConversationBoundaryInitialReceipt.txt
```text
FAIL Q036 ordinary report mentioning existing file: conversation became a command
FAIL Q036 ordinary report mentioning command marker: marker reference became a command
FAIL Q036 ordinary report mentioning pass marker: marker reference became a route
PASS Q036 short acknowledgment
PASS Q036 long conversational report
PASS Q036 boot acknowledgment
PASS Q036 invalid explicit empty command
PASS Q036 file request preserved
PASS Q036 structured attachment-only recognition
PASS baseline
PASS newest first
PASS closed recovery and repeated markers
PASS raw lexical escape parity
PASS incomplete recovery
PASS unmatched and missing close nonactionable
PASS malformed then valid
PASS unrecognized
PASS append pre-close isolation
PASS empty append content
PASS append one terminal
PASS terminal rejection matrix
PASS invalid path variants
PASS fenced close
Exit code: 1
```

## Q-036_ConversationBoundaryRevalidationReceipt.txt
```text
PASS Q036 ordinary report mentioning existing file
PASS Q036 ordinary report mentioning command marker
PASS Q036 ordinary report mentioning pass marker
PASS Q036 short acknowledgment
PASS Q036 long conversational report
PASS Q036 boot acknowledgment
PASS Q036 invalid explicit empty command
PASS Q036 file request preserved
PASS Q036 structured attachment-only recognition
PASS baseline
PASS newest first
PASS closed recovery and repeated markers
PASS raw lexical escape parity
PASS incomplete recovery
PASS unmatched and missing close nonactionable
PASS malformed then valid
PASS unrecognized
PASS append pre-close isolation
PASS empty append content
PASS append one terminal
PASS terminal rejection matrix
PASS invalid path variants
PASS fenced close
Exit code: 0
```

## Q-036_PostReviewIsolationReceipt.txt
```text
Expected file: C:\Users\Charlie Hurley\AppData\Local\Temp\Q036_Isolation_4f65a31017384cd4be3e59e41c0f7f5e\bin\Debug\net10.0-windows\DisposableRoot_PostReview\machine.md
Actual text: '', files: C:\Users\Charlie Hurley\AppData\Local\Temp\Q036_Isolation_4f65a31017384cd4be3e59e41c0f7f5e\bin\Debug\net10.0-windows\DisposableRoot_PostReview\machine.md
PASS: Machine attachment-only delivery and deduplication
PASS: Machine send preserves human pending attachment
PASS: Human attachment-only send consumes only human files
PASS: Missing attachment does not trigger empty provider turn
PASS: Repository artifact delivery preserved
PASS: Startup artifact delivery preserved
PASS: Busy machine turn rejected without contaminating human attachments
PASS: Legacy BOARD attachment recognized
PASS: Legacy attachment-only delivery without duplicates
PASS: Rail accepts attachment-only chat request
PASS: Rail still observes empty chat request
PASS: Attachments do not bypass unrelated payload rail
PASS: Optional boot payload behavior preserved
PASS: Dormant callback test preconditions established
PASS: Dormant machine callback cannot consume human attachments
All fifteen isolation and rail checks passed. No external AI calls.
Exit code: 0
```
