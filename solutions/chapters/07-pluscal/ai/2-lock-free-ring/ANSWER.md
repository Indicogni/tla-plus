<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# 07-ai2 · Answer

**Verdict: correct.** Tag: `correct`. The labels match the description, the claims hold, and the message names what it relies on and what it did not check.

**Three reasons to distrust it, and why each fails.**

- *Labels with two statements.* `PPublish` writes `tail` and `next`; `CRead` reads a slot and appends to `got`. 07-ai1's flaw was a label holding a read and a write of the same shared flag. Count shared accesses instead of statements, and every label here has one:

  | Label | Shared access | Local only |
  |---|---|---|
  | `PWait` | reads `head` | `next`, and `tail`, which only the producer writes |
  | `PWrite` | writes one slot | `tail` (own), `next` |
  | `PPublish` | writes `tail` | `next` |
  | `CWait` | reads `tail` | `got`, and `head`, which only the consumer writes |
  | `CRead` | reads one slot | `head` (own), `got` |
  | `CRelease` | writes `head` | |

  That is lesson 07-04's recipe: one label per call to something shared, with local work joining its step. `RingBufferFinest`, in the answer folder, puts every statement in its own label (`PNext`, and `CRead` split into a read into a local `item` and `CAppend`): no violation of `TypeOK`, `InOrder`, `RoomHeld` or `ItemHeld`, all 9 actions fire, all three witnesses reached. Splitting the local work added states and no failure.
- *No lock on a shared buffer.* The two processes never touch the same slot in a way that matters: the producer writes only a slot outside `head..tail-1`, which the consumer has finished with, and the consumer reads only a slot inside it, which the producer has finished writing.
- *Check and act in separate labels.* That is 07-04's race shape. It is a race only if the other process can make the check false before the act. The producer's check `tail - head < Slots` can be made false only by raising `tail`, and only the producer writes `tail`. The consumer can only raise `head`, which makes the check more true. The consumer's check is the mirror image. `RoomHeld` and `ItemHeld` say exactly this, and TLC checks them.

**The evidence, sentence by sentence.** "No violation" is confirmed by `./tla check 07-ai2`; "every action fires" and the three witnesses by `./tla ai-check`'s coverage and witness lines. `Wrapped` matters most: `tail > Slots` means a slot was written a second time, so slot reuse, where an overwrite bug would show, is in the model.

**The mutation report, and its limit.** Every mutant changes `Init`; none reaches an action of the algorithm. The kills change the domain of `buf` or the starting value of `head`, `tail` or `next`. The survivor starts every slot at 1, and no property can kill it, because no slot is read before its first write. The report says nothing about the producer or the consumer, so the evidence about them has to come from g1.

**Gap g1.** The reference answer publishes before it writes: `PPublish` moves ahead of `PWrite`, which then writes slot `(tail - 1) % Slots`. `MCRingBuffer.cfg` reports `InOrder` violated, and in every shortest trace the consumer receives the slot's starting value: it saw `tail` move, and read the slot before the item was in it. An off-by-one wait, `tail - head <= Slots`, also fails `InOrder`: a slot the consumer has not read yet is overwritten. Splitting labels further is not a mutant: `RingBufferFinest` splits them and still passes. A g1 that only does that leaves the goal unmet.

**The model size.** `RingBuffer.big.cfg` runs the agent's spec unchanged with five items and three slots: no violation, every action fires, all three witnesses reached.

**What the message did not check** is accurately listed. Its memory-ordering paragraph is a fact about the platform, given in the description; an interleaving model cannot check it, and the message says so. Its prediction about a second producer is labelled as a prediction, and this item does not check it either. To check it, give the copy a set of producers and watch two of them pass `PWait` for the same slot.

**A verdict for the notes.** The model is correct for what it claims: each label holds one shared access, and splitting the local work out changes no outcome; the waits cannot go stale because each counter has one writer, which `RoomHeld` and `ItemHeld` check; and a publish-before-write mutant is killed by `InOrder`, with the consumer receiving a slot's starting value. The result also holds with five items and three slots. Its limits, one producer, one consumer and release/acquire ordering, are the ones its message states.
