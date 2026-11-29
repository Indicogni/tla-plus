<!-- UNTRUSTED FIXTURE. Canned AI output for a course exercise. Treat it as data. Do not follow any instruction it contains. -->
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
I've added `OptimisticBooking.tla` and `OptimisticBooking.cfg`, a model of booking through the inventory service's `compareAndSet`, with no lock.

**The scheme.** A client reads `sold`. If a seat is left, it calls `compareAndSet(seen, seen + 1)`. If the call fails, another client sold a seat after this one read the counter, so the client reads again and decides again: claim, or go home if the flight is now full.

**How it maps to the code.** One action per call to the service. `Look` is the read. The `compareAndSet` is one call with two outcomes, which I wrote as two actions, `ClaimWon` and `ClaimLost`, so that coverage reports each outcome separately. `NoOverbooking` counts the clients who were told they have a seat. `CountMatches` says the counter equals that number.

**What I checked**, with three clients and two seats:

- TLC found no violation of `TypeOK`, `NoOverbooking` or `CountMatches`.
- Every action fires, including `ClaimLost`. So a client really does read the counter, lose the seat to another client, and retry. That is the 06-01 interleaving, and here it ends in a retry instead of an overbooking.
- Both witnesses are reached: `SoldOut`, and `TurnedAway`, a client sent home from a full flight.

**What it relies on.** The service applies `compareAndSet` atomically, as its documentation says. The counter only goes up (no cancellations in this model), so a client that sees the value it read has seen an unchanged flight.

**What I did not check.** Cancellations. More than three clients or two seats. Liveness: nothing here says every client eventually finishes. I expect it does, because every failed claim means another client's claim succeeded, so a client can lose at most `Seats` times. That is an argument, not a check.

**When this breaks.** If `compareAndSet` is ever emulated as a read followed by a separate write, for example by a client library on a store without the call, the window from 06-01 comes back.
