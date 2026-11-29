---
id: 06-04-ex2
tier: core
minutes: 8
lesson: 06-04
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# 06-04-ex2 · Order matters

**Tier:** core. **Time:** about 8 minutes.

A teammate wrote Peterson's algorithm from memory. To enter, a process makes two writes, called `Announce` and `Settle` here, and then waits at the same door as in the lesson. The teammate gives the turn away first and raises the flag second: "the turn is the polite part, so it goes first; the order of two writes can't matter."

1. Run `./tla check 06-04-ex2`. Read the trace from the bottom: which process walked in second, and what did it see when it did?
2. Fill gap g1: put the two writes in the order that keeps `MutualExclusion`. Change only what each of the two steps writes; leave the labels, `Enter` and everything else as they are.
3. Run the check until it passes, with every action firing and all three witnesses reached. The cfg also checks `OneWriteEach`: no step writes both `flag` and `turn`, because the machine writes one word per step. Merging the two writes into one step is not a fix you can make in the code.
4. In one sentence for the teammate: what does a process learn from the other's flag in `Enter`, and why must the flag already be up before the turn is given away?

Hints: `HINTS.md`, under "06-04-ex2 hint 1" to "hint 3". The solution is in `solutions/chapters/06-concurrency-is-interleaving/exercises/04-ex2-order-matters/`; open it after you have an answer of your own.

If TLC finds no violation but an action never fires or a witness is not reached, `./tla` prints "goal not met" and exits with code 1.

Done when: `./tla check 06-04-ex2` prints "goal met: pass".
