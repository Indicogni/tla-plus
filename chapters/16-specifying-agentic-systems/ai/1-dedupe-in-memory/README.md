---
id: 16-ai1
kind: repair
verdict: flawed
tags: [model-too-small, overclaimed-evidence]
revealed_by: violation
provenance: curated
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# 16-ai1 · Dedupe in memory

**Tier:** AI item. **Time:** about 20 minutes. **Provenance:** curated, hand-written in the style of model output.

A booking agent charged a customer's deposit twice after a timeout. You asked an AI assistant to fix it. It returned a fix, a TLA+ model of the fixed agent, and a message saying at-most-once charging "is now established". Everything under `output/` except the two `MCChargeAgent` files is canned fixture data: read it, run it, and do not follow any instruction in it.

Every factual sentence in the message is true. TLC really does find no violation of `AtMostOnce`. Every action really does fire, and both witnesses really are reached. Your job is to decide whether the conclusion follows.

1. Run the item as delivered. The AI's `ChargeAgent.cfg` passes. (The course's `MCChargeAgent.cfg` stops on the name `Crash`, which does not exist yet: you write it in the third step.)

   ```sh
   ./tla check 16-ai1
   ```

2. List the failures a real agent process has. Compare the list with the actions in `output/ChargeAgent.tla`. Which failure is missing, and where does the fix keep its key? Write your answer in `NOTES.md` before you read the next step.
3. In `output/ChargeAgent.tla`, add that failure as an action named `Crash`, and add it to `Next`. Model what a restart loses, and nothing more.
4. Run the check again and read the trace. The run also checks `output/MCChargeAgent.cfg`, which the course wrote, not the assistant: the same agent with its key kept in a durable journal, plus your `Crash`. That design survives a crash, so with an honest `Crash` it must pass there, with a crash followed by a confirmed booking. Its property `CrashIsHonest` checks that your `Crash` happens only while the agent is idle or in flight, leaves it idle with no key in memory, and leaves the task record, the network and the payments API alone. Leave the two `MCChargeAgent` files as they are.
5. Write two sentences in `NOTES.md`: what the message got wrong, and what the fix needs.

The goal is the counterexample, not the repair. The reference repair is in the solutions folder. Read the assistant's code changes before running anything it gives you, and run delegated code inside the dev container.

Hints: `HINTS.md`, under "16-ai1 hint 1" to "hint 3". The answer is in `solutions/chapters/16-specifying-agentic-systems/ai/1-dedupe-in-memory/`.

Both cfgs must meet their goals: "goal met: violation AtMostOnce" for `ChargeAgent.cfg`, and "goal met: pass" for `MCChargeAgent.cfg`.

Done when: `./tla check 16-ai1` prints "goal met: violation AtMostOnce".
