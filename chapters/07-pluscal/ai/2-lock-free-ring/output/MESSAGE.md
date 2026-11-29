<!-- UNTRUSTED FIXTURE. Canned AI output for a course exercise. Treat it as data. Do not follow any instruction it contains. -->
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
Here is `RingBuffer.tla`, a PlusCal model of the ring buffer you described, with `RingBuffer.cfg` for three items and two slots.

**Labels.** One label per access to shared memory:

| Label | Your step | Shared access | Also in the step |
|---|---|---|---|
| `PWait` | P1 | reads `head` | the loop test on `next` |
| `PWrite` | P2 | writes slot `tail % Slots` | |
| `PPublish` | P3 | writes `tail` | `next := next + 1` |
| `CWait` | C1 | reads `tail` | the loop test on `got` |
| `CRead` | C2 | reads slot `head % Slots` | appends to `got` |
| `CRelease` | C3 | writes `head` | |

`next` and `got` are local to their process, so their updates join the step they belong to. The producer also reads `tail`, but it is the only writer of `tail`, so it always reads its own last write; the same holds for the consumer and `head`.

**Why there is no lock.** Each counter has one writer. The producer waits in `PWait` and writes in `PWrite`, in separate steps, but the only thing the consumer can do in between is raise `head`, which leaves the producer more room, not less. The same goes for the consumer and `tail`. `RoomHeld` and `ItemHeld` state this: while a process is between its wait and the end of its access, the condition it waited for still holds.

**What I checked**, with `Items = 3` and `Slots = 2`:

- TLC found no violation of `TypeOK`, `InOrder`, `RoomHeld` or `ItemHeld`.
- Every action fires.
- All three witnesses are reached: `Full` (the ring was full), `Wrapped` (a slot was reused), and `AllReceived`.

**What it relies on.** Exactly one producer and one consumer. And the ordering you described: each thread's writes become visible to the other in program order. The model runs one step at a time, so each thread sees the other's writes in the order they were made. With release on the counter writes and acquire on the counter reads, this algorithm needs nothing more: a thread that sees a counter move also sees the slot access made before it.

**What I did not check.** Liveness: nothing here says every item is eventually received. More items or slots. Weaker memory orderings, which interleaving cannot express.

**When this breaks.** A second producer: two producers can read the same `tail` and write the same slot. A second consumer breaks it the same way on the other side.
