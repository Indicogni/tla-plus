---
id: 02-02-ex2
tier: core
minutes: 8
lesson: 02-02
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# 02-02-ex2 · Pour a cup

**Tier:** core. **Time:** about 8 minutes.

`Kettle.tla` has three variables and four actions. `Pour` is still a placeholder, `FALSE`: an action that no pair of states satisfies.

1. Run `./tla check 02-02-ex2`. In the first block, `Kettle.cfg`, TLC reports a deadlock: a state with no possible next step. Read the last state of the trace. What would a person do next in that kitchen, and why can the spec not do it?
2. Write `Pour` in gap g1 from its comment: pour out one cup, only while the kettle is switched off. Use bulleted `/\` lines, one conjunct per line. Before you run it, check your action against this question: for each of the three variables, which line says what its new value is?
3. Run the check again. Delete the `\* GAP` marker once your answer works.

The cfg also checks `PourOneCup`, a claim the course wrote about steps: the water goes down only one cup at a time, only while the kettle is switched off, and with the power and the temperature left as they were. If TLC reports it violated, read the last step of the trace. The second block, `Kettle.pour.cfg`, checks `CanPour`: whenever the kettle is off and holds water, a step can pour out one cup. A guard the comment does not ask for, such as pouring only hot water, fails it. The starter fails it after the first `Fill`.

If you see "not completely specified", read which variable TLC names. If you see a violation of `NeverDry`, read the trace: what was the kettle doing when the last cup went?

Hints: `HINTS.md`, under "02-02-ex2 hint 1" to "hint 3". The solution is in `solutions/chapters/02-actions-are-formulas/exercises/02-ex2-pour-a-cup/`; open it after you have a passing answer of your own.

If TLC finds no violation but an action never fires or a witness is not reached, `./tla` prints "goal not met" and exits with code 1.

You are done only when both blocks print the line below and neither prints "goal not met".

Done when: `./tla check 02-02-ex2` prints "goal met: pass".
