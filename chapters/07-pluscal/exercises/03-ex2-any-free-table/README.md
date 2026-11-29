---
id: 07-03-ex2
tier: core
minutes: 8
lesson: 07-03
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# 07-03-ex2 · Any free table

**Tier:** core. **Time:** about 8 minutes.

Restaurant hosts seat arriving parties. In `HostStand.tla`, a host picks a table with `with t \in Tables`: any table, including one where a party already sits. The second party then replaces the first in the table plan.

1. Run `./tla check 07-03-ex2` and read the trace. Which invariant fails, and in what state?
2. Fill gap g1: change the `with` so that a host chooses only among tables where nobody sits. Keep the label `Seat` and the assignment below the gap. Delete the `\* GAP` marker.
3. Run the check again. Then read the translation of `Seat`. What does `with` become, and what happens to a host if the set it chooses from is empty?

There is more than one correct answer: a smaller set to choose from, or an `await` inside the `with`. Try to say why both work.

Hints: `HINTS.md`, under "07-03-ex2 hint 1" to "hint 3". The solution is in `solutions/chapters/07-pluscal/exercises/03-ex2-any-free-table/`; open it after you have a passing answer of your own.

If TLC finds no violation but an action never fires or the witness `AllTablesTaken` is not reached, `./tla` prints "goal not met" and exits with code 1.

Done when: `./tla check 07-03-ex2` prints "goal met: pass".
