# Q-049 Design Proposal — Configurable Claude Output-Token Limits

**Item:** Q-049 (P1, LPFastFix, BACKLOG)
**Specialist:** TARS2 (AI-7, Builder)
**Return destination:** Scotty2
**Artifact path:** Brain/LPFastFix_Pipeline/runs/fastfix_live_001/Q-049_Design.md

## Objective and scope

Concise design attempt only (≤750 words), authorized this turn. Define the minimal configuration/model/UI/service changes for a configurable Claude max-output-token limit while preserving the incomplete-response integrity rail. No implementation, no production file changes, no queue transition, no acceptance.

## Sources reviewed

- Dashboard/Services/AIServices/ClaudeAIService.cs
- Dashboard/Models/Settings/ClaudeAIServiceSettings.cs
- Dashboard/Models/Settings/AgentSettings.cs
- Dashboard/Views/AgentConfigurationView.xaml
- Dashboard/ViewModels/AgentViewModel.cs
- Brain/LPFastFix_Pipeline/runs/fastfix_live_001/queue.json
- LPFastFix.json (workspace roster)

## Observations (from supplied source)

1. `ClaudeAIService.SendMessageAsync` builds `requestBody` with a literal `["max_tokens"] = 8192`. There is no configuration path to it.
2. `SelectedModel` is read per request with the comment that a change applies to the next message and keeps the conversation. Token limit is not read this way.
3. The integrity rail is: accept only when `stop_reason == "end_turn"` and `ReplyJson.Error(...)` is null; otherwise throw `IncompleteReplyException(ProviderName, error ?? stopReason, replyText)`.
4. `_acceptTurn` is assigned only after the rail passes, and `ClearHistory`/entry sets it null. History is mutated only by `AcceptTurn()`.
5. In `AgentViewModel.SendMessageCoreAsync`, `responseText` stays null when the service throws, so embedded command parsing and `_backchannelQueue.Enqueue` are not reached; partial text is surfaced as `[Incomplete - not acted on]` and machine turns call `HoldMachineTurnFailure()`.
6. `ClaudeAIServiceSettings` has no token property; `AgentSettings.Claude` is a plain serialized object. The Claude UI panel exposes key and model only.

## Recommendation (design, not confirmed behavior)

**Model/settings.** Add to `ClaudeAIServiceSettings`:
`public int MaxOutputTokens { get; set; } = 8192;`
A non-nullable int with an initializer keeps existing JSON compatible: files lacking the property deserialize to 8192, preserving today's behavior. Round-tripping writes the property back. A legacy `0` or negative value must be treated as "unset" and normalized to the default rather than sent.

**Validation bounds.** Centralize one static clamp helper in the settings type, e.g. `ResolveMaxOutputTokens()`: values below `MinTokens = 256` or above `MaxTokens = 64000` clamp to the nearest bound; `<= 0` yields the 8192 default. Rationale: a floor avoids guaranteed truncation; a conservative ceiling avoids provider rejection when a model's real cap is lower. Provider-side 400s remain handled by the existing `ExtractApiError` path. Recommend treating the ceiling as a constant now and model-aware caps as deferred follow-up.

**Request construction.** Replace the literal with a per-request read mirroring `model`:
`["max_tokens"] = _settings.ResolveMaxOutputTokens()`
Read inside `SendMessageAsync` so a settings change applies to the next message without rebuilding the service or losing `_history`.

**Integrity rail — unchanged.** No edit to the `stop_reason`/error check. A lowered limit increases `stop_reason == "max_tokens"`, which already fails the rail, throws `IncompleteReplyException`, leaves `_acceptTurn` null, keeps `_history` untouched, and prevents command enqueue. Recommend improving only the operator message: when the stop reason is `max_tokens`, include the configured limit in the exception reason text so the cause is diagnosable. This is message text, not acceptance logic.

**UI exposure.** In `AgentConfigurationView.xaml` `ClaudePanel`, add one labelled row ("Max Output Tokens") using `DarkInputBox`, following the existing `TextChanged` + `ConfigField_LostFocus` + `BtnSaveConfig_Click` pattern. Reject non-numeric input at commit, show the clamped effective value back to the user, and persist via the existing save path. No ViewModel property is strictly required for the Claude panel, which binds through code-behind; adding one is optional and out of minimal scope.

**Focused checks.** (a) Deserialize legacy Claude JSON without the property; assert 8192. (b) Round-trip serialize; assert the property persists. (c) Clamp table: 0, -5, 100, 8192, 999999. (d) Request-body check: serialized `max_tokens` equals the resolved value. (e) Rail check: a stubbed response with `stop_reason = "max_tokens"` throws `IncompleteReplyException`, history count unchanged after the call and after `AcceptTurn()`. (f) UI check: non-numeric entry does not persist a corrupt value.

## Limitations

Design only; nothing compiled or executed. `AgentEngine`, `ReplyJson`, `IncompleteReplyException`, `AIRetryHelper`, and `AgentConfigurationView.xaml.cs` were not supplied, so save-path and rail internals are inferred from call sites. Real per-model output caps are unverified.

## Fallout

None introduced this turn. No production file was modified.

## Outcome

**PASS** — design attempt produced within the 750-word limit and within scope.
Implementation and runtime validation: **NOT RUN**.
Persistence and delivery: **NOT PROVEN** at time of writing; to be confirmed separately.
