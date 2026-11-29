---
id: 12-03
title: Symmetry and its traps
minutes: 45
track: core
lab: none
recall: [12-02-a, 10-02-a, 09-02-a]
skills: [evidence, abstraction]
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->

## RECALL

One card from 12-02 on what a constraint and a view cost, one from chapter 10 on the definition of weak fairness, and one from chapter 09 on where a property must hold on a lasso. All three meet in the second half of this lesson, where a reduction that is perfectly sound for invariants quietly breaks a liveness check.

## COMMIT

`specs/TaskBoard.tla` is the team's board, chapter 12's copy: three workers, three tasks, each worker holding at most one task at a time. No action, constant or property names a particular worker. Checked with no reduction, `TaskBoard.cfg` finds no violation in {{fact 12-state-space-and-evidence/specs/TaskBoard distinct}} distinct states.

`specs/MCTaskBoard.cfg` checks the same model with `SYMMETRY WorkerSymmetry`, where `WorkerSymmetry == Permutations(Workers)`: any reordering of the three workers.

```commit
id: a
kind: number
prompt: How many distinct states will TLC report for MCTaskBoard.cfg, the same board with the workers treated as interchangeable?
answer: {{fact 12-state-space-and-evidence/specs/MCTaskBoard distinct}}
band: exact | Right. You counted boards up to the names of the workers: what matters is which tasks are in progress, not who holds them.
band: close | Within 10 %. Count the status combinations of the three tasks; once worker names stop mattering, each combination is one state.
band: low | Under by more than half. You probably divided by more than the reduction can give. States with no task in progress have no names to swap, so they shrink by nothing. | misc=symmetry-divides-exactly
band: high | More than double. A symmetry set can only merge states, never add them, so the count cannot grow. | misc=symmetry-changes-behavior
band: other | If you divided by the six orderings of three workers, you assumed every state has six versions. Only states with two or three tasks in progress do. | misc=symmetry-divides-exactly
```

`specs/Relay.tla` has two runners and a baton. The holder may finish the job; the other may grab the baton instead, and each runner is weakly fair. `Relay.cfg` checks `EventuallyFinished` and reports the endless relay as a lasso. `MCRelay.cfg` runs the same check with `SYMMETRY RunnerSymmetry`. The runners really are interchangeable.

```commit
id: b
kind: choice
prompt: Relay.cfg reports EventuallyFinished violated by an endless relay of two weakly fair runners. MCRelay.cfg runs the same check with a symmetry set over the runners. What does ./tla report for MCRelay.cfg?
choice: x | The same violation: the runners are interchangeable, so the reduction is sound. | misc=symmetry-always-sound
choice: y | No violation, with a warning from TLC. | correct
choice: z | A deadlock: once the two unfinished states are one state, a grab leads nowhere new. | misc=symmetry-changes-behavior
feedback: x | The reduction is sound for invariants, where a state's verdict is all that matters. A liveness property depends on paths, and a symmetry set keeps states, not paths.
feedback: z | A grab that leads back into the same orbit is still a step. A symmetry set merges states; it never removes a step, so it cannot make a state deadlocked. What it can change is which loops exist.
```

## LAB

```sh
./tla check chapters/12-state-space-and-evidence/specs/MCTaskBoard.cfg
./tla check chapters/12-state-space-and-evidence/specs/Relay.cfg
./tla check chapters/12-state-space-and-evidence/specs/MCRelay.cfg
```

:::expected 12-state-space-and-evidence/specs/MCTaskBoard

:::expected 12-state-space-and-evidence/specs/MCRelay

:::reveal a
TLC reports {{fact 12-state-space-and-evidence/specs/MCTaskBoard distinct}} distinct states, down from {{fact 12-state-space-and-evidence/specs/TaskBoard distinct}}. With a fourth worker the payoff grows: {{fact 12-state-space-and-evidence/specs/TaskBoard.w4 distinct}} distinct states without symmetry, {{fact 12-state-space-and-evidence/specs/MCTaskBoard.w4 distinct}} with it.
:::

:::reveal b
No violation, after TLC's warning that declaring symmetry during liveness checking is dangerous. Without symmetry, `Relay.cfg` finds a lasso of {{fact 12-state-space-and-evidence/specs/Relay trace_states}} states: the baton passes back and forth for ever. With symmetry, the same behavior is gone from what TLC searched.
:::

## REASON

If you divided by six, you had the right picture of what symmetry does and the wrong picture of how much. Let us count.

A board state says, for each task, whether it is to do, in progress or done, and who holds each task in progress. Without symmetry, TLC counts every assignment of holders. Pick the tasks in progress, then hand them to distinct workers.

<!-- lint-allow: number reason=derivation from Workers and Tasks of size three, checked against the facts in the reveal above -->
With k tasks in progress there are 3-choose-k ways to pick them, 2 to the power 3 − k ways to set the others to "to do" or "done", and 3 × 2 × … (k factors) ways to give them owners. For k = 0, 1, 2, 3 that is 8, 36, 36 and 6: total 86. With symmetry, the owners' names stop mattering. Since each worker holds at most one task and there are as many workers as tasks, every choice of statuses is one state: 3 × 3 × 3 = 27. Of those 27 orbits, only 7 have six members: the ones with two or three tasks in progress. A board with nothing in progress has no names to swap at all.

:::math src=chapters/12-state-space-and-evidence/specs/MCTaskBoard.tla
A permutation of the workers is a symmetry of the spec when it maps every initial state to an initial state, every step allowed by `Next` to an allowed step, and leaves every checked property's value unchanged. Then each state's orbit, the set of states you get by permuting it, is all good or all bad, and TLC needs to explore one state per orbit.
:::

That definition is also the warning label. `SYMMETRY` is a claim you make about the spec. TLC does not check it; it believes you, and explores one state per orbit.

`specs/TaskBoardRoles.tla` adds roles: the task `Release` must never be held by a junior, and `Juniors = {w3}`. The copy has a bug: `Claim` forgets the rule. `TaskBoardRoles.cfg` finds it in a trace of {{fact 12-state-space-and-evidence/specs/TaskBoardRoles trace_states}} states. A teammate copies `Permutations(Workers)` from `MCTaskBoard` into `MCTaskBoardRoles`.

:::lying
`MCTaskBoardRoles.cfg` reports no violation in {{fact 12-state-space-and-evidence/specs/MCTaskBoardRoles distinct}} distinct states, every action fires, and the witness is reached. The bug is one step from the start. Predict why TLC missed it before you open the fold.
:::

:::fold Write something before opening: why did TLC miss a bug one step from the start?
You told it that swapping `w3` with `w1` changes nothing. So "the junior holds Release" and "a senior holds Release" are one orbit, and TLC keeps and checks whichever of them it meets first; the pass tells you it met a senior's claim first. Go back to the order of 12-01's loop: TLC checks the invariants only in a state whose fingerprint is new. With a symmetry set, the fingerprint belongs to the whole orbit, so when the junior's claim arrives, its fingerprint is already known and TLC drops it without checking anything. The symmetry broke the definition above: `ReleaseBySenior` names `Juniors`, so swapping a junior with a senior changes its value. Permuting only the seniors, `Permutations(Workers \ Juniors)`, is sound here, and the bug comes back.
:::

:::fold Write something before opening: you are handed a spec and a `SYMMETRY` line. Where do you look to decide whether the line is sound?
Everywhere a single element of the set can be named. In the cfg: a constant assigned one particular model value, or a subset such as `Juniors = {w3}`. In the spec: an action whose guard or effect treats one element differently, an ordering between elements, an initial state that is not the same for all of them. In the properties and witnesses: any that mention one element by name. If every mention is "for all workers" or "some worker", each permutation maps the spec to itself. One named element is enough to break that, and TLC will not tell you.
:::

The second trap is subtler, because it catches a symmetry that is perfectly sound for invariants.

:::tlc src=chapters/12-state-space-and-evidence/specs/MCRelay.cfg
With a `SYMMETRY` set, TLC warns: "Declaring symmetry during liveness checking is dangerous. It might cause TLC to miss violations of the stated liveness properties. Please check liveness without symmetry defined." A liveness check searches for a loop of states. A symmetry reduction keeps one state per orbit, and the loops of the reduced graph need not correspond to loops of the real one, so a real violation can vanish.
:::

Here is how it vanished in `Relay`. Without symmetry, the lasso is: one runner holds the baton, the other grabs it, the first grabs it back, for ever. Each runner takes a step again and again, so weak fairness is satisfied, and the job is never done.

:::fold Write something before opening: with symmetry, the two unfinished states are one state. Draw the reduced graph. Which loop is left, and is it fair?
Call the kept state A: runner A holds the baton. From A, the only relay step is the other runner grabbing it, and that leads to a state in A's orbit, so to A again. The reduced loop is "the other runner grabs, for ever". Runner A could finish in every state of that loop and never moves, so weak fairness on runner A rules the loop out. No fair loop avoids finishing, and TLC reports no violation. The real loop needed both runners to take turns, and the reduced graph has no path that does.
:::

So the rule from 12-01 earns its keep: symmetry in the safety cfg, never in the liveness cfg. By the course's convention, a cfg with both `SYMMETRY` and `PROPERTY` carries a `\* @lint-allow: symmetry-liveness reason=…` header line that says why. Nothing enforces that convention yet, so check your liveness cfgs yourself. `MCRelay.cfg` carries the line because it is wrong on purpose.

Symmetry is a one-line change that makes a check faster, which makes it an easy suggestion for anyone, assistant or teammate, to make. This chapter's AI item is exactly that.

:::did-not-show
The symmetric board run checked one representative per orbit, which is complete only because no constant, action or property tells workers apart. Roles, priorities or a named worker break that. No symmetric run here says anything about liveness. The counts hold for three tasks and three or four workers, and for nothing larger.
:::

## IN YOUR EDITOR

Check this lesson's exercises with:

```sh
./tla check 12-03
```

For each symmetry set you write, say in a comment why every constant, action and property treats the permuted elements alike.

## PRACTICE

**Warm-up.** The board with roles. Write a symmetry set that keeps the known bug visible, on two teams with different juniors.

**Core.** A failover spec's liveness cfg was copied from its safety cfg, `SYMMETRY` line and all. Decide whether the line belongs, write the client's requirement, and read the lasso.

:::exercises

## EXPLAIN IT

Open `NOTES.md` and answer the three prompts under 12-03, about the Core exercise.

```text
What I built, and why it is correct:
Which assumption, if false, breaks it:
What TLC did not check here:
```

Compare your answers with "12-03 check your explanation" in `HINTS.md`.

## CARDS

```card
id: 12-03-a
q: When is a symmetry set over a set of model values sound for invariants?
a: When permuting those values maps initial states to initial states, allowed steps to allowed steps, and leaves every checked property unchanged. A constant or property that singles one value out breaks it.
```

```card
id: 12-03-b
q: Why may a symmetry set that is sound for invariants make TLC miss a liveness violation?
a: TLC searches the reduced graph, one state per orbit. A real loop that moves between states of one orbit can become a different loop, or none, in the reduced graph, so a fair loop that violates the property can disappear. TLC warns about it.
```
