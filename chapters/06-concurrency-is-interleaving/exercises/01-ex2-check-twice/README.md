---
id: 06-01-ex2
tier: core
minutes: 8
lesson: 06-01
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# 06-01-ex2 · Check twice

**Tier:** core. **Time:** about 8 minutes.

A teammate saw the overbooking trace and proposed a fix:

```text
def reserve(client):
    if sold < SEATS:          # check
        if sold < SEATS:      # check again, just to be sure
            sold = sold + 1   # book
        else:
            turn_away(client) # turned away late
```

"The second check catches anyone who sneaked in after the first." `SeatReserve.tla` models the new code, one step per line. The second check is missing.

1. Run `./tla check 06-01-ex2`. Read the starter's deadlock: where are the clients stuck?
2. Fill gap g1: `Recheck(c)` sends the client on to `"book"` if a seat is still free, and to `"late"` if not. Nothing else changes.
3. Before you run it, decide: does the second check fix the overbooking? Then run the check and read the trace.
4. Write one sentence for the teammate: what the second check does not do.

The check also runs `MCSeatReserve.cfg`, the course's own test of your `Recheck`. It glues the second check to the booking, so that no other client can step in between. With that glue your `Recheck` must never overbook, and must turn a late client away. Leave the two `MC` files as they are.

Hints: `HINTS.md`, under "06-01-ex2 hint 1" to "hint 3". The solution is in `solutions/chapters/06-concurrency-is-interleaving/exercises/01-ex2-check-twice/`; open it after you have an answer of your own.

Both cfgs must meet their goals: "goal met: violation NoOverbooking" for `SeatReserve.cfg`, and "goal met: pass" for `MCSeatReserve.cfg`. If TLC finds no violation but an action never fires or a witness is not reached, `./tla` prints "goal not met" and exits with code 1.

Done when: `./tla check 06-01-ex2` prints "goal met: violation NoOverbooking".
