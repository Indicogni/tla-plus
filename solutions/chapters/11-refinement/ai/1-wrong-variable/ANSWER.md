<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# 11-ai1 · Answer

**Verdict: flawed.** Tag: `refinement-mapping-wrong`. Revealed by: a violation of `CountStep`.

**What the message got wrong.** "Replicas converge, so read any one" confuses two claims. Eventually, after every merge, all replicas report the same total. At any moment before that, one replica's total is what *it has heard of*, not what has happened. The abstract `count` of `AtomicCounter` is what has happened, and it moves by exactly one per increment. A replica's view moves by one when it increments itself, by nothing while another replica increments, and by several at once when a merge brings news. The mapping reads the wrong variable: a replica's knowledge instead of the system's history.

**How TLC shows it.** The trace has the other replica increment twice, which leaves the read replica's total, the shadow, where it was: two stuttering steps. Then a merge copies the news over, and the shadow jumps by two in one step. `AtomicCounter`'s `Inc` adds one, so no abstract step explains it. The message's last paragraph said TLC was never run; one run would have refuted the conclusion.

**The repair.** Each increment is recorded in one place only, the incrementing replica's own entry, `view[r][r]`. The count is the sum of those entries:

```tla
Own == [r \in Replicas |-> view[r][r]]

C == INSTANCE AtomicCounter WITH count <- SumOver(Own, Replicas)
```

An `Inc` adds one to one own entry, so the sum moves by one. A `Merge` changes only entries that are not the receiving replica's own (it takes the larger of two values for each entry, and nobody else ever knows more about `r`'s own count than `r` does), so the sum does not move: a stutter. The solution's `MCGCounter.cfg` passes with every action firing, and its witness is strengthened to `C!AtLeast(Max * 2)`: the shadow reaches every increment the model allows. The course's `CountCheck.cfg` asks for the same witness, so a repair that counts only some increments fails there even when its own cfg passes. Reading one replica's own entry, `view[r][r]` for a fixed `r`, is such a repair: every increment of that replica moves it by one, the other replica's increments are stutters, `CountStep` holds, and the shadow never gets past `Max`.

**Two sentences for the notes.** The message read the counter off one replica's view, which lags behind and then jumps, while the intent's count moves by one per increment. Its argument from convergence describes the end of a run, not every step, and only running the check shows the difference.
