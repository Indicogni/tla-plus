---
id: 10-02-ex1
tier: warm-up
minutes: 5
lesson: 10-02
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# 10-02-ex1 · Wake the elevator

**Tier:** warm-up. **Time:** about 5 minutes.

The lift from chapter 09, written in this chapter's style. `LiveSpec` has no fairness yet, so a car with calls waiting may stop for good.

1. Run `./tla check 10-02-ex1`. `Elevator.cfg` reports `CallsAnswered` violated. Read how the trace ends, and which of the car's actions is possible in its last state.
2. Fill gap g1: weak fairness on each of the car's own actions, one conjunct per action. The car's actions are the ones a controller performs. Pressing a button is not one of them.
3. Run the check again. Both cfgs must pass, with every action firing and the witness `BusyMiddle` reached.

`MCElevator.cfg` is the course's check that your fairness does not assume too much. It runs a spec with strong fairness on the car's actions and no fairness on anyone pressing a button, and asks whether every behavior of that spec satisfies your `LiveSpec`. Fairness on `Call` fails there: no lift controller can make people keep pressing buttons. Leave `MCElevator.tla` and its cfg as they are.

Hints: `HINTS.md`, under "10-02-ex1 hint 1" to "hint 3". The solution is in `solutions/chapters/10-fairness/exercises/02-ex1-wake-the-elevator/`; open it after you have a passing answer of your own.

Both cfgs must print "goal met: pass".

Done when: `./tla check 10-02-ex1` prints "goal met: pass".
