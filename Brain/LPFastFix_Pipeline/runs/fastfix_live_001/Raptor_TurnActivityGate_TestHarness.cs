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

var gateClock = new TestClock();

var gate = new TurnActivityGate(
    RailFailAction.Block, 3, clock: gateClock);

Check(Enumerable.Range(1, 20).All(_ =>
    gate.Evaluate(context, false).Allowed),
    "Human conversation does not trigger machine rail");

var calls = 0;

TurnGateDecision MachineRequest()
{
    var decision = gate.Evaluate(context, true);
    if (decision.Allowed)
        calls++;
    return decision;
}

Check(MachineRequest().Allowed && MachineRequest().Allowed,
    "First two machine requests admitted");

var blocked = MachineRequest();

Check(!blocked.Allowed && blocked.NewlyBlocked &&
    gate.IsBlocked && calls == 2,
    "Threshold blocks before simulated provider call");

Check(!MachineRequest().Allowed && calls == 2,
    "Further machine requests blocked");

gateClock.Advance(TimeSpan.FromHours(1));

Check(!MachineRequest().Allowed && calls == 2,
    "Elapsed time cannot automatically resume activity");

Check(gate.Evaluate(context, false).Allowed && gate.IsBlocked,
    "Human access preserved without clearing latch");

var independent = new TurnActivityGate(
    RailFailAction.Block, 3, clock: gateClock);

Check(independent.Evaluate(context, true).Allowed,
    "Other agent remains independent");

gate.Resume();

Check(!gate.IsBlocked && MachineRequest().Allowed &&
    calls == 3,
    "Explicit recovery clears latch and history");

var monitorOnly = new TurnActivityGate(
    RailFailAction.LogOnly, 1, clock: gateClock);

var observed = monitorOnly.Evaluate(context, true);

Check(observed.Allowed && observed.Observation != null &&
    !monitorOnly.IsBlocked,
    "LogOnly reports without blocking");

Check(monitorOnly.Evaluate(context, true).Allowed,
    "LogOnly cooldown does not block");

Console.WriteLine("All ten intervention checks passed.");

sealed class TestClock : TimeProvider
{
    private long _ticks;

    public override long TimestampFrequency =>
        TimeSpan.TicksPerSecond;

    public override long GetTimestamp() => _ticks;

    public void Advance(TimeSpan elapsed) =>
        _ticks += elapsed.Ticks;
}

