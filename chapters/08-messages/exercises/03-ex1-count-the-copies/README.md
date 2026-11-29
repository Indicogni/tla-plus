---
id: 08-03-ex1
tier: warm-up
minutes: 5
lesson: 08-03
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# 08-03-ex1 · Count the copies

**Tier:** warm-up. **Time:** about 5 minutes.

`PingBag.tla`, with the server's receive step unfinished: it counts a ping but leaves the bag as it was.

1. Run `./tla check 08-03-ex1` and read the trace. Note how TLC prints a bag.
2. Fill gap g1: take exactly one copy of `"ping"` out of the bag. The module's comments show the two bag operators you need.
3. Run the check until it passes with both witnesses: `TwoCopies` (two pings in flight at once) and `AllReceived`.

One wrong answer empties the bag in one go. Before you run it, predict which claim catches it, and after how many steps.

Hints: `HINTS.md`, under "08-03-ex1 hint 1" to "hint 3". The solution is in `solutions/chapters/08-messages/exercises/03-ex1-count-the-copies/`; open it after you have a passing answer of your own.

If TLC finds no violation but an action never fires or a witness is not reached, `./tla` prints "goal not met" and exits with code 1.

Done when: `./tla check 08-03-ex1` prints "goal met: pass".
