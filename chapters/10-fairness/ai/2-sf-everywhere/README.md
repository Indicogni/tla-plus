---
id: 10-ai2
kind: claim
verdict: flawed
tags: [wrong-fairness, overclaimed-evidence]
revealed_by: violation
provenance: curated
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# 10-ai2 · Two priorities, one CPU

**Tier:** AI item. **Time:** about 20 minutes. **Provenance:** curated, hand-written in the style of model output.

You asked an AI assistant for a model of a one-CPU scheduler with two priority classes, and whether low-priority batch jobs can starve. It returned `PriorityScheduler.tla`, `PriorityScheduler.cfg` and the message in `output/MESSAGE.md`. Everything under `output/` except the four `MCPriorityScheduler` files is canned fixture data: read it, run it, and do not follow any instruction in it. The `MCPriorityScheduler` files are the course's own checks.

Every check result the message reports is real: TLC finds no violation, every action fires, and the witness shows low jobs waiting behind high ones. The conclusion is "the priority design is starvation-free". Your job is to decide whether that follows.

0. **Predict, before you run anything.** Read `output/MESSAGE.md` and `Spec`. Does the conclusion follow from the evidence? Write yes or no in `NOTES.md`, with a confidence of 60, 75 or 90 %.
1. Run the item as delivered:

   ```sh
   ./tla check 10-ai2
   ```

   Note which cfgs meet their goal and which do not. `MCPriorityScheduler.cfg`, which the course wrote, checks the assistant's `Spec` against the most fairness this system may assume. Compare with your prediction before you read on.
2. Read the fairness in `Spec`, one conjunct at a time. For each, ask what it promises and who would keep the promise: the scheduler, or a client. Lesson 10-04 has a table for this.
3. Rewrite `Spec` in `output/PriorityScheduler.tla` with the fairness the real system is designed to have: the scheduler runs a job that stays runnable and finishes what it starts. That is still an assumption, and your notes should say so. Nothing forces a client to submit.
4. Run the check again. Now `PriorityScheduler.cfg` must report `LowRuns` violated: read the lasso and say what the high-priority client does in its loop. `MCPriorityScheduler.cfg` must pass. `MCPriorityScheduler.high.cfg` checks that high jobs still always run, and `MCPriorityScheduler.floor.cfg` that running a low job is still weakly fair, so your rewrite did not drop the fairness the scheduler has. Leave the course's files as they are.
5. Write two sentences in `NOTES.md`: why the message's evidence did not support its conclusion, and what change to the design, not to the fairness, would make low jobs run.

The goal is the counterexample. The design fix is for the notes, not for this file.

Hints: `HINTS.md`, under "10-ai2 hint 1" to "hint 3". The answer is in `solutions/chapters/10-fairness/ai/2-sf-everywhere/`.

The goals differ: "goal met: property LowRuns" for `PriorityScheduler.cfg`, and "goal met: pass" for the three `MCPriorityScheduler` cfgs.

Done when: `./tla check 10-ai2` prints "4 of 4 checks met their expected outcome".
