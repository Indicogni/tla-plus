---
id: 09-04
title: Doing nothing is legal
minutes: 43
track: essentials
lab: none
recall: [09-03-a, 01-03-a, 03-05-b]
skills: [intent, counterexamples]
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->

## RECALL

One card from 09-03 (what `PROPERTY P` checks when P has no temporal operator), one from chapter 01 (why a behavior never ends), and one from 03-05 (what `CHECK_DEADLOCK FALSE` changes). Chapter 01's card is today's lesson in one line, if you read it carefully.

## COMMIT

A new spec: `specs/BoundedBuffer.tla`. A producer puts a batch of `Items = 3` items into a buffer that holds `Cap = 2`; a consumer takes them out. `Done` means every item has been taken. Its `Spec` is the shape from chapter 04 and nothing more:

```tla
Spec == Init /\ [][Next]_vars
```

In every state where the batch is not done, some step is possible: if the buffer holds an item the consumer can take it, and if it is empty the producer can put one in.

```commit
id: a
kind: choice
prompt: BoundedBuffer.nofair.cfg checks EventuallyDone == <>Done against Spec == Init /\ [][Next]_vars, with no other conjunct. What does TLC report?
choice: x | No violation: until Done, some step is always possible, so the batch gets through. | misc=may-is-must
choice: y | A violation: a trace that gets partway, then stutters for ever. | correct
choice: z | A deadlock: the buffer gets stuck before Done. | misc=deadlock-is-logic
feedback: x | "Possible" is not "happens". The spec says which steps are allowed. It never says that an allowed step is taken.
feedback: z | A deadlock is a state where no step is possible, and you just read that every state before Done has one. What TLC finds is a behavior that stops although a step is possible.
```

The same module also defines a second spec, with one more conjunct:

```tla
FairSpec == Spec /\ WF_vars(Next)
```

```commit
id: b
kind: choice
prompt: BoundedBuffer.live.cfg checks the same EventuallyDone against FairSpec. What does TLC report?
choice: x | No violation: the extra conjunct rules out stopping while a real step, one that changes something, is possible. | correct
choice: y | The same violation: fairness is about sharing time between processes, and here there is nothing to share. | misc=fairness-defs-vague
choice: z | A new failure: once Done, the buffer cannot take a step, and the conjunct demands steps. | misc=fairness-defs-vague
feedback: y | Fairness constrains which infinite behaviors count, for any spec, with one process or many. This conjunct says: do not stop while a real step remains possible.
feedback: z | The conjunct demands a step only while a step that changes something is possible. At Done, the only step left is Finished, which changes nothing, so resting there for ever is allowed.
```

## LAB

```sh
./tla check chapters/09-eventually/specs/BoundedBuffer.nofair.cfg
./tla check chapters/09-eventually/specs/BoundedBuffer.live.cfg
```

The run without fairness:

:::expected 09-eventually/specs/BoundedBuffer.nofair

:::reveal a
A violation: `./tla` prints a trace of {{fact 09-eventually/specs/BoundedBuffer.nofair trace_states}} states whose last line is `(stutter)  nothing changes from here on, forever`; its summary line says `then stuttering forever`. The batch is not done in the last state, and a step is possible there (in the run above, an item is still in the buffer and the consumer could take it). The spec does not require anyone to take it.
:::

:::reveal b
No violation, in {{fact 09-eventually/specs/BoundedBuffer.live distinct}} distinct states, with both witnesses reached. The only difference between the two runs is `WF_vars(Next)`. The model's states are the same; what changed is which infinite behaviors count.
:::

## REASON

If you said the batch must get through because a step is always possible, you read the spec as a program that runs. It is not one. It is a formula, and the formula has a loophole that you have been using since chapter 04.

`[][Next]_vars` says: every step is a `Next` step *or a step that leaves `vars` unchanged*. Chapter 04 called those stuttering steps and explained why a spec must allow them. Now look at what they allow.

:::fold Write something before opening: write down a behavior of BoundedBuffer's Spec in which no item is ever taken.
The initial state, then the initial state again, and again, for ever. Every step leaves `vars` unchanged, so every step is allowed by `[][Next]_vars`. It is a perfectly legal behavior of `Spec`: nothing wrong ever happens, because nothing ever happens.
:::

That is the whole lesson in one behavior: **doing nothing is legal.** A spec of the form `Init /\ [][Next]_vars` allows every behavior to stop, at any point, for ever. It satisfies a liveness property only if every behavior that stops for good satisfies it, including the one that never leaves its initial state. `<>Done` fails because the behavior may stop before `Done`; a `P ~> Q` fails whenever a behavior can stop after a P with no Q yet.

TLC found exactly such a behavior. It did not find a bug in the buffer. It found a gap in what you told it about the world.

:::math src=chapters/09-eventually/specs/BoundedBuffer.tla
`[][Next]_vars` is `[](Next \/ UNCHANGED vars)`. A behavior `s1`, …, `sk`, `sk`, `sk`, … that repeats `sk` for ever satisfies it whenever `s1` through `sk` do. Its stuttering tail satisfies `<>P` only if P already held somewhere in `s1` through `sk`. `WF_vars(Next)`, read "weak fairness of Next", rules out exactly the tails that stop while a `Next` step that changes `vars` stays possible. Chapter 10 derives its precise definition.
:::

So liveness needs an **assumption**, written into `Spec`, about what the world does. `WF_vars(Next)` is the plainest one: the system does not stop while it can still take a real step. The lights, lighthouse and lift of this chapter have been carrying it since 09-01. With it, a behavior may still stutter for ever, but only in a state where nothing real can happen: here, at `Done`, where the `Finished` disjunct changes nothing.

:::fold Write something before opening: is "the system does not stop while it can take a step" true of a real buffer?
It depends on what is underneath. If the consumer is a thread that the operating system schedules, it is a reasonable assumption about the scheduler. If the consumer is a person who may go home, it is false, and a spec that assumes it will pass checks the real system fails. An assumption is a claim about the world. You state it so that a reviewer can disagree with it.
:::

:::tlc src=chapters/09-eventually/specs/BoundedBuffer.nofair.cfg
In TLC's own output a stuttering counterexample ends with `State n: Stuttering`; `./tla` prints it as `(stutter)  nothing changes from here on, forever`. On some runs TLC adds a warning that the counterexample "may be caused by the absence of a fairness constraint". The Warm-up's run has that warning; this run does not. Do not wait for it.
:::

When a liveness check fails, look at the end of the trace first. A loop means the system keeps busy and still never gets there: a design bug, like the nearest-first lift, or an environment the requirement has to assume away, like lesson 09-05's network. A stutter means the behavior was allowed to stop. If a real step is possible in the last state, as here, an assumption is missing. If none is, the system stopped for good, stuck or at an end the spec allows, and lesson 09-05 tells those apart.

:::fold Write something before opening: FairSpec passes. Does that mean the producer and the consumer each get their turn?
No. `WF_vars(Next)` is about `Next` as a whole: while some real step is possible, some real step happens. It says nothing about which one. In this buffer that is enough, because every `Put` adds to `made` and every `Take` adds to `taken`, both are bounded by `Items`, and so only finitely many real steps can happen before `Done`, whoever takes them. When the buffer is full only the consumer can move, and when it is empty only the producer can. Now imagine a producer that could keep working for ever on its own. Fairness on the whole of `Next` would be satisfied by the producer alone, and the consumer could starve. Fairness on `Next` is a promise about the system as a whole, never about each of its parts. Chapter 10 opens with exactly that scheduler.
:::

:::lying
**TLC says:** `EventuallyDone` is violated. In the last state of its trace the batch is not done, and a step is enabled there (in the run above, `Take`, with an item in the buffer).

**Predict before you read on:** TLC knows the step is possible. How can it claim the batch never gets through?

**What is going on:** enabled is not taken. The spec allows the consumer to take the item and equally allows it to do nothing for ever, and "nothing for ever" is a behavior in which the batch is never done. Every state of this buffer that is not `Done` has a step enabled, so wherever the trace stops, the same complaint would apply. The fix is not in the buffer. It is the assumption `WF_vars(Next)`, which rules that behavior out.
:::

:::did-not-show
`WF_vars(Next)` assumes something about the world: that the producer and consumer never stop while one of them could act. TLC checked `EventuallyDone` with `Items = 3` and `Cap = 2` under that assumption, and only under it. It did not check that any real scheduler provides it, or what happens when one side crashes.
:::

## IN YOUR EDITOR

The buffer is `chapters/09-eventually/specs/BoundedBuffer.tla`, with `Spec` and `FairSpec` side by side. Check this lesson's exercises with:

```sh
./tla check 09-04
```

The run with fairness:

{{output 09-eventually/specs/BoundedBuffer.live}}

## PRACTICE

**Warm-up.** A kettle that is switched on never has to boil. Read the stuttering trace, then give `Spec` the assumption it is missing.

**Core.** A courier with two parcels. Write the assumption the depot manager makes about a courier who still has work, and the property "every parcel is delivered". The course checks your property against a courier with no assumption at all, and against one who delivers a single parcel and keeps the rest; it must fail on both.

Before the Core, write in one sentence what your assumption says about the courier. If you cannot defend that sentence to the courier's manager, the assumption is wrong, however green the check.

:::exercises

## EXPLAIN IT

Open `NOTES.md` and answer the three prompts under 09-04, about the Core exercise.

```text
What I built, and why it is correct:
Which assumption, if false, breaks it:
What TLC did not check here:
```

Compare your answers with "09-04 check your explanation" in `HINTS.md`.

## CARDS

```card
id: 09-04-a
q: Why does a spec of the form Init /\ [][Next]_vars satisfy no liveness property like <>Done?
a: [][Next]_vars allows stuttering steps, so every behavior may stop at any point and repeat its state for ever. Unless Done already holds there, <>Done fails.
```

```card
id: 09-04-b
q: A liveness check's summary line ends "then stuttering forever". What do you look at first, and what can it mean?
a: Whether a real step is possible in the last state. If one is, the spec is missing an assumption, such as WF_vars(Next). If none is, the system stopped for good: stuck in a deadlock, or at an end the spec allows before the property was met.
```
