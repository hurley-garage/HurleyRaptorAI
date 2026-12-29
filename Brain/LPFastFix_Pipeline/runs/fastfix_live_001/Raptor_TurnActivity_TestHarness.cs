using Dashboard.Engines.Rails;

void Check(bool passed, string name)
{
    if (!passed)
        throw new Exception("FAIL: " + name);

    Console.WriteLine("PASS: " + name);
}

var context = new RailContext(
    "test", "AgentA", RailHook.BeforeTurn,
    null, null, new Dictionary<string, string>());

var clock = new TestClock();
var rail = new TurnActivityRail(clock: clock);

Check(Enumerable.Range(1, 11)
    .All(_ => rail.Evaluate(context).Passed),
    "First eleven turns pass");

Check(!rail.Evaluate(context).Passed,
    "Twelfth turn produces observation");

Check(rail.Evaluate(context).Passed,
    "Repeated observation suppressed");

clock.Advance(TimeSpan.FromMinutes(11));

Check(rail.Evaluate(context).Passed,
    "Expired activity removed");

Check(Enumerable.Range(1, 10)
    .All(_ => rail.Evaluate(context).Passed),
    "New activity window starts normally");

Check(!rail.Evaluate(context).Passed,
    "Observation rearmed after window");

var secondAgent = new TurnActivityRail(clock: clock);

Check(secondAgent.Evaluate(context with
    { AgentName = "AgentB" }).Passed,
    "Independent agent monitor");

var otherHook = new TurnActivityRail(1, clock: clock);

Check(otherHook.Evaluate(context with
    { Hook = RailHook.BeforeCommand }).Passed,
    "Unrelated hook ignored");

Check(!otherHook.Evaluate(context).Passed,
    "BeforeTurn hook observes activity");

Console.WriteLine("All nine checks passed. No external AI calls.");

sealed class TestClock : TimeProvider
{
    private long _ticks;

    public override long TimestampFrequency =>
        TimeSpan.TicksPerSecond;

    public override long GetTimestamp() => _ticks;

    public void Advance(TimeSpan elapsed) =>
        _ticks += elapsed.Ticks;
}
