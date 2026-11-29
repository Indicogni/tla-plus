---
id: 14-02-ex2
tier: core
minutes: 8
lesson: 14-02
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# 14-02-ex2 · The turnstile's log

**Tier:** core. **Time:** about 8 minutes.

A coin-operated turnstile at a ferry pier. `Turnstile.tla` is its contract: a coin unlocks the arm, one person pushes through and the arm locks again. A push against a locked arm moves nothing, so in the spec it is a stuttering step, not a `Next` step. The controller logs three kinds of line, described at the top of `TurnstileTrace.tla`. `morning.ndjson` is a normal shift. `evening.ndjson` is from the day the arm's latch stuck.

1. Run `./tla check 14-02-ex2`. With every matcher `FALSE`, what do you expect each log's replay to report? Compare with the output.
2. Fill gaps g1 to g3 in `TurnstileTrace.tla`: one matcher for a coin, one for a push that went through, one for a push that did not. Use the spec's own actions where the spec has a step. Check every field the controller logged that the spec can say something about.
3. Fill gap g4 in `TurnstileTrace.cfg`: the invariants to check, and deadlock checking off, with the reason in a comment.
4. Run the check until the morning log is accepted and the evening log is rejected.

`TurnstileTrace.grader.cfg` replays the evening log. Before you look at its verdict, find the line yourself where the evening log stops making sense, and write down why. Two more cfgs test the fields a loose matcher would skip, each on a short hand-written log: `TurnstileTrace.miscount.cfg`, from a controller whose count skips a number, and `TurnstileTrace.jammed.cfg`, from an arm that stayed shut after a coin had unlocked it. Leave all three files as they are.

Hints: `HINTS.md`, under "14-02-ex2 hint 1" to "hint 3". The solution is in `solutions/chapters/14-specs-meet-code/exercises/02-ex2-turnstile-trace/`; open it after you have a passing answer of your own.

All four cfgs must meet their goals: "goal met: trace-accepted" for `TurnstileTrace.cfg`, "goal met: trace-rejected at=6" for `TurnstileTrace.grader.cfg`, "goal met: trace-rejected at=4" for `TurnstileTrace.miscount.cfg`, and "goal met: trace-rejected at=2" for `TurnstileTrace.jammed.cfg`.

Done when: `./tla check 14-02-ex2` prints "goal met: trace-accepted".
