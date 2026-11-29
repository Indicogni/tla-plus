---
id: 02-03-ex2
tier: core
minutes: 8
lesson: 02-03
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# 02-03-ex2 · Lost in the post

**Tier:** core. **Time:** about 8 minutes.

A sender pushes three messages over a link that may deliver each one or lose it. `Send` has a disjunction inside it. The first disjunct, delivery, is complete. The second, loss, has been started and not finished.

1. Run `./tla check 02-03-ex2`. Read the error. Which variable does TLC name, and which branch of `Send` was it computing? The trace's last step tells you.
2. Finish the loss disjunct in gap g1. It needs a line for each variable it changes and a frame for each one it leaves alone. `sent` is already handled outside the disjunction. Delete the `\* GAP` marker.
3. Run the check again. You need both witnesses: a batch in which every message arrives and one in which every message is lost.

Then look at the initial state. How many different states can follow it now, and how many could follow it when `Send` could only deliver? Write both numbers and the reason in `NOTES.md`: what did the `\/` add?

Hints: `HINTS.md`, under "02-03-ex2 hint 1" to "hint 3". The solution is in `solutions/chapters/02-actions-are-formulas/exercises/03-ex2-lost-in-the-post/`; open it after you have a passing answer of your own.

If TLC finds no violation but an action never fires or a witness is not reached, `./tla` prints "goal not met" and exits with code 1.

Done when: `./tla check 02-03-ex2` prints "goal met: pass".
