<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# 05-ai1 · Answer

**Verdict: flawed.** Tag: `vacuous-property`.

**What the message got wrong.** Its facts are true: TLC finds no violation, every action fires, and `TwoFlagsOn` is reached. The conclusion, that the refusal works, does not follow. Both `TurnOn`'s refusal and `NoConflict` test `Conflicting \in ...`. `\in` asks whether the set of conflicting flags is *one of the flags*, and a set of two flags is never a flag. So the refusal never refuses, and `NoConflict` is `TRUE` in every state. A passing check of an invariant that cannot fail says nothing.

**What revealed it.** The state count.
<!-- lint-allow: number reason=derived from the constants: three flags, two of which conflict; the learner compares it with the distinct counts in their terminal -->
Three flags have eight combinations, and two of them contain both conflicting flags, so a working refusal leaves six reachable. Compare that with the distinct counts in your terminal: the AI's model (`FeatureFlags.cfg`) reaches every combination, and the course's `MCFeatureFlags.cfg`, the same service with the refusal written with `\subseteq`, reaches the smaller number. The extra states are exactly the ones the requirement forbids, and `NoConflict` did not object to them. No witness gave it away: every witness the AI wrote is reached, which is why the message could cite them honestly.

**The counterexample.** With `NoConflict == ~(Conflicting \subseteq enabled)` in `output/FeatureFlags.tla`, TLC refutes it: the trace in your terminal switches both conflicting flags on, one after the other, and the second is not refused. Read its length as "k states (k − 1 steps)" from the `model check:` line. The same `NoConflict` passes on `MCFeatureFlags.cfg`, so it is not stricter than the requirement, and fails on `MCFeatureFlags.pair.cfg`, where at most two flags are ever on, so it is about the pair and not about how many flags are on, and on `MCFeatureFlags.third.cfg`, where the pair is only ever on beside a third flag. Answers such as `enabled # Flags` or `Cardinality(enabled) <= 2` also break the main cfg, but they pass the pair cfg; `enabled # Conflicting`, which forbids only the bare pair, passes the third cfg. That is why each is there.

**The repair.** Write `\subseteq` in both places. The repaired spec is in `fixed/`: TLC finds no violation of `TypeOK` or `NoConflict` with three flags, every action fires, both witnesses are reached, and the distinct count matches the course's model. The `ASSUME` and `TypeOK` were right all along, because `x \in SUBSET S` means `x \subseteq S`; the slip was dropping the `SUBSET` while keeping the `\in`.

**The closing promise.** The message also says the structure "carries over" to more flags and more conflicting pairs. Nothing checked that, and it is false as written: one `Conflicting` set models exactly one group of flags. Several pairs need a set of pairs, such as `Conflicts \subseteq SUBSET Flags`, and a `NoConflict` that quantifies over it. A confident sentence about the future is a claim to test, not a feature of the model.

**Two sentences for the notes.** The message read "no violation, full coverage, a two-flag witness" as evidence that the refusal works, but `NoConflict` used `\in` where `\subseteq` was meant and could never be false. The distinct count gave it away: every combination of flags was reachable, including the two the requirement forbids.
