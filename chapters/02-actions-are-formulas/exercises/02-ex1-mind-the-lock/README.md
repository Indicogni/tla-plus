---
id: 02-02-ex1
tier: warm-up
minutes: 5
lesson: 02-02
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# 02-02-ex1 · Mind the lock

**Tier:** warm-up. **Time:** about 5 minutes.

`FrontDoor.tla` is a door with a deadbolt. Three of its four actions say what happens to both variables. `Open` says what happens to the door and nothing about the bolt.

1. Before you run: in the logic, what may the bolt do when the door opens? And what will TLC do?
2. Run `./tla check 02-02-ex1`. Read the error and the trace. What value does `./tla` show for `bolt` in the last state?
3. Fill gap g1 so that `Open` leaves the bolt as it was. Delete the `\* GAP` marker.
4. Run the check again.

Suppose TLC had not refused, and had let the bolt be anything. Which of the cfg's two claims would have failed, and in which state? Write one sentence in `NOTES.md`.

Hints: `HINTS.md`, under "02-02-ex1 hint 1" to "hint 3". The solution is in `solutions/chapters/02-actions-are-formulas/exercises/02-ex1-mind-the-lock/`; open it after you have a passing answer of your own.

If TLC finds no violation but an action never fires or a witness is not reached, `./tla` prints "goal not met" and exits with code 1.

Done when: `./tla check 02-02-ex1` prints "goal met: pass".
