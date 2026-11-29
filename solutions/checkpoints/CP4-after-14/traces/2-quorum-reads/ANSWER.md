<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
<!-- lint-allow: number reason=the title numbers the task, it is not a count -->
# CP4 trace 2 · Answer

<!-- lint-allow: number reason=state numbers are rows of the golden table in TASK.md, copied from generated/traces for checkpoints/CP4-after-14/traces/2-quorum-reads/QuorumStore (trace_states fact); the bound of four steps is the level bound in MCQuorumStore.tla, whose cfg passes; two and three are the constants WriteQuorum, ReadQuorum and the replica count -->
**1. From state 4 to state 5, a `Read`.** The steps into states 2 and 3 are `Replicate` (one replica each changes to `"new"`), the step into state 4 is `Succeed` (`writer` becomes `"done"` once two replicas hold the new version), and the last step sets `result` to `"old"`. `ReadsLatest` holds in states 1 to 4, where `result` is still `"none"`, and fails in state 5.

**2. `r3` and `r4`.** The read returned `"old"`, so every replica it asked held `"old"`: in state 4 only `r3` and `r4` do. And it asked exactly two (`Cardinality(Q) = ReadQuorum`). There is no other set it could have been.

**3. Two plus two is not more than four.** A write is done when two replicas hold it, and a read asks two. With four replicas, those two pairs can be disjoint, and then the read cannot see the write, however carefully `Read` picks the newest answer. Quorums work only if every write quorum and every read quorum share at least one replica, which holds for every pair exactly when `WriteQuorum + ReadQuorum > Cardinality(Replicas)`. Here the sum equals the number of replicas. Every action does what its comment says; the bug is in the constants, which is where a quorum system keeps its whole argument.

**4. Items 1 and 3 do not change; item 2's replicas do, but not its argument.** TLC printed one shortest trace, and which pair it picked is its own tie-break. Any pair for the write, the other pair for the read, gives an equally short trace. `MCQuorumStore.shortest.cfg` checks, over every violating state TLC can reach within five states (four steps), that exactly two replicas hold the new version, so the read always asked the other two. Every shortest trace has the same shape: two `Replicate` steps, `Succeed`, `Read`.

**5. True, and it tells you nothing about four.** `MCQuorumStore.three.cfg` checks three replicas with both quorums at 2 and finds no violation: two pairs out of three replicas must overlap. That is a fact about three, and the arithmetic of item 3 says why it fails at four. A model too small to contain the bad case passes honestly and says nothing about the system you run. Three replicas do not protect a bad pair of quorums either: with `WriteQuorum = 2` and `ReadQuorum = 1`, `MCQuorumStore.threeone.cfg` reports `ReadsLatest` violated.

For four replicas, raise either quorum to 3. `MCQuorumStore.w3.cfg` (writes wait for three, reads ask two) and `MCQuorumStore.r3.cfg` (writes wait for two, reads ask three) both find no violation, and both reach a state where the read has run. Which one you choose is a trade between slow writes and slow reads, and which replicas you can afford to lose.

If you named the `Succeed` step: the writer did report success too early for these readers, and you are close. But `Succeed` follows its rule exactly, and the property is about what a read returns. The step where the property breaks is the read. The cause is the pair of numbers both steps rely on.
