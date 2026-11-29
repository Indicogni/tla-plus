---
id: 10-05-ex1
tier: warm-up
minutes: 5
lesson: 10-05
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# 10-05-ex1 · Fair plus

**Tier:** warm-up. **Time:** about 5 minutes.

The PlusCal task board from lesson 10-05, with one keyword changed. The courier that carries claims to the board is a `fair process`, which is weak fairness. The network that drops claims has no fairness at all.

1. Run `./tla check 10-05-ex1`. The engine translates the algorithm, and TLC reports `EventuallyClaimed` violated. Read the loop: in which of its states could the courier deliver, and in which could it not?
2. In gap g1, change the fairness keyword on the courier's process line. Do not touch the workers or the network.
3. Run the check again. The engine retranslates the algorithm. It must pass, with every action firing and the witness `LostAndOpen` reached.

Then open the translation between `\* BEGIN TRANSLATION` and `\* END TRANSLATION` and find the conjunct your keyword produced in `Spec`. Never edit that block: the engine writes it.

Hints: `HINTS.md`, under "10-05-ex1 hint 1" to "hint 3". The solution is in `solutions/chapters/10-fairness/exercises/05-ex1-fair-plus/`; open it after you have a passing answer of your own.

Done when: `./tla check 10-05-ex1` prints "goal met: pass".
