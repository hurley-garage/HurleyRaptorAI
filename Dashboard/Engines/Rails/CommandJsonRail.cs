using System.Text.Json;

namespace Dashboard.Engines.Rails;

/// <summary>
/// Validates one raw agent-emitted command candidate before Raptor accepts it.
/// Uses the handler's own deserializer, so rail and parser cannot disagree.
/// </summary>
public sealed class CommandJsonRail : IRaptorRail
{
    public string Name => "CommandJson";
    public IReadOnlyList<RailHook> Hooks { get; } = [RailHook.BeforeAcceptance];

    public RailResult Evaluate(RailContext context)
    {
        if (context.Hook != RailHook.BeforeAcceptance)
            return RailResult.Pass();

        try
        {
            AgentResponseProtocolHandler.DeserializeCandidate(context.Payload ?? string.Empty);
            return RailResult.Pass();
        }
        catch (JsonException ex)
        {
            // System.Text.Json reports the cause, line and byte position (zero-based).
            return RailResult.Fail(ex.Message);
        }
    }
}
