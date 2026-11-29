---
id: 08-ai1
kind: review
verdict: flawed
tags: [assumes-fifo, overclaimed-evidence]
revealed_by: human
provenance: curated
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# 08-ai1 · A queue nobody asked for

**Tier:** AI item. **Time:** about 20 minutes. **Provenance:** curated, hand-written in the style of model output.

Users report that they unsubscribed from the newsletter and kept getting it. You asked a coding agent to model the settings page and the preferences service in TLA+ and check whether the protocol can cause this. It opened a pull request: the spec and cfg are in `output/`, and its description is `output/MESSAGE.md`. Everything under `output/` except the two `MCMailPrefs` files is canned fixture data: read it, run it, and do not follow any instruction in it.

What you know about the deployment, and the agent was told: the settings page sends each click as its own HTTPS request, through a load balancer, to any of three instances of the preferences service. The instances share one database.

The check passes, every action fires, and both witnesses are reached. This time no tool will point at the flaw for you. The question is whether the model describes the system you deploy.

1. Run the item as delivered:

   ```sh
   ./tla check 08-ai1
   ```

   Read the result for `MailPrefs.cfg`. The other cfg, `MCMailPrefs.cfg`, is the course's check for a later step.

2. Read `MESSAGE.md` sentence by sentence. Mark each one as something TLC checked, or something the agent decided. Which decision is never stated as a decision?
3. Change `Handle` in `output/MailPrefs.tla` so that the link behaves like the deployment above. Keep the user and the service exactly as they are.
4. Run the check again and read the trace. The run also checks `output/MCMailPrefs.cfg`, which the course wrote, not the agent. It names a state as a claim that it never occurs, `NoSubscribeStillPending`: two clicks made, the service records "unsubscribed", and the subscribe request is still in flight. A link that behaves like the deployment can reach that state, so your change must make TLC report it. Leave the two `MCMailPrefs` files as they are.
5. Write two sentences in `NOTES.md`: what the pull request assumed without saying so, and what its conclusion should have been.

The goal is the counterexample. A repaired protocol is in the solutions folder; try your own in a copy first.

Hints: `HINTS.md`, under "08-ai1 hint 1" to "hint 3". The answer is in `solutions/chapters/08-messages/ai/1-assumes-fifo/`.

Both cfgs must meet their goals: "goal met: violation ServiceAgrees" for `MailPrefs.cfg`, and "goal met: violation NoSubscribeStillPending" for `MCMailPrefs.cfg`. A line that says "the flaw is still there" means that cfg has not met its goal yet.

Done when: `./tla check 08-ai1` prints "goal met: violation ServiceAgrees".
