---
id: 12-04
title: Simulation and honest claims
minutes: 44
track: core
lab: none
recall: [12-03-a, 03-05-a, 11-01-b]
skills: [evidence]
milestone: 6
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->

## RECALL

One card from 12-03 on when a symmetry set is sound, one from 03-05 on what a pass with only `TypeOK` lets you say, and one from 11-01 on what a model leaves out. Today's question is the chapter's hook: TLC checked three participants, and your cluster has five. What do you know?

## COMMIT

`specs/RecantingCommit.tla` is `TwoPhaseCommit` with one change: a participant may give up after it has voted yes. Its yes vote is already on the network, so the coordinator can still commit. Breadth-first search with three participants finds the bug in a trace of {{fact 12-state-space-and-evidence/specs/RecantingCommit trace_states}} states.

With ten participants, breadth-first search would have to store every reachable state, and 12-02 showed how fast that count grows. `RecantingCommit.sim.cfg` uses **simulation** instead: TLC builds random behaviors, as many and as long as the cfg's `@simulate: depth=40 num=1000` line says, from a fixed seed, and checks the invariants along each one.

```commit
id: a
kind: choice
prompt: What does ./tla report for the simulation run with ten participants?
choice: x | The violation: more participants give the bug more ways to happen. | misc=simulation-is-exhaustive
choice: y | No violation. | correct
choice: z | It does not finish: ten participants make the state space huge, for simulation as for breadth-first search. | misc=simulation-stores-states
feedback: x | More participants give the bug more ways to happen and make each one much rarer. The bug needs every participant to vote yes before anything else ends the transaction, and a random walk rarely collects ten votes first.
feedback: z | Simulation stores no set of seen states and never tries to finish the model, so its size barely matters: it stops after the behaviors the cfg asks for. That is its strength, and the reason it can be silent about almost everything.
```

```commit
id: b
kind: choice
prompt: TLC found no violation of Consistent in TwoPhaseCommit with three participants. Your cluster runs five. Which sentence can you sign?
choice: x | Consistent holds for our cluster: TLC searched every reachable state, and none of them broke it. | misc=tlc-proved-it
choice: y | TLC found no violation of Consistent in the model with three participants and a lossless network; five were not checked. | correct
choice: z | Consistent holds for any number of participants: by the small-scope hypothesis, three participants are enough. | misc=small-scope-is-proof
choice: w | TLC found no violation of Consistent with three participants and a lossless network, and by symmetry among the participants that carries over to five. | misc=symmetry-scales-model
feedback: x | That is a claim about a system TLC never saw. TLC searched one finite model. The sentence you can sign names the model.
feedback: z | The small-scope hypothesis is an observation that many bugs show up in small models. It is a reason to start small, not a proof that small is enough.
feedback: w | Symmetry merges states inside one model, where the participants are interchangeable. It says nothing about a model with more of them: five participants have combinations that three cannot have.
```

## LAB

```sh
./tla check chapters/12-state-space-and-evidence/specs/RecantingCommit.cfg
./tla check chapters/12-state-space-and-evidence/specs/RecantingCommit.sim.cfg
```

:::expected 12-state-space-and-evidence/specs/RecantingCommit

:::expected 12-state-space-and-evidence/specs/RecantingCommit.sim

:::reveal a
No violation, after {{fact 12-state-space-and-evidence/specs/RecantingCommit.sim generated}} generated states. How much of the model those states covered is the question of the next box.
:::

:::reveal b
Only the second sentence describes what TLC did. The first claims a result for a system nobody checked, the third turns a rule of thumb into a proof, and the fourth stretches a reduction inside one model into a claim about another.
:::

## REASON

If you expected the bug, you treated the simulation run like a bigger version of breadth-first search. It is a different instrument, and the difference is the whole lesson.

Breadth-first search remembers. Its fingerprint set means it never explores a state twice, and when the queue is empty it has seen every reachable state. That is why its silence means something: "no reachable state of this model breaks the invariant."

Simulation forgets. It picks an initial state, then a random successor, then a random successor of that, until it reaches the depth limit, and then starts again. It keeps no set of seen states, so a model with billions of states costs it no more memory than one with ten. Each behavior is genuine, and any violation it reports is real. Its silence means only "none of the behaviors I happened to pick broke the invariant."

:::tlc src=chapters/12-state-space-and-evidence/specs/RecantingCommit.sim.cfg
With `-simulate`, TLC generates random behaviors instead of searching breadth-first. `-depth` caps the length of each behavior and `-seed` fixes the random choices, so a run with one worker, on the same jar, repeats its verdict and its trace. The generated count of a run that stops at a violation may not repeat, so the course quotes none. The course's engine always passes a fixed seed. Without one, two runs of the same cfg explore different behaviors.
:::

:::lying
"Simulation found no violation" after generating {{fact 12-state-space-and-evidence/specs/RecantingCommit.sim generated}} states. That sounds like a thorough search of a big model. Predict, before you open the fold, how much of the model it saw.
:::

:::fold Write something before opening: what do those generated states count, and how much of the model did they cover?
They count one state for every step of every random behavior, repeats included: `num=1000` behaviors of `depth=40` steps each, plus the initial state. A behavior that ends the transaction early, because a participant gives up before voting or the coordinator times out, spends the rest of its length stuttering in a finished state. The coverage gap is the honest number. `Commit` never fired: not one behavior took a `Commit` step, so none even reached the part of the model where the bug lives. Simulation has no way to tell you what fraction of the reachable states it saw.
:::

Why is the bug so rare at random? To meet it, every participant must vote yes before any participant gives up without voting, and the coordinator must not abort until all ten votes are in. A voter may give up at any time after its vote; that is the step that makes the bug. If every possible move were equally likely, more than half of the moves at the start would rule the bug out: any participant may give up before voting, and the coordinator may abort. Each vote shrinks that share, but all ten votes have to win against it, and the `num=1000` tries of the `@simulate` line are not many. Breadth-first search does not need luck: with three participants it tries every order, and the shortest path to the bug is only {{fact 12-state-space-and-evidence/specs/RecantingCommit trace_steps}} steps long.

That is the **small-scope hypothesis**, named by Daniel Jackson in his work on Alloy: many bugs show up in small instances of a system, because a bug is a bad combination of a few events, and small models already contain many combinations. It is a hypothesis supported by experience, not a theorem. It tells you where to look first. It does not tell you that you are done.

:::fold Write something before opening: name a kind of bug that no model with three participants can contain.
Anything that needs four participants. Two that give up while two others vote. Four that each hold a different piece of state at once. A rule written as a fraction of the participants, which can round differently at four. Keep the list in mind for the Core exercise.
:::

So, the hook. TLC checked three participants and the cluster has five. You know exactly what the claim says: every reachable state of that model, under those constants, with that network, satisfied `Consistent`. You have a good reason to expect the bug, if there is one, to be small. You do not know that five participants are safe. To learn more you can check four and five if the growth curve from 12-02 allows it; simulate larger models, knowing what simulation's silence is worth; or prove the invariant for every size, which is 12-05 and 12-06.

Whichever you choose, write the claim so that a sceptical teammate can check it. It names the property, the model and its constants, every reduction (constraint, view, symmetry), the fairness for a liveness result, the witnesses reached, and what was not checked. It is long. That is the point.

:::did-not-show
The breadth-first run covered every reachable state of one model with three participants. The simulation run covered the `num=1000` random behaviors of its `@simulate` line, in the model where `Participants` has ten members, from one seed, and nothing else; another seed may find the bug. Neither run says anything about message loss, crashes or a real network, which the spec abstracts away.
:::

## IN YOUR EDITOR

Check this lesson's exercises with:

```sh
./tla check 12-04
```

## PRACTICE

**Warm-up.** The simulation run cannot find the recanting bug with ten participants. Choose a model in which random behaviors meet it, keeping the same number of behaviors and the same depth.

**Core.** A leader election passes with the staging cluster's three nodes. Production will not run three. Find the cluster size that breaks it, and write the claim the staging check really supported.

:::exercises

## EXPLAIN IT

Open `NOTES.md` and answer the three prompts under 12-04, about the Core exercise.

```text
What I built, and why it is correct:
Which assumption, if false, breaks it:
What TLC did not check here:
```

Compare your answers with "12-04 check your explanation" in `HINTS.md`.

## YOUR SYSTEM

Milestone 6: your bounds, and the small-scope claim you are making.

Work in `my-system/`, in your private repository. Strip identifiers from anything you share, and do not paste proprietary designs, customer data or credentials into a third-party AI tool without your organisation's approval.

1. For every constant in your cfgs, write next to it the value you use, the value production uses, and why the smaller value still contains the combinations you care about. If you cannot say why, that constant is a candidate for a second, larger model.
2. Run your largest model and write down the distinct count. Then run one size up and predict the count first. Decide from the curve which sizes you can afford to check exhaustively.
3. If you rely on a simulation run anywhere, add `@simulate` with a fixed depth and count, and read its coverage line.
4. Write your claim sentence in `my-system/DECISIONS.md` in the form this lesson used: property, model and constants, reductions, fairness, witnesses, and what was not checked.

Tick milestone 6 in `my-system/MILESTONES.md` when the claim names every bound.

## CARDS

```card
id: 12-04-a
q: Simulation reports no violation after many thousands of states. What does that tell you?
a: That none of the random behaviors it picked broke the invariant. It keeps no record of what it has seen, so it cannot say what fraction of the model it covered; read its coverage line.
```

```card
id: 12-04-b
q: What does the small-scope hypothesis claim, and what does it not?
a: That many bugs show up in small instances, so small models are the right place to start. It is an empirical observation, not a proof: a bug that needs four of something cannot appear in a model with three.
```
