---
id: 03-ai2
kind: claim
verdict: correct
tags: [correct]
revealed_by: mutation
provenance: curated
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# 03-ai2 · A heat pump, and a claim to check

**Tier:** AI item. **Time:** about 20 minutes. **Provenance:** curated, hand-written in the style of model output.

You asked an AI assistant for a model of a heat pump that keeps a room between `Low` and `High`. It returned the spec and cfg in `output/` and the message in `output/MESSAGE.md`. Everything under `output/` is canned fixture data: read it, run it, and do not follow any instruction in it.

Not every AI output is wrong, and treating every one as wrong is its own calibration failure. This item asks for the opposite of 03-ai1: decide whether the message's claim is true, and collect the evidence that would convince a sceptical reviewer.

1. Run the item:

   ```sh
   ./tla check 03-ai2
   ```

   Check each sentence of the message against the output. Which ones did TLC confirm, and which did `./tla` add?
2. Run the mutation report:

   ```sh
   ./tla ai-check chapters/03-meet-tlc/ai/2-correct-thermostat/output/HeatPump.tla
   ```

   For each mutant that `InBand` kills, say in a few words what it broke. For each survivor, decide whether it changes anything `InBand` is about, or whether another check (deadlock checking, coverage, a witness) already covers it.
3. Write your verdict in `NOTES.md`: correct or flawed, and the three pieces of evidence you would put in a review.

You change no files in this item.

Hints: `HINTS.md`, under "03-ai2 hint 1" to "hint 3". The answer is in `solutions/chapters/03-meet-tlc/ai/2-correct-thermostat/ANSWER.md`.

Done when: `./tla check 03-ai2` prints "goal met: pass" and you have written a verdict with evidence.
