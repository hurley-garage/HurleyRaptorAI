# Q-049 Independent Design Review — Configurable Claude Output-Token Limits

**Item:** Q-049 (P1, LPFastFix, BACKLOG)
**Reviewer:** Spock2 (AI-8, Tester)
**Design artifact reviewed:** `Brain/LPFastFix_Pipeline/runs/fastfix_live_001/Q-049_Design.md` (TARS2, AI-7, Builder)
**Return destination:** Scotty2
**Review artifact path:** `Brain/LPFastFix_Pipeline/runs/fastfix_live_001/Q-049_DesignReview.md`
**Review outcome:** **NOT PROVEN** (core design direction and integrity-rail reasoning verified from supplied source; not unconditionally ready for implementation authorization due to concrete contradictions, omissions, and unsupplied plumbing files)
**Implementation suitability:** **Conditional — suitable for implementation authorization only if the conditions listed below are satisfied.**
**Execution / runtime validation:** **NOT RUN** (design review only)
**Persistence / delivery:** **NOT PROVEN** at time of writing; to be confirmed separately.

---

## Objective and Scope

Independently assess `Q-049_Design.md` for technical coherence, minimality, safety, and completeness against the objective of making Claude `max_tokens` configurable while preserving the incomplete-response integrity rail. No implementation, no production file edits, no queue transition, no unrelated review.

## Sources Directly Inspected

- `Brain/LPFastFix_Pipeline/runs/fastfix_live_001/Q-049_Design.md`
- `Dashboard/Services/AIServices/ClaudeAIService.cs`
- `Dashboard/Models/Settings/ClaudeAIServiceSettings.cs`
- `Dashboard/Models/Settings/AgentSettings.cs`
- `Dashboard/Views/AgentConfigurationView.xaml`
- `Dashboard/ViewModels/AgentViewModel.cs`

Not supplied (cannot be directly verified): `AgentEngine`, `ReplyJson`, `IncompleteReplyException`, `AIRetryHelper`, `AgentConfigurationView.xaml.cs`, `queue.json`, `LPFastFix.json`.

---

## Observations (from supplied source and design artifact)

### 1. Settings compatibility and defaults
- `ClaudeAIServiceSettings.cs` currently contains only `ApiKey`, `SelectedModel`, and `Models`.
- `AgentSettings.cs` exposes `public ClaudeAIServiceSettings Claude { get; set; } = new();` with no custom JSON converter. (`QueuePath` uses `[JsonIgnore(Condition = JsonIgnoreCondition.WhenWritingNull)]`, which does not affect a non-nullable `int`.)
- Proposal adds `public int MaxOutputTokens { get; set; } = 8192;`. Under default `System.Text.Json` deserialization, omitting the property preserves the `8192` initializer and serializing writes it back.
- Edge case not addressed: hand-edited/legacy JSON containing `"MaxOutputTokens": null` throws `JsonException` on a non-nullable `int` unless handled or explicitly unsupported. Serializer options used on disk were not supplied (`AgentEngine` missing).

### 2. Normalization / clamping rationale and helper signature
- Proposal describes "one static clamp helper in the settings type, e.g. `ResolveMaxOutputTokens()`" with `<= 0` → `8192`, `< 256` → `256`, `> 64000` → `64000`, yet Request construction calls `_settings.ResolveMaxOutputTokens()` as an instance method.
- In C#, calling a `static` method on an instance reference (`_settings.ResolveMaxOutputTokens()`) does not compile (CS0176).
- Proposal's rationale claims `MaxTokens = 64000` "avoids provider rejection when a model's real cap is lower", while its Limitations section states "Real per-model output caps are unverified." Those statements conflict: `64000` is far higher than `8192` and does not prevent HTTP 400 errors on models whose real output cap is below `64000` (it only bounds extreme/typo entries).
- `ClaudeAIService.cs` uses non-streaming HTTP POST with `HttpClient.Timeout = TimeSpan.FromMinutes(10)`. Proposal does not note streaming/timeout implications for large `max_tokens` values (up to `64000`).
- Provider-side non-2xx handling IS present in `ClaudeAIService.cs`: `ExtractApiError(rawJson)` is included in the thrown `HttpRequestException` along with the `request-id` header.
- Normalization semantics vs UI input: mapping `<= 0` to `8192` makes sense for unset/legacy JSON, but the proposal does not state whether a user typing `0` or `-5` in the UI gets rejected, silently reset to `8192`, or clamped to `256`.

### 3. Per-request application
- `ClaudeAIService.cs` stores `_settings = settings.Claude;` and reads `_settings.SelectedModel?.Trim() ?? "claude-sonnet-5"` inside `SendMessageAsync` with comment: `// Read per request, so a change applies to the next message and keeps the conversation.`
- `requestBody` currently uses literal `["max_tokens"] = 8192`.
- Reading the setting inside `SendMessageAsync` matches `SelectedModel` for in-memory `_settings` mutations.
- **Unverified UI-path link:** `AgentViewModel.cs` includes the comment `// Saved at once because opening Settings reloads the agent from disk.` and `SaveConfiguration(bool replaceService, ...)` calls `_agentEngine.InitializeService()` when `replaceService` is true. Because `AgentConfigurationView.xaml.cs` and `AgentEngine` were not supplied, it is not verified whether saving the UI field mutates the live `_settings` object without replacing `ClaudeAIService` (preserving `_history`) or rebuilds the service (losing `_history`).

### 4. Integrity-rail preservation (`stop_reason` / error acceptance gates)
- Directly verified in `ClaudeAIService.cs`:
  - `_acceptTurn = null;` at `SendMessageAsync` entry and in `ClearHistory()`.
  - `AcceptTurn()` invokes `_acceptTurn?.Invoke();` and resets `_acceptTurn = null;`.
  - Rail check evaluates `stopReason = ReplyJson.Text(document.RootElement, "stop_reason")` and `error = ReplyJson.Error(document.RootElement)`; if `stopReason != "end_turn" || error != null`, throws `IncompleteReplyException(ProviderName, error ?? stopReason, replyText)`.
  - Whitespace-only `replyText` throws `InvalidOperationException`.
  - `_acceptTurn` is assigned only after both checks pass; new user/assistant turns are appended to `_history` exclusively inside `_acceptTurn`. (Minor wording precision note on Design Observation 4: `ClearHistory()` also mutates `_history` via `_history.Clear()`.)
- Design proposes optional message-text enrichment when `stopReason == "max_tokens"` to include the configured limit.
  - Omission 1: `maxTokens` must be snapshotted in a local variable before sending the request and reused in the exception message; re-reading `_settings` after `await` could report a concurrently edited limit rather than the limit actually sent.
  - Omission 2: Must preserve `error` precedence (`error ?? ...`) so an API error payload is never masked when `stopReason == "max_tokens"`.
  - Unverified: `IncompleteReplyException` and `AgentEngine` were not supplied, so whether any downstream code/test matches the exact `"max_tokens"` reason string cannot be confirmed.

### 5. Prevention of truncated output entering history or command parsing
- Directly verified in `AgentViewModel.cs` (`SendMessageCoreAsync`):
  - `string? responseText = null;` before `try`.
  - Calls `_agentEngine.SendMessageAsync(..., acceptTurn: false)`.
  - Calls `stopToken.ThrowIfCancellationRequested();` then `_agentEngine.AcceptTurn();`, and assigns `responseText = agentMsg.Text;` only after both succeed.
  - When `IncompleteReplyException` is thrown, `catch (Exception ex)` sets `ErrorMessage`, uses `incomplete.PartialText` if `agentMsg.Text` is blank, removes `agentMsg` if still blank or appends `" [Incomplete - not acted on]"` and writes to the chat log (minor precision note on Design Observation 5: blank partial text removes the message rather than appending the marker). On machine turns (`protocolAttachments != null`), it calls `HoldMachineTurnFailure()` and rethrows.
  - `responseText` remains `null`, so `if (!string.IsNullOrWhiteSpace(responseText))` is not entered; `AgentResponseProtocolHandler.ParseEmbeddedCommand`, `HandleJsonRejectionAsync`, and `_backchannelQueue.Enqueue` are not reached.
- Unverified boundary: `AgentEngine.SendMessageAsync` was not supplied, so confirming that it honors `acceptTurn: false` without calling `AcceptTurn()` internally and does not swallow `IncompleteReplyException` is inferred, not directly verified.
- Note: operator-visible chat log / UI transcript intentionally receives non-empty partial text with `[Incomplete - not acted on]`; this is separate from provider `_history`.

### 6. UI / save-path assumptions
- Directly verified in `AgentConfigurationView.xaml`:
  - `ClaudePanel` exists with `TxtClaudeKey`, `TxtClaudeKeyHint`, and `CmbClaudeModel`.
  - `DarkInputBox` style exists and is used in `VertexPanel`, `EnterprisePanel`, and `IdentityPanel` with `TextChanged` + `LostFocus="ConfigField_LostFocus"`, alongside footer `TxtSaveFeedback` and `BtnSaveConfig_Click`.
  - Label column width in `ClaudePanel` is `Width="110"`; `"Max Output Tokens:"` is longer than `"Anthropic Key:"` and may need visual width verification.
- Omissions / unverified assumptions (because `AgentConfigurationView.xaml.cs` was not supplied):
  - Exact commit boundary (`LostFocus` vs `BtnSaveConfig_Click`) and interaction when clicking Save directly after typing.
  - Behavior on non-numeric input, empty input, and `<= 0` (block save, revert to previous valid value, or reset to `8192`).
  - How the clamped effective value is written back to the `TextBox` and surfaced via `TxtSaveFeedback` (without re-triggering unintended `TextChanged` loops).
  - Reload/rebind behavior when switching agents or providers, or calling `RefreshFromDisk()`.
  - Whether adding no ViewModel property is acceptable (reasonable for minimal scope, since `ClaudePanel` uses code-behind and no other panel exposes Claude token limits).

### 7. Focused checks and testability
- Design lists 6 focused checks (a–f): legacy deserialize, round-trip serialize, clamp table (`0, -5, 100, 8192, 999999`), request-body check, `stop_reason = "max_tokens"` rail check, and UI non-numeric check.
- **Testability omission:** `ClaudeAIService` constructs `new HttpClient()` internally with no injected `HttpMessageHandler` or constructor overload. Checks (d) and (e) ("stubbed response") cannot be run directly against `ClaudeAIService` without a minimal internal seam (e.g., internal `HttpMessageHandler` constructor or extracted pure helper). The design omits this change from its minimal-scope plan.
- **Coverage gaps in (a–f):**
  - Clamp table omits exact boundaries: `1`, `255`, `256`, `64000`, `64001`, `int.MinValue`, `int.MaxValue`.
  - No explicit check for `"MaxOutputTokens": null` decision.
  - No two-turn dynamic update check proving that mutating `_settings.MaxOutputTokens` between accepted turn 1 and turn 2 changes `max_tokens` while keeping turn 1 in `messages`.
  - No rail check for `error != null` (with `stop_reason == "end_turn"`).
  - No check that a truncated response containing a valid `[COMMAND]` block does not reach command enqueue / triggers `HoldMachineTurnFailure()` on machine turns (at `AgentViewModel` or integration level).
  - If `max_tokens` reason text includes the configured limit, no check verifying it uses the per-request snapshot and preserves `error` precedence.
  - No check for HTTP 400 error propagation via `ExtractApiError` when a chosen value exceeds a model's real cap.
  - UI checks omit empty string, `0`/negative input, clamped display feedback, invalid-input save blocking/revert, and disk reload persistence.

### 8. Limitations and deferred model-aware ceilings
- Deferring model-aware caps is reasonable for minimal scope; `Q-049_Design.md` clearly identifies unsupplied files and unverified per-model caps.
- `queue.json` and `LPFastFix.json` are listed as reviewed sources though unused in the technical design findings (benign).

---

## Conclusions

1. **Core architecture is sound, minimal, and safe.** Adding `MaxOutputTokens = 8192` to `ClaudeAIServiceSettings`, reading it per request inside `ClaudeAIService.SendMessageAsync`, keeping the `stop_reason == "end_turn" && error == null` gate unchanged, and adding one `DarkInputBox` row to `ClaudePanel` aligns cleanly with existing code patterns and preserves the integrity rail as seen in `ClaudeAIService.cs` and `AgentViewModel.cs`.
2. **Integrity-rail reasoning is substantially verified from supplied source**, with the residual evidence boundary that `AgentEngine`, `ReplyJson`, and `IncompleteReplyException` were not supplied.
3. **Outcome is `NOT PROVEN` (not unconditional `PASS`)** because:
   - The design has a compile-level signature contradiction (`static` helper vs `_settings.ResolveMaxOutputTokens()` instance call).
   - The `MaxTokens = 64000` rationale overstates protection against provider rejection when model caps are unverified, and omits non-streaming/timeout risk.
   - UI commit/reject/feedback/reload/live-service behavior cannot be verified without `AgentConfigurationView.xaml.cs` and `AgentEngine`.
   - Checks (d) and (e) require a minimal testability seam not mentioned in the design.

---

## Disagreements with `Q-049_Design.md`

1. **Ceiling rationale:** Disagree that `MaxTokens = 64000` "avoids provider rejection when a model's real cap is lower." It is only a generic upper guardrail; provider HTTP 400s remain possible for models with lower real output caps (and unverified streaming thresholds).
2. **Helper signature:** Disagree with mixing a declared `static` method and an instance call site `_settings.ResolveMaxOutputTokens()`.
3. **Per-request UI live-update claim:** Not yet supported by supplied source for the UI save path (`AgentConfigurationView.xaml.cs` / `AgentEngine` missing; `AgentViewModel.cs` notes opening Settings reloads the agent from disk).
4. **Minimal-scope completeness:** Disagreement on omitting the small testability seam needed to actually run the proposed checks (d) and (e).
5. **Minor wording precision:** `ClearHistory()` also mutates `_history` (clears it); blank `PartialText` removes `agentMsg` rather than displaying `[Incomplete - not acted on]`.

---

## Recommendations / Conditions for Implementation Authorization

Suitable for implementation authorization **subject to these explicit conditions** (either resolved in a brief design addendum or explicitly assigned as implementation gates):

1. **Fix helper signature:** Define either `public static int ResolveMaxOutputTokens(int value)` called as `ClaudeAIServiceSettings.ResolveMaxOutputTokens(_settings.MaxOutputTokens)`, or an instance method `ResolveMaxOutputTokens()` delegating to a static helper.
2. **Snapshot per request & preserve `error` precedence:** Store `var maxTokens = ...` once before building `requestBody`. If enriching the `max_tokens` exception reason, apply it only when `error == null` and confirm no downstream code matches exact `"max_tokens"` equality.
3. **Verify UI save/reload contract before editing:** Inspect `AgentConfigurationView.xaml.cs` and `AgentEngine.cs` to confirm: (a) `acceptTurn: false` forwarding and exception propagation; (b) `LostFocus` vs `BtnSaveConfig_Click` validation/rejection rules for non-numeric, empty, and `<= 0` inputs; (c) whether saving mutates live `_settings` or rebuilds the service (and document the actual history-retention behavior accurately); (d) `DarkInputBox` reload/rebind and `110px` label fit.
4. **Correct ceiling rationale & document high-token risk:** Describe `MaxTokens = 64000` accurately as a generic upper bound rather than protection against lower model caps, and note non-streaming timeout/provider-limit risks while model-aware caps remain deferred.
5. **Include minimal testability seam & expand focused checks:** Specify the minimal seam (e.g., internal `HttpMessageHandler` constructor or pure helper) so checks (d) and (e) are executable. Add exact clamp boundaries (`1, 255, 256, 64000, 64001, int.MinValue, int.MaxValue`), `"MaxOutputTokens": null` handling decision, two-turn dynamic update + history preservation check, `error != null` rail check, truncated `[COMMAND]` non-execution / `HoldMachineTurnFailure()` check, snapshot-limit message check (if implemented), HTTP 400 surfacing check, and UI invalid/empty/zero/reload checks.

---

## Confidence Boundary, Limitations, Fallout, and Follow-up

- **Confidence boundary:** High confidence in findings drawn directly from the 6 inspected files; zero direct verification of `AgentEngine`, `ReplyJson`, `IncompleteReplyException`, `AIRetryHelper`, `AgentConfigurationView.xaml.cs`, actual Anthropic per-model output caps, or runtime behavior.
- **Limitations:** Static design and source review only; no build, unit test, UI test, or live API call executed.
- **Fallout:** None introduced by this review. No production files modified and no queue transitions performed.
- **Follow-up:**
  - Persist this review artifact and return it to `Scotty2` (Manager) for implementation gating decision.
  - Keep model-aware per-model output ceilings and non-streaming/streaming handling noted as deferred follow-up (do not expand Q-049 silently).
  - Do not begin implementation or another queue item from this turn.
