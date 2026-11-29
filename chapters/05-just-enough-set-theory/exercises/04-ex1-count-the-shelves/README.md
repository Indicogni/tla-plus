---
id: 05-04-ex1
tier: warm-up
minutes: 5
lesson: 05-04
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# 05-04-ex1 · Count the shelves

**Tier:** warm-up. **Time:** about 5 minutes.

The storeroom ledger from the lesson, with the recursive `Total` unfinished: for a nonempty set of bins it returns 0.

1. Run `./tla check 05-04-ex1`. TLC refutes `LedgerMatches` after the first delivery. Which side of the equation is wrong?
2. Fill gap g1: for a nonempty `S`, pick any bin `b` of `S` with `CHOOSE`, and add `qty[b]` to the `Total` of the other bins of `S`. Name the bin with `LET`.
3. Run the check.

If you forget to take `b` out of `S` before the recursive call, `Total` calls itself on the same set forever, and TLC stops with an error instead of a verdict.

The check also runs `MCInventoryLedger.cfg`, the course's test of your `Total`: a clerk who never writes in the ledger, so the ledger stays at 0 while the shelves fill. There `LedgerMatches` must fail. A `Total` that passes there is not counting the shelves. Leave the two `MC` files as they are.

Hints: `HINTS.md`, under "05-04-ex1 hint 1" to "hint 3". The solution is in `solutions/chapters/05-just-enough-set-theory/exercises/04-ex1-count-the-shelves/`; open it after you have a passing answer of your own.

If TLC finds no violation but an action never fires or a witness is not reached, `./tla` prints "goal not met" and exits with code 1.

Both cfgs must meet their goals, each in its own block of output: "goal met: pass" for `InventoryLedger.cfg` and "goal met: violation LedgerMatches" for `MCInventoryLedger.cfg`. Read each block's goal line, not only the last line.

Done when: `./tla check 05-04-ex1` prints "goal met: pass".
