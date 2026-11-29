---
id: 05-02-ex2
tier: core
minutes: 8
lesson: 05-02
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# 05-02-ex2 · Two shows

**Tier:** core. **Time:** about 8 minutes.

The box office now sells two performances, `matinee` and `evening`, with the same seats and guests. The chart becomes one function of two arguments: `seat[sh, s]` is the guest in seat `s` at show `sh`, or `Free`. The rule becomes: a guest may hold one seat *per show*. A teammate started the change. `Cancel`, `Next`, the invariant `OneSeatPerShow`, the action property `NoResale` (a sold seat never passes to another guest) and the two witnesses already use the new shape; `TypeOK`, `Init` and `Book` still describe one show.

1. Run `./tla check 05-02-ex2`. TLC stops with "Attempted to apply function:", and the `raw log:` line in your terminal names the file with the rest: the argument was `<<matinee, aisle>>`, "which is not in the domain of the function". The chart's domain is still `Seats`. Who asked it about a pair? The terminal points at `Init`, because the raw log says the error came "While working on the initial state": TLC checks the invariants on every initial state. The last lines of the raw log's list of nested positions are the expression that asked.
2. Read `Cancel`: it is your model for the new shape. `seat[sh, s]` means `seat[<<sh, s>>]`, and `EXCEPT ![sh, s]` changes the one entry at that pair.
3. Change `TypeOK` (gap g1), `Init` (g2) and `Book` (g3) so that the chart's domain is `Shows \X Seats`. 05-02's IN YOUR EDITOR shows `[x \in A \X B |-> e]`.
4. Run the check until it passes with both witnesses: both shows full, and some guest with a seat at each show.

The check also runs two course tests of your `TypeOK`, and it must be violated in both: `MCSeatChart.cfg` starts from the teammate's old chart, a function of the seats alone, and `MCSeatChart.range.cfg` from a chart over `Shows \X Seats` with a seat's name in every entry. Leave the `MC` files as they are.

Hints: `HINTS.md`, under "05-02-ex2 hint 1" to "hint 3". The solution is in `solutions/chapters/05-just-enough-set-theory/exercises/02-ex2-two-shows/`; open it after you have a passing answer of your own.

If TLC finds no violation but an action never fires or a witness is not reached, `./tla` prints "goal not met" and exits with code 1.

All three cfgs must meet their goals, each in its own block of output: "goal met: pass" for `SeatChart.cfg` and "goal met: violation TypeOK" for both `MCSeatChart` cfgs. Read each block's goal line, not only the last line.

Done when: `./tla check 05-02-ex2` prints "goal met: pass".
