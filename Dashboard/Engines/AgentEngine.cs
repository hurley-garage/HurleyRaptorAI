using System.IO;
using System.Text;
using System.Text.Json;
using System.Text.Json.Nodes;
using Dashboard.Models;
using Dashboard.Models.Settings;
using Dashboard.Services.AIServices;
using Dashboard.Services.AIServices.Gemini;

namespace Dashboard.Engines;

public sealed class AgentEngine : IDisposable
{
    private IAIService? _service;
    private string? _sourceFilePath;
    private readonly object _logLock = new();
    private readonly TimeSpan _requestTimeout = TimeSpan.FromSeconds(120);

    public string Name { get; private set; }
    public AgentSettings Settings { get; private set; }
    public IAIService? Service => _service;
    public string? SourceFilePath => _sourceFilePath;

    public AgentEngine(string name, AgentSettings settings, string? sourceFilePath = null)
    {
        Name = string.IsNullOrWhiteSpace(name) ? "Agent Engine" : name.Trim();
        Settings = settings ?? throw new ArgumentNullException(nameof(settings));
        _sourceFilePath = NormalizePath(sourceFilePath);
        InitializeService();
    }

    public static AgentEngine FromConfigFile(string agentName, string configFilePath)
    {
        var resolvedPath = ResolvePath(configFilePath, agentName);
        if (!File.Exists(resolvedPath))
            throw new FileNotFoundException($"Agent configuration file not found: {resolvedPath}");

        var json = File.ReadAllText(resolvedPath);
        var settings = JsonSerializer.Deserialize<AgentSettings>(json, new JsonSerializerOptions
        {
            PropertyNameCaseInsensitive = true
        }) ?? new AgentSettings();

        return new AgentEngine(agentName, settings, resolvedPath);
    }

    public void ReloadFromDisk()
    {
        var targetPath = !string.IsNullOrWhiteSpace(_sourceFilePath) && File.Exists(_sourceFilePath)
            ? _sourceFilePath
            : ResolvePath($"{Name}.json", Name);

        if (!File.Exists(targetPath)) return;

        var json = File.ReadAllText(targetPath);
        var settings = JsonSerializer.Deserialize<AgentSettings>(json, new JsonSerializerOptions
        {
            PropertyNameCaseInsensitive = true
        });

        if (settings != null)
        {
            Settings = settings;
            _sourceFilePath = NormalizePath(targetPath);
            InitializeService();
        }
    }

    public void InitializeService()
    {
        _service?.Dispose();
        _service = null;
        _service = AIServiceFactory.Create(Settings.SelectedProvider, Settings);
    }

    public async Task<string> SendMessageAsync(
        string userMessage,
        IEnumerable<AttachmentItem>? attachments = null,
        CancellationToken cancellationToken = default,
        IProgress<string>? status = null,
        Action<string>? onText = null,
        bool acceptTurn = true)
    {
        if (_service == null)
            throw new InvalidOperationException("Agent does not have an active AI service. Check API keys and provider configuration.");

        var requestAttachments = attachments?.ToList() ?? new List<AttachmentItem>();

        using var timeoutCts = new CancellationTokenSource(_requestTimeout);
        using var linkedCts = CancellationTokenSource.CreateLinkedTokenSource(cancellationToken, timeoutCts.Token);

        try
        {
            string reply;
            if (onText != null && requestAttachments.Count == 0 && _service is BaseGeminiAIService gemini)
            {
                var text = new StringBuilder();
                await foreach (var part in gemini.StreamMessageAsync(userMessage, status, linkedCts.Token))
                {
                    text.Append(part);
                    onText(part);
                }
                reply = text.ToString();
            }
            else
            {
                reply = await _service.SendMessageAsync(userMessage, requestAttachments, linkedCts.Token, status);
            }

            // A provider may finish in spite of Stop or the time limit. Its reply is still too late.
            linkedCts.Token.ThrowIfCancellationRequested();

            if (acceptTurn) AcceptTurn();
            return reply;
        }
        catch (OperationCanceledException) when (timeoutCts.IsCancellationRequested && !cancellationToken.IsCancellationRequested)
        {
            throw new TimeoutException($"The request to {_service.ProviderName} timed out after {_requestTimeout.TotalSeconds} seconds. Check network and credentials.");
        }
    }

    // The provider remembers the last reply only after this. A caller that still has to decide passes acceptTurn: false.
    public void AcceptTurn() => (_service as ITurnHistory)?.AcceptTurn();

    public void AppendChatLog(string role, string text)
    {
        try
        {
            var logsDir = GetAgentLogsDirectory();
            Directory.CreateDirectory(logsDir);
            var logFilePath = NormalizePath(Path.Combine(logsDir, $"{Name}_chat.log"));

            var timestamp = DateTime.Now.ToString("yyyy-MM-dd HH:mm:ss");
            var entry = $"[{timestamp}] [{role}]{Environment.NewLine}{text}{Environment.NewLine}{new string('-', 60)}{Environment.NewLine}";

            lock (_logLock)
            {
                File.AppendAllText(logFilePath, entry);
            }
        }
        catch
        {
            // Ignore logging errors
        }
    }

    public void AppendBackchannelLog(string role, string text)
    {
        try
        {
            var logsDir = GetAgentLogsDirectory();
            Directory.CreateDirectory(logsDir);
            var logFilePath = NormalizePath(Path.Combine(logsDir, $"{Name}_backchannel.log"));

            var timestamp = DateTime.Now.ToString("yyyy-MM-dd HH:mm:ss");
            var entry = $"[{timestamp}] [{role}]{Environment.NewLine}{text}{Environment.NewLine}{new string('-', 60)}{Environment.NewLine}";

            lock (_logLock)
            {
                File.AppendAllText(logFilePath, entry);
            }
        }
        catch
        {
            // Ignore logging errors
        }
    }

    public void ClearHistory() => _service?.ClearHistory();

    public void Dispose()
    {
        _service?.Dispose();
        _service = null;
    }

    public string SaveSettings(string? directoryPath = null)
    {
        string targetPath;

        if (!string.IsNullOrWhiteSpace(directoryPath))
        {
            targetPath = NormalizePath(Path.Combine(directoryPath, $"{Name}.json"));
        }
        else if (!string.IsNullOrWhiteSpace(_sourceFilePath))
        {
            targetPath = _sourceFilePath;
        }
        else
        {
            var configsDir = GetAgentConfigsDirectory();
            Directory.CreateDirectory(configsDir);
            targetPath = NormalizePath(Path.Combine(configsDir, $"{Name}.json"));
        }

        var dir = Path.GetDirectoryName(targetPath);
        if (!string.IsNullOrWhiteSpace(dir))
            Directory.CreateDirectory(dir);

        var json = JsonSerializer.Serialize(Settings, new JsonSerializerOptions
        {
            WriteIndented = true
        });

        File.WriteAllText(targetPath, json);
        _sourceFilePath = targetPath;
        return _sourceFilePath;
    }

    // Writes only these values of the active provider. Settings may hold unsaved edits from the
    // configuration drawer, so everything else is kept as it is on disk. When forModel is given,
    // the values belong to that model and are refused if a different one is saved.
    public void SaveProviderValues(string? forModel, params (string Name, string Value)[] values)
    {
        if (string.IsNullOrWhiteSpace(_sourceFilePath) || !File.Exists(_sourceFilePath))
            throw new FileNotFoundException("This agent has no saved configuration file.");

        var section = Settings.SelectedProvider switch
        {
            AIProviderType.GeminiAiStudio => nameof(AgentSettings.AiStudio),
            AIProviderType.GeminiEnterprise => nameof(AgentSettings.EnterpriseAi),
            AIProviderType.ChatGPT => nameof(AgentSettings.ChatGPT),
            AIProviderType.Claude => nameof(AgentSettings.Claude),
            AIProviderType.Grok => nameof(AgentSettings.Grok),
            _ => nameof(AgentSettings.VertexAi)
        };

        // Property names match regardless of case, as they do when a configuration is loaded.
        var root = JsonNode.Parse(File.ReadAllText(_sourceFilePath), new JsonNodeOptions { PropertyNameCaseInsensitive = true })!.AsObject();
        if (root[section] is not JsonObject provider)
            root[section] = provider = new JsonObject(root.Options);
        if (forModel != null)
        {
            var saved = (string?)provider["SelectedModel"] ?? new ChatGptAIServiceSettings().SelectedModel;
            if (!string.Equals(saved.Trim(), forModel.Trim(), StringComparison.OrdinalIgnoreCase))
                throw new InvalidOperationException($"The saved model is still {saved}.");
        }
        foreach (var (name, value) in values)
            provider[name] = value;

        // Replaced in one step, so a failed write leaves the saved file as it was.
        var copy = _sourceFilePath + ".tmp";
        try
        {
            File.WriteAllText(copy, root.ToJsonString(new JsonSerializerOptions { WriteIndented = true }));
            File.Move(copy, _sourceFilePath, overwrite: true);
        }
        finally
        {
            File.Delete(copy);
        }
    }

    public static string GetAgentConfigsDirectory()
    {
        var root = GetRootDirectory();
        var target = Path.Combine(root, "Dashboard", "AgentConfigs");
        return NormalizePath(target);
    }

    public static string GetAgentLogsDirectory()
    {
        var root = GetRootDirectory();
        var target = Path.Combine(root, "Dashboard", "Agentlogs");
        return NormalizePath(target);
    }

    public static string ResolvePath(string path, string? fallbackAgentName = null)
    {
        var fileName = Path.GetFileName(path);
        if (string.IsNullOrWhiteSpace(fileName) && !string.IsNullOrWhiteSpace(fallbackAgentName))
        {
            fileName = fallbackAgentName.EndsWith(".json", StringComparison.OrdinalIgnoreCase)
                ? fallbackAgentName
                : $"{fallbackAgentName}.json";
        }

        var configsDir = GetAgentConfigsDirectory();

        if (!string.IsNullOrWhiteSpace(fileName))
        {
            var primaryCandidate = NormalizePath(Path.Combine(configsDir, fileName));
            if (File.Exists(primaryCandidate))
                return primaryCandidate;
        }

        if (Path.IsPathRooted(path) && File.Exists(path))
            return NormalizePath(path);

        var root = GetRootDirectory();
        var checks = new[]
        {
            Path.Combine(configsDir, path),
            Path.Combine(root, "AgentConfigs", path),
            Path.Combine(AppDomain.CurrentDomain.BaseDirectory, "AgentConfigs", path),
            Path.Combine(AppDomain.CurrentDomain.BaseDirectory, path)
        };

        foreach (var c in checks)
        {
            var norm = NormalizePath(c);
            if (File.Exists(norm)) return norm;

            var jsonNamed = norm.EndsWith(".json", StringComparison.OrdinalIgnoreCase) ? norm : $"{norm}.json";
            if (File.Exists(jsonNamed)) return jsonNamed;
        }

        return NormalizePath(Path.Combine(configsDir, fileName ?? path));
    }

    public static string GetRootDirectory()
    {
        try
        {
            var checks = new[]
            {
                Path.Combine(AppDomain.CurrentDomain.BaseDirectory, "appsettings.json"),
                Path.Combine(Directory.GetCurrentDirectory(), "appsettings.json"),
                Path.Combine(Directory.GetCurrentDirectory(), "Dashboard", "appsettings.json")
            };

            foreach (var cfg in checks)
            {
                if (File.Exists(cfg))
                {
                    var doc = JsonDocument.Parse(File.ReadAllText(cfg));
                    if (doc.RootElement.TryGetProperty("RootPath", out var elem))
                    {
                        var root = elem.GetString();
                        if (!string.IsNullOrWhiteSpace(root) && Directory.Exists(root))
                            return NormalizePath(root);
                    }
                }
            }
        }
        catch { }

        var current = new DirectoryInfo(AppDomain.CurrentDomain.BaseDirectory);
        while (current != null)
        {
            if (Directory.Exists(Path.Combine(current.FullName, "Dashboard", "AgentConfigs")))
                return NormalizePath(current.FullName);

            if (Directory.Exists(Path.Combine(current.FullName, "AgentConfigs")))
                return NormalizePath(current.FullName);

            current = current.Parent;
        }

        return NormalizePath(AppDomain.CurrentDomain.BaseDirectory);
    }

    public static string NormalizePath(string? path)
    {
        return string.IsNullOrWhiteSpace(path) ? string.Empty : path.Replace('\\', '/');
    }
}