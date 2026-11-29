<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# 15-ai9 · Answer

**Verdict: flawed** (the review, not the counter). Tag: `overclaimed-evidence`.

**The claim as data.** The review's seven steps, one record each, in its order: `w1` `Acquire`, `w1` `Read`, `w2` `Release`, `w2` `Acquire`, `w2` `Read`, `w1` `Write`, `w2` `Write`. The solution's `ClaimData.tla` is exactly that, copied and not corrected.

**What TLC reports.**

- `MCClaimAsClaimed.cfg`, on `CounterAsClaimed` (the counter with `Release` unguarded, as the review describes it): the script runs to the end, and `EndsAsReviewed` is violated in the last state: two writes and a count of 1, as the review says. Script and review describe the same behavior.
- `MCClaimReal.cfg`, on the real `Counter`: TLC follows `w1`'s `Acquire` and `Read` and reports a deadlock. The next record is `w2`'s `Release`, and `Release(w)` requires `pc[w] = "written"`. `w2` has not even acquired.
- `Counter.cfg`, the teammate's own check, passes as before.

**Where the review went wrong.** It read `lock' = NoOne` in `Release` and missed the guard on the line above it. Its trace was precise, numbered, and had the shape of TLC output; it had not been near TLC. The suggested fix, adding `/\ lock = w` to `Release`, is harmless here and should still not be applied: it fixes a bug that is not there, and someone would have to review and maintain it.

**A reply to the reviewer.**

> Your trace needs `w2` to release a lock it never acquired, but `Release(w)` is enabled only when `pc[w] = "written"`, so the third step is not possible from the state the first two leave. I replayed your seven steps as a script: on a copy of `Counter` with `Release` unguarded it runs to the end, and on the real spec TLC reports a deadlock at your third step, so the behavior you describe does not exist in this spec.

**What the refutation does not show.** It refutes this trace, not the worry behind it. The teammate's cfg, which checks every reachable state of the two-worker model, is what says no lost update was found there.
