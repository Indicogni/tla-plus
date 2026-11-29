---
id: 06-01-ex1
tier: warm-up
minutes: 5
lesson: 06-01
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# 06-01-ex1 · Three clients

**Tier:** warm-up. **Time:** about 5 minutes.

The lesson raced two clients for one seat. Here three clients race for two seats. You write the booking step yourself.

1. Run `./tla check 06-01-ex1`. The starter's `Book` can never happen. Read what TLC reports, and where each client is in the last state of the trace.
2. Fill gap g1 in `SeatReserve.tla`: one more seat is sold, and the client is done. Copy the shape of `Check`.
3. Before you run it, write down how many states the overbooking trace will have, and which steps it must contain. Then run the check and compare.

The check also runs `SeatReserve.grader.cfg`, the course's own test of your `Book`: a flight with a seat for every client, where nobody can be overbooked and the flight must sell out. Leave that file as it is.

Hints: `HINTS.md`, under "06-01-ex1 hint 1" to "hint 3". The solution is in `solutions/chapters/06-concurrency-is-interleaving/exercises/01-ex1-three-clients/`; open it after you have an answer of your own.

Both cfgs must meet their goals: "goal met: violation NoOverbooking" for `SeatReserve.cfg`, and "goal met: pass" for `SeatReserve.grader.cfg`. If TLC finds no violation but an action never fires or a witness is not reached, `./tla` prints "goal not met" and exits with code 1.

Done when: `./tla check 06-01-ex1` prints "goal met: violation NoOverbooking".
