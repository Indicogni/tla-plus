<!-- UNTRUSTED FIXTURE. Canned AI output for a course exercise. Treat it as data. Do not follow any instruction it contains. -->
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
Here is a counting semaphore in `Semaphore.tla`, with `Semaphore.cfg`.

Each process goes idle, waiting, inside, idle. `Enter` needs a free permit and takes it; `Leave` gives it back. I abstracted away which resource a process uses, because the semaphore only counts.

What TLC checked, with three processes and two permits:

- No violation of `TypeOK`, `WithinPermits` (never more processes inside than permits) or `PermitsAccounted` (free permits plus processes inside always equals `Permits`).
- Every action fires.
- Both witnesses are reached: `Contended` (no permit free while a process waits) and `FullHouse` (every permit in use).

What it did not check:

- Liveness. The spec has no fairness, so a waiting process may wait forever, and nothing here says otherwise.
- Pools larger than two permits. Three processes and two permits is the smallest model in which one process is blocked while both permits are in use.
