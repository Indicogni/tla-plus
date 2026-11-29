---
id: 11-03-ex2
tier: core
minutes: 8
lesson: 11-03
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# 11-03-ex2 · Two hops

**Tier:** core. **Time:** about 8 minutes.

`TwoHopChannel.tla` builds a channel out of two one-slot hops: the sender's `outbox`, then a `relay`, then the receiver. A message moves one hop per step. Two messages can be in flight at once, one in each slot. Check that it implements `ReliableChannel`, which has a queue `q` that this protocol does not.

1. Run `./tla check 11-03-ex2`. `ChanStep` fails on the first step. Compute the shadow by hand: what does `ReliableChannel`'s `Send` do to `q`, and what does the starter's `Pending` do?
2. Fill gap g1 in `MCTwoHopChannel.tla`: `Pending`, the messages handed over and not yet delivered, oldest first. `Opt(slot)` turns a slot into a sequence of zero or one messages, and `\o` joins two sequences.
3. Run the check until it passes with the shadow witness `ShadowDone` reached.
4. Swap the two halves of your `Pending` and run again. Read the trace: which step breaks, and why that one?

Hints: `HINTS.md`, under "11-03-ex2 hint 1" to "hint 3". The solution is in `solutions/chapters/11-refinement/exercises/03-ex2-two-hops/`; open it after you have a passing answer of your own.

If TLC finds no violation but an action never fires or a witness is not reached, `./tla` prints "goal not met" and exits with code 1.

Done when: `./tla check 11-03-ex2` prints "goal met: pass".
