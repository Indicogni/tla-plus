---
id: 08-04-ex2
tier: core
minutes: 8
lesson: 08-04
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# 08-04-ex2 · Numbers, not bits

**Tier:** core. **Time:** about 8 minutes.

The alternating bit fails over set networks: a stale copy of message 1 arrives when the receiver expects its bit again. Repair it with numbers. Each message already carries its number as its data.

1. Run `./tla check 08-04-ex2` and read the trace. With `N = 3`, message 3 carries the same bit as message 1, so after message 2 a stale copy of message 1 looks like message 3.
2. Gap g1, in `Receive`: the bit cannot tell message 1 from message 3, but the message's number can. Decide what the receiver should compare it with, and what it should send back.
3. Gap g2, in `GetAck`: once the receiver acknowledges numbers, what must an acknowledgement carry before the sender may move on? In both gaps, each side may read only its own variables (the comments mark them) and the network it receives from. The check cannot see which variables an action reads: a sender that consults the receiver's `delivered` reaches the same states as the right answer and passes, but it is not an answer, because a real sender cannot see the receiver's memory.
4. Run the check until it passes with both witnesses, `AllDelivered` and `AllAcked`.

Before you write g2, predict what the sender does if the receiver acknowledges numbers but the sender still compares them with its bit.

Hints: `HINTS.md`, under "08-04-ex2 hint 1" to "hint 3". The solution is in `solutions/chapters/08-messages/exercises/04-ex2-numbers-not-bits/`; open it after you have a passing answer of your own.

If TLC finds no violation but an action never fires or a witness is not reached, `./tla` prints "goal not met" and exits with code 1.

Done when: `./tla check 08-04-ex2` prints "goal met: pass".
