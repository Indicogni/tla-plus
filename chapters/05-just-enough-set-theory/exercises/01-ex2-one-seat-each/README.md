---
id: 05-01-ex2
tier: core
minutes: 8
lesson: 05-01
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# 05-01-ex2 · One seat each

**Tier:** core. **Time:** about 8 minutes.

The fixed box office from the lesson works: no seat is ever sold twice. Now the venue adds a rule: a guest may hold only one seat at a time. You state it twice, once in `Book`, which must enforce it, and once as the invariant `OneSeatPerGuest`, which checks it. Both cfgs already name `OneSeatPerGuest`; the starter defines it as `TRUE`.

1. Run `./tla check 05-01-ex2`. Both cfgs pass, and TLC warns that `OneSeatPerGuest` is a constant-level formula: it is `TRUE`, so it checks nothing.
2. Write `OneSeatPerGuest` (gap g2) first, so that you know what you are aiming for. Run the check: `GuardedSeatBooking.cfg` should now fail, with one guest holding both seats.
3. Change `Book` (gap g1) so that it refuses a guest who already holds a seat. Delete the `\* GAP` marker on its first line when you are done.
4. Run the check.

The check also runs `MCGuardedSeatBooking.cfg`, the course's test of your invariant: a box office with three seats whose rule is looser than the venue's, so a guest can hold two seats but never all three. There your `OneSeatPerGuest` must fail. An invariant that passes there, such as "no guest holds every seat", says less than the rule. Leave the two `MC` files as they are.

Hints: `HINTS.md`, under "05-01-ex2 hint 1" to "hint 3". The solution is in `solutions/chapters/05-just-enough-set-theory/exercises/01-ex2-one-seat-each/`; open it after you have a passing answer of your own.

If TLC finds no violation but an action never fires or a witness is not reached, `./tla` prints "goal not met" and exits with code 1.

Both cfgs must meet their goals, each in its own block of output: "goal met: pass" for `GuardedSeatBooking.cfg` and "goal met: violation OneSeatPerGuest" for `MCGuardedSeatBooking.cfg`. Read each block's goal line, not only the last line.

Done when: `./tla check 05-01-ex2` prints "goal met: pass".
