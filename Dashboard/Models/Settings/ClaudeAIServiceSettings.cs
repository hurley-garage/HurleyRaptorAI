using System.Globalization;

namespace Dashboard.Models.Settings;

public class ClaudeAIServiceSettings
{
    // The upper bound only catches typing errors. A model may allow less and refuse the request.
    public const int DefaultMaxOutputTokens = 8192;
    public const int LowestMaxOutputTokens = 256;
    public const int HighestMaxOutputTokens = 64000;

    public string ApiKey { get; set; } = string.Empty;
    public string SelectedModel { get; set; } = "claude-sonnet-5";
    public List<string> Models { get; set; } = new();
    public int MaxOutputTokens { get; set; } = DefaultMaxOutputTokens;

    // What is sent for a stored value. Zero or less means not set.
    public static int ResolveMaxOutputTokens(int stored) => stored <= 0
        ? DefaultMaxOutputTokens
        : Math.Clamp(stored, LowestMaxOutputTokens, HighestMaxOutputTokens);

    // What a person may enter: digits only, within the bounds. Anything else is refused, not adjusted.
    public static bool TryParseMaxOutputTokens(string? text, out int value) =>
        int.TryParse(text?.Trim(), NumberStyles.None, CultureInfo.InvariantCulture, out value)
        && value is >= LowestMaxOutputTokens and <= HighestMaxOutputTokens;
}