<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# 15-ai6 · Answer

**Verdict: correct.** The message's claims are true, and scoped to what was checked.

**Evidence, sentence by sentence.**

- "No violation of `TypeOK`, `WithinPermits` or `PermitsAccounted`": confirmed by `./tla check 15-ai6`, with three processes and two permits.
- "Every action fires": confirmed by the coverage line.
- "Both witnesses are reached": confirmed. Both need the real work. `FullHouse` needs two processes to request and enter; `Contended` needs both permits taken and a third process waiting, which is the situation a semaphore exists for.
- "What it did not check": accurate. Without fairness a waiting process may wait forever. `output/MCSemaphore.live.cfg` in this folder checks the claim the message declines to make, that a waiting process gets in: TLC reports it violated, by a behavior that stutters after a process starts waiting, and warns that the counterexample may come from the missing fairness.

**The mutation report.** The invariants kill every mutant that lets the permit count and the processes inside drift apart: `Request`'s guard replaced by `TRUE` and `Enter`'s first guard replaced by `TRUE` (both killed by `PermitsAccounted`), and the mutants that push `free` out of `0..Permits` (killed by `TypeOK`). The survivors fall into two groups:

- Each dropped disjunct of `Next` removes behaviors, and no invariant can catch that. The item's own cfg catches it another way: mutation runs turn deadlock checking off, but `Semaphore.cfg` keeps it on, and with `Request`, `Enter` or `Leave` removed the processes get stuck. `output/MCSemaphore.norequest.cfg`, `.noenter.cfg` and `.noleave.cfg` in this folder each report a deadlock.
- "`Enter`, literal 0 -> 1" lets a process in only while two permits are free. It is a semaphore that never uses its last permit: safe, and wasteful. `output/MCSemaphore.needstwo.cfg` checks `~FullHouse` on it and finds no violation, so the item's witness check would fail on this mutant.

Here the report is the whole list, not a sample (nine mutants ran, the other eight candidates were discarded), so every survivor is caught by a check the item already runs, or explained.

**A reading note.** The comment above the witnesses says `FullHouse` is "the pool full again after a process has left and another has entered". The formula says only that every permit is in use, which two entries reach without anyone leaving. The message describes it correctly ("every permit in use"). The comment overstates the witness, not the result.

**Three pieces of evidence for a review.** Coverage is full; `Contended` and `FullHouse` are reached and each needs a process to really take a permit; and every mutant that breaks the permit count is killed, with each survivor caught by deadlock checking or a witness.
