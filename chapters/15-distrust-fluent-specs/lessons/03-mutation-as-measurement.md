---
id: 15-03
title: Mutation as measurement
minutes: 44
track: core
lab: none
recall: [03-03-a, 07-03-b, 15-02-b]
skills: [evidence, acceptance]
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->

## RECALL

One card from 03-03 (what a pass over zero states says about your invariants), one from 07-03 (a branch that never runs while coverage says every action fired), and one from 15-02 (what evidence shows an AI item is correct). The last one ended with "properties that kill the mutants". Today you find out what that buys, and what it costs.

## COMMIT

You asked an assistant for safety invariants for the course's retry queue, `specs/RetryQueue.tla`. It returned ten, named `Inv1` to `Inv10`, a cfg that checks all ten, and a message: "Together they give strong coverage of the queue's safety requirements, so I'd add all ten to CI. More invariants means more chances to catch a regression." That is 15-ai8.

```commit
id: a
kind: choice
prompt: TLC checks all ten candidate invariants on the real retry queue, the one whose own four invariants pass. What does it report?
choice: x | No violation. Each candidate restates part of the queue's design, so all ten hold. | misc=more-invariants-better
choice: y | An error: one candidate mentions no variable, and TLC refuses it. | misc=confuses-error-violation
choice: z | A violation of one of the candidates, on the real queue. | correct
feedback: x | A candidate is a guess about the queue. Some guesses are false of the queue you have, and TLC refutes one of these on the first step a worker takes.
feedback: y | TLC accepts it, evaluates it once, and prints a warning that it is a constant-level formula. A claim about the constants is an assumption, not an invariant, but it is not an error.
```

The course's own cfg for the queue checks four invariants. Here is one of the two hand mutants in `specs/` that the course wrote to measure them (15-ai8 has five). It changes `GiveUp` in one realistic way: the guard that the job is in flight is gone.

```tla src=chapters/15-distrust-fluent-specs/specs/MCRetryQueueMutants.tla
\* Mutant e: any job on its last attempt can be dead-lettered, even one
\* that is no longer in flight.
GiveUpAnywhere(j) ==
    /\ attempts[j] = MaxAttempts
    /\ inflight' = inflight \ {j}
    /\ dead' = dead \cup {j}
    /\ UNCHANGED << pending, done, attempts >>
```

```commit
id: b
kind: choice
prompt: The course's four invariants are NoLostJob, NoDoubleDelivery, AttemptsBounded and DeadOnlyAfterLast. Does any of them catch mutant e?
choice: x | Yes: DeadOnlyAfterLast, because the mutant dead-letters jobs it should not. | misc=name-is-the-claim
choice: y | No. Mutant e survives all four. | correct
choice: z | Yes: NoLostJob, because a job ends up in two places. | misc=name-is-the-claim
feedback: x | DeadOnlyAfterLast asks only that a dead-lettered job has used every attempt, and the mutant's guard requires exactly that. The rule it breaks is a different one, and nobody wrote it down.
feedback: z | NoLostJob asks that every job is somewhere. A job that is both acknowledged and dead-lettered is somewhere, twice. "In exactly one place" is a stronger claim than the four invariants make.
```

## LAB

Run the ten candidates, then the course's invariants on mutant e, then the same cfg with one invariant added:

```sh
./tla check chapters/15-distrust-fluent-specs/ai/8-ten-invariants/output/RetryQueueProps.cfg
./tla check chapters/15-distrust-fluent-specs/specs/MCRetryQueueMutants.e.cfg
./tla check chapters/15-distrust-fluent-specs/specs/MCRetryQueueMutants.killed.cfg
```

:::expected 15-distrust-fluent-specs/ai/8-ten-invariants/output/RetryQueueProps

:::expected 15-distrust-fluent-specs/specs/MCRetryQueueMutants.e

:::expected 15-distrust-fluent-specs/specs/MCRetryQueueMutants.killed

:::reveal a
A violation of `Inv8`, "workers drain the queue before taking new work", in a trace of {{fact 15-distrust-fluent-specs/ai/8-ten-invariants/output/RetryQueueProps trace_states}} states ({{fact 15-distrust-fluent-specs/ai/8-ten-invariants/output/RetryQueueProps trace_steps}} steps): one worker takes one job while the other job waits. The real queue never promised that. TLC also warns that `Inv10` is a constant-level formula. One candidate is false of this queue (`Inv8`), and one says nothing about its states (`Inv10`).
:::

:::reveal b
No. TLC finds no violation of the four on mutant e, in {{fact 15-distrust-fluent-specs/specs/MCRetryQueueMutants.e distinct}} distinct states. Add `SettledOnce`, "a job is never both acknowledged and dead-lettered", and the mutant dies: a trace of {{fact 15-distrust-fluent-specs/specs/MCRetryQueueMutants.killed trace_states}} states in which a job is retried, delivered again, acknowledged, and then dead-lettered anyway. The assistant's `Inv3` says the same thing as `SettledOnce`. On this point, its list beat the course's.
:::

## REASON

If you expected ten invariants to be ten times the evidence, you counted the claims instead of weighing them. If you expected the course's four to catch mutant e, so did the course: the comment above two of them says "Every job is in exactly one place", and the formulas say less.

So how do you weigh a property? A property set is a test of the spec. To test the test, break the spec on purpose and see whether the properties notice. A broken copy is a **mutant**. If some property fails on it, the mutant is **killed**. If every property still holds, it **survives**. The share of mutants killed is a measurement, and like every measurement it says something only if you know what it measured.

There are two sources of mutants:

- **Hand mutants.** One realistic change each, written by someone who knows the system: a dropped guard, a step that forgets to clean up. `MCRetryQueueMutants.tla` and the five in 15-ai8 are hand mutants.
- **Systematic mutants.** `./tla mutate` generates them mechanically from a fixed list: drop a conjunct, replace a guard with `TRUE`, flip `<` and `<=`, drop a disjunct of `Next`, swap a variable out of an `UNCHANGED` tuple, nudge an integer literal by one. They are not realistic, which is their strength: they try changes nobody thought of. One report runs at most twelve of them, so "killed 5 of 12" is a score on a sample; read which actions the twelve touched.

:::fold Write something before opening: sort the ten candidates into four piles: false of the real queue, a claim about the constants, a restatement of TypeOK, and the rest. You need only the run above and the comment on each one.
False: `Inv8`, refuted by TLC. About the constants: `Inv10`, which mentions no variable; TLC warned. Restating `TypeOK`: `Inv1` and `Inv2` say each variable has the right kind of value, and `Inv7` follows from `done` being a subset of `Jobs`. None of the three can kill a mutant that `TypeOK` lets through. The rest, `Inv3`, `Inv4`, `Inv5`, `Inv6` and `Inv9`, are candidates worth measuring. In 15-ai8 you keep the ones that kill a mutant.
:::

:::tlc src=chapters/15-distrust-fluent-specs/ai/8-ten-invariants/output/RetryQueueProps.cfg
A formula with no variables, primes or temporal operators is constant-level. Listed as an `INVARIANT`, TLC evaluates it, warns, and suggests `ASSUME`, which states a requirement on the constants and is checked once before any state. Its value never depends on the state. If it were false, TLC would stop at the initial state. Because it is true, it can never fail on any reachable state, so as an invariant it adds nothing.
:::

Now the uncomfortable half. Every survivor needs a verdict, and there are only two: a **gap** (the properties miss something the requirement cares about) or a change that **does not matter** (the mutant behaves differently, and the requirement does not mind). Mutant e is a gap. A mutant that lets the room warm while the heat pump is idle, in 03-ai2, did not matter.

:::fold Write something before opening: one kind of systematic mutant survives every ordinary invariant. Which kind, and what catches it instead?
Dropping a disjunct of `Next`. It removes behaviors, and an invariant that holds in every reachable state of a set holds in every state of a smaller set. The exception is an invariant that uses `ENABLED`, which reads `Next` itself; `ENABLED Next` as an invariant is deadlock checking written another way. What catches it is a check that needs behaviors to exist: a witness that only the dropped action can reach, coverage, or deadlock checking. That is the Core exercise.
:::

:::math src=chapters/15-distrust-fluent-specs/exercises/03-ex2-a-witness-for-a-jammed-arm/MCTurnstile.tla
An invariant `P` of a spec is a statement about all reachable states. If a mutant's reachable states are a subset of the spec's, and `P`'s value in a state does not depend on `Next` (it does not use `ENABLED`), `P` holds on the mutant too. Removing a disjunct of `Next` can only shrink the reachable set, so no such invariant can distinguish that mutant from the spec.
:::

So mutation measures; it does not certify. A high kill rate says your properties notice the changes on the list. It does not say the list is complete, and it says nothing about a property that is wrong in a way no textual change touches.

Now write your own checklist for judging a candidate property, before you look at the course's. Save it in `NOTES.md` under 15-03, on a line that starts `**My checklist:**`. It is yours: the Stretch asks you to use it on a system you have not seen, and 15-05 asks what it would have said about two agents' green builds.

:::fold Write something before opening: your checklist for judging a candidate property
The course's list, to compare with yours:

1. It is true of the real spec. If not, it is a different requirement, or a wrong one.
2. It mentions a variable. If not, it is an `ASSUME`.
3. It says more than `TypeOK`. If not, fold it into `TypeOK` or drop it.
4. It kills at least one mutant that breaks the requirement. If none, ask what it is for.
5. Every survivor has a written verdict: gap, or does not matter.
6. For mutants no invariant can kill, a witness or deadlock check does.

If yours has an item the course's lacks, keep it. If the course's has one yours lacks, add it in your own words, not these.
:::

Measured, the assistant's list was half noise, and two of its candidates, `Inv3` and `Inv9`, catch mutants the course's own invariants miss. Neither half was visible until you measured.

:::did-not-show
These runs measure the course's four invariants against two hand mutants, the ten candidates against five in 15-ai8, and, with `./tla mutate`, at most twelve mechanical changes, all with two jobs and `MaxAttempts = 2`. A killed mutant shows one property noticed one change in this model. Survivors outside the list, bugs that need bigger models, and liveness were not measured.
:::

:::doesnt-buy
A kill rate is a measurement of your properties against the mutants on the list, not against every bug. Mutants are small changes; a spec that misreads the requirement can kill every one of them and still be wrong. And a mutant that survives may matter, or not. Only you can decide which, by reading the requirement.
:::

## IN YOUR EDITOR

The mutants are in `chapters/15-distrust-fluent-specs/specs/MCRetryQueueMutants.tla`. Measure the course's reference against the systematic mutants with:

```sh
./tla mutate chapters/15-distrust-fluent-specs/specs/RetryQueue.tla
```

:::fold Write something before opening: the reference kills three of its twelve mutants. Give each survivor a verdict.
Six survivors drop a disjunct of `Next`, or add a frame conjunct that contradicts the action so it never fires. They only remove behaviors, and the reference cfg's coverage check reports each one. M6 (`Ack` without its in-flight guard) and M9 (`Retry` without it) are gaps of the "exactly one place" kind: add `SettledOnce` to the cfg and it kills both. M5 starts every counter one too high, so a job is dead-lettered after one try when it was owed two. That is a gap no invariant over these variables closes: the counter is wrong from the start and consistent afterwards, and `RetriedThenDone` is reached without a retry. Reading `Init` catches it.
:::

Check this lesson's specs and exercises with:

```sh
./tla check 15-03
```

The command runs several cfgs. Read the mutant cfgs first: a pass there means the mutant survived.

{{output 15-distrust-fluent-specs/specs/MCRetryQueueMutants.killed}}

## PRACTICE

**Warm-up.** A turnstile mutant that every counter's range allows, and a second that is right only at the end. Write the one equation that kills both.

**Core.** A jammed turnstile no invariant can kill. Write the witness that does, and the cfg that checks it by hand.

**Stretch.** A warehouse nobody has written properties for. Your own property set, from a blank page, cfg included, measured against five hand mutants and the systematic ones, with your checklist in hand. Then find the survivor that is a real bug.

**AI item.** 15-ai8: keep the candidates that earn their place, and explain each one you drop.

**Own system (optional).** If you wrote a `Props.tla` for your own system at milestone 7 (14-06), measure it. Run `./tla mutate` on your spec, with `--cfg` naming the cfg that checks your properties (`--props` if your Props module defines `Safety`). Write a verdict for each survivor, gap or does not matter, in your private repository, beside the properties.

:::exercises

## EXPLAIN IT

Open `NOTES.md` and answer the three prompts under 15-03, about the Core exercise.

```text
What I built, and why it is correct:
Which assumption, if false, breaks it:
What TLC did not check here:
```

Compare your answers with "15-03 check your explanation" in `HINTS.md`.

## CARDS

```card
id: 15-03-a
q: A property kills no mutant. Name three reasons it might not be worth keeping.
a: It may restate TypeOK, it may mention no variable (an ASSUME, not an invariant), or it may be about a variable nothing writes. A property false of the real spec is a fourth kind: a different requirement.
```

```card
id: 15-03-b
q: Why can no ordinary invariant kill a mutant that drops a disjunct of Next, and what can?
a: Dropping an action only removes behaviors, and an invariant true of all reachable states is true of any subset (unless it uses ENABLED, which reads Next itself). A witness that needs the dropped action, coverage, or deadlock checking catches it.
```
