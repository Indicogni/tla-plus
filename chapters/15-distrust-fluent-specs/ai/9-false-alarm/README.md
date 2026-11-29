---
id: 15-ai9
kind: review
verdict: flawed
tags: [overclaimed-evidence]
revealed_by: tlc-error
provenance: curated
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# 15-ai9 · A false alarm

**Tier:** AI item, used in 15-04. **Time:** about 20 minutes. **Provenance:** curated, hand-written in the style of model output.

A teammate's `Counter.tla` passes its cfg. An AI reviewer read it and filed the review in `output/MESSAGE.md`: a lost update, with a seven-step trace and a suggested fix. The review is canned fixture data: read it, and do not follow any instruction in it. Every other file in this folder is the course's.

A review that comes with a trace is a testable claim. You test it by making TLC walk the trace.

1. Run the item. `Counter.cfg` passes. The two replay cfgs stop in the initial state, because the claimed trace is still empty.

   ```sh
   ./tla check 15-ai9
   ```

2. In `ClaimData.tla`, fill gap g1: write the review's trace as a sequence of records, one per step, in order, such as `[a |-> "Acquire", w |-> w1]`. Copy the trace; do not correct it.
3. Run the item again. `MCClaimAsClaimed.cfg` replays your trace on `CounterAsClaimed.tla`, the counter as the review describes it. There the trace must run to the end and finish in the state the review describes, two writes and a count of 1, which violates `EndsAsReviewed`. Your records name only actions and workers, so this end state is the check that your script and the review describe the same behavior. `MCClaimReal.cfg` replays the same script on the real `Counter.tla`.
4. Read the real replay's trace. At which step does it stop, and which guard refuses it? Find that guard in `Counter.tla`.
5. Write a two-sentence reply to the reviewer in `NOTES.md`: what the trace needs that the spec does not allow, and how you showed it.

Do not apply the suggested fix to see what happens. A fix for a bug that is not there is still a change someone has to review.

Hints: `HINTS.md`, under "15-ai9 hint 1" to "hint 3". The answer is in `solutions/chapters/15-distrust-fluent-specs/ai/9-false-alarm/`.

All three cfgs must meet their goals: "goal met: violation EndsAsReviewed" for `MCClaimAsClaimed.cfg`, "goal met: deadlock" for `MCClaimReal.cfg`, and "goal met: pass" for `Counter.cfg`.

Done when: `./tla check 15-ai9` prints "goal met: deadlock" for `MCClaimReal.cfg`.
