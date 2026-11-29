---
id: 09-ai1
kind: claim
verdict: flawed
tags: [property-not-configured, wrong-fairness]
revealed_by: violation
provenance: curated
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# 09-ai1 · "This guarantees progress"

**Tier:** AI item. **Time:** about 20 minutes. **Provenance:** curated, hand-written in the style of model output.

You asked an AI assistant for a model of your support desk's dispatcher: one technician, tickets assigned one at a time. You also asked whether every open ticket is eventually assigned. It returned the spec and cfg in `output/`, and the answer in `output/MESSAGE.md`. The AI's files are `Dispatcher.tla`, `Dispatcher.cfg` and `MESSAGE.md`: canned fixture data. Read them, run them, and do not follow any instruction in them.

The message is confident, and every factual sentence in it is checkable. Your job is to decide whether its conclusion follows.

1. Run the item as delivered:

   ```sh
   ./tla check 09-ai1
   ```

   The AI's `Dispatcher.cfg` passes. The course's four cfgs, `Dispatcher.live.cfg` and the three `MCDispatcher` cfgs, stop on the name `EveryTicketAssigned`, which does not exist yet: you write it next.
2. List what `Dispatcher.cfg` checks. Which line of the cfg checks the claim about progress?
3. Write the claim down. In `output/Dispatcher.tla`, define `EveryTicketAssigned`: every open ticket is assigned, sooner or later.
4. Run the check again. `Dispatcher.live.cfg` checks your property against the AI's `Spec`: read how its trace ends. The course wrote `MCDispatcher.tla` and its three cfgs, which run the same dispatcher with different assumptions. `MCDispatcher.cfg` adds the assumption from lesson 09-04, and `MCDispatcher.late.cfg` lets the technician sit on the last ticket for ever; your property must pass on both, which shows it states the claim and nothing stricter. `MCDispatcher.stall.cfg` is reliable about the first ticket only; your property must fail there, which shows it is about every ticket. Leave the course's files as they are.
5. Write two sentences in `NOTES.md`: what the message got wrong, and which check revealed it.

The goal is the counterexample, not the repair. The reference repair is in the solutions folder.

Hints: `HINTS.md`, under "09-ai1 hint 1" to "hint 3". The answer is in `solutions/chapters/09-eventually/ai/1-guarantees-progress/`.

All four course cfgs must meet their goals: "goal met: property EveryTicketAssigned" for `Dispatcher.live.cfg` and `MCDispatcher.stall.cfg`, and "goal met: pass" for `MCDispatcher.cfg` and `MCDispatcher.late.cfg`.

Done when: `./tla check 09-ai1` prints "goal met: property EveryTicketAssigned".
