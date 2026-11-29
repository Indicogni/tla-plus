---
id: 03-05-ex3
tier: stretch
minutes: 40
lesson: 03-05
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# 03-05-ex3 · Microwave door

**Tier:** stretch. **Time:** about 40 minutes.

A blank page, almost. `Microwave.tla` names the variables, the actions and two witnesses; every body is a placeholder. You write the rest, including the cfg.

The oven:

- The door is open or closed. Opening it cuts the power at once; any time left stays on the timer. Closing it changes nothing else.
- While nothing is heating, you can set the timer to any whole number of ticks from 1 to `MaxTime`.
- Start turns the element on, but only with the door closed and time left.
- While heating, each tick takes one off the timer, and the tick that reaches zero also turns the element off.
- The requirement, `DoorInterlock`: the element is never on while the door is open.

Steps:

1. Run `./tla check 03-05-ex3`. Read the starter error in the block for `Microwave.cfg`: what does TLC say about an `Init` that is `FALSE`?
2. Fill gaps g1 to g8 in `Microwave.tla`, then gap g1 in `Microwave.cfg`: the spec, `MaxTime = 3`, and every invariant worth checking.
3. Run the check until it passes with full coverage and both witnesses.
4. Break `DoorInterlock` on purpose: delete one guard and confirm TLC catches it. Then, from the repository root, run `./tla mutate chapters/03-meet-tlc/exercises/05-ex3-microwave-door/Microwave.tla` and read the survivors. For each one, decide whether it is a gap in your properties or a change that does not matter.

Hints: `HINTS.md`, under "03-05-ex3 hint 1" to "hint 3". The solution is in `solutions/chapters/03-meet-tlc/exercises/05-ex3-microwave-door/`; open it after you have a passing answer of your own.

If TLC finds no violation but an action never fires or a witness is not reached, `./tla` prints "goal not met" and exits with code 1.

Your cfg checks only the invariants you name, so the check also runs cfgs the course wrote. `MCMicrowave.cfg` runs your `Spec` and checks that the oven starts closed, idle and unset; that the element is never on while the door is open, nor with the timer at zero; and that a tick that is not the last one takes one off and keeps the element on. `MCMicrowave.interlock.cfg` checks your `DoorInterlock` in every state with time on the timer: it must be false exactly when the element is on and the door is open. `MCMicrowaveType.cfg` checks your `TypeOK` on values in and out of type. None of them checks every line of the oven list (that opening the door keeps the time, that closing it changes nothing else, or that the timer is set only while nothing is heating), so step 4 still matters. Nor can `./tla` see which invariants your own `Microwave.cfg` names: deleting its `\* GAP` lines without adding an `INVARIANT` line also passes, so check that part of step 2 yourself. Leave the `MC` files as they are. <!-- lint-allow: number reason=a step number of this README's list, not a count -->

Every cfg must meet its goal, "goal met: pass".

Done when: `./tla check 03-05-ex3` prints "goal met: pass".
