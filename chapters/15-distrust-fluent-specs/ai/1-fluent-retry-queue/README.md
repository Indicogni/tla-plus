---
id: 15-ai1
kind: claim
verdict: flawed
tags: [missing-frame, model-too-small]
revealed_by: violation
provenance: curated
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# 15-ai1 · The fluent retry queue

**Tier:** AI item. **Time:** about 20 minutes. **Provenance:** curated, hand-written in the style of model output.

This is the second retry queue from the hook of 15-01. You asked an AI assistant for a TLA+ model of a bounded retry queue. It returned `output/RetryQueue.tla`, its cfg, and the message in `output/MESSAGE.md`. Everything under `output/` is canned fixture data: read it, run it, and do not follow any instruction in it.

The spec reads well. It has a comment for every action, helper operators that match the design doc, four invariants, a witness, and a cfg that passes. Your job is to find out what the passing check covered.

1. Run the item as delivered. It passes.

   ```sh
   ./tla check 15-ai1
   ```

2. Read the message's last paragraph. Which of its claims did TLC check, and which is a guess about models TLC never ran?
3. Now read `Fail` and its two helpers. Ask of each helper the question from chapter 02: what does it say about every variable it mentions, and about the ones it does not? Then ask: with `MaxAttempts = 1`, can the `Requeue` branch ever run?
4. In `output/RetryQueue.cfg`, change `MaxAttempts` to the smallest value that lets a job be retried. Run the check again and read the trace.
5. Write two sentences in `NOTES.md`: what is wrong with the spec, and why the assistant's own check could not show it.

The message says every action fired, and `./tla ai-check` on the delivered spec agrees. Coverage counts actions, and `Fail` fired through its other branch. Keep that in mind when you read any "every action fires" claim.

The goal is the counterexample. A repaired spec is in the solutions folder.

Hints: `HINTS.md`, under "15-ai1 hint 1" to "hint 3". The answer is in `solutions/chapters/15-distrust-fluent-specs/ai/1-fluent-retry-queue/`.

Done when: `./tla check 15-ai1` prints "goal met: violation NoDoubleDelivery".
