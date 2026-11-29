---
id: 08-04-ex1
tier: warm-up
minutes: 5
lesson: 08-04
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# 08-04-ex1 · Flip the bit

**Tier:** warm-up. **Time:** about 5 minutes.

`AlternatingBit.tla` with one line of `GetAck` wrong: when the current message is acknowledged, the sender moves on but keeps its bit.

1. Run `./tla check 08-04-ex1` and read the trace to the end. Which invariant fails, and how did the sender get ahead of the receiver?
2. Fill gap g1: the next message goes out with the other bit. The sender may read only its own variables (the comments mark them) and the acks it receives; the receiver's bit is not its to read. The check cannot see which variables an action reads: in this model, reading the receiver's bit reaches the same states as the right answer and passes, but it is not an answer, because a real sender cannot see the receiver's memory.
3. Run the check until it passes with both witnesses, `AllDelivered` and `AllAcked`, and every action firing, including every lose and duplicate action.

In the starter's trace, find the duplicated acknowledgement. Would the bug still show up if the channel never duplicated? Answer before you look at hint 1.

Hints: `HINTS.md`, under "08-04-ex1 hint 1" to "hint 3". The solution is in `solutions/chapters/08-messages/exercises/04-ex1-flip-the-bit/`; open it after you have a passing answer of your own.

If TLC finds no violation but an action never fires or a witness is not reached, `./tla` prints "goal not met" and exits with code 1.

Done when: `./tla check 08-04-ex1` prints "goal met: pass".
