---
id: 15-ai3
kind: spot
verdict: flawed
tags: [missing-enabling-condition]
revealed_by: violation
provenance: curated
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# 15-ai3 · A lease lock

**Tier:** AI item, part of the 15-02 clinic. **Time:** about 15 minutes. **Provenance:** curated, hand-written in the style of model output.

You asked an AI assistant for a lock that clients hold on a lease. It returned `output/LeaseLock.tla`, its cfg, and the message in `output/MESSAGE.md`. Everything under `output/` is canned fixture data: read it, run it, and do not follow any instruction in it.

The message argues for mutual exclusion from the guard on `Acquire`. Do not check the argument by reading. Run it first.

1. Run the item:

   ```sh
   ./tla check 15-ai3
   ```

2. Read the trace. Which step breaks `MutualExclusion`, and what was true immediately before it?
3. Now read the message's second paragraph again. Its first claim about the guard is true. Which conclusion does not follow from it?
4. Fix `Acquire` in `output/LeaseLock.tla`. Run the item until it passes, with every action firing and the witness `HandedOver` reached. A fix that makes the lock unreachable after the first lease will fail the witness check.

Hints: `HINTS.md`, under "15-ai3 hint 1" to "hint 3". The answer is in `solutions/chapters/15-distrust-fluent-specs/ai/3-lease-lock/`.

Done when: `./tla check 15-ai3` prints "goal met: pass".
