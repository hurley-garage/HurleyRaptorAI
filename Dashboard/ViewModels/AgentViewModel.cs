using System.Collections.ObjectModel;
using System.ComponentModel;
using System.IO;
using System.Runtime.CompilerServices;
using Dashboard.Engines;
using Dashboard.Engines.Rails;
using Dashboard.Models;
using Dashboard.Models.Backchannel;
using Dashboard.Models.Settings;
using Dashboard.Services.AIServices;
using Dashboard.Services.AIServices.Gemini;

namespace Dashboard.ViewModels;

public sealed class AgentViewModel : INotifyPropertyChanged, IDisposable
{
    private readonly AgentEngine _agentEngine;
    private readonly AgentBackchannelQueue _backchannelQueue;
    private readonly AgentResponseProtocolHandler _protocolHandler;
    private readonly AgentBackchannelCommandHandler _commandHandler;
    private readonly TurnActivityGate _turnActivityGate = new(RailFailAction.Block);

    private bool _requiresSessionRecovery;
    private bool _isBusy;
    private bool _isBackchannelBusy;
    private bool _isBackchannelExpanded;
    private string? _errorMessage;
    private string? _statusText;
    private string _selectedModel = string.Empty;
    private CancellationTokenSource? _cts;

    public Func<string, string?, IEnumerable<AgentViewModel>>? PeerResolver { get; set; }

    public string AgentName => _agentEngine.Settings.Agent?.Name ?? _agentEngine.Name;

    // The name this agent's config file is saved under (Dashboard/AgentConfigs/<ConfigFileName>.json)
    // and the exact string a WorkspaceConfig's AgentNames list uses to reference it. Not always the
    // same as the displayed AgentName above, which can be overridden separately via Settings.Agent.Name —
    // needed for Delete Agent to remove the right entry from the workspace config.
    public string ConfigFileName => _agentEngine.Name;

    public string ActiveProvider => _agentEngine.Service != null 
        ? $"Agent ({_agentEngine.Service.ProviderName})"
        : $"Agent ({_agentEngine.Settings.ActiveAIServiceProvider ?? "Disconnected"})";

    public ObservableCollection<ChatMessage> Messages { get; } = new();
    public ObservableCollection<ChatMessage> BackchannelMessages { get; } = new();
    public ObservableCollection<string> AvailableModels { get; } = new();
    public ObservableCollection<AttachmentItem> PendingAttachments { get; } = new();
    public ObservableCollection<AttachmentItem> PendingBackchannelAttachments { get; } = new();

    public AgentSettings Settings => _agentEngine.Settings;

    public bool IsBackchannelExpanded
    {
        get => _isBackchannelExpanded;
        set
        {
            if (_isBackchannelExpanded != value)
            {
                _isBackchannelExpanded = value;
                OnPropertyChanged();
            }
        }
    }

    public string? ActiveDirectory
    {
        get => _agentEngine.Settings.Agent?.ActiveDirectory ?? "Brain/Experiments";
        set
        {
            if (_agentEngine.Settings.Agent != null && _agentEngine.Settings.Agent.ActiveDirectory != value)
            {
                _agentEngine.Settings.Agent.ActiveDirectory = value;
                OnPropertyChanged();
            }
        }
    }

    public string SelectedModel
    {
        get => _selectedModel;
        set
        {
            if (_selectedModel != value && !string.IsNullOrEmpty(value))
            {
                _selectedModel = value;
                OnPropertyChanged();
                SetModelOnActiveSettings(value);
                if (_agentEngine.Service is BaseGeminiAIService geminiService)
                {
                    geminiService.SetModel(value);
                }
                if (ShowReasoningEffort)
                {
                    // An effort level was chosen for the previous model; the new one may refuse it.
                    _agentEngine.Settings.ChatGPT.ReasoningEffort = string.Empty;
                    OnPropertyChanged(nameof(ReasoningEffort));
                    SaveChoice(null, ("SelectedModel", value), ("ReasoningEffort", string.Empty));
                }
                else
                {
                    SaveChoice(null, ("SelectedModel", value));
                }
                OnModelListStatusChanged();
            }
        }
    }

    private const string DefaultEffort = "default";
    private static readonly string[] Efforts = [DefaultEffort, "low", "medium", "high", "xhigh", "max"];
    public IReadOnlyList<string> ReasoningEfforts => Efforts;

    public bool ShowReasoningEffort => _agentEngine.Settings.SelectedProvider == AIProviderType.ChatGPT;

    // "default" is stored as blank and is not sent.
    public string ReasoningEffort
    {
        get => string.IsNullOrWhiteSpace(_agentEngine.Settings.ChatGPT.ReasoningEffort)
            ? DefaultEffort
            : _agentEngine.Settings.ChatGPT.ReasoningEffort.Trim().ToLowerInvariant();
        set
        {
            if (Efforts.Contains(value) && value != ReasoningEffort)
            {
                var stored = value == DefaultEffort ? string.Empty : value;
                _agentEngine.Settings.ChatGPT.ReasoningEffort = stored;
                OnPropertyChanged();
                SaveChoice(_selectedModel, ("ReasoningEffort", stored));
            }
        }
    }

    // Null for providers that do not report where their model list came from.
    public string? ModelListStatus => _agentEngine.Service is not ChatGPTAIService service ? null
        : service.AccountModels == null ? $"Not confirmed for this account. {service.DiscoveryProblem}"
        : IsModelListed(service) ? "OpenAI lists this model for this account."
        : "OpenAI does not list this model for this account, so it may be refused.";

    public bool IsModelUnconfirmed => _agentEngine.Service is ChatGPTAIService service && !IsModelListed(service);

    private bool IsModelListed(ChatGPTAIService service) =>
        service.AccountModels?.Contains(_selectedModel, StringComparer.OrdinalIgnoreCase) == true;

    private void OnModelListStatusChanged()
    {
        OnPropertyChanged(nameof(ModelListStatus));
        OnPropertyChanged(nameof(IsModelUnconfirmed));
    }

    // Saved at once because opening Settings reloads the agent from disk.
    private void SaveChoice(string? forModel, params (string Name, string Value)[] values)
    {
        try { _agentEngine.SaveProviderValues(forModel, values); }
        catch (Exception ex)
        {
            ErrorMessage = $"The change applies now but was not saved, so reloading the agent will undo it: {ex.Message}";
        }
    }

    public bool IsPaused
    {
        get => _agentEngine.Settings.IsPaused;
        set
        {
            if (_agentEngine.Settings.IsPaused != value)
            {
                _agentEngine.Settings.IsPaused = value;
                OnPropertyChanged();
                OnPropertyChanged(nameof(PauseButtonLabel));
                _agentEngine.SaveSettings();

                if (!value)
                {
                    _ = LoadModelsAsync();
                    _ = BootAgent();
                }
            }
        }
    }

    public string PauseButtonLabel => IsPaused ? "Paused" : "Active";

    public bool IsBusy
    {
        get => _isBusy;
        private set
        {
            if (_isBusy != value)
            {
                _isBusy = value;
                OnPropertyChanged();
                OnPropertyChanged(nameof(CanSend));
                OnPropertyChanged(nameof(CanStop));
            }
        }
    }

    public bool IsBackchannelBusy
    {
        get => _isBackchannelBusy;
        private set
        {
            if (_isBackchannelBusy != value)
            {
                _isBackchannelBusy = value;
                OnPropertyChanged();
                OnPropertyChanged(nameof(CanSendBackchannel));
            }
        }
    }

    public bool CanSend => !IsBusy;
    public bool CanStop => IsBusy;
    public bool CanSendBackchannel => !IsBackchannelBusy;

    public string? StatusText
    {
        get => _statusText;
        set
        {
            if (_statusText != value)
            {
                _statusText = value;
                OnPropertyChanged();
            }
        }
    }

    public bool HasError => !string.IsNullOrEmpty(ErrorMessage);

    public string? ErrorMessage
    {
        get => _errorMessage;
        private set
        {
            if (_errorMessage != value)
            {
                _errorMessage = value;
                OnPropertyChanged();
                OnPropertyChanged(nameof(HasError));
            }
        }
    }

    public event PropertyChangedEventHandler? PropertyChanged;

    public AgentViewModel(AgentEngine agentEngine)
    {
        _agentEngine = agentEngine ?? throw new ArgumentNullException(nameof(agentEngine));

        _protocolHandler = new AgentResponseProtocolHandler(
            attachFile: AddAttachment,
            sendNextTurn: () => SendMessageCoreAsync(string.Empty, true, Array.Empty<AttachmentItem>())
        );

        _commandHandler = new AgentBackchannelCommandHandler(
            agentEngine: _agentEngine,
            getAgentName: () => AgentName,
            getActiveDirectory: () => ActiveDirectory,
            peerResolver: (target, sender) => PeerResolver?.Invoke(target, sender) ?? Enumerable.Empty<AgentViewModel>(),
            notifyUi: NotifyBackchannelUIAsync,
            sendMessage: (text, wait, attachments) => System.Windows.Application.Current.Dispatcher.InvokeAsync(() => SendMessageCoreAsync(text, wait, attachments)).Task.Unwrap(),
            isExecutionSuspended: () => _backchannelQueue?.IsSuspended == true
        );

        _backchannelQueue = new AgentBackchannelQueue(
            _agentEngine, _commandHandler.ExecuteCommandAsync, NotifyRaptorInterventionState);

        _requiresSessionRecovery = _backchannelQueue.IsSuspended;

        SyncModelsFromSettings();
        
        if (!IsPaused)
        {
            _ = LoadModelsAsync();
        }
        
        // Auto-boot agent identity and artifact into FIFO queue
        //BootAgent();
    }

    public async Task BootAgent()
    {
        if (IsPaused || _backchannelQueue.IsSuspended)
            return;

        try
        {
            var identity = _backchannelQueue.EnqueueWithSequence(
                new BackchannelCommand
                {
                    Command = "boot_identity",
                    From = AgentName
                });

            var artifact = _backchannelQueue.EnqueueWithSequence(
                new BackchannelCommand
                {
                    Command = "load_current_artifact",
                    From = AgentName
                });

            // Preserve awaited startup semantics without blocking
            // parallel initialization across independent agents.
            while (!_backchannelQueue.IsSuspended)
            {
                var pending = _backchannelQueue.PendingSequences();
                var inflight = _backchannelQueue.InFlightSequences();

                if (!pending.Contains(identity) &&
                    !pending.Contains(artifact) &&
                    !inflight.Contains(identity) &&
                    !inflight.Contains(artifact))
                    break;

                await Task.Delay(25);
            }
        }
        catch (ObjectDisposedException)
        {
            // Agent removed or application shutting down.
        }
        catch (Exception ex)
        {
            ErrorMessage = ex.Message;
            _agentEngine.AppendBackchannelLog(
                "BOOT_FAILED", ex.ToString());
            NotifyRaptorInterventionState();
        }
    }

    public void AddAttachment(AttachmentItem item)
    {
        if (item != null)
            PendingAttachments.Add(item);
    }

    public void RemoveAttachment(AttachmentItem item)
    {
        if (item != null)
            PendingAttachments.Remove(item);
    }

    public void AddBackchannelAttachment(AttachmentItem item)
    {
        if (item != null)
            PendingBackchannelAttachments.Add(item);
    }

    public void RemoveBackchannelAttachment(AttachmentItem item)
    {
        if (item != null)
            PendingBackchannelAttachments.Remove(item);
    }

    public void RefreshFromDisk()
    {
        _agentEngine.ReloadFromDisk();
        SyncModelsFromSettings();
        OnPropertyChanged(nameof(AgentName));
        OnPropertyChanged(nameof(ActiveProvider));
        OnPropertyChanged(nameof(Settings));
        _ = LoadModelsAsync();
    }

    public void SyncModelsFromSettings()
    {
        AvailableModels.Clear();
        var s = _agentEngine.Settings;
        var provider = (s.ActiveAIServiceProvider ?? string.Empty).Trim().ToLowerInvariant();

        List<string>? configModels;
        string? activeSelected;

        switch (provider)
        {
            case "aistudio":
                configModels = s.AiStudio.Models;
                activeSelected = s.AiStudio.SelectedModel;
                break;
            case "enterprise":
            case "enterpriseai":
                configModels = s.EnterpriseAi.Models;
                activeSelected = s.EnterpriseAi.SelectedModel;
                break;
            case "chatgpt":
                configModels = s.ChatGPT.Models;
                activeSelected = s.ChatGPT.SelectedModel;
                break;
            case "claude":
                configModels = s.Claude.Models;
                activeSelected = s.Claude.SelectedModel;
                break;
            case "grok":
                configModels = s.Grok.Models;
                activeSelected = s.Grok.SelectedModel;
                break;
            default:
                configModels = s.VertexAi.Models;
                activeSelected = s.VertexAi.SelectedModel;
                break;
        }

        if (configModels is { Count: > 0 })
        {
            foreach (var m in configModels.Distinct(StringComparer.OrdinalIgnoreCase))
            {
                if (!AvailableModels.Contains(m))
                    AvailableModels.Add(m);
            }
        }

        _selectedModel = !string.IsNullOrWhiteSpace(activeSelected)
            ? activeSelected
            : (AvailableModels.Count > 0 ? AvailableModels[0] : "gemini-2.5-flash");

        if (!AvailableModels.Contains(_selectedModel))
            AvailableModels.Insert(0, _selectedModel);

        OnPropertyChanged(nameof(AvailableModels));
        OnPropertyChanged(nameof(SelectedModel));
        OnPropertyChanged(nameof(ShowReasoningEffort));
        OnPropertyChanged(nameof(ReasoningEffort));
        OnModelListStatusChanged();
    }

    private void SetModelOnActiveSettings(string model)
    {
        var s = _agentEngine.Settings;
        var provider = (s.ActiveAIServiceProvider ?? string.Empty).Trim().ToLowerInvariant();
        switch (provider)
        {
            case "aistudio": s.AiStudio.SelectedModel = model; break;
            case "enterprise":
            case "enterpriseai": s.EnterpriseAi.SelectedModel = model; break;
            case "chatgpt": s.ChatGPT.SelectedModel = model; break;
            case "claude": s.Claude.SelectedModel = model; break;
            case "grok": s.Grok.SelectedModel = model; break;
            default: s.VertexAi.SelectedModel = model; break;
        }
    }

    public async Task LoadModelsAsync()
    {
        var service = _agentEngine.Service;
        if (IsPaused || service == null) return;

        try
        {
            var discoveredModels = await service.GetAvailableModelsAsync();

            if (discoveredModels is { Count: > 0 })
            {
                await System.Windows.Application.Current.Dispatcher.InvokeAsync(() =>
                {
                    // A late answer from a replaced provider must not enter this list.
                    if (!ReferenceEquals(service, _agentEngine.Service)) return;

                    foreach (var model in discoveredModels)
                    {
                        if (!AvailableModels.Contains(model))
                        {
                            AvailableModels.Add(model);
                        }
                    }

                    if (!AvailableModels.Contains(_selectedModel))
                    {
                        AvailableModels.Insert(0, _selectedModel);
                    }
                    OnPropertyChanged(nameof(AvailableModels));
                    OnPropertyChanged(nameof(SelectedModel));
                    OnModelListStatusChanged();
                });
            }
        }
        catch
        {
        }
    }

    public string SaveConfiguration(bool replaceService, bool persistToFile = false)
    {
        string savedPath = string.Empty;

        if (replaceService)
        {
            _agentEngine.InitializeService();
            SyncModelsFromSettings();
        }

        if (persistToFile)
        {
            savedPath = _agentEngine.SaveSettings();
        }

        OnPropertyChanged(nameof(AgentName));
        OnPropertyChanged(nameof(ActiveProvider));
        OnPropertyChanged(nameof(SelectedModel));
        _ = LoadModelsAsync();

        return savedPath;
    }

    private void HoldMachineTurnFailure()
    {
        try
        {
            _backchannelQueue.RequestHardStop();

            _agentEngine.AppendBackchannelLog(
                "RAPTOR_INTERVENTION_PROVIDER_FAILURE",
                "Machine provider turn failed or was cancelled; recovery required.");
        }
        catch (Exception ex)
        {
            _agentEngine.AppendBackchannelLog(
                "RAPTOR_INTERVENTION_HOLD_ERROR", ex.ToString());
        }
        finally
        {
            NotifyRaptorInterventionState();
        }
    }

    public Task SendMessageAsync(string text, bool waitForFollowUp = false)
        => SendMessageCoreAsync(text, waitForFollowUp, null);

    private async Task SendMessageCoreAsync(string text, bool waitForFollowUp,
        IReadOnlyList<AttachmentItem>? protocolAttachments)
    {
        if (protocolAttachments == null && IsBusy)
            return;

        // A human conversation is not a failed machine operation.
        // Wait without blocking the UI or issuing a provider request.
        while (IsBusy)
        {
            if (_backchannelQueue.IsSuspended)
                throw new InvalidOperationException(
                    "Raptor Intervention: waiting machine turn interrupted.");

            await Task.Delay(25);
        }

        if (string.IsNullOrWhiteSpace(text) &&
            (protocolAttachments?.Count ?? PendingAttachments.Count) == 0) return;

        if (protocolAttachments != null)
        {
            if (_backchannelQueue.IsSuspended)
                throw new InvalidOperationException("Raptor Intervention: machine turn suspended.");

            if (protocolAttachments.Any(a =>
                !string.IsNullOrWhiteSpace(a.FilePath) &&
                Dashboard.Services.LibrarianService.IsRuntimeStatePath(
                    AgentEngine.GetRootDirectory(), a.FilePath)))
                throw new InvalidOperationException("RuntimeState cannot be delivered through machine turns.");

            var decision = _turnActivityGate.Evaluate(
                new RailContext("local", AgentName, RailHook.BeforeTurn,
                    null, null, new Dictionary<string, string>(),
                    protocolAttachments.Count), true);

            if (!decision.Allowed)
            {
                _backchannelQueue.RequestHardStop();
                _agentEngine.AppendBackchannelLog("RAIL_BLOCK",
                    $"[TurnActivity] {decision.Observation}");
                NotifyRaptorInterventionState();
                throw new InvalidOperationException(decision.Observation);
            }
        }

        IsBusy = true;
        ErrorMessage = null;
        _cts = new CancellationTokenSource();
        var stopToken = _cts.Token;

        var attachmentsList = protocolAttachments?.ToList() ?? PendingAttachments.ToList();
        if (protocolAttachments == null)
            PendingAttachments.Clear();

        var agentRoleName = _agentEngine.Service != null
            ? $"Agent ({_agentEngine.Service.ProviderName})"
            : $"Agent ({_agentEngine.Settings.ActiveAIServiceProvider ?? "Disconnected"})";

        var userMsg = new ChatMessage 
        { 
            Role = "USER", 
            Text = text,
            Attachments = attachmentsList
        };

        var agentMsg = new ChatMessage 
        { 
            Role = agentRoleName, 
            Text = "", 
            IsThinking = true, 
            ThinkingStatus = "Thinking..." 
        };

        Messages.Add(userMsg);
        Messages.Add(agentMsg);

        _agentEngine.AppendChatLog("USER", text);

        var progress = new Progress<string>(update =>
        {
            System.Windows.Application.Current?.Dispatcher.Invoke(() =>
            {
                agentMsg.ThinkingStatus = update;
                StatusText = update;
            });
        });

        string? responseText = null;

        try
        {
            agentMsg.Text = await _agentEngine.SendMessageAsync(text, attachmentsList, cancellationToken: stopToken,
                status: progress, onText: part => agentMsg.Text += part, acceptTurn: false);

            // The one point of acceptance. A stopped turn is neither remembered nor acted on, and nothing
            // below waits before a command is queued, so Stop cannot come between the two.
            stopToken.ThrowIfCancellationRequested();
            _agentEngine.AcceptTurn();

            responseText = agentMsg.Text;
            _agentEngine.AppendChatLog(agentRoleName, agentMsg.Text);
        }
        // After Stop, a late timeout or connection error is still shown as Stop.
        catch (Exception ex) when (ex is OperationCanceledException || stopToken.IsCancellationRequested)
        {
            if (string.IsNullOrWhiteSpace(agentMsg.Text))
            {
                agentMsg.Text = "[Generation stopped by user]";
            }
            else
            {
                agentMsg.Text += " [Stopped]";
            }
            _agentEngine.AppendChatLog(agentRoleName, agentMsg.Text);

            if (protocolAttachments != null)
            {
                HoldMachineTurnFailure();
                throw;
            }
        }
        catch (Exception ex)
        {
            ErrorMessage = ex.ToString();
            if (string.IsNullOrWhiteSpace(agentMsg.Text) && ex is IncompleteReplyException incomplete)
            {
                agentMsg.Text = incomplete.PartialText;
            }

            if (string.IsNullOrWhiteSpace(agentMsg.Text))
            {
                Messages.Remove(agentMsg);
            }
            else
            {
                agentMsg.Text += " [Incomplete - not acted on]";
                _agentEngine.AppendChatLog(agentRoleName, agentMsg.Text);
            }

            if (protocolAttachments != null)
            {
                HoldMachineTurnFailure();
                throw;
            }
        }
        finally
        {
            _cts?.Dispose();
            _cts = null;
            IsBusy = false;
            StatusText = null;
            agentMsg.IsThinking = false;
        }

        // Process response outside finally so IsBusy is completely reset first
        if (!string.IsNullOrWhiteSpace(responseText))
        {
            // The reply to the boot-identity handshake prompt legitimately has no action to take,
            // but can run long enough (echoing back the injected identity variables) to false-fire
            // AgentResponseProtocolHandler's "forgot the marker" recovery nudge - confirmed
            // 2026-09-12 with Spock. Recognizing it here, from the outbound prompt we ourselves
            // just sent, is a structural signal rather than a guess at the LLM's reply content.
            var isBootAckTurn = text.StartsWith(AgentBackchannelCommandHandler.BootIdentityPromptMarker, StringComparison.Ordinal);

            // Parse any embedded [COMMAND] or [PASS:] blocks generated by the agent and enqueue them
            var embeddedCmd = AgentResponseProtocolHandler.ParseEmbeddedCommand(responseText, AgentName, isBootAckTurn);

            if (await HandleJsonRejectionAsync(embeddedCmd, text, protocolAttachments != null))
                return;

           // if (embeddedCmd != null && (embeddedCmd.Attachments.Count > 0 || embeddedCmd.Payload != null))
            //{
                if (embeddedCmd != null)
                {
                    _backchannelQueue.Enqueue(embeddedCmd);
                }

                //await _protocolHandler.ProcessResponseAsync(responseText, waitForFollowUp);
            //}
        }
    }

    // Returns true when the reply is fully handled here and must not be enqueued.
    // A rejected command gets one correction turn, run immediately as part of this turn
    // rather than queued, so no other turn can use it and none is left behind to replay.
    private async Task<bool> HandleJsonRejectionAsync(
        BackchannelCommand? cmd, string prompt, bool isMachineTurn)
    {
        var rejection = cmd?.JsonRejection;
        var isAppend = string.Equals(cmd?.Command, "append_file", StringComparison.OrdinalIgnoreCase);
        var isCorrectionTurn = isMachineTurn &&
            prompt.StartsWith(AgentResponseProtocolHandler.JsonRejectedMarker, StringComparison.Ordinal);
        var repeatsAppend = isAppend && isCorrectionTurn &&
            prompt.StartsWith(AgentResponseProtocolHandler.FollowUpRejectedMarker, StringComparison.Ordinal);

        if (rejection == null && !repeatsAppend)
            return false;

        var stopReason =
            repeatsAppend ? "The correction tried to append again after the append was already saved." :
            isCorrectionTurn ? "The correction was also invalid JSON." :
            !isAppend && _backchannelQueue.IsSuspended ? "The agent is on hold, so no correction was requested." :
            null;

        _agentEngine.AppendBackchannelLog("RAIL_REJECT",
            $"[CommandJson] {rejection?.Reason} " +
            (stopReason == null
                ? isAppend ? "Append accepted; its follow-up command was not." : "Nothing was executed. One correction requested."
                : $"{stopReason} Nothing in this reply was executed. Human direction required."));

        if (stopReason != null)
        {
            ErrorMessage = $"Raptor rejected a command. {stopReason} " +
                $"Nothing in this reply was executed; human direction required. {rejection?.Reason}";
            return true;
        }

        // The append is valid. Its acknowledgment carries the follow-up rejection.
        if (isAppend)
            return false;

        try
        {
            await SendMessageCoreAsync(
                cmd!.Payload!.Value.GetProperty("message").GetString()!,
                false, Array.Empty<AttachmentItem>());
        }
        catch (Exception ex) when (!isMachineTurn)
        {
            // Any required hold is already set. Do not fault the human's send.
            ErrorMessage ??= ex.Message;
        }

        return true;
    }

    public async Task QueryActiveDirectoryAsync()
    {
        await SendMessageAsync("ActiveDirectory?");
        var lastReply = Messages.LastOrDefault(m => m.Role.StartsWith("Agent"))?.Text?.Trim();
        if (!string.IsNullOrWhiteSpace(lastReply))
        {
            ActiveDirectory = lastReply.Trim('`', '"', ' ');
        }
    }

    public async Task SendBackchannelMessageAsync(string text)
    {
        if (string.IsNullOrWhiteSpace(text) && PendingBackchannelAttachments.Count == 0) return;

        IsBackchannelBusy = true;
        var attachmentsList = PendingBackchannelAttachments.ToList();
        PendingBackchannelAttachments.Clear();

        BackchannelMessages.Add(new ChatMessage
        {
            Role = "BACKCHANNEL_IN",
            Text = text,
            Attachments = attachmentsList
        });

        _agentEngine.AppendBackchannelLog("BACKCHANNEL_IN", text);

        try
        {
            var commands = BackchannelCommand.Parse(text, null); // attachmentsList);
            foreach (var cmd in commands)
            {
                if (!string.IsNullOrWhiteSpace(cmd.Command))
                {
                    if (string.IsNullOrWhiteSpace(cmd.From))
                        cmd.From = AgentName;

                    _backchannelQueue.Enqueue(cmd);
                }
            }

            foreach(var attachment in attachmentsList)
            {
                var rootDir = AgentEngine.GetRootDirectory();
                var qualifiedPath = Path.Combine(rootDir, attachment.FilePath + "");
                var json = File.ReadAllText(qualifiedPath);
                var commands2 = BackchannelCommand.Parse(json, null);
                foreach (var cmd in commands2)
                {
                    if (string.IsNullOrWhiteSpace(cmd.From))
                        cmd.From = AgentName;

                    _backchannelQueue.Enqueue(cmd);
                    
                }
            }
        }
        catch (Exception ex)
        {
            _agentEngine.AppendBackchannelLog("BACKCHANNEL_PARSE_ERROR", ex.ToString());
            BackchannelMessages.Add(new ChatMessage
            {
                Role = "BACKCHANNEL_ERROR",
                Text = $"Parse error: {ex.ToString()}"
            });
        }

        await Task.CompletedTask;
        IsBackchannelBusy = false;
    }

    public void EnqueueExternalCommand(BackchannelCommand cmd)
    {
        _backchannelQueue.Enqueue(cmd);
    }

    private async Task NotifyBackchannelUIAsync(string role, string text)
    {
        await System.Windows.Application.Current.Dispatcher.InvokeAsync(() =>
        {
            BackchannelMessages.Add(new ChatMessage
            {
                Role = role,
                Text = text
            });
        });
    }

    public bool IsRaptorInterventionSuspended => _backchannelQueue.IsSuspended;

    public string RaptorInterventionButtonLabel =>
        IsRaptorInterventionSuspended ? "Held - Recover" : "Hold";

    public IReadOnlyList<long> RaptorInterventionPending()
        => _backchannelQueue.PendingSequences();

    public IReadOnlyList<long> RaptorInterventionInFlight()
        => _backchannelQueue.InFlightSequences();

    public string? RaptorInterventionError => _backchannelQueue.LastError;

    private void NotifyRaptorInterventionState()
    {
        var dispatcher = System.Windows.Application.Current?.Dispatcher;
        if (dispatcher != null && !dispatcher.CheckAccess())
        {
            if (!dispatcher.HasShutdownStarted)
                dispatcher.BeginInvoke(new Action(NotifyRaptorInterventionState));
            return;
        }

        OnPropertyChanged(nameof(IsRaptorInterventionSuspended));
        OnPropertyChanged(nameof(RaptorInterventionButtonLabel));
        OnPropertyChanged(nameof(CanStop));
    }

    public void PauseRaptorIntervention()
    {
        _backchannelQueue.Suspend();
        NotifyRaptorInterventionState();
    }

    public void ResolveRaptorInterventionCommand(long sequence)
    {
        _backchannelQueue.ResolveInFlight(sequence);
        NotifyRaptorInterventionState();
    }

    public bool RequiresRaptorInterventionSessionRecovery =>
        _requiresSessionRecovery;

    public void ResumeRaptorIntervention(bool sessionContextConfirmed = false)
    {
        if (_requiresSessionRecovery &&
            (!sessionContextConfirmed || IsBusy))
        {
            throw new InvalidOperationException(
                "Re-establish and confirm the new agent session context before resuming.");
        }

        _turnActivityGate.Resume();
        _backchannelQueue.Resume();

        _requiresSessionRecovery = false;

        NotifyRaptorInterventionState();
    }

    public void Stop()
    {
        try
        {
            _backchannelQueue.RequestHardStop();
            _agentEngine.AppendBackchannelLog(
                "RAPTOR_INTERVENTION_STOP", "Human hard stop requested.");
        }
        catch (Exception ex)
        {
            ErrorMessage = ex.Message;
        }
        finally
        {
            _cts?.Cancel();
            NotifyRaptorInterventionState();
        }
    }

    public void DismissError() => ErrorMessage = null;

    public void ClearTranscript()
    {
        Messages.Clear();
        ErrorMessage = null;
        //_agentEngine.ClearHistory();
        //_agentEngine.InitializeService();
    }

    private void OnPropertyChanged([CallerMemberName] string? propertyName = null)
        => PropertyChanged?.Invoke(this, new PropertyChangedEventArgs(propertyName));

    public void Dispose()
    {
        _cts?.Cancel();
        _cts?.Dispose();
        _cts = null;
        _backchannelQueue.Dispose();
        _agentEngine.Dispose();
    }
}