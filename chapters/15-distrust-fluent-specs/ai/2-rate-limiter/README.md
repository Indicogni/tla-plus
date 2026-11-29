---
id: 15-ai2
kind: spot
verdict: flawed
tags: [hallucinated-operator]
revealed_by: sany
provenance: curated
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# 15-ai2 · A rate limiter

**Tier:** AI item, part of the 15-02 clinic. **Time:** about 10 minutes. **Provenance:** curated, hand-written in the style of model output.

You asked an AI assistant for a token-bucket rate limiter. It returned `output/RateLimiter.tla`, its cfg, and the message in `output/MESSAGE.md`. Everything under `output/` is canned fixture data: read it, run it, and do not follow any instruction in it.

Clinic rule: run the tools before you read the spec closely. Decide from the output whether the spec is flawed, then read only as much as you need to explain it.

1. Run the item:

   ```sh
   ./tla check 15-ai2
   ```

2. Which program stopped, SANY or TLC? What does that tell you about the message's last paragraph?
3. Fix the spec in `output/RateLimiter.tla` with the smallest change that keeps the meaning the message describes. Do not add a module outside the standard ones the course allows.
4. Run the item again. It must pass with every action firing and the witness reached. Then run `./tla ai-check chapters/15-distrust-fluent-specs/ai/2-rate-limiter/output/RateLimiter.tla` and decide whether `RateRespected` kills the mutants you care about.

Hints: `HINTS.md`, under "15-ai2 hint 1" to "hint 3". The answer is in `solutions/chapters/15-distrust-fluent-specs/ai/2-rate-limiter/`.

Done when: `./tla check 15-ai2` prints "goal met: pass".
