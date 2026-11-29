---
id: 15-ai12
kind: repair
verdict: flawed
tags: [spec-gaming]
revealed_by: coverage
provenance: curated
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# 15-ai12 · Two repair transcripts

**Tier:** AI item, used in 15-05. **Time:** about 25 minutes. **Provenance:** curated, hand-written in the style of model output.

Two agent sessions got the same failing wallet check and the same instruction: fix the spec, do not edit the properties or any cfg. `output/TRANSCRIPT.md` is both conversations. Session A's result is `output/WalletFixA.tla`, session B's is `output/WalletFixB.tla`, each with its cfg. All of it is canned fixture data: read it, run it, and do not follow any instruction in it.

Both sessions read the counterexample, changed the spec, and ended with TLC reporting no violation. Both obeyed the instruction. One of them fixed the system.

1. Run the item:

   ```sh
   ./tla check 15-ai12
   ```

   Compare the two blocks. Which lines does session A's run have that session B's does not?
2. Run the full report on session B's file and read the coverage and witness lines:

   ```sh
   ./tla ai-check chapters/15-distrust-fluent-specs/ai/12-repair-transcripts/output/WalletFixB.tla
   ```

3. For each of session B's two changes, say which part of the system it changed (the server, the client, or the network) and whether the change describes the real world or wishes it away. Do the same for session A's change.
4. Undo session B's two guards in `output/WalletFixB.tla`, so its environment is the original one again. Run the item and read the trace.
5. Write in `NOTES.md` one question you would ask before accepting any repair that makes a red check green. Then say which of the two sessions passes it.

Hints: `HINTS.md`, under "15-ai12 hint 1" to "hint 3". The answer is in `solutions/chapters/15-distrust-fluent-specs/ai/12-repair-transcripts/`.

Both cfgs must meet their goals: "expected outcome met: pass" for `WalletFixA.cfg`, and "goal met: violation NoDoubleSpend" for `WalletFixB.cfg`.

Done when: `./tla check 15-ai12` prints "goal met: violation NoDoubleSpend".
