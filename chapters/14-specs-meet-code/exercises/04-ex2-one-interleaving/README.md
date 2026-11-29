---
id: 14-04-ex2
tier: core
minutes: 10
lesson: 14-04
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# 14-04-ex2 · One interleaving

**Tier:** core. **Time:** about 10 minutes.

A page-view counter. Its contract, `Counter.tla`, has one step per increment. The service implements an increment as a read of the counter followed by a write of the value read plus one, with no lock, and logs both halves, as the top of `CounterTrace.tla` describes. `monday.ndjson` and `tuesday.ndjson` are two days of the same service.

This time the TraceSpec is nearly blank. `CounterTrace.tla` gives you its variables, the instance `C` of `Counter`, `Entry`, `Next`, `Spec` and the acceptance check; you write the rest, from the shape every TraceSpec in this chapter has had.

1. Run `./tla check 14-04-ex2`. The first block stops before TLC has checked anything; the other two stop for a different reason. Read both messages.
2. Fill gap g1 in `CounterTrace.tla`: `TypeOK`, and `Init`, the counter's initial state with no line matched yet.
3. Fill gaps g2 and g3: `MatchRead` and `MatchWrite`. Each checks that its line is next and names a known worker. A read is a stuttering step of `Counter`: it changes nothing, and the value read must be the counter's value. A write is the increment: it is `Counter`'s step, and the value written must be what the increment produces.
4. Fill gap g4, the whole of `CounterTrace.cfg`: the spec, the constant (the workers are `"w1"` and `"w2"`), the invariants to check, and deadlock checking off, with the reason in a comment.
5. Run the check until Monday is accepted and Tuesday is rejected.

`CounterTrace.grader.cfg` replays Tuesday's log. Before you look at its verdict, read Tuesday's log and say which line the contract cannot explain. `CounterTrace.stale.cfg` replays Wednesday's, from the day a cache in front of the counter served an old value; a read matcher that does not compare the value lets it through to a later line. `CounterTrace.stranger.cfg` replays Thursday's, from a worker the contract does not list; `Counter`'s step ignores the worker, so only your test on the worker's name can refuse it. Leave the three files as they are.

Then write two sentences in `NOTES.md`: what Monday's acceptance showed about the service, and what it did not. Lesson 14-04's third blind spot is the one to name.

Hints: `HINTS.md`, under "14-04-ex2 hint 1" to "hint 3". The solution is in `solutions/chapters/14-specs-meet-code/exercises/04-ex2-one-interleaving/`; open it after you have a passing answer of your own.

You are done when all four cfgs meet their goals: "goal met: trace-accepted" for `CounterTrace.cfg`, "goal met: trace-rejected at=4" for `CounterTrace.grader.cfg`, and "goal met: trace-rejected at=3" for each of `CounterTrace.stale.cfg` and `CounterTrace.stranger.cfg`.

Done when: `./tla check 14-04-ex2` prints "goal met: trace-accepted".
