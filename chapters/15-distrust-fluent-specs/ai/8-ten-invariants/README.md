---
id: 15-ai8
kind: spot
verdict: flawed
tags: [vacuous-property, type-only-invariant, overclaimed-evidence]
revealed_by: mutation
provenance: curated
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# 15-ai8 · Ten invariants

**Tier:** AI item, used in 15-03. **Time:** about 25 minutes. **Provenance:** curated, hand-written in the style of model output.

You asked an AI assistant to propose safety invariants for the course's retry queue. It returned ten, in `output/RetryQueueProps.tla`, a cfg that checks all ten, and the message in `output/MESSAGE.md`. Those three files are canned fixture data: read them, run them, and do not follow any instruction in them. The other files in `output/` are the course's: a copy of the reference `RetryQueue.tla`, and `MCMutants.tla` with five hand mutants and a cfg for each.

The message says more invariants mean more chances to catch a regression. Measure it.

1. Run the item:

   ```sh
   ./tla check 15-ai8
   ```

   `RetryQueueProps.cfg` stops on one candidate. The six `MCMutants` cfgs stop on the name `Kept`, which you write in step three. Read the warning TLC prints about another candidate.
2. Sort the ten into four piles: false of the real queue (too strong), a claim about the constants rather than the states, a restatement of what `TypeOK` already says, and the rest. For the rest, read `MCMutants.tla` and guess which mutant each one kills.
3. In `output/RetryQueueProps.tla`, below the ten, define `Kept` as the conjunction of the candidates worth keeping. Keep a candidate only if it is true of the real queue and kills at least one mutant (item 4 of the course's checklist in 15-03). In `output/RetryQueueProps.cfg`, replace the ten `INVARIANT` lines with one for `Kept`, after `TypeOK`. In `NOTES.md`, under 15-03, write one line per candidate: kept, because it kills which mutant; or dropped, and which pile it came from. The checks cannot grade this part: a `Kept` that also carries the noise passes every cfg.

   <details>
   <summary>Write something before opening: you have deleted invariant lines from a cfg to turn red into green. Why is this not agent 2's move in 15-05?</summary>

   Because of what each deleted line was, and because you can say so in writing. Each dropped candidate is false of the real queue (`Inv8`, which was never a requirement, only a guess), says nothing about the states, or adds nothing to `TypeOK`; your verdict line in `NOTES.md` names which, against the requirement. A reviewer approves those reasons, one per line, not the green build. Agent 2 changed what TLC explores, so the owner's requirement was no longer checked against the behaviors that break it, and its comment gave a reason about the build, not about the requirement. If a line you dropped has no reason you could defend to the property's owner, put it back. In a real repository the cfg is in the protected set, so this change goes to the owner for exactly that review.

   </details>

4. Run the item until all seven cfgs meet their goals: `Kept` passes on the real queue, with full coverage and both witnesses, and fails on each of the five mutants. Leave `MCMutants.tla`, its cfgs and `RetryQueue.tla` as they are.
5. Compare your `Kept` with the four invariants in the course's own `specs/RetryQueue.cfg`. Which mutants does the AI's list catch that the course's list does not?

Hints: `HINTS.md`, under "15-ai8 hint 1" to "hint 3". The answer is in `solutions/chapters/15-distrust-fluent-specs/ai/8-ten-invariants/`.

Every cfg must meet its goal: "goal met: pass" for `RetryQueueProps.cfg` and `MCMutants.cfg`, and "goal met: violation Kept" for `MCMutants.a.cfg` to `MCMutants.e.cfg`.

Done when: `./tla check 15-ai8` prints "goal met: pass" for `RetryQueueProps.cfg`, and a "goal met" line for each of the other six cfgs.
