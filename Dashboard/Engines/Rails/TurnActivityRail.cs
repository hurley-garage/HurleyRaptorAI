namespace Dashboard.Engines.Rails;

public sealed class TurnActivityRail : IRaptorRail
{
    private readonly TimeProvider _clock;
    private readonly int _threshold;
    private readonly TimeSpan _window;
    private readonly Queue<long> _turns = new();
    private readonly object _sync = new();
    private long? _lastObservation;

    public string Name => "TurnActivity";

    public IReadOnlyList<RailHook> Hooks { get; } =
        [RailHook.BeforeTurn];

    public TurnActivityRail(
        int threshold = 12,
        TimeSpan? window = null,
        TimeProvider? clock = null)
    {
        _threshold = threshold;
        _window = window ?? TimeSpan.FromMinutes(10);
        _clock = clock ?? TimeProvider.System;

        if (_threshold < 1)
            throw new ArgumentOutOfRangeException(nameof(threshold));

        if (_window <= TimeSpan.Zero)
            throw new ArgumentOutOfRangeException(nameof(window));
    }

    public RailResult Evaluate(RailContext context)
    {
        if (context.Hook != RailHook.BeforeTurn)
            return RailResult.Pass();

        lock (_sync)
        {
            var now = _clock.GetTimestamp();

            while (_turns.Count > 0 &&
                   _clock.GetElapsedTime(_turns.Peek(), now) > _window)
            {
                _turns.Dequeue();
            }

            _turns.Enqueue(now);

            while (_turns.Count > _threshold)
                _turns.Dequeue();

            if (_turns.Count < _threshold)
                return RailResult.Pass();

            if (_lastObservation.HasValue &&
                _clock.GetElapsedTime(_lastObservation.Value, now) < _window)
            {
                return RailResult.Pass();
            }

            _lastObservation = now;

            return RailResult.Fail(
                $"At least {_threshold} turns within " +
                $"{_window.TotalMinutes:g} minutes. " +
                "Sustained activity observed; no intervention.");
        }
    }
}
