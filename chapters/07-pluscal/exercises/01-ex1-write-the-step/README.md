---
id: 07-01-ex1
tier: warm-up
minutes: 5
lesson: 07-01
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# 07-01-ex1 · Write the step

**Tier:** warm-up. **Time:** about 5 minutes.

Two clerks pay a bill each from one petty-cash tin. `PettyCashByHand.tla` is the hand-written spec, with a program counter, as in chapter 06. `PettyCash.tla` is the same system in PlusCal, with one label left empty.

1. Run `./tla check 07-01-ex1`. TLC reports that the action property `StepsMatchHand` is violated. Read the trace: the last step is a `Pay` step. What did it change, and what does `Pay(c)` in `PettyCashByHand.tla` change?
2. Fill gap g1 in `PettyCash.tla`: write the statements of the `Pay` label so that the step does exactly what `Pay(c)` does. Delete the `skip` and its `\* GAP` marker.
3. Run the check again. Then scroll to the translation block and compare the translator's `Pay(self)` with the hand-written `Pay(c)`, line by line.

`StepsMatchHand` is the course's check, defined below the translation: every step your algorithm takes must be a step the hand-written spec allows, or a step that changes nothing. Leave it and `PettyCashByHand.tla` as they are. `./tla check` rewrites the translation for you; do not edit it by hand.

Hints: `HINTS.md`, under "07-01-ex1 hint 1" to "hint 3". The solution is in `solutions/chapters/07-pluscal/exercises/01-ex1-write-the-step/`; open it after you have a passing answer of your own.

If TLC finds no violation but an action never fires or the witness `BothPaid` is not reached, `./tla` prints "goal not met" and exits with code 1.

Done when: `./tla check 07-01-ex1` prints "goal met: pass".
