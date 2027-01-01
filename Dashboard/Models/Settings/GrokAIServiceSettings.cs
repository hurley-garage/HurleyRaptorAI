namespace Dashboard.Models.Settings;

/// <summary>
/// Settings for the Grok provider (xAI).
/// Public-facing name: "Grok (xAI)".
/// </summary>
public class GrokAIServiceSettings
{
    public string ApiKey { get; set; } = string.Empty;
    public string SelectedModel { get; set; } = "grok-4.7";
    public List<string> Models { get; set; } = new();
}
