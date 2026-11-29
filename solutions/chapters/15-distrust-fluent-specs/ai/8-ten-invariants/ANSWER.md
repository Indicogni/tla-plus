<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# 15-ai8 · Answer

**Verdict: flawed.** Tags: `vacuous-property`, `type-only-invariant`, `overclaimed-evidence`. The list is also useful, measured.

**The four piles.**

- *False of the real queue:* `Inv8` ("workers drain the queue before taking new work"). TLC refutes it on the first `Deliver`, with the other job still pending. The real queue never promised that.
- *About the constants:* `Inv10` (`MaxAttempts >= 1`). It mentions no variable; TLC evaluates it once and warns that it is a constant-level formula. It belongs in an `ASSUME`.
- *Restating `TypeOK`:* `Inv1` and `Inv2` say each variable has the right kind of value, and `Inv7` follows from `done` being a subset of `Jobs`. None can kill a mutant that `TypeOK` lets through.
- *Worth measuring:* `Inv3`, `Inv4`, `Inv5`, `Inv6`, `Inv9`.

**`Kept`.** Each of the five kills at least one hand mutant: `Inv4` (attempts bounded) kills mutant a, retried past the budget; `Inv5` (dead only after the last attempt) kills b; `Inv6` (never queued while in flight) kills c; `Inv9` (every settled job was attempted) kills d, acknowledged while still waiting; `Inv3` (never both acknowledged and dead-lettered) kills e, and c and d too, because both let a job be acknowledged and later dead-lettered. So `Inv3`, `Inv4` and `Inv5` alone kill all five. `Inv6` and `Inv9` stay under the README's rule, and each names the rule its mutant breaks more directly than `Inv3` does; a `Kept` of the three passes the checks too, and is defensible if your notes say so. The solution's `output/RetryQueueProps.tla` defines `Kept` as their conjunction, and its cfg checks `TypeOK` and `Kept`: it passes on the real queue with every action firing and both witnesses reached, and each of `MCMutants.a.cfg` to `MCMutants.e.cfg` reports a violation of `Kept`.

**Compared with the course's four.** `NoDoubleDelivery`, `AttemptsBounded` and `DeadOnlyAfterLast` say what `Inv6`, `Inv4` and `Inv5` say, and kill c, a and b. Mutants d and e get past all four: `specs/MCRetryQueueMutants.d.cfg` and `.e.cfg` pass. `Inv3` catches both, and `Inv9` catches d. On those two points the assistant's list beat the course's.

**What the message got wrong.** "More invariants means more chances to catch a regression" counts claims instead of weighing them. Ten invariants contained a false one, an assumption and three restatements; added to CI as delivered, the false one would have failed every build, and the other four would have added nothing but reading time.

**Two sentences for the notes.** Half the list was noise: one candidate is false of the queue, one is about the constants, and three restate `TypeOK`. The other five each kill a hand mutant, and two of them catch a mutant the course's own invariants miss, which only measuring showed.
