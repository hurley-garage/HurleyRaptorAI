using System;
using System.IO;
using System.Linq;
using System.Reflection;
using System.Text.Json;

const string Dll="Dashboard/bin/Debug/net10.0-windows/Dashboard.dll", O="\u005BCOMMAND\u005D", Z="\u005B/COMMAND\u005D", A="\u005BAPPEND_TO\u005D", AC="\u005B/APPEND_TO\u005D";
var dll=Path.GetFullPath(Dll,Directory.GetCurrentDirectory());
if(!File.Exists(dll))throw new FileNotFoundException("Required Dashboard DLL is missing",dll);
var type=Assembly.LoadFrom(dll).GetType("Dashboard.Engines.AgentResponseProtocolHandler")??throw new Exception("Handler type missing");
var parser=type.GetMethod("ParseEmbeddedCommand",BindingFlags.Static|BindingFlags.Public|BindingFlags.NonPublic)??throw new Exception("Parser missing");
static string J(object x)=>JsonSerializer.Serialize(x);
static string B(object x)=>O+J(x)+Z;
static JsonElement Run(MethodInfo p,string s){var x=p.Invoke(null,new object?[]{s,"Q-030-Harness",false});if(x is null)return default;using var d=JsonDocument.Parse(JsonSerializer.Serialize(x));return d.RootElement.Clone();}
static bool TryG(JsonElement x,string n,out JsonElement value){if(x.ValueKind==JsonValueKind.Object)foreach(var p in x.EnumerateObject())if(p.Name.Equals(n,StringComparison.OrdinalIgnoreCase)){value=p.Value;return true;}value=default;return false;}
static JsonElement G(JsonElement x,string n){if(TryG(x,n,out var value))return value;throw new Exception("missing "+n);}
static string S(JsonElement x,string n)=>G(x,n).GetString()!;
static void Eq(string a,string b,string n){if(!a.Equals(b,StringComparison.OrdinalIgnoreCase))throw new Exception(n);}
static void True(bool v,string n){if(!v)throw new Exception(n);}
static void Cmd(JsonElement x,string c)=>Eq(S(x,"Command"),c,"command");
static bool Actionable(JsonElement x){if(!TryG(x,"Payload",out var p)||p.ValueKind!=JsonValueKind.Object)return false;return p.EnumerateObject().Any(v=>(v.Name.Equals("message",StringComparison.OrdinalIgnoreCase)||v.Name.Equals("prompt",StringComparison.OrdinalIgnoreCase))&&v.Value.ValueKind==JsonValueKind.String&&!string.IsNullOrWhiteSpace(v.Value.GetString()))||p.EnumerateObject().Any(v=>(v.Name.Equals("paths",StringComparison.OrdinalIgnoreCase)||v.Name.Equals("attachments",StringComparison.OrdinalIgnoreCase))&&v.Value.ValueKind==JsonValueKind.Array&&v.Value.GetArrayLength()>0);}
static void NoFollow(JsonElement x)=>True(G(G(x,"Payload"),"followUpCommand").ValueKind==JsonValueKind.Null,"unexpected follow-up");
var nl=Environment.NewLine;var q=(char)34;var bs=(char)92;var dq=q.ToString()+q;
var cases=new (string,Action)[]{
 ("Q036 ordinary report mentioning existing file",()=>{
     var path=Path.GetTempFileName();
     try
     {
         var r=Run(parser,"I reviewed \""+path+"\". No action necessary.");
         True(r.ValueKind==JsonValueKind.Undefined,"conversation became a command");
     }
     finally { File.Delete(path); }
 }),
 ("Q036 ordinary report mentioning command marker",()=>{
     True(Run(parser,"The [COMMAND] marker is documented. No action necessary.")
         .ValueKind==JsonValueKind.Undefined,"marker reference became a command");
 }),
 ("Q036 ordinary report mentioning pass marker",()=>{
     True(Run(parser,"The [PASS:Doc] example is documented. No action necessary.")
         .ValueKind==JsonValueKind.Undefined,"marker reference became a route");
 }),
 ("Q036 short acknowledgment",()=>{
     True(Run(parser,"Acknowledged. Stopping.").ValueKind==JsonValueKind.Undefined,"unexpected command");
 }),
 ("Q036 long conversational report",()=>{
     True(Run(parser,new string('a',1000)).ValueKind==JsonValueKind.Undefined,"unexpected recovery");
 }),
 ("Q036 boot acknowledgment",()=>{
     True(parser.Invoke(null,new object?[]{new string('a',1000),"Q036",true}) is null,"unexpected boot command");
 }),
 ("Q036 invalid explicit empty command",()=>{
     var r=Run(parser,B(new{command="chat_request",payload=new{}}));
     Cmd(r,"chat_request");
     True(S(G(r,"Payload"),"message").Contains("recognized"),"missing validation");
 }),
 ("Q036 file request preserved",()=>{
     var r=Run(parser,"[REQUEST_FILE]: \"Brain/test.md\"");
     Cmd(r,"load_artifact");
     Eq(G(G(r,"Payload"),"paths")[0].GetString()!,"Brain/test.md","path");
 }),
 ("Q036 structured attachment-only recognition",()=>{
     var r=Run(parser,B(new{command="chat_request",payload=new{attachments=new[]{new{path="Brain/test.md"}}}}));
     Cmd(r,"chat_request");
     True(G(G(r,"Payload"),"attachments").GetArrayLength()==1,"attachment lost");
 }),
("baseline",()=>{var r=Run(parser,B(new{command="chat_request",payload=new{message="base"}}));Cmd(r,"chat_request");Eq(S(G(r,"Payload"),"message"),"base","baseline");}),
("newest first",()=>{var r=Run(parser,B(new{command="chat_request",payload=new{message="old"}})+B(new{command="load_artifact",payload=new{paths=new[]{"Brain/new.md"}}}));Cmd(r,"load_artifact");Eq(G(G(r,"Payload"),"paths")[0].GetString()!,"Brain/new.md","newest");}),
("closed recovery and repeated markers",()=>{var marker=O+" "+Z;var first=O+J(new{command="chat_request",payload=new{message="closed",prompt=marker}})+Z+nl;var r=Run(parser,first+B(new{command="chat_request",payload=new{message=marker,prompt=marker}}));Cmd(r,"chat_request");Eq(S(G(r,"Payload"),"message"),marker,"message");Eq(S(G(r,"Payload"),"prompt"),marker,"prompt");}),
("raw lexical escape parity",()=>{var oddRun=new string(bs,3);var oddRaw=O+"{"+q+"command"+q+":"+q+"chat_request"+q+","+q+"payload"+q+":{"+q+"message"+q+":"+q+"a"+oddRun+q+"b "+O+" "+Z+q+"}}"+Z;var odd=Run(parser,oddRaw);Cmd(odd,"chat_request");Eq(S(G(odd,"Payload"),"message"),"a"+bs+q+"b "+O+" "+Z,"odd escape");var evenRun=new string(bs,2);var evenRaw=O+"{"+q+"command"+q+":"+q+"chat_request"+q+","+q+"payload"+q+":{"+q+"message"+q+":"+q+"a"+evenRun+q+"}}"+Z;var even=Run(parser,evenRaw);Cmd(even,"chat_request");Eq(S(G(even,"Payload"),"message"),"a"+bs,"even run before closing quote");}),
("incomplete recovery",()=>{var r=Run(parser,O+"{"+q+"command"+q+":"+q+"chat_request"+q+nl+B(new{command="load_artifact",payload=new{paths=new[]{"Brain/x.md"}}}));Cmd(r,"load_artifact");}),
("unmatched and missing close nonactionable",()=>{var r=Run(parser,O+"{"+q+"command"+q+":"+q+"chat_request"+q+","+q+"payload"+q+":{"+q+"message"+q+":"+q+"bad "+O+Z);Cmd(r,"chat_request");True(!Actionable(r),"unmatched actionable");var m=Run(parser,O+J(new{command="chat_request",payload=new{message="open"}}));Cmd(m,"chat_request");True(!TryG(m,"Payload",out var p)||p.ValueKind==JsonValueKind.Null||!Actionable(m),"missing-close payload/actionability");}),
("malformed then valid",()=>{var r=Run(parser,O+"{"+q+"command"+q+":"+Z+" "+B(new{command="chat_request",payload=new{message="valid"}}));Eq(S(G(r,"Payload"),"message"),"valid","malformed recovery");}),
("unrecognized",()=>{var r=Run(parser,O+"{"+q+"bogus"+q+":"+q+"x"+q+"}"+Z);Cmd(r,"chat_request");True(S(G(r,"Payload"),"message").Contains("recognized"),"nudge");}),
("append pre-close isolation",()=>{var r=Run(parser,A+": "+q+"tmp.md"+q+nl+"before close"+nl+AC+nl+"after close prose");Cmd(r,"append_file");Eq(S(G(r,"Payload"),"content"),"before close","pre-close content");NoFollow(r);}),
("empty append content",()=>{var r=Run(parser,A+": "+q+"tmp.md"+q+nl+nl+AC);Cmd(r,"chat_request");True(S(G(r,"Payload"),"message").Contains("Invalid append marker"),"empty content");}),
("append one terminal",()=>{var appendBase=A+": "+q+"tmp.md"+q+nl+"content"+nl+AC+nl;var r=Run(parser,appendBase+B(new{command="chat_request",payload=new{message="terminal"}}));Cmd(r,"append_file");using var d=JsonDocument.Parse(S(G(r,"Payload"),"followUpCommand"));Cmd(d.RootElement,"chat_request");Eq(S(G(d.RootElement,"Payload"),"message"),"terminal","terminal");}),
("terminal rejection matrix",()=>{var appendBase=A+": "+q+"tmp.md"+q+nl+"content"+nl+AC+nl;var tails=new[]{O+"{"+q+"command"+q+":"+Z,O+"{"+q+"command"+q+":"+q+"chat_request"+q+","+q+"payload"+q+":{"+q+"message"+q+":"+q+"bad"+Z,O+"{"+q+"command"+q+":"+Z+" "+B(new{command="chat_request",payload=new{message="later"}}),B(new{command="chat_request",payload=new{message="one"}})+" prose"};foreach(var tail in tails){var r=Run(parser,appendBase+tail);Cmd(r,"append_file");NoFollow(r);}}),
("invalid path variants",()=>{var paths=new[]{dq,q+"tmp.md","tmp.md"+q,string.Empty};foreach(var path in paths){var r=Run(parser,A+": "+path+nl+"content"+nl+AC);Cmd(r,"chat_request");True(S(G(r,"Payload"),"message").Contains("Invalid append marker"),"invalid path");}}),
("fenced close",()=>{var r=Run(parser,A+": "+q+"tmp.md"+q+nl+"```"+nl+AC+nl+"```"+nl+AC);Cmd(r,"append_file");True(S(G(r,"Payload"),"content").Contains(AC),"fence");})};
var failures=0;foreach(var test in cases){try{test.Item2();Console.WriteLine("PASS "+test.Item1);}catch(Exception e){failures++;Console.WriteLine("FAIL "+test.Item1+": "+e.Message);}}Environment.ExitCode=failures==0?0:1;


