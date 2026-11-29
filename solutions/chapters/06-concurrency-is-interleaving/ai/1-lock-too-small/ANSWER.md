<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# 06-ai1 · Answer

**Verdict: flawed.** Tags: `model-too-small`, `overclaimed-evidence`.

**What the message got wrong.** Every fact in it is true: TLC finds no violation, every action fires, and `SoldOut` is reached. Two things are wrong. The diagnosis: the race in lesson 06-01 was never two clients incrementing `sold` at once (`Book` was already one step). It was a client acting on a check that had gone stale. The evidence: with two clients and two seats, every client can book at most once, so `sold` can never pass `Seats`, and `NoOverbooking` holds in the unfixed spec too. A check that passes on the known-bad version tells you nothing about the fix.

**How to find it.** Before changing anything, decide what evidence would change your mind: a run of this check that could have failed on the known-bad spec. Then ask whether the check could have failed. It could not, so change the model until it can: one seat for two clients (or three clients for two seats). Then TLC reports a violation of `NoOverbooking`. With one seat, both clients pass the check while the flight still has a seat, and each one then takes the mutex in turn and books; every overbooking run has that shape, because once anyone has booked, no check sees a free seat. The mutex does its job, one booking at a time, and the second booking is still one too many. TLC reports no violation of `OneBooking` anywhere in that trace, which is exactly the problem: it states what the mutex does, not what the airline needs.

**Why this needed judgement.** No tool flagged it. Coverage was full, the witness was reached, the invariant named the real requirement. Seeing the flaw meant asking what the constants allowed, which is the step from "the checks passed" to "the checks could have failed".

**The repair.** Take the mutex before the check and release it after the booking, so that the check and the act are inside one critical section. The repaired spec is in `fixed/`: with `Seats = 1` and two clients, TLC finds no violation of `TypeOK` or `NoOverbooking`, every action fires, the flight sells out, and the witness `TurnedAway` shows the check inside the critical section really turning a client away. The course's `output/MCSeatReserve.cfg` runs the same repair on the agent's own module.

**Two sentences for the notes.** The agent put its lock around the booking but not around the check, so two clients can still both see a free seat; it then tested on a flight with a seat for every client, where overbooking was impossible with or without the lock. I asked whether the passing check could have failed, saw it could not, gave the model fewer seats than clients, and TLC produced the overbooking.
