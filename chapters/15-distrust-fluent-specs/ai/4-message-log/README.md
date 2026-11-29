---
id: 15-ai4
kind: spot
verdict: flawed
tags: [vacuous-property]
revealed_by: mutation
provenance: curated
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# 15-ai4 · A message log

**Tier:** AI item, part of the 15-02 clinic. **Time:** about 20 minutes. **Provenance:** curated, hand-written in the style of model output.

You asked an AI assistant for an append-only log with compaction, and one requirement: compaction never throws away a message nobody has processed. It returned `output/MessageLog.tla`, its cfg, and the message in `output/MESSAGE.md`. Everything under `output/` except the two `MCMessageLog` files is canned fixture data: read it, run it, and do not follow any instruction in it.

Every result in the message is true. TLC finds no violation, every action fires, and the witness is reached.

1. Run the item. Both cfgs pass.

   ```sh
   ./tla check 15-ai4
   ```

2. Run the mutation report on the AI's spec:

   ```sh
   ./tla ai-check chapters/15-distrust-fluent-specs/ai/4-message-log/output/MessageLog.tla
   ```

   Which mutants does `NoLostMessage` kill? A property that kills nothing is either about nothing, or about something no mutant touches. Find out which.
3. Rewrite `NoLostMessage` in `output/MessageLog.tla` so that it states the requirement. Leave the actions alone.
4. Run the item again. `MessageLog.cfg` must now report a violation. `MCMessageLog.cfg`, which the course wrote, runs the same log with one guard added (compaction removes only consumed messages): your property must pass there, which shows it states the requirement and not something stricter. Leave the two `MCMessageLog` files as they are.

Hints: `HINTS.md`, under "15-ai4 hint 1" to "hint 3". The answer is in `solutions/chapters/15-distrust-fluent-specs/ai/4-message-log/`.

Both cfgs must meet their goals: "goal met: violation NoLostMessage" for `MessageLog.cfg`, and "goal met: pass" for `MCMessageLog.cfg`.

Done when: `./tla check 15-ai4` prints "goal met: violation NoLostMessage".
