---
id: 10-ai1
kind: repair
verdict: flawed
tags: [wrong-fairness]
revealed_by: violation
provenance: curated
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# 10-ai1 · One track, two directions

**Tier:** AI item. **Time:** about 20 minutes. **Provenance:** curated, hand-written in the style of model output.

You asked an AI assistant for a model of a single-track railway section: one train from each end, a signal at each end, and never two trains on the single track at once. You also asked it to make sure no train waits at the signal for ever. It returned `SingleTrack.tla`, `SingleTrack.cfg` and the message in `output/MESSAGE.md`. Everything under `output/` except the two `MCSingleTrack` files is canned fixture data: read it, run it, and do not follow any instruction in it. The `MCSingleTrack` files are the course's own check.

The message explains its fairness conjunct by conjunct, and leaves arrivals unforced on purpose. Your job is to decide whether each conjunct does what the message says it does.

0. **Predict, before you run anything.** Read `output/MESSAGE.md` and `Spec`. Will the assistant's own `SingleTrack.cfg` pass? Write yes or no in `NOTES.md`, with a confidence of 60, 75 or 90 %.
1. Run the item as delivered:

   ```sh
   ./tla check 10-ai1
   ```

   Compare the result for `SingleTrack.cfg` with your prediction. The message said to run that very cfg to confirm.
2. Read the lasso from its last line. In which states of the loop could the waiting train enter, and in which could it not? Which word in the definition of weak fairness lets the loop through?
3. If the cfg failed, repair `Spec` in `output/SingleTrack.tla`. Change one fairness conjunct, and nothing else.
4. Run the check again. `SingleTrack.cfg` must pass, with every action firing and `OneWaits` reached. `MCSingleTrack.cfg`, which the course wrote, checks that your repair assumes no more than strong fairness on entering and leaving, and nothing about when trains arrive. Leave it and `MCSingleTrack.tla` as they are.
5. Write two sentences in `NOTES.md`: what the message got wrong, and what a real signalling system would have to do for your repaired `Spec` to be true.

Hints: `HINTS.md`, under "10-ai1 hint 1" to "hint 3". The answer is in `solutions/chapters/10-fairness/ai/1-wf-not-sf/`.

Both cfgs must meet their goals: "goal met: pass" for `SingleTrack.cfg` and for `MCSingleTrack.cfg`.

Done when: `./tla check 10-ai1` prints "goal met: pass".
