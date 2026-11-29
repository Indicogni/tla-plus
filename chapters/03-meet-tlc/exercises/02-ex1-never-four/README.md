---
id: 03-02-ex1
tier: warm-up
minutes: 5
lesson: 03-02
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# 03-02-ex1 · Never four

**Tier:** warm-up. **Time:** about 5 minutes.

Can the big jug hold exactly 4 cups? Ask TLC the way the lesson asked about 5.

1. Run `./tla check 03-02-ex1`. The starter passes. Read the TLC warning it prints: what does TLC think of a claim that is nothing but `TRUE`?
2. Fill gap g1 in `KitchenMeasures.tla`: claim that the big jug never holds exactly 4 cups.
3. Run the check and read the trace as a recipe. Before you run it, write down how many moves you think the shortest recipe takes.

The cfg already names `INVARIANT NeverFour`. If you change only the module and the result does not change, check that you deleted the `\* GAP` marker. The check also runs `KitchenMeasures.grader.cfg`, the course's own test of your claim in a kitchen where four cups can never happen: there, your claim must pass. Leave that file as it is. The grader does not catch every wrong claim: one about another amount that kitchen never reaches, such as `big # 6`, passes both cfgs. Check that the last state of your trace has 4 cups in the big jug. <!-- lint-allow: number reason=4 is the amount the exercise names, in cups, not a count of states or steps -->

Hints: `HINTS.md`, under "03-02-ex1 hint 1" to "hint 3". The solution is in `solutions/chapters/03-meet-tlc/exercises/02-ex1-never-four/`; open it after you have a passing answer of your own.

Both cfgs must meet their goals: "goal met: violation NeverFour" for `KitchenMeasures.cfg`, and "goal met: pass" for `KitchenMeasures.grader.cfg`. If TLC finds no violation but an action never fires or a witness is not reached, `./tla` prints "goal not met" and exits with code 1.

Done when: `./tla check 03-02-ex1` prints "goal met: violation NeverFour".
