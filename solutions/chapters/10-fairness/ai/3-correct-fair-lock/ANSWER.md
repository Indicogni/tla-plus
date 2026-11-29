<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# 10-ai3 · Answer

**Verdict: correct.** The message's claim is true, and it is scoped to what was checked.

**Evidence, sentence by sentence.**

- "TLC finds no violation of `TypeOK`, `Mutex` or `NoStarvation`": confirmed by `./tla check 10-ai3`, with three processes.
- "Every action fires": confirmed by `./tla`'s coverage line.
- "The witness `TwoQueued` is reached": confirmed. It matters: it shows that two processes really do queue behind the holder, so `NoStarvation` is not passing because nobody ever waits behind anyone.
- "Only the head of the queue can acquire, and nothing removes it from the head": true of the spec. `Acquire(p)` requires `Head(queue) = p`. The only action that removes anything from `queue` is the head's own `Acquire`; `Request` only appends at the back. And `lock` is set only by `Acquire`, which only the head can take. So once the lock is free, the head's `Acquire` stays enabled until it happens: it is enabled continuously, and weak fairness is enough. That is lesson 10-05's point: the queue is the mechanism that makes strong fairness unnecessary.
- "What I did not check": accurate. Three processes only; an atomic append and pop; no fairness on `Request`, deliberately, because a process need not want the lock.

**The mutation report.** Read the counts from your own run of `./tla ai-check`; they depend on the engine's mutation operators. The killed mutants include ones caught by `TypeOK`, one caught by `Mutex` (`Acquire` without `lock = FALSE`), and one caught by `NoStarvation` (`Acquire` without `Head(queue) = p`, which lets a process behind the head take the lock and drops the head from the queue). The survivors fall into two groups:

- `Acquire`'s guard `pc[p] = "waiting"` replaced by `TRUE`, and its guard `queue # << >>` replaced by `TRUE`. Neither changes any behavior. A process is in the queue exactly while it waits, so `Head(queue) = p` already implies both. These are redundant guards, not gaps in the properties.
- A disjunct of `Next` dropped: `Request`, `Acquire` or `Release`. Dropping `Request` removes every interesting behavior, and the witness and coverage catch it. Dropping `Acquire` or `Release` while `Spec` still names them in `WF` is lesson 10-04's `LostAcquire`: the fairness then forbids every behavior in which anyone asks, so the properties pass vacuously. Mutation runs turn deadlock checking off. With it on, as in `QueueLock.cfg`, both mutants stop with a deadlock: with no `Acquire`, every process ends up waiting at a free lock; with no `Release`, the holder keeps the lock and the others queue behind it.

**Two extra checks, course-written.** `output/MCQueueLock.tla` in this folder backs the two claims the message rests on. `MCQueueLock.noacquire.cfg` drops the weak fairness on `Acquire`, and `NoStarvation` is violated: that conjunct is needed. `MCQueueLock.jump.cfg` keeps the same weak fairness but lets any waiting process take a free lock, and `NoStarvation` is violated by a lasso: the queue is what makes weak fairness enough.

**Three pieces of evidence for a review.** Coverage is full and `TwoQueued` is reached; the only mutant that breaks the queue discipline is killed by `NoStarvation`, and every survivor is explained; and removing either the queue or the fairness on `Acquire` brings starvation back.
