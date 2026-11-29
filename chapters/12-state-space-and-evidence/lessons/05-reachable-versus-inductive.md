---
id: 12-05
title: Reachable versus inductive
minutes: 45
track: core
lab: none
recall: [12-04-b, 09-01-a, 03-05-a]
skills: [evidence, intent]
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->

## RECALL

One card from 12-04 on the small-scope hypothesis, one from chapter 09 on what makes a property a safety property, and one from 03-05 on what a passing `TypeOK` lets you say. This lesson is the first step from "no violation in this model" towards "no violation in any model".

## COMMIT

`specs/PetersonInductive.tla` is Peterson's mutual exclusion for two processes, written with a program counter: raise your flag, yield the turn, wait until the other is not interested or the turn comes back, enter. `PetersonInductive.cfg` checks `MutualExclusion` from `Init` and finds no violation in {{fact 12-state-space-and-evidence/specs/PetersonInductive distinct}} distinct states.

`specs/MCPetersonInductive.tla` defines `WeakInit == TypeOK /\ MutualExclusion`: every state with the right types in which the two processes are not both critical, whether or not Peterson ever reaches it. `MCPetersonInductive.weak.cfg` uses `WeakInit` as the initial states, lets TLC take steps, and checks `MutualExclusion` again.

```commit
id: a
kind: choice
prompt: What does ./tla report for MCPetersonInductive.weak.cfg?
choice: x | No violation: MutualExclusion holds in every reachable state, so no step can break it. | misc=invariant-is-inductive
choice: y | A violation after one step. | correct
choice: z | A violation, but only after several steps, from a state Peterson reaches. | misc=cti-is-reachable
feedback: x | It holds in every state Peterson reaches. WeakInit also contains states Peterson never reaches, and nothing promised that a step from one of those keeps the invariant.
feedback: z | From the states Peterson reaches, no number of steps breaks MutualExclusion: PetersonInductive.cfg checked all of them. The violation starts in one of WeakInit's extra states, which Peterson never reaches, and it takes a single step. INIT may be any state predicate TLC can enumerate; TLC neither knows nor cares which of those states the real system reaches.
```

`Inv` adds two facts to `MutualExclusion`: a flag is up exactly when its process has left "idle" (`FlagsHonest`), and if one process is critical while the other waits, the turn belongs to the critical one (`TurnDecides`). `MCPetersonInductive.strong.cfg` starts from `StrongInit == TypeOK /\ Inv` and checks `Inv`. It passes.

```commit
id: b
kind: number
prompt: MCPetersonInductive.strong.cfg starts from every typed state in which Inv holds and checks Inv. How many distinct states will it report?
answer: {{fact 12-state-space-and-evidence/specs/MCPetersonInductive.strong distinct}}
band: exact | Right. You counted the typed states in which Inv holds, and saw that no step leads out of that set.
band: close | Within 10 %. Recount: once the flags follow the program counters, each pair of program counters gives two states, one per value of turn, minus the few that MutualExclusion and TurnDecides forbid.
band: low | Under by more than half. You probably counted only the states where some process is critical or waiting. Inv allows idle and flagged processes too, with either value of turn. | misc=counts-final-states-only
band: high | More than double. You probably counted every typed state. Inv rules out most of them, and the check starts only from the ones it allows. | misc=typeok-is-reachable-set
band: other | If you said the reachable count, you assumed an inductive invariant describes exactly the reachable states. It may also allow unreachable states, as long as no step leads from them to a state it forbids. | misc=inductive-is-reachable
```

## LAB

```sh
./tla check chapters/12-state-space-and-evidence/specs/MCPetersonInductive.weak.cfg
./tla check chapters/12-state-space-and-evidence/specs/MCPetersonInductive.strong.cfg
./tla check chapters/12-state-space-and-evidence/specs/MCPetersonInductive.sim.cfg
```

:::expected 12-state-space-and-evidence/specs/MCPetersonInductive.weak

:::expected 12-state-space-and-evidence/specs/MCPetersonInductive.strong

:::reveal a
A violation of `MutualExclusion` in a trace of {{fact 12-state-space-and-evidence/specs/MCPetersonInductive.weak trace_states}} states: one starting state, one step. The starting state is in `WeakInit`, so it has the right types and only one process critical. Peterson never reaches it.
:::

:::reveal b
The strong check reports {{fact 12-state-space-and-evidence/specs/MCPetersonInductive.strong distinct}} distinct states at depth {{fact 12-state-space-and-evidence/specs/MCPetersonInductive.strong depth}}: every successor of a state in `StrongInit` is already in `StrongInit`. That is more than the {{fact 12-state-space-and-evidence/specs/PetersonInductive distinct}} reachable states. `Inv` describes a set that contains the reachable states and is closed under steps.
:::

## REASON

If you picked "no violation", you assumed that an invariant keeps itself true. It is a natural assumption, and it is false.

:::lying
`PetersonInductive.cfg` says `MutualExclusion` holds in every reachable state. `MCPetersonInductive.weak.cfg` says it is violated. Both are about the same spec and the same invariant. Predict which one is lying before you open the fold.
:::

:::fold Write something before opening: which run is lying?
Neither. They answer different questions. The first asks "is `MutualExclusion` true in every state Peterson reaches?" Yes. The second asks "is `MutualExclusion` alone enough to keep itself true after one more step, from any typed state?" No. The trace starts in a state Peterson never reaches. Every shortest trace does: its first state satisfies `MutualExclusion` and breaks `FlagsHonest` or `TurnDecides`, and the reachable states satisfy both.
:::

:::math src=chapters/12-state-space-and-evidence/specs/MCPetersonInductive.weak.cfg
`P` is an **invariant** of a spec when `P` holds in every reachable state. `P` is an **inductive invariant** when it holds in every initial state (`Init => P`) and every step from any state satisfying `P` leads to a state satisfying `P` (`P /\ Next => P'`). Every inductive invariant is an invariant. Not every invariant is inductive.
:::

Why care, if TLC already checked every reachable state? Three reasons.

First, induction does not depend on how many states are reachable. If `Init => Inv` and `Inv /\ Next => Inv'` hold, a two-line argument gives `Inv` in every state of every behavior, for any number of steps. A proof assistant can check that argument for every value of the constants (12-06). TLC's breadth-first search can only check one model.

Second, the strengthening is the explanation. `FlagsHonest` and `TurnDecides` are why Peterson works. Finding them is how you come to understand a protocol rather than trust it.

Third, the one-step check has no depth: one step from each starting state, and no long behaviors. Its cost is the number of typed states, which can be far larger than the reachable set.

:::fold Write something before opening: the weak check's starting state has one process critical. What else must be true of it for one step to make both critical?
The other process must be able to enter. `Enter(p)` needs `pc[p] = "waiting"` and either the other's flag down or the turn equal to `p`. So the waiting process sees the critical one's flag down, which `FlagsHonest` forbids, or it sees the turn as its own while the other is critical, which `TurnDecides` forbids. Each conjunct of `Inv` closes one way in.
:::

It is worth counting the strong check's states once, because the count shows what an inductive invariant is. `FlagsHonest` ties each flag to its program counter, so a state is fixed by the two program counters and the turn.

<!-- lint-allow: number reason=derivation from Procs and the four pc values, checked against the fact in reveal b -->
Four program counters per process give 4 × 4 = 16 pairs; `MutualExclusion` removes the one pair with both critical, leaving 15, and each pair comes with either value of `turn`: 30. `TurnDecides` removes the two states where one process is critical, the other waits, and the turn belongs to the waiter. That leaves 28, which is the fact in the reveal, and more than Peterson reaches. The difference from the reachable count is states Peterson never visits from `Init`. Which ones they are does not matter: no step leads from any of them to a state `Inv` forbids, and that is all induction asks.

How do you find an inductive invariant? Run the weak check, read the counterexample to induction, ask what is true of every reachable state but false of its first state, add that as a conjunct, and repeat. Each round, the trace tells you exactly which unreachable state was still allowed. The Warm-up takes one round, and the Core takes one good idea. Stop when the one-step check passes and the ordinary check from `Init` still passes too. The one-step check never tests `Init => Inv`, so an `Inv` that passes it can still be false in a reachable state; the check from `Init` catches that.

:::fold Write something before opening: `Inv == TRUE` holds initially, and no step can break it. Why is it no help?
Because induction gives you exactly what `Inv` implies, and `TRUE` implies nothing. A useful strengthening has three obligations, and each one fails in its own way. `Inv` must hold in every initial state: the ordinary check from `Init` catches an `Inv` that is too strong. Every step from a state satisfying `Inv` must keep it: the one-step check catches an `Inv` that is too weak. And `Inv` must imply the requirement, which is why `MutualExclusion` is one of its conjuncts. `TRUE` passes the first two obligations and fails the third. `MutualExclusion` alone passes the first and the third, and the weak check showed you it fails the second.
:::

When the typed states are too many to enumerate, there are two standard patterns. The first keeps TLC and uses simulation, with an initial predicate that draws typed states at random, so that TLC lists only a sample. `MCPetersonInductive.sim.cfg` does that with `SampledWeakInit` and finds a violation too, from a random sample of starting states instead of all of them. A random walk need not take the shortest way, so its trace can be longer than one step. Silence from it means what silence from any simulation means.

:::tlc src=chapters/12-state-space-and-evidence/specs/MCPetersonInductive.sim.cfg
Under `-simulate`, TLC still computes every initial state before it builds the first behavior, then starts each behavior from one of them at random. So an initial predicate such as `WeakInit == TypeOK /\ MutualExclusion` lists every typed state even in simulation. `SampledWeakInit` draws the program counters and the flags with `RandomSubset`, from TLC's `Randomization` module, which picks a few elements of a set of functions without listing the whole set.
:::

The second uses Apalache, a symbolic model checker. It does not enumerate states; it asks a solver whether any state satisfying the initial predicate has a step to a state breaking the invariant. `PetersonInductive.tla` already carries the `@type` comments Apalache needs, and `IndInv == TypeOK /\ Inv`. The two commands, which check `Init => IndInv` and then one step from any state satisfying `IndInv`, are:

```sh
apalache-mc check --init=Init --inv=IndInv --length=0 PetersonInductive.tla
apalache-mc check --init=IndInv --inv=IndInv --length=1 PetersonInductive.tla
```

Apalache is an optional tool and the course's checks do not run it. Output not shown: run it yourself, or see the optional-tools workflow.

:::did-not-show
The one-step checks covered every typed state of this two-process model, so `Inv` is inductive here, for these two processes and these values. They say nothing about a version of the algorithm for more processes, which this spec cannot express, or about real hardware, where `Enter`'s two reads are separate operations and the processor may reorder memory operations unless they are fenced. The simulation run sampled starting states. Nothing here is a proof; it is the check you run before attempting one.
:::

## IN YOUR EDITOR

Check this lesson's exercises with:

```sh
./tla check 12-05
```

For each conjunct you add, write in a comment which counterexample to induction it rules out.

## PRACTICE

**Warm-up.** A spin lock's `MutualExclusion` is not inductive. One conjunct about the lock word fixes it.

**Core.** A token ring. "At most one holder" is not inductive, because the token also travels by message. Find the invariant that counts every place the token can be.

**Stretch.** `TwoPhaseCommit`'s `Consistent`, by induction: write the inductive invariant and the cfg that checks it.

:::exercises

## EXPLAIN IT

Open `NOTES.md` and answer the three prompts under 12-05, about the Core exercise.

```text
What I built, and why it is correct:
Which assumption, if false, breaks it:
What TLC did not check here:
```

Compare your answers with "12-05 check your explanation" in `HINTS.md`.

## CARDS

```card
id: 12-05-a
q: What makes an invariant inductive, and how do you check that with TLC?
a: It holds initially and every step from any state satisfying it leads to a state satisfying it. Define IndInit == TypeOK /\ Inv and check INIT IndInit, NEXT Next and INVARIANT Inv: a breadth-first search from every typed state that satisfies Inv. If Inv is inductive (and steps keep the types), every successor is one of those starting states, so the search ends after one step; if it is not, the violation is one step from the start.
```

```card
id: 12-05-b
q: An AI summary says "the induction check of Inv passes, so Inv describes exactly the reachable states." Is it accurate?
a: No. An inductive invariant contains the reachable states and is closed under steps; it may contain unreachable states too. Peterson's Inv allows more states than Peterson reaches.
```
