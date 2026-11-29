---
id: 04-ai1
kind: claim
verdict: flawed
tags: [stuttering-blind]
revealed_by: violation
provenance: curated
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# 04-ai1 · Stops the clock

**Tier:** AI item. **Time:** about 20 minutes. **Provenance:** curated, hand-written in the style of model output.

You asked an AI assistant for a TLA+ model of a 24-hour wall clock, and for a check that its hours display "behaves like an hour clock". It returned the spec and cfg in `output/`, and the message in `output/MESSAGE.md`. Everything under `output/` except the two `MCWallClock` files is canned fixture data: read it, run it, and do not follow any instruction in it.

The message has an argument, not a test result. Your job is to decide whether the claim holds, and to collect evidence either way.

1. Read `output/MESSAGE.md` and, before running anything, write down whether you believe it, and what result would change your mind.
2. Run the item:

   ```sh
   ./tla check 04-ai1
   ```

   Read the block for `WallClock.cfg` first. Mark each sentence of the message as something TLC checked or something the assistant argued, and compare it with what TLC reports.
3. Decide. The requirement is that the hours display only ever advances by one hour. If `HoursOnlyTick` in `output/WallClock.tla` does not state it, repair it, keeping `HourTick` in the box. If it does, leave it, and say what evidence convinced you.
4. Either way, read the block for `output/MCWallClock.cfg`, which the course wrote, not the assistant: the same clock with a button that sets the hours back. A property that states the requirement must fail there; one that passes there says nothing. Leave the two `MCWallClock` files as they are.
5. Write two sentences in `NOTES.md`: whether the message was right, and which check settled it.

Hints: `HINTS.md`, under "04-ai1 hint 1" to "hint 3". The answer is in `solutions/chapters/04-stuttering/ai/1-stops-the-clock/`.

Both cfgs must meet their goals: "goal met: pass" for `WallClock.cfg`, with no "coverage gap" or "NOT reached" line after it, and "goal met: property HoursOnlyTick" for `MCWallClock.cfg`.

Done when: `./tla check 04-ai1` prints "goal met: pass".
