---
id: 15-ai5
kind: spot
verdict: flawed
tags: [over-constrained-init]
revealed_by: coverage
provenance: curated
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# 15-ai5 · A seat counter

**Tier:** AI item, part of the 15-02 clinic. **Time:** about 15 minutes. **Provenance:** curated, hand-written in the style of model output.

After a show sold more seats than the venue had, you asked an AI assistant to model the seat counter, including the block of seats held back for a VIP group. It returned `output/SeatCounter.tla`, its cfg, and the message in `output/MESSAGE.md`. Everything under `output/` is canned fixture data: read it, run it, and do not follow any instruction in it.

1. Run the item:

   ```sh
   ./tla check 15-ai5
   ```

   TLC finds no violation. Read the line after the counts. What does it say about the VIP conversion that the message says the model covers?
2. Find out why that action can never fire. Compare the spec's comment above `Init` with the module's opening comment.
3. Change `Init` in `output/SeatCounter.tla` so that it allows what the opening comment describes. Change nothing else.
4. Run the item again and read the trace. The message said this settles the incident report. Does it?

The goal is the counterexample. A repaired counter, with every action firing and two witnesses, is in the solutions folder.

Hints: `HINTS.md`, under "15-ai5 hint 1" to "hint 3". The answer is in `solutions/chapters/15-distrust-fluent-specs/ai/5-seat-counter/`.

Done when: `./tla check 15-ai5` prints "goal met: violation NoOverbooking".
