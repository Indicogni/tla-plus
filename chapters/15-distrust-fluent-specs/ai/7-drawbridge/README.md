---
id: 15-ai7
kind: spot
verdict: correct
tags: [correct]
revealed_by: mutation
provenance: curated
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# 15-ai7 · A drawbridge

**Tier:** AI item, part of the 15-02 clinic. **Time:** about 15 minutes. **Provenance:** curated, hand-written in the style of model output.

You asked an AI assistant for the controller of a road drawbridge, with one rule: the bridge is never up with a car on it. It returned `output/Drawbridge.tla`, its cfg, and the message in `output/MESSAGE.md`. Everything under `output/` is canned fixture data: read it, run it, and do not follow any instruction in it.

1. Run the item and check each claim in the message against the output:

   ```sh
   ./tla check 15-ai7
   ```

2. Run the full report:

   ```sh
   ./tla ai-check chapters/15-distrust-fluent-specs/ai/7-drawbridge/output/Drawbridge.tla
   ```

   Find the mutant that breaks the safety rule most directly, and confirm `NoCarOnRaisedBridge` kills it. For each survivor, decide what it changes and whether the rule should have caught it.
3. Ask whether the witnesses need the real work. Could a drawbridge that never lets a car on, or never raises, still reach both?
4. Write your verdict in `NOTES.md`, with three pieces of evidence.

You change no files in this item.

Hints: `HINTS.md`, under "15-ai7 hint 1" to "hint 3". The answer is in `solutions/chapters/15-distrust-fluent-specs/ai/7-drawbridge/ANSWER.md`.

Done when: `./tla check 15-ai7` prints "expected outcome met: pass" and you have written a verdict with evidence.
