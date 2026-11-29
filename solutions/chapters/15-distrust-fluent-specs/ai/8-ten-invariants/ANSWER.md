<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# 15-ai8 · Answer

**Verdict: flawed.** Tags: `vacuous-property`, `type-only-invariant`, `overclaimed-evidence`. The list is also useful, measured.

**The four piles.**

- *False of the real queue:* `Inv8` ("workers drain the queue before taking new work"). TLC refutes it on the first `Deliver`, with the other job still pending. The real queue never promised that.
- *About the constants:* `Inv10` (`MaxAttempts >= 1`). It mentions no variable; TLC evaluates it once and warns that it is a constant-level formula. It belongs in an `ASSUME`.
- *Restating `TypeOK`:* `Inv1` and `Inv2` say each variable has the right kind of value, and `Inv7` follows from `done` being a subset of `Jobs`. None can kill a mutant that `TypeOK` lets through.
- *Worth measuring:* `Inv3`, `Inv4`, `Inv5`, `Inv6`, `Inv9`.

**`Kept`.** Each of the five kills a different hand mutant: `Inv4` (attempts bounded) kills mutant a, retried past the budget; `Inv5` (dead only after the last attempt) kills b; `Inv6` (never queued while in flight) kills c; `Inv9` (every settled job was attempted) kills d, acknowledged while still waiting; `Inv3` (never both acknowledged and dead-lettered) kills e. The solution's `output/RetryQueueProps.tla` defines `Kept` as their conjunction, and its cfg checks `TypeOK` and `Kept`: it passes on the real queue with every action firing and both witnesses reached, and each of `MCMutants.a.cfg` to `MCMutants.e.cfg` reports a violation of `Kept`.

**Compared with the course's four.** `NoDoubleDelivery`, `AttemptsBounded` and `DeadOnlyAfterLast` say what `Inv6`, `Inv4` and `Inv5` say, and kill c, a and b. Mutants d and e get past all four: `specs/MCRetryQueueMutants.d.cfg` and `.e.cfg` pass. `Inv9` and `Inv3` catch them. On those two points the assistant's list beat the course's.

**What the message got wrong.** "More invariants means more chances to catch a regression" counts claims instead of weighing them. Ten invariants contained a false one, an assumption and three restatements; added to CI as delivered, the false one would have failed every build, and the other four would have added nothing but reading time.

**Two sentences for the notes.** Half the list was noise: one candidate is false of the queue, one is about the constants, and three restate `TypeOK`. The other five each kill a hand mutant, and two of them catch mutants the course's own invariants miss, which only measuring showed.
