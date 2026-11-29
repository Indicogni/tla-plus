---
id: 07-02-ex1
tier: warm-up
minutes: 5
lesson: 07-02
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# 07-02-ex1 · Label the loop

**Tier:** warm-up. **Time:** about 5 minutes.

Two packing stations print shipping labels from one shared roll. The algorithm in `LabelRoll.tla` looks complete, but the translator refuses it.

1. Run `./tla check 07-02-ex1`. Read the message: which line and column does it name, and what statement is there?
2. Fill gap g1: give that statement the label it needs, named `Print`. Delete the `\* GAP` marker.
3. Run the check again. Then read the translation: how many actions does it have, and which statements ended up inside `Print`?

Before you run it, predict: is `Accounted` (every label is still on the roll or printed) safe with the whole loop body in one label? Why?

The cfg's `@coverage` line names `Print`, so the label must have exactly that name.

Hints: `HINTS.md`, under "07-02-ex1 hint 1" to "hint 3". The solution is in `solutions/chapters/07-pluscal/exercises/02-ex1-label-the-loop/`; open it after you have a passing answer of your own.

If TLC finds no violation but `Print` never fires or the witness `RollEmpty` is not reached, `./tla` prints "goal not met" and exits with code 1.

Done when: `./tla check 07-02-ex1` prints "goal met: pass".
