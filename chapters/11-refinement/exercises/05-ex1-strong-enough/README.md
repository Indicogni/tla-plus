---
id: 11-05-ex1
tier: warm-up
minutes: 5
lesson: 11-05
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# 11-05-ex1 · Strong enough

**Tier:** warm-up. **Time:** about 5 minutes.

`AlternatingBit.tla` here has a `Fairness` written by someone who reached for weak fairness on both sides. `MCAlternatingBit.live.cfg` checks `ReliableChannel`'s liveness through the lesson's mapping, on `FairSpec`.

1. Run `./tla check 11-05-ex1`. `ChanLiveness` is violated, with a lasso. Read the loop: which action keeps being possible, and why does weak fairness not force it? Recall what the network does to the data channel inside the loop.
2. Fill gap g1 in `AlternatingBit.tla`: fairness that makes `Chan!Liveness` hold on a network that loses messages, by changing only the receiver's conjunct. Keep the sender's conjunct as it is, and do not add fairness to `LoseData` or `LoseAck`.
3. Run the check until it passes with every action firing and `ShadowDone` reached. The check does not read the shape of `Fairness`: a conjunct that assumes delivery outright passes too. Keep to step 2's rules; the exercise is which kind of fairness the receiver needs. <!-- lint-allow: number reason=a step number of this list, not a count -->

Fairness on the receiver says something about the real system. In `NOTES.md`, write two sentences. First: what in a real network and a real receiver has to be true for your fairness to hold? Second: the sender kept its weak fairness, and the check still passed. Why is weak fairness enough for `SendData` when it was not enough for `RcvData`?

Hints: `HINTS.md`, under "11-05-ex1 hint 1" to "hint 3". The solution is in `solutions/chapters/11-refinement/exercises/05-ex1-strong-enough/`; open it after you have a passing answer of your own.

If TLC finds no violation but an action never fires or a witness is not reached, `./tla` prints "goal not met" and exits with code 1.

Done when: `./tla check 11-05-ex1` prints "goal met: pass".
