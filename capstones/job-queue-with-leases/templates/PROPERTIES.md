<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# Properties of the job queue

Fill this file in place. One row per property: the owner's sentence, your formula, and the mutant that kills it. A property earns its row only when you have watched it fail, on a hand-made mutant of your own spec, on a cfg without fairness, or on a mapping that should not hold. "It passes" is not evidence that it says anything.

To make a mutant, copy `spec/` to a scratch folder, make one realistic change to `JobQueue.tla`, and run `./tla check` on the copied cfg. Describe the change in the voice of the teammate who would have made it.

## Safety

| Owner's sentence (from `BRIEF.md`) | Formula, or the conjunct of `Safety` | Mutant that kills it | What TLC printed |
|---|---|---|---|
| A job is marked done only if a handler run for it actually finished. | | | |
| Every finished run traces back to a delivery. | | | |
| No job is handed out more than `MaxReceives` times. | | | |
| Nothing goes to the dead-letter queue until it has used every delivery it was allowed. | | | |
| Only an ack that carries the job's latest receipt can mark it done: what a single state can show of it (the fifth clause of `Safety`). | | | |

## The step property

| Owner's sentence | `AckRule` | Mutant that kills it | A history it catches that the fifth `Safety` clause misses |
|---|---|---|---|
| Only an ack that carries the job's latest receipt can mark it done. An ack with an old receipt changes nothing in the queue. | | | |

## Liveness

| Owner's sentence | Formula | The fairness it needs | The cfg or mutant that shows it failing without that fairness |
|---|---|---|---|
| No job waits forever. | | | |

## Refinement

| What `GateRef` promises | Your mapping for it | A wrong mapping you tried, and what TLC printed |
|---|---|---|
| `outcome` | | |
| `runs` | | |

## What no property here says

Name at least two things the owner might assume these properties promise and they do not. (Start with: how many times a handler runs for a job that ends up done.)
