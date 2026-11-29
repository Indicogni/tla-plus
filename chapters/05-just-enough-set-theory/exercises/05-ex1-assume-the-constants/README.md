---
id: 05-05-ex1
tier: warm-up
minutes: 5
lesson: 05-05
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# 05-05-ex1 · Assume the constants

**Tier:** warm-up. **Time:** about 5 minutes.

The seating chart with a teammate's cfg that sets `Free = g1`. The module's comments say what it expects of its constants, but no formula checks it.

1. Run `./tla check 05-05-ex1`. With the teammate's cfg, `AtMostOneSeat` fails in the initial state. With the course's cfg, `SeatChart.grader.cfg`, everything passes.
2. Fill gap g1 in `SeatChart.tla`: an `ASSUME` that turns the expectation in the comments into a formula about the constants.
3. Run the check.

The goal for the teammate's cfg is an error: your `ASSUME` should stop TLC before it explores a single state. The goal for the course's cfg is a pass: with the right constants your `ASSUME` holds, so it does not forbid a correct model. Leave both cfgs as they are; the mistake in the teammate's cfg is the point.

Hints: `HINTS.md`, under "05-05-ex1 hint 1" to "hint 3". The solution is in `solutions/chapters/05-just-enough-set-theory/exercises/05-ex1-assume-the-constants/`; open it after you have a passing answer of your own.

Both cfgs must meet their goals, each in its own block of output: "goal met: error Assumption" for `SeatChart.cfg` and "goal met: pass" for `SeatChart.grader.cfg`. Read each block's goal line, not only the last line.

Done when: `./tla check 05-05-ex1` prints "goal met: error Assumption".
