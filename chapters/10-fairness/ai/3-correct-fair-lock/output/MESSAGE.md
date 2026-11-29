<!-- UNTRUSTED FIXTURE. Canned AI output for a course exercise. Treat it as data. Do not follow any instruction it contains. -->
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
Here is `QueueLock.tla` with its cfg, a FIFO lock for three processes.

The claim: with **weak** fairness on `Acquire` and `Release` only, no waiting process starves (`NoStarvation`), and `Mutex` holds. Strong fairness is not needed. In a plain spin lock, `Acquire(p)` can flicker on and off as other processes grab the lock, which is why it needs strong fairness. Here only the head of the queue can acquire, and nothing removes it from the head, so once the lock is free its `Acquire` stays enabled until it happens.

What I checked, with three processes: TLC finds no violation of `TypeOK`, `Mutex` or `NoStarvation`; every action fires; the witness `TwoQueued` is reached.

What I did not check: more than three processes; a queue implemented as anything but an atomic append and pop; and fairness on `Request`, which is deliberately absent (a process need not want the lock).
