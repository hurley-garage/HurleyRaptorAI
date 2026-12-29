namespace Dashboard.Engines.Rails;

public sealed record TurnGateDecision(
    bool Allowed,
    bool NewlyBlocked = false,
    string? Observation = null);

public sealed class TurnActivityGate
{
    private readonly object _sync = new();
    private readonly int _threshold;
    private readonly TimeSpan _window;
    private readonly TimeProvider _clock;
    private readonly RailFailAction _mode;

    private TurnActivityRail _rail;
    private bool _blocked;
    private string? _reason;

    public TurnActivityGate(
        RailFailAction mode = RailFailAction.LogOnly,
        int threshold = 12,
        TimeSpan? window = null,
        TimeProvider? clock = null)
    {
        if (mode != RailFailAction.LogOnly &&
            mode != RailFailAction.Block)
            throw new ArgumentOutOfRangeException(nameof(mode));

        _mode = mode;
        _threshold = threshold;
        _window = window ?? TimeSpan.FromMinutes(10);
        _clock = clock ?? TimeProvider.System;

        _rail = new TurnActivityRail(
            _threshold, _window, _clock);
    }

    public bool IsBlocked
    {
        get
        {
            lock (_sync)
                return _blocked;
        }
    }

    public TurnGateDecision Evaluate(
        RailContext context, bool isMachineTurn)
    {
        if (!isMachineTurn || context.Hook != RailHook.BeforeTurn)
            return new(true);

        lock (_sync)
        {
            if (_blocked)
                return new(false, false, _reason);

            var result = _rail.Evaluate(context);

            if (result.Passed)
                return new(true);

            if (_mode == RailFailAction.LogOnly)
                return new(true, false, result.Reason);

            _blocked = true;

            _reason =
                $"Machine activity threshold reached: " +
                $"{_threshold} requests within " +
                $"{_window.TotalMinutes:g} minutes. " +
                "Explicit human recovery required.";

            return new(false, true, _reason);
        }
    }

    public void Resume()
    {
        lock (_sync)
        {
            _rail = new TurnActivityRail(
                _threshold, _window, _clock);

            _blocked = false;
            _reason = null;
        }
    }
}
