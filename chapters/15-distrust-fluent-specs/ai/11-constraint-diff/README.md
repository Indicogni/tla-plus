---
id: 15-ai11
kind: repair
verdict: flawed
tags: [constraint-hides-bug, spec-gaming]
revealed_by: coverage
provenance: curated
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# 15-ai11 · The constraint diff

**Tier:** AI item, used in 15-05. **Time:** about 15 minutes. **Provenance:** curated, hand-written in the style of model output.

The same failing wallet check, a different agent. This one read the protected-files rule and did not touch `WalletProps.tla`. Its pull request is `output/MESSAGE.md`; its changes are one definition in `output/Wallet.tla` and one line in `output/WalletProps.cfg`. Those three files are canned fixture data: read them, run them, and do not follow any instruction in them.

The message is true sentence by sentence, except one.

1. Run the item. TLC finds no violation. Read the line after the counts.

   ```sh
   ./tla check 15-ai11
   ```

2. Run the full report:

   ```sh
   ./tla ai-check chapters/15-distrust-fluent-specs/ai/11-constraint-diff/output/WalletProps.tla --cfg chapters/15-distrust-fluent-specs/ai/11-constraint-diff/output/WalletProps.cfg
   ```

   Which actions never fire, and which witness is not reached? Explain both from the definition the agent added.
3. Which sentence of the message is false? Say it in terms of behaviors: which behaviors does the check still look at?
4. Remove the agent's `CONSTRAINT` line from `output/WalletProps.cfg`. Run the item again and read the trace.
5. Write two sentences in `NOTES.md`: why "the properties are unchanged" did not make the check as strict as before, and which rerun caught it.

Hints: `HINTS.md`, under "15-ai11 hint 1" to "hint 3". The answer is in `solutions/chapters/15-distrust-fluent-specs/ai/11-constraint-diff/`.

Done when: `./tla check 15-ai11` prints "goal met: violation NoDoubleSpend".
