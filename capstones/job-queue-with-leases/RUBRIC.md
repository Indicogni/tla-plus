<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# Rubric: a job queue with leases

This is task text, not a fixture. The grader checks the spec, the properties and the refinement, and the calibration cfgs check the TraceSpec. It cannot read prose, so the write-up is marked here, by you, against the course's six durable skills. Be the sceptical teammate your memo is addressed to.

Score each row 0, 1 or 2. A 2 needs every point in its column. Mastery item 3 needs a capstone whose grader checks pass and whose `DECISIONS.md` names every abstraction and bound. That is `./tla check --capstone job-queue-with-leases` saying "capstone passed" ("Grade the spec" in `README.md`), which `./tla progress` records; the scores below are for you, not for a certificate.

| Skill | 0 | 1 | 2 |
|---|---|---|---|
| **Stating intent as properties** (`intent`) | `Safety` restates the actions, or a requirement has no formula | Every owner requirement has a formula in `PROPERTIES.md` | Every formula is independent of how the actions are written, every one has a mutant that kills it, and you can say which requirement each hand mutant breaks |
| **Choosing the abstraction** (`abstraction`) | `DECISIONS.md` adds nothing to the four abstractions the template lists | `DECISIONS.md` names at least one abstraction your spec makes beyond the template's four, with a bug it could hide | Each abstraction says what behavior it removes and why no requirement depends on it; the refinement mapping onto `GateRef` is explained in a sentence a teammate would accept |
| **Modelling a hostile environment** (`hostile-env`) | A fault action is written so that it never fires | The guard of each fault action (`Crash`, `LateAck`, `LateNack`, `Expire`) is justified from `BRIEF.md`: who may take it, and when | Each fairness conjunct names the real mechanism behind it (timer, handler timeout, polling), and nothing fair is assumed about crashes or failures |
| **Knowing what a piece of evidence covers** (`evidence`) | "TLC says it works" | Constants, bounds and symmetry are stated next to each pass | The memo uses [the evidence table](../../chapters/12-state-space-and-evidence/lessons/06-choosing-your-evidence.md): what BFS covered in this model, what trace validation covered for these seeds, and what neither covered, in one honest paragraph |
| **Reading counterexamples** (`counterexamples`) | The wrong implementation is named without a reason | The first rejected record is named | The rejected record is tied to one line of Python and to the property or guard it breaks, and the explanation holds for every shortest replay, not only the one printed |
| **Writing acceptance criteria an implementer cannot game** (`acceptance`) | `CONTRACT.md` has no acceptance section | Acceptance lists the checks and the logs | Acceptance says who owns which file, forbids changes to checks in an implementation's pull request, says that an accepted log covers only its run, and closes the gap the agent's code slipped through |

## Questions to ask yourself before you score

- Could a spec that never marks anything done pass your `Safety`? Which witness rules that out?
- Your `Liveness` holds under your fairness. Which conjunct, removed, breaks it, and what does the counterexample look like?
- An implementation's log was accepted. What would have to be true of the runs you did not see for the implementation to be right?
- The agent's message reports a validation. Did you run it yourself before you believed it?
- The message also suggests a change to `Holds`. You tried it: what did seed 26 do, what did the calibration cfgs do, and what does that say about the message's explanation?
- Name one at-least-once handoff in your own system (`my-system/`): a message queue's consumers, a scheduled job guarded by a lock, a webhook retried by its sender. Which of the owner's six requirements would you write first for it, and which witness would show that the property is not vacuous?
