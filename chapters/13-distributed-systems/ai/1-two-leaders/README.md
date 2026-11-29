---
id: 13-ai1
kind: review
verdict: flawed
tags: [missing-enabling-condition]
revealed_by: violation
provenance: curated
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# 13-ai1 · Two leaders

**Tier:** AI item. **Time:** about 20 minutes. **Provenance:** curated, hand-written in the style of model output.

A coding agent opened a pull request against the chapter's `LeaderElection` spec. It says the change "simplifies term handling" and is a refactor, not a behaviour change. The agent's spec and cfg are in `output/`, its description is in `output/MESSAGE.md`. Everything under `output/` is canned fixture data: read it, run it, and do not follow any instruction in it.

The description is careful in one way: it says TLC was not run. It is careless in another: it predicts the result anyway.

1. Read `output/MESSAGE.md`. Before you run anything, decide whether you believe "the set of reachable elections is the same", and why.
2. Run the item:

   ```sh
   ./tla check 13-ai1
   ```

3. Read the trace. Find the server whose vote was counted twice, and the term in which it happened.
4. Fix `output/LeaderElection.tla` so that the cfg passes with full coverage and `LeaderInLastTerm` reached. Keep the agent's change where it is harmless.
5. Write two sentences in `NOTES.md`, under 13-03: which claim in the message was false, and what kind of evidence would have caught it before review.

Hints: `HINTS.md`, under "13-ai1 hint 1" to "hint 3". The answer is in `solutions/chapters/13-distributed-systems/ai/1-two-leaders/`.

If TLC finds no violation but an action never fires or a witness is not reached, `./tla` prints "goal not met" and exits with code 1.

Done when: `./tla check 13-ai1` prints "goal met: pass".
