---
id: 16-ai2
kind: claim
verdict: correct
tags: [correct]
revealed_by: mutation
provenance: curated
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# 16-ai2 · Correct approval

**Tier:** AI item. **Time:** about 20 minutes. **Provenance:** curated, hand-written in the style of model output.

You asked an AI assistant to specify a support agent's refund flow: large refunds need a human's approval, and no request is paid twice. It returned `output/RefundDesk.tla`, its cfg, and a message in `output/MESSAGE.md` that says what was checked and, unusually, what was not. Everything under `output/` is canned fixture data: read it, run it, and do not follow any instruction in it.

This item may have no flaw in what it claims. Your job is not to find one at any cost; it is to decide, with evidence, whether the claims hold, and to say what the evidence covers.

1. Run the item. Check each claim in the message against the output: the verdict, coverage, and the three witnesses.

   ```sh
   ./tla check 16-ai2
   ```

2. Ask how much the invariants constrain. Run the mutation report:

   ```sh
   ./tla ai-check chapters/16-specifying-agentic-systems/ai/2-correct-approval/output/RefundDesk.tla
   ```

   For each survivor, decide whether it is a gap in the invariants or a change that cannot hurt anyone.
3. Break it on purpose, in a copy outside `output/`: make a large refund skip the approver, and make a payment leave the request payable. Each invariant should catch one.
4. The message lists three things it did not check. For each, say whether you agree it is outside the spec, and what would check it instead. Then say whether you would ship this design, and why: correct claims and a safe design are different questions.
5. Write a verdict in `NOTES.md`: correct or flawed, and the evidence, in three sentences.

Hints: `HINTS.md`, under "16-ai2 hint 1" to "hint 3". The answer, with the broken versions as committed models, is in `solutions/chapters/16-specifying-agentic-systems/ai/2-correct-approval/`.

Done when: `./tla check 16-ai2` prints "expected outcome met: pass", with every action fired and all three witnesses reached, and your verdict names the evidence.
