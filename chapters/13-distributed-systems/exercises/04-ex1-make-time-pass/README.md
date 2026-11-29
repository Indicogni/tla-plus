---
id: 13-04-ex1
tier: warm-up
minutes: 5
lesson: 13-04
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# 13-04-ex1 · Make time pass

**Tier:** warm-up. **Time:** about 5 minutes.

`LeaseLock.tla` is the lesson's lease with a one-tick margin, and with no time. `Tick` is a placeholder: only the slow server tick and a release can move anything.

1. Run `./tla check 13-04-ex1`. The starter passes with a coverage gap. A lease in a world without time never runs out, so another client gets the lock only when the holder hands it back; `NoOverlap` holds for the dullest reason there is.
2. Fill gap g1 in `LeaseLock.tla`: one tick of real time passes, and every clock sees it. It is possible while any counter is above zero, and no counter goes below zero. The module defines `Dec` for that.
3. Run the check until it passes with full coverage and both witnesses reached.

Then try two wrong versions, one at a time: tick only the server's counter, then only the clients'. For each one, predict what `./tla` will report, and which line tells you.

The lesson's `specs/LeaseLock.tla` has a `Tick` of its own; write yours before you open it.

Hints: `HINTS.md`, under "13-04-ex1 hint 1" to "hint 3". The solution is in `solutions/chapters/13-distributed-systems/exercises/04-ex1-make-time-pass/`; open it after you have a passing answer of your own.

If TLC finds no violation but an action never fires or a witness is not reached, `./tla` prints "goal not met" and exits with code 1.

Done when: `./tla check 13-04-ex1` prints "goal met: pass".
