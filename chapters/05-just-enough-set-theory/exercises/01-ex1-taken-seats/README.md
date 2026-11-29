---
id: 05-01-ex1
tier: warm-up
minutes: 5
lesson: 05-01
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# 05-01-ex1 · Taken seats

**Tier:** warm-up. **Time:** about 5 minutes.

The fixed box office from the lesson, with one new claim. With no double booking, every sold seat is exactly one pair in `bookings`, so the set of taken seats has as many elements as the set of pairs. `CountsAgree` says so, using a set `Taken` that you write.

1. Run `./tla check 05-01-ex1`. The starter's `Taken` is the empty set, and TLC refutes `CountsAgree` after the first sale. Read the trace: what does `Cardinality` count on each side?
2. Fill gap g1 in `GuardedSeatBooking.tla`: `Taken` is the set of seats that some guest holds. Write it as a filter, `{s \in Seats : ...}`, with a quantifier inside.
3. Run the check again.

The cfg also checks `TakenAreSeats`: `Taken` must hold seats. The set of *guests* who hold a seat is a different set, with a different size, since a guest may hold both seats here; and `bookings` itself has the right size but holds pairs. Either answer fails `TakenAreSeats`.

Hints: `HINTS.md`, under "05-01-ex1 hint 1" to "hint 3". The solution is in `solutions/chapters/05-just-enough-set-theory/exercises/01-ex1-taken-seats/`; open it after you have a passing answer of your own.

If TLC finds no violation but an action never fires or a witness is not reached, `./tla` prints "goal not met" and exits with code 1.

Done when: `./tla check 05-01-ex1` prints "goal met: pass".
