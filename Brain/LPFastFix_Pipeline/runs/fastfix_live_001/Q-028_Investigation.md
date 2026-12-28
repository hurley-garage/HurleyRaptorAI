# Q-028 Investigation — REQUEST_FILE Retrieval Failure

**Date:** December 27, 2026  
**Authorized by:** CMH  
**Role:** AI-7 / Builder  
**Agent:** TARS2  
**Scope:** Existing REQUEST_FILE implementation, action-marker parsing, load_artifact, path resolution, attachment behavior, and the discrepancy between retrieving Brain/LPFastFix_Pipeline/queue.json through REQUEST_FILE versus backchannel attachments.

## Executive finding

The failure is an implementation defect in the REQUEST_FILE-to-attachment path, not a queue metadata issue and not an intentional path boundary.

REQUEST_FILE parsing records requested paths in cmd.Payload.paths, but HandleLoadArtifactCommandAsync merely changes the command to chat_request and delegates to HandleChatRequestCommandAsync. That handler resolves only explicit payload attachments[].path entries. It does not resolve or attach payload paths[].

The parser has a second, unreliable path: while scanning lines it calls File.Exists(filePath) directly on the marker's path before the root directory is applied. A relative workspace path such as Brain/LPFastFix_Pipeline/queue.json is therefore tested against the process current working directory, not AgentEngine.GetRootDirectory(). If that working directory is not the workspace root, the existence test fails and no cmd.Attachments entry is created. The payload still contains paths, but the executor does not turn those paths into attachments. It consequently emits the file-not-found recovery nudge even when the file exists beneath the configured root.

Backchannel attachment delivery succeeds because it arrives as an already materialized AttachmentItem with a usable FilePath; HandleChatRequestCommandAsync directly calls the attachment callback for that path.

## Execution trace

### 1. Action-marker parsing

AgentResponseProtocolHandler.ParseEmbeddedCommand first attempts structured command-block parsing. For a legacy request consisting of the REQUEST_FILE action marker followed by the quoted path Brain/LPFastFix_Pipeline/queue.json, the fallback parsing loop examines the line:

- key becomes the REQUEST_FILE marker name.
- cmd.Command becomes load_artifact.
- the quoted path is added to requestedFilePaths.

The parser also performs an existence check before the command reaches the handler. The check uses File.Exists(filePath) directly. This is a process-relative check for a relative path. It does not combine the path with rootDir, does not use the agent's configured workspace root, and does not enforce the existing path boundary. It is therefore unreliable for ordinary workspace-relative requests and unsuitable as the authoritative resolver.

The requested path is then placed in a payload equivalent to:

    {
      "paths": ["Brain/LPFastFix_Pipeline/queue.json"]
    }

when no other payload exists.

### 2. load_artifact handling

HandleLoadArtifactCommandAsync does not load a file itself. It changes the command to chat_request and delegates to HandleChatRequestCommandAsync.

This delegation is reasonable only if chat_request handles every valid load representation. It currently does not handle payload paths.

### 3. chat_request attachment handling

HandleChatRequestCommandAsync handles payload attachments with path properties by combining relative paths with rootDir. It then checks the resulting full path and attaches the file when it exists.

However, it never iterates over payload paths. If the parser's earlier process-relative existence check failed, cmd.Attachments is empty. The handler reaches its special paths fallback and sends a failure nudge. That fallback indicates that paths is intended to represent an unresolved file request; it does not show that the requested path was checked beneath the root.

### 4. Why backchannel attachments work

A backchannel attachment already exists in cmd.Attachments and has a concrete FilePath. The handler directly attaches it and sends the message. It does not depend on parsing a workspace-relative marker path or on the process current directory.

The two routes are therefore not equivalent:

- REQUEST_FILE: path metadata, process-relative existence probe, usually only payload paths, no handler resolver, then failure nudge.
- Backchannel attachment: concrete file path, direct attachment callback, successful delivery.

## Classification

### Not a metadata issue

The authoritative queue path is a valid workspace-relative path under Brain/, and the supplied behavior demonstrates that the same file can be delivered when represented as an attachment. Nothing in the shown implementation indicates that queue metadata, queue shape, or queue configuration is needed for retrieval.

### Not an intended path boundary

The existing chat_request attachment branch explicitly accepts relative paths and resolves them beneath rootDir. The load_current_artifact branch does the same for configured relative artifact paths. The codebase therefore already establishes workspace-relative artifact loading as an intended capability.

The defect is that REQUEST_FILE uses a different, incomplete resolution path and does not reach the established root-relative resolver.

### Implementation defect

There are two coupled defects:

1. The parser's existence probe uses File.Exists(filePath) before root resolution.
2. The load_artifact/chat_request execution path ignores payload paths.

The second defect is the direct reason a parsed request cannot be retrieved when the first probe fails. The first defect explains why the normal relative queue path enters that broken state.

## Limitations of this investigation

This investigation is based on the supplied AgentBackchannelCommandHandler.cs and AgentResponseProtocolHandler.cs implementation and the reported contrasting behavior. No application code was changed, no runtime trace or filesystem inspection was performed, and no patch was applied. The exact process current directory and runtime path-policy helpers were not supplied, so the diagnosis identifies the observed control-flow defect without asserting a particular deployment directory.

The shown chat_request attachment branch combines relative paths with rootDir but does not visibly perform the stricter canonical containment, reparse-point, or regular-file checks used by the replace_file path validator. Any correction must preserve the application's established read-path policy rather than silently broaden it. This is a limitation of the supplied code excerpt, not a reason to classify the queue as unavailable.

## Path restrictions and security observations

Existing restrictions must remain intact:

- Do not permit absolute paths to escape the workspace.
- Do not introduce parent-directory traversal or filesystem-root access.
- Do not weaken routing or self-routing behavior.
- Do not treat a requested path as trusted merely because it came from an action marker.
- Do not use the parser's process-relative File.Exists result as authorization.

The current chat_request attachment branch is more permissive than the stricter replace_file path validator: it combines relative paths with rootDir, but it does not visibly perform canonical containment, reparse-point, or regular-file checks. The smallest correction should avoid broadening that surface. It should reuse the existing intended root-relative behavior or, preferably, centralize a narrowly scoped safe resolver for read attachments that rejects rooted paths escaping the workspace and validates the resolved file before invoking the attachment callback.

No change is justified to route forwarding, unresolved-route rejection, or self-routing logic. REQUEST_FILE should continue to execute locally unless its enclosing command is explicitly routed; it must not gain a route fallback.

## Smallest justified correction

The smallest behaviorally complete correction is:

1. In the local execution path for load_artifact, or in HandleChatRequestCommandAsync when handling payload paths, iterate each requested path.
2. Resolve each path relative to rootDir when it is not rooted.
3. Reject rooted or out-of-root paths according to the existing read-path policy; do not silently reinterpret them.
4. For an existing permitted regular file, invoke the attachment callback with AttachmentItem.FromFile(fullPath) and log the attachment.
5. Preserve existing message and prompt behavior and send the turn once attachments are queued.
6. Retain the current paths failure nudge only when none of the requested paths resolves.

Additionally, remove or stop relying on the parser-time File.Exists(filePath) attachment side effect. The parser should preserve the requested path as data; filesystem resolution belongs in the handler, where rootDir and the active path policy are available. If compatibility requires retaining parser-created attachments for already absolute paths, that behavior must still be checked against the root boundary before attachment. A cleaner minimal design is to eliminate parser-side attachment synthesis and make the handler authoritative for payload paths.

This is a proposed correction boundary only, not a code patch. No application code was changed or proposed for immediate application.

## Focused regression tests

1. **Relative REQUEST_FILE resolves beneath root**
   - Arrange a temporary root containing Brain/LPFastFix_Pipeline/queue.json.
   - Set the process current directory to a different directory.
   - Parse a REQUEST_FILE action marker requesting Brain/LPFastFix_Pipeline/queue.json.
   - Execute the resulting command.
   - Assert the attachment callback receives the root-contained queue file and no file-not-found nudge is sent.

2. **load_artifact consumes payload paths**
   - Construct a load_artifact command with payload paths and no payload attachments or prebuilt cmd.Attachments.
   - Assert the file is attached and the follow-up message is sent.

3. **Missing requested file retains failure behavior**
   - Request a nonexistent relative path.
   - Assert no attachment is emitted and the failure response identifies the requested path.

4. **Absolute path outside root is denied**
   - Request an existing file outside rootDir.
   - Assert it is not attached and a controlled failure or rejection is reported.

5. **Traversal is denied**
   - Request a path containing parent-directory traversal, including equivalent separator variants.
   - Assert no attachment is emitted.

6. **Root-contained relative path with separators works**
   - Request the authoritative queue path using both slash styles.
   - Assert both normalize to the same root-contained file, subject to the existing platform policy.

7. **Backchannel attachment behavior remains unchanged**
   - Supply a prebuilt cmd.Attachments item.
   - Assert it is attached exactly once and still sends the requested message.

8. **Multiple paths**
   - Supply two valid paths and one missing path.
   - Assert valid files are attached, the missing path is reported only according to the established partial-failure policy, and the turn is not duplicated.

9. **Routing remains unchanged**
   - Send a REQUEST_FILE command with a resolvable peer route target; assert forwarding occurs and local attachment does not.
   - Send one with an unresolved nonblank route; assert rejection and no local fallback.

10. **Self-routing remains unchanged**
    - Verify a request routed to the current agent follows the existing local-execution path without a routing loop.

## Conclusion

The authoritative queue is retrievable through attachments because attachment delivery bypasses the broken REQUEST_FILE path-resolution gap. The smallest justified correction is a handler-side, root-aware resolution of payload paths for load_artifact, with the parser no longer serving as an uncontrolled filesystem resolver. This restores the intended behavior while preserving path restrictions, routing, and self-routing semantics.

No code patch was proposed or applied in this investigation.
