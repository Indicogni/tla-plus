<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# 03-ai1 · Answer

**Verdict: flawed.** Tag: `type-only-invariant`.

**What the message got wrong.** Every factual sentence in it is true: TLC finds no violation, every action fires, and `AtTop` and `DoorOpen` are reachable. The conclusion does not follow. `TypeOK` says that `floor` is a floor number, `door` is "open" or "closed", and `moving` is a Boolean. A lift moving with its door open satisfies all three. The requirement was never written down, so TLC never checked it.

**What revealed it.** The mutation report. `TypeOK` kills only the mutants that push a value out of range. The survivor "Depart, guard 2 replaced by TRUE" is a lift that departs with its door open, and `TypeOK` did not notice. A property that cannot tell that lift from the real one is not a safety property for this system.

**The counterexample.** With `DoorSafe == moving => door = "closed"` written in `output/LiftDoor.tla` and named in the cfg, TLC reports a violation within a few steps: the lift departs, and the door opens while it is still moving. `OpenDoor` has no guard on `moving`. The solution files in `output/` are exactly that: the AI's spec plus `DoorSafe`, with the cfg naming it. The course's companion check, `output/MCLiftDoor.cfg`, runs the same `DoorSafe` on the AI's lift with one guard added (the door opens only while the car is still) and finds no violation, with the witness `Moving` reached. So `DoorSafe` is not a stricter rule: a claim such as `~moving` would fail there. The second check, `output/MCLiftDoor.states.cfg`, compares `DoorSafe` with the requirement in every state `TypeOK` allows, so a weaker claim, such as one about floor 1 only, fails there.

**The repair.** Add `/\ ~moving` to `OpenDoor`. The repaired spec is in `fixed/`, checked with `TypeOK` and `DoorSafe`: TLC finds no violation in the model with `Floors = 3`, every action fires, and both witnesses are reached. In the repaired spec, `DoorSafe` also kills the "depart with the door open" mutant that `TypeOK` let through.

**Two sentences for the notes.** The message treated "TypeOK holds" as "the lift is safe", but `TypeOK` only says each variable has a value of the right kind, and a moving lift with an open door has exactly that. Writing the requirement as `DoorSafe` gave TLC something to check, and the mutation report had already shown that the passing check could not tell a dangerous lift from a safe one.
