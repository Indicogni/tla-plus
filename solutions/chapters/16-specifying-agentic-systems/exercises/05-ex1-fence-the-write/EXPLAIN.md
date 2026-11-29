<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# 16-05-ex1 · Model explanation

The store keeps a write only if its token equals the task's latest token, so a worker whose lease expired and was re-issued is refused. The worker does not need to know its lease expired; the store checks at the moment the write lands, which closes the gap between checking and writing. `OneWriter` alone is too weak to show this: a store that accepts only the first write for a task also keeps one write, but it may be the zombie's, and `KeptIsLatest` catches that. So does accepting only token 1, which also stops every takeover. TLC checked two workers, two tasks and two leases per task; it did not check a replicated store or side effects outside the store.
