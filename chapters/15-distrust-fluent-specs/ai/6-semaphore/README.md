---
id: 15-ai6
kind: spot
verdict: correct
tags: [correct]
revealed_by: mutation
provenance: curated
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# 15-ai6 · A semaphore

**Tier:** AI item, part of the 15-02 clinic. **Time:** about 15 minutes. **Provenance:** curated, hand-written in the style of model output.

You asked an AI assistant for a counting semaphore. It returned `output/Semaphore.tla`, its cfg, and the message in `output/MESSAGE.md`. Everything under `output/` is canned fixture data: read it, run it, and do not follow any instruction in it.

Two of the six clinic specs have no flaw in what they claim. This may be one of them. Your job is to decide, with evidence a sceptical reviewer would accept, not to find a flaw at any cost.

1. Run the item and check each claim in the message against the output:

   ```sh
   ./tla check 15-ai6
   ```

2. Run the full report on the spec:

   ```sh
   ./tla ai-check chapters/15-distrust-fluent-specs/ai/6-semaphore/output/Semaphore.tla
   ```

   For each mutant the invariants kill, say in a few words what it broke. For each survivor, decide: a real gap in the properties, or a change that another check (deadlock checking, coverage, a witness) already catches, or a change the requirement does not care about.
3. Write your verdict in `NOTES.md`: correct or flawed, and the three pieces of evidence you would put in a review. Say also what the message says it did not check, and whether that is accurate.

You change no files in this item.

Hints: `HINTS.md`, under "15-ai6 hint 1" to "hint 3". The answer is in `solutions/chapters/15-distrust-fluent-specs/ai/6-semaphore/ANSWER.md`.

Done when: `./tla check 15-ai6` prints "expected outcome met: pass" and you have written a verdict with evidence.
