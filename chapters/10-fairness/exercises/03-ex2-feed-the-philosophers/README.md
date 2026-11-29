---
id: 10-03-ex2
tier: core
minutes: 8
lesson: 10-03
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# 10-03-ex2 · Feed the philosophers

**Tier:** core. **Time:** about 8 minutes.

The table from lesson 10-03: three philosophers, three forks, and philosopher 0 reaching for the other fork first. `LiveSpec` has no fairness yet. Your job is the fairness that makes `NoStarvation` hold: every hungry philosopher eventually eats.

1. Run `./tla check 10-03-ex2`. `DiningPhilosophers.cfg` reports `NoStarvation` violated. The invariant `EatersHoldForks` holds; the problem is liveness only.
2. Fill gap g1. Start with weak fairness on every action a philosopher takes once hungry, and run it. Read the new lasso the way lesson 10-03's IN YOUR EDITOR section says: for each action of each starving philosopher, is it enabled in every loop state, in some, or in none?
3. Strengthen only the conjuncts the lasso shows you need, and run again. It must pass, with every action firing and the witness `EatsWhileNeighbourWaits` reached.

`MCDiningPhilosophers.cfg` is the course's check that your fairness does not assume too much. It allows strong fairness on everything a hungry philosopher does, and nothing on `GetHungry`: nobody can make a philosopher hungry. Leave `MCDiningPhilosophers.tla` and its cfg as they are.

For each conjunct you wrote, add a comment saying what it promises about the table, in a sentence a waiter would understand.

Hints: `HINTS.md`, under "10-03-ex2 hint 1" to "hint 3". The solution is in `solutions/chapters/10-fairness/exercises/03-ex2-feed-the-philosophers/`; open it after you have a passing answer of your own.

Done when: `./tla check 10-03-ex2` prints "2 of 2 checks met their expected outcome".
