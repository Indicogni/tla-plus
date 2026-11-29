---
id: 02-01-ex2
tier: core
minutes: 8
lesson: 02-01
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# 02-01-ex2 · Swap the cups

**Tier:** core. **Time:** about 8 minutes.

Two cups stand on a tray and share three sugar lumps. `Swap` should exchange the cups' places. Whoever wrote it thought like a programmer swapping two variables: first the left gets the right's value, then the right gets the left's.

1. Read `Swap` in `TeaCups.tla` and predict: does TLC report a violation of `NoneLost` ("there are always three lumps"), and if so, how many lumps does the bad state hold?
2. Run `./tla check 02-01-ex2` and read the first block's trace, `TeaCups.cfg`. Find the step where the lumps changed in number. Which primed variable did the second line of `Swap` read, and what value did that have?
3. Fill gap g1 so that each new value is the other position's old value. Delete both `\* GAP` markers.
4. Run the check again. Then, as an experiment, swap the order of your two lines and run it once more. Does the result change? Why not, this time?

The witness `AllLeft` matters: lumps only ever move to the right, so getting all three into the left-hand cup needs at least one swap. The cfg also checks `SwapsOrMoves`, a claim the course wrote about steps: every step either drops one lump to the right or really swaps the cups. Chapter 04 explains how such claims work; here you only read its verdict. The second block, `TeaCups.four.cfg`, runs the same cups with four lumps: an answer that leans on the number 3 instead of the old values fails there. It also checks `CanSwap`: whenever the cups hold different numbers of lumps, a step can really swap them. A guard the comment does not ask for, such as swapping only when the right cup holds more, fails it. The starter fails it in the initial state.

Hints: `HINTS.md`, under "02-01-ex2 hint 1" to "hint 3". The solution is in `solutions/chapters/02-actions-are-formulas/exercises/01-ex2-swap-the-cups/`; open it after you have a passing answer of your own.

If TLC finds no violation but an action never fires or a witness is not reached, `./tla` prints "goal not met" and exits with code 1.

You are done only when both blocks print the line below and neither prints "goal not met".

Done when: `./tla check 02-01-ex2` prints "goal met: pass".
