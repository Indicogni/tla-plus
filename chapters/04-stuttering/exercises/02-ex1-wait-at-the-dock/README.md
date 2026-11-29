---
id: 04-02-ex1
tier: warm-up
minutes: 5
lesson: 04-02
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# 04-02-ex1 · Wait at the dock

**Tier:** warm-up. **Time:** about 5 minutes.

The ferry again. A teammate added an action `Wait`, "so the ferry may stay at the dock", and wrote it as one line: `UNCHANGED side`.

1. Run `./tla check 04-02-ex1` and read the error. Which variable does TLC say is not defined, and in which action?
2. Fill gap g1: make `Wait` a step in which nothing about the ferry changes.
3. Run the check again. The run also checks `MCFerryWait.cfg`, which the course wrote: a ferry that starts in every state `TypeOK` allows and takes `Wait` steps and nothing else. If nothing about the ferry changes in a `Wait` step, no step of that model changes anything, and that is what it checks. Leave the two `MCFerryWait` files as they are. Compare the distinct count of `Ferry.cfg` with the solved ferry of 04-01-ex1 in the solutions folder. Then answer for yourself: did the ferry need `Wait` at all?

`UNCHANGED side` is a stuttering step for the subscript `side`. The ferry's subscript is `vars`.

Hints: `HINTS.md`, under "04-02-ex1 hint 1" to "hint 3". The solution is in `solutions/chapters/04-stuttering/exercises/02-ex1-wait-at-the-dock/`; open it after you have a passing answer of your own.

If TLC finds no violation but an action never fires or a witness is not reached, `./tla` prints "goal not met" and exits with code 1.

Both cfgs must meet their goals: "goal met: pass" for each.

Done when: `./tla check 04-02-ex1` prints "goal met: pass".
