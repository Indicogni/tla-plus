---
id: 07-05-ex2
tier: core
minutes: 8
lesson: 07-05
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# 07-05-ex2 · Know when to stop

**Tier:** core. **Time:** about 8 minutes.

A barista puts the `Orders = 3` cups of one rush on the pass, a counter with room for `Room = 2`, and a runner takes them to the tables. In `CoffeePass.tla`, the runner loops `while TRUE`, like a real service. TLC reports a deadlock at the end of the rush.

1. Run `./tla check 07-05-ex2`. Read the last state of the trace: where is each process, and what is the runner waiting for?
2. Fill gap g1: make the runner stop once every order of the rush has been served. Keep deadlock checking on and leave the cfg as it is. Delete the `\* GAP` marker.
3. Run the check again. Then look at the end of the translation: what is there now that was not there before, and why?

The cfg asks for the witness `RushOver`: a state in which both processes are `"Done"`. A fix that keeps the runner looping, for example by giving it a step that does nothing while the pass is empty, ends the deadlock report but never lets the runner finish, so `./tla` reports `RushOver` not reached. Coverage alone would not catch it: while the runner's body is a `while TRUE` loop, the translator writes no `Terminating` for coverage to miss.

Hints: `HINTS.md`, under "07-05-ex2 hint 1" to "hint 3". The solution is in `solutions/chapters/07-pluscal/exercises/05-ex2-know-when-to-stop/`; open it after you have a passing answer of your own.

If TLC finds no violation but an action never fires or a witness is not reached, `./tla` prints "goal not met" and exits with code 1.

Done when: `./tla check 07-05-ex2` prints "goal met: pass".
