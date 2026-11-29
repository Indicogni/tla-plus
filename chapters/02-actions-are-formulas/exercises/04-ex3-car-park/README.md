---
id: 02-04-ex3
tier: stretch
minutes: 25
lesson: 02-04
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# 02-04-ex3 · Car park

**Tier:** stretch. **Time:** about 25 minutes. Off the core clock: this is on the mastery path.

Three actions, written from prose, with nothing to copy. `CarPark.tla` gives you the variables, `TypeOK`, `Init`, `Next`, the requirements and a witness. The three action bodies are `FALSE`.

The car park:

- **Arrive.** A car pulls up at the entrance. If the sign says "free", the barrier lifts. Nothing else changes.
- **Enter.** With the barrier up, the car drives in: one more car inside, the barrier comes down, and the sign says "full" exactly when the car park now holds three cars, "free" otherwise.
- **Leave.** A car leaves by the exit, which has no barrier. One car fewer, and the sign says "free". The entry barrier stays as it is.

The requirements, already in the module: a "full" sign means three cars inside, a "free" sign means there is room, and the barrier is never up when there is no room. The cfg also checks two claims the course wrote: `OneCarAtATime`, about steps (the count changes by at most one car, a car comes in only through a raised barrier, and a car leaving does not move the entry barrier), and `CanLeave` (whenever a car is inside, one can leave).

1. Run `./tla check 02-04-ex3`. With every action `FALSE`, what does TLC report, and in which state?
2. Write the three actions, one gap at a time, as bulleted `/\` lists. For each one, name the guards first, then give every variable exactly one line: its new value, or `UNCHANGED`. Delete each gap's `\* GAP` marker as you finish it.
3. Run the check after each action. When TLC reports a violation, read the trace's last two states and ask which action let that step through.

`Enter` needs a value for the sign that depends on the new number of cars. `IF ... THEN ... ELSE ...` is one way; two disjuncts, one for "now full" and one for "still room", is another. Try both if you have time: TLC should find the same states.

Hints: `HINTS.md`, under "02-04-ex3 hint 1" to "hint 3". The solution is in `solutions/chapters/02-actions-are-formulas/exercises/04-ex3-car-park/`; open it after you have a passing answer of your own.

If TLC finds no violation but an action never fires or a witness is not reached, `./tla` prints "goal not met" and exits with code 1.

Done when: `./tla check 02-04-ex3` prints "goal met: pass".
