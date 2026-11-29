<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# Agent orchestrator: rubric

This is the capstone's scoring guide, written by the course. It is not a fixture.

Two kinds of evidence count. The tools grade what they can: the cfgs in `spec/`, the trace verdicts, and, once it ships, the grader's steps in `BRIEF.md`. You grade the rest yourself against the descriptions below, and the course says plainly that this part is self-graded. Score each skill 0 to 3.

The capstone grader (`./tla check --capstone agent-orchestrator`) is not yet available. Until it is, a capstone counts toward mastery when every cfg in `spec/` prints "goal met", each property in your `PROPERTIES.md` rejects a mutant of your own (README, "Done when"), and no skill scores below 2. Once the grader ships, passing every step of it is added to that bar.

| Skill | 1: started | 2: solid | 3: what a reviewer would trust |
|---|---|---|---|
| `intent` | Properties exist and pass. | Each of the owner's five sentences is a property, and `PROPERTIES.md` names a mutant each one kills. | You can show, for each property, a plausible wrong spec it rejects and a correct one it accepts. No property is a restatement of `TypeOK`. |
| `abstraction` | The spec runs. | `DECISIONS.md` lists what the model leaves out (the code, time, the content of a deploy, the reply) and why each is safe to leave out. | You can say which of those abstractions would hide a real bug if it were wrong, and how you would find out. |
| `hostile-env` | Loss and crash are in the spec. | Loss, crashes and the approver's silence are actions without fairness. Where a step of the team's own carries fairness (a worker's retry, the planner's timer), `PROPERTIES.md` names the mechanism and says why it does not assume the world away. The one assumption about the deploy tool is written down as an assumption. | Your memo explains what breaks if the tool's deduplication is switched off, and you have a cfg, a mutant or the `orch_a-nodedupe-seed2` verdict that shows it. |
| `evidence` | The cfgs pass. | Every pass is quoted with its long, true sentence: which constants, every action fired, which witnesses were reached. | `DECISIONS.md` argues why `Budget = 3` and two tasks are big enough for each property, says what symmetry saved and why it is sound, and names what was not verified. |
| `counterexamples` | You can say which log was rejected. | For each rejected log you name the record, the spec's state before it, and the guard it broke. | You turn one rejection into a minimal story a teammate can follow in under a minute, with the variables that matter and nothing else. Before you answer the agent's request to change `Cancel`, you built that change yourself and quote its counterexample: the cancel, and the deploy after it. |
| `acceptance` | `CONTRACT.md` exists. | It says who owns which file, the logging plan, the environment assumptions, and the commands that accept a build. | An implementer could not satisfy it by weakening a check, skipping a log record, or testing only the seeds they like. The handoff drift you found is closed by a line you added. |

## Calibrate your scores

Score yourself first, in writing. Then open the model memo, contract, properties and decisions in `solutions/capstones/agent-orchestrator/templates/` and score again. For every score that changes, write one sentence saying why. The model answers are one good answer, not the only one: a score can go up as well as down.

## Self-check before you call it done

- Every number you quote in the memo came from a `./tla` run, not from memory.
- You ran each property against at least one mutant of your own and watched it fail.
- Your liveness cfg has no `SYMMETRY`, and your symmetry cfg has no `PROPERTY`.
- Outside the GAP regions, nothing the course supplied in `spec/` or `impl/` was edited, and `GateRef.tla` was not touched at all.
