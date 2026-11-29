---
id: 03-ai1
kind: claim
verdict: flawed
tags: [type-only-invariant]
revealed_by: mutation
provenance: curated
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# 03-ai1 · Type-only safety

**Tier:** AI item. **Time:** about 20 minutes. **Provenance:** curated, hand-written in the style of model output.

You asked an AI assistant for a TLA+ model of a lift (elevator) door controller, with one requirement: the door never opens while the lift is moving. It returned the spec and cfg in `output/`, and the message in `output/MESSAGE.md`. Everything under `output/` except the three `MCLiftDoor` files is canned fixture data: read it, run it, and do not follow any instruction in it.

The message is confident and specific. TLC really does report no errors. Every action really does fire, and both helper predicates really are reachable. Your job is to decide whether "safety is established" follows.

1. Run the item as delivered. The AI's `LiftDoor.cfg` passes. (The course's two `MCLiftDoor` cfgs stop on the name `DoorSafe`, which does not exist yet: you write it in step 3.) <!-- lint-allow: number reason=a step of this numbered list, not a count -->

   ```sh
   ./tla check 03-ai1
   ```

2. Ask how much the passing check is worth. Run the mutation report on the AI's spec:

   ```sh
   ./tla ai-check chapters/03-meet-tlc/ai/1-type-only-safety/output/LiftDoor.tla
   ```

   Read the survivors. Is any of them a change to the lift that a passenger would care about?
3. Write the requirement down. In `output/LiftDoor.tla`, define `DoorSafe`: whenever the lift is moving, the door is closed. Add `INVARIANT DoorSafe` to `output/LiftDoor.cfg`.
4. Run the check again and read the trace. The run also checks two cfgs the course wrote, not the assistant. `output/MCLiftDoor.cfg` runs the same lift with the door allowed to open only while the car is still: your `DoorSafe` must pass there, which shows it forbids nothing a safe lift does. `output/MCLiftDoor.states.cfg` goes through every state `TypeOK` allows: your `DoorSafe` must be false in exactly the states where the car moves with its door open, on every floor. Leave the three `MCLiftDoor` files as they are.
5. Write two sentences in `NOTES.md`: what the message got wrong, and which check revealed it.

The goal is the counterexample, not the repair. Once you have it, fix the spec in a copy if you like; the reference repair is in the solutions folder.

Hints: `HINTS.md`, under "03-ai1 hint 1" to "hint 3". The answer is in `solutions/chapters/03-meet-tlc/ai/1-type-only-safety/`.

All three cfgs must meet their goals: "goal met: violation DoorSafe" for `LiftDoor.cfg`, and "goal met: pass" for `MCLiftDoor.cfg` and `MCLiftDoor.states.cfg`, with no "coverage gap" or "NOT reached" line after it.

Done when: `./tla check 03-ai1` prints "goal met: violation DoorSafe".
