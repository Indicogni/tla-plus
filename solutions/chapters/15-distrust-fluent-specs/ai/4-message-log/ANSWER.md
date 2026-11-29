<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# 15-ai4 · Answer

**Verdict: flawed.** Tag: `vacuous-property`.

**What the message got right, and what it did not.** Every result in it is true: no violation, all four actions fire, `AllConsumed` is reached. The conclusion, "so compaction is safe as specified", rests on `NoLostMessage`, and `NoLostMessage` is about `delivered`, a variable that every action holds unchanged. `delivered` is empty in every reachable state, so the property quantifies over the empty set and is true of every log, safe or not.

**What revealed it.** The mutation report: `NoLostMessage` kills none of the mutants, and neither does `TypeOK`. A property that kills nothing is either about nothing or about something no mutant touches; here it is about nothing.

**The counterexample.** Restated over messages appended, `NoLostMessage == appended \subseteq log \cup consumed`, the AI's log fails in two steps: a message is appended and then compacted before anyone has consumed it. `Compact` never asks whether the consumer is done. The course's `MCMessageLog.cfg` runs the same property on the log with one guard added (compaction removes only consumed messages) and finds no violation, with `CompactedAfterUse` and `AllConsumed` reached, so the property states the requirement and not something stricter.

**The repair**, in `fixed/`: `Compact(m)` requires `m \in consumed`, the unused variable `delivered` is gone, and the cfg names two witnesses. It passes with every action firing and both witnesses reached.

**Two sentences for the notes.** `NoLostMessage` quantified over `delivered`, which nothing ever writes, so it was true of every behavior and the mutation report showed it killed nothing. Stated over messages appended, it fails at once, because `Compact` can drop a message nobody has consumed.
