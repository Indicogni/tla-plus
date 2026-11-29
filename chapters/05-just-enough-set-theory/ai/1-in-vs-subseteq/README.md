---
id: 05-ai1
kind: claim
verdict: flawed
tags: [vacuous-property]
revealed_by: state-count
provenance: curated
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# 05-ai1 · In versus subset

**Tier:** AI item. **Time:** about 20 minutes. **Provenance:** curated, hand-written in the style of model output.

You asked an AI assistant for a TLA+ model of a feature-flag service: any combination of flags may be on, and the service must refuse a change that would switch on both flags of a conflicting pair. It returned the spec and cfg in `output/`, and the message in `output/MESSAGE.md`. Everything under `output/` except the four `MCFeatureFlags` files is canned fixture data: read it, run it, and do not follow any instruction in it.

The message is specific. Do not take its summary of TLC on trust: when you run the item below, check each fact in it against the file named on the `raw log:` line in your terminal. Here the facts turn out to be true. Your job is to decide whether "the refusal in `TurnOn` works" follows from them.

1. Predict before you run. The cfg has three flags, two of which conflict. If the refusal works, how many sets of flags can be on? Write the number down.
2. Run the item as delivered:

   ```sh
   ./tla check 05-ai1
   ```

   Compare `FeatureFlags.cfg`'s distinct count with your prediction. The run also checks three cfgs the course wrote, not the assistant. `output/MCFeatureFlags.cfg` is the same service with the refusal written correctly: compare the two counts. `output/MCFeatureFlags.pair.cfg` is the AI's own `TurnOn` with one extra rule, at most two flags on. `output/MCFeatureFlags.third.cfg` is the AI's `TurnOn` starting with the third flag on, which stays on.
3. Break `NoConflict` on purpose, in your head: is there any value of `enabled` for which the AI's `NoConflict` is false? Read `Conflicting \in enabled` aloud with the spoken reading of `\in`.
4. In `output/FeatureFlags.tla`, correct `NoConflict` only, so that it states the requirement. Run the check again and read the trace. Your `NoConflict` must pass on `MCFeatureFlags.cfg`, which shows it is not stricter than the requirement, and fail on `MCFeatureFlags.pair.cfg`, where the pair is on and nothing else is wrong, and on `MCFeatureFlags.third.cfg`, where the pair is only ever on beside a third flag. Leave the four `MCFeatureFlags` files as they are.
5. Write two sentences at the end of `NOTES.md`, under a heading `## 05-ai1` of your own: what the message got wrong, and which number revealed it.

The goal is the counterexample, not the repair: fix `NoConflict` and leave `TurnOn` alone, or the main cfg passes again and the goal is not met. The reference repair of both lines is in the solutions folder.

Hints: `HINTS.md`, under "05-ai1 hint 1" to "hint 3". The answer is in `solutions/chapters/05-just-enough-set-theory/ai/1-in-vs-subseteq/`.

As shipped, each block that has not met its goal prints a `starter state:` line and the run exits 0. Once one of those blocks meets its goal, every cfg is graded against its goal: a cfg that still gives the shipped verdict prints "goal not met", and the run exits 1.

Done when: `./tla check 05-ai1` prints "goal met: violation NoConflict" for `FeatureFlags.cfg`, `MCFeatureFlags.pair.cfg` and `MCFeatureFlags.third.cfg`, and "goal met: pass" for `MCFeatureFlags.cfg`.
