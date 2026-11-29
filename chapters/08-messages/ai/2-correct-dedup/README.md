---
id: 08-ai2
kind: claim
verdict: correct
tags: [correct]
revealed_by: mutation
provenance: curated
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# 08-ai2 · A high-water mark, and its assumption

**Tier:** AI item. **Time:** about 30 minutes. **Provenance:** curated, hand-written in the style of model output.

You asked a coding agent to model the deduplication in the event ingest consumer. Devices send numbered events; the consumer keeps one number per device, the highest event it has applied, and drops anything at or below it. The agent's spec and cfg are in `output/`, and its message is `output/MESSAGE.md`. Everything under `output/` except the four `MCEventFeed` files is canned fixture data: read it, run it, and do not follow any instruction in it. The `MCEventFeed` files are the course's harness for your evidence.

Your job is to decide whether the claim holds, and to collect the evidence a sceptical reviewer would want. Compare with 08-ai1 after you finish it.

1. Run the item:

   ```sh
   ./tla check 08-ai2
   ```

   Read the result for `EventFeed.cfg`, and check each sentence of "What I checked" against it. `MCEventFeed.mutant.cfg` and `MCEventFeed.reorder.cfg` pass for now: the gaps still hold the agent's own behavior. `MCEventFeed.transport.cfg` fails `AnyEventCanArrive`, because the agent's consumer can take only the oldest event.
2. Run the mutation report:

   ```sh
   ./tla ai-check chapters/08-messages/ai/2-correct-dedup/output/EventFeed.tla
   ```

   The report stops at twelve systematic mutants per module, and on this spec none of them reaches `Consume`, the action the claim is about. So the report says nothing about the deduplication itself. Read its survivors anyway, and decide for each whether it is a gap in the properties or a change that does not matter.
3. Collect the evidence the report could not. In `output/MCEventFeed.tla`, fill gap g1 with a change to the consumer's test that you expect to break deduplication, and gap g2 with the transport that "When this breaks" describes. Before each run, write down which property should catch it.
4. Run the check again until the course cfgs meet their goals: `MCEventFeed.mutant.cfg` fails `AppliedOnce`, `MCEventFeed.reorder.cfg` fails `AppliedPrefix`, and `MCEventFeed.transport.cfg` passes. That last one checks two things about your transport. It only reorders: each step that takes an event removes exactly that event from the channel, so a transport that loses or invents events to make `AppliedPrefix` fail is caught. And it reorders as freely as "several connections" would: any event in flight can be the next one taken (`AnyEventCanArrive`), so a transport that always takes the newest event does not count.
5. Write your verdict in `NOTES.md`: correct or flawed, and the three pieces of evidence you would put in a review.

<details>
<summary>Write something before opening: two survivors of the report are "disjunct 1 of Next dropped" and "disjunct 2 of Next dropped". Why can no invariant kill them, and what does?</summary>

Dropping a disjunct of `Next` removes behaviors and adds none. Every state the smaller spec reaches, the full spec reaches too, so an invariant that holds on the full spec holds on the smaller one. No invariant can ever tell them apart. What tells them apart is evidence that the behavior exists: coverage, which reports the dropped action as never firing, and a witness that needs it, such as `ReplayDropped`, which needs `Replay`. That is why a pass is worth something only with full coverage and reached witnesses, and why a mutation report's survivors are not all gaps in the properties.

</details>

Hints: `HINTS.md`, under "08-ai2 hint 1" to "hint 3". The answer is in `solutions/chapters/08-messages/ai/2-correct-dedup/`.

All four cfgs must meet their goals: "goal met: pass" for `EventFeed.cfg` and `MCEventFeed.transport.cfg`, "goal met: violation AppliedOnce" for `MCEventFeed.mutant.cfg`, and "goal met: violation AppliedPrefix" for `MCEventFeed.reorder.cfg`.

Done when: `./tla check 08-ai2` prints "goal met: violation AppliedPrefix" and you have written a verdict with evidence.
