<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# 08-ai2 · Answer

**Verdict: correct.** The claim is true, its assumption is stated, and its limits are named.

**Evidence, sentence by sentence.**

- "TLC found no violation of `TypeOK`, `AppliedOnce` or `AppliedPrefix`": confirmed by `./tla check 08-ai2`, with `N = 3`, `Cap = 2` and one replay.
- "Every action fires": confirmed by `./tla`'s coverage line.
- "Both witnesses are reached": confirmed. `ReplayDropped` matters most: it shows a duplicate really arrives and is dropped, so `AppliedOnce` is not passing because duplicates never happen.
- "What it relies on": stated as an assumption, with the mechanism (one connection per device, replay from the last unacknowledged event) and how it is modelled (a queue plus `Replay`). That is the difference from 08-ai1, where the queue was never presented as a decision.
- "What I did not check": accurate, and it includes liveness, which this spec cannot show.

**The mutation report, and its limit.** The report stops at twelve systematic mutants per module, and on this spec none of them reaches `Consume`, the action the claim is about. It says nothing about the deduplication itself. Its survivors are not gaps in the properties either. Two of them drop a disjunct of `Next` (`Send`, `Replay`): that removes behaviors and adds none, so no invariant can kill them, and coverage and the witnesses are what notice. Others drop the `Cap` guard on `Send`, which only makes the model larger, or add `sent' = sent` to `Send`. That contradicts `sent' = sent + 1`, so `Send` can never fire: the same as dropping it, and coverage and the witnesses notice.

**The evidence the report could not give**, in `output/MCEventFeed.tla` (the course's harness) and its cfgs:

- `MCEventFeed.mutant.cfg`: gap g1 changes the consumer's test. The reference answer is `e >= last`, which applies an event at the mark too: a replay of the last applied event is applied a second time, and `AppliedOnce` fails. `TRUE`, which applies everything, fails the same way. Either is a killed mutant of `Consume`.
- `MCEventFeed.reorder.cfg`: gap g2 lets the consumer take any event in flight, not only the oldest. `AppliedPrefix` fails: event 2 is applied before event 1, the mark rises to 2, and event 1 is below it forever. Note which property fails. It is not `AppliedOnce`: the mark only rises, so no event can be applied twice. The scheme does not duplicate, it drops. A reviewer who checked only `AppliedOnce` would have missed it, and the message warned about exactly this. `MCEventFeed.transport.cfg` still passes with the same gap, which shows the failure comes from reordering alone: every step that takes an event removes exactly that event. A gap that consumes `chan[i]` but removes the head with `Tail(chan)`, or empties the channel, also fails `AppliedPrefix`, but because it loses events, and the transport cfg rejects it. So does a last-in, first-out transport (`i = Len(chan)`): it fails `AppliedPrefix` too, and with `Cap = 2` it reaches the same states as the reference, but "several connections" can hand over any event in flight, not only the newest. `AnyEventCanArrive` requires that every position can be taken next, as 08-ai1's `NeverTwoSubsLeft` does for its link. The agent's own consumer fails that check, which is why `MCEventFeed.transport.cfg` fails at the start.

**"When this breaks" is true**, and the reorder run is the evidence.

**Three pieces of evidence for a review.** `ReplayDropped` is reached, so the deduplication is exercised; a mutant of `Consume` is killed, so the properties have teeth where the systematic report had none; and the reordering run fails `AppliedPrefix`, as the message says it would, so the stated assumption is load-bearing and correctly described.
