---
id: 15-01-ex1
tier: warm-up
minutes: 5
lesson: 15-01
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# 15-01-ex1 · Frame the ack

**Tier:** warm-up. **Time:** about 5 minutes.

The course's retry queue from 15-01, with one line of `Ack` cut short. It is a `missing-frame` flaw, and here TLC stops with an error the first time it tries to take an `Ack` step, before any invariant can be violated.

1. Run `./tla check 15-01-ex1` and read the error. Which action does TLC name, and which variable?
2. Say in one sentence what a successful attempt should do to that variable. Then fill gap g1 in `RetryQueue.tla`.
3. Run the check again. It must pass with every action firing and both witnesses reached.

TLC stops because it cannot compute the state after `Ack`. A missing frame does not always stop TLC: in 15-ai1 the frame is present and wrong, and the spec runs. Before you move on, write down which of the two you would rather meet in review.

Hints: `HINTS.md`, under "15-01-ex1 hint 1" to "hint 3". The solution is in `solutions/chapters/15-distrust-fluent-specs/exercises/01-ex1-frame-the-ack/`; open it after you have a passing answer of your own.

If TLC finds no violation but an action never fires or a witness is not reached, `./tla` prints "goal not met" and exits with code 1.

Done when: `./tla check 15-01-ex1` prints "goal met: pass".
