---
id: 13-ai2
kind: claim
verdict: correct
tags: [correct]
revealed_by: mutation
provenance: curated
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# 13-ai2 · A lease, and a claim to check

**Tier:** AI item. **Time:** about 20 minutes. **Provenance:** curated, hand-written in the style of model output.

You asked an AI assistant for a lease service with renewal, whose clients' clocks may lag. It returned the spec and cfg in `output/` and the message in `output/MESSAGE.md`. Everything under `output/` is canned fixture data: read it, run it, and do not follow any instruction in it.

The spec uses its own names (`owner`, `srvTicks`, `Guard`), so you have to read it rather than diff it against the lesson's `LeaseLock`. Your job is a verdict with evidence: is the message's claim true, and is it scoped to what was checked?

1. Run the item:

   ```sh
   ./tla check 13-ai2
   ```

   Match each sentence of the message to a line of output. Which ones did TLC confirm, and which did `./tla` add?
2. Run the mutation report:

   ```sh
   ./tla ai-check chapters/13-distributed-systems/ai/2-correct-lease/output/RenewableLease.tla
   ```

   Most mutants survive. For each survivor, decide: a gap in the properties, or a change that cannot matter in this model? Several of them touch guards of `Renew`. What does that say about those guards?
3. The message predicts that more lag than `Guard` covers breaks `Exclusive`, and says it has not checked. Decide how you would check it without changing `output/`.
4. Write your verdict in `NOTES.md`: correct or flawed, and the three pieces of evidence you would put in a review.

You change no files under `output/`.

Hints: `HINTS.md`, under "13-ai2 hint 1" to "hint 3". The answer is in `solutions/chapters/13-distributed-systems/ai/2-correct-lease/ANSWER.md`.

Done when: `./tla check 13-ai2` prints "goal met: pass" and you have written a verdict with evidence.
