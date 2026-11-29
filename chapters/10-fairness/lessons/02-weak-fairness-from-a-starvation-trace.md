---
id: 10-02
title: Weak fairness from a starvation trace
minutes: 44
track: essentials
lab: scheduler
lab_model: 10-fairness/specs/FairLock.live
recall: [10-01-a, 04-01-b, 09-03-a]
skills: [intent, counterexamples]
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->

## RECALL

One card from 10-01 on why a spec with no fairness lets a process wait for ever, one from 04-01 on `[A]_v` and `<<A>>_v`, and one from 09-03 on why liveness lives in its own cfg. Today `<<A>>_v` stops being notation and starts doing a job.

## COMMIT

Here is one behavior of `FairLock` with no fairness. `A` asks, `B` asks, `B` takes the lock. Then nothing happens, for ever: `B` sits in its critical section and `A` waits.

You want one rule, about one action, that throws this behavior out and nothing reasonable with it.

```commit
id: a
kind: choice
prompt: In the last state of that behavior, which step stays possible at every moment of the "for ever", and never happens?
choice: x | Release(B): B holds the lock, and releasing is always possible while it does. | correct
choice: y | Acquire(A): A is waiting, so A's acquire is the step that is owed. | misc=fairness-defs-vague
choice: z | Request(A): A should ask again. | misc=liveness-without-fairness
feedback: y | A's acquire is the step you want, but it is not possible here: the lock is taken. A rule that forced a step that is not possible would be asking for the impossible. Look for a step that is possible in every one of those states.
feedback: z | A is already waiting, so Request(A) is not possible. And forcing a process to ask is a different kind of rule, about what users do, not about what the scheduler does.
```

The rule you found, applied to every `Acquire(p)` and every `Release(p)`, is `WFSpec` in `specs/FairLock.tla`. The module also defines a weaker liveness property, `Progress`: if anyone waits, someone eventually holds the lock.

```commit
id: b
kind: choice
prompt: Under WFSpec, which of Progress and NoStarvation does TLC find no violation of?
choice: x | Both. | misc=enabled-sometimes-is-enough
choice: y | Progress only. | correct
choice: z | Neither. | misc=liveness-without-fairness
choice: w | NoStarvation only. | misc=fairness-defs-vague
feedback: x | NoStarvation needs the waiting process's own Acquire to happen. Ask whether that step is possible at every moment of the scheduler's favouritism trick, or only at some.
feedback: z | The rule throws out every behavior that stops while a release or an acquire stays possible. That is enough for someone to get the lock; check it against the trace in the lab.
feedback: w | NoStarvation is the stronger property: it implies Progress. A spec cannot satisfy the stronger one and break the weaker.
```

## LAB

:::lab scheduler model=10-fairness/specs/FairLock.live caption="What you're looking at: FairLock's state graph. Each action's enabled states are shaded along your path. Under weak fairness, try once more to keep B waiting."
:::

Pick the weak-fairness variant, then play the favourites trick from 10-01: let `A` ask, take, release and ask again while `B` waits. At each state, look at whether `B`'s `Acquire` is shaded. Then run:

```sh
./tla check chapters/10-fairness/specs/FairLock.wf.live.cfg
./tla check chapters/10-fairness/specs/FairLock.wfstarve.live.cfg
```

:::expected 10-fairness/specs/FairLock.wfstarve.live

:::reveal a
`Release(B)`. In every state from the moment `B` holds the lock, releasing is possible, and in the behavior it never happens. That is the shape a weak fairness rule forbids: a step possible at every moment from some point on, and never taken.
:::

:::reveal b
`Progress` passes, in the same {{fact 10-fairness/specs/FairLock.wf.live distinct}} distinct states as every other `FairLock` run. `NoStarvation` fails, with a lasso of {{fact 10-fairness/specs/FairLock.wfstarve.live trace_states}} states. It is the favourites trick again: someone keeps getting the lock, which is all `Progress` asks for, and it is never the process that waits.
:::

## REASON

If you picked `Acquire(A)` in the first question, you named the step you wanted, not the step the rule can demand. A fairness rule can only demand a step that is possible. So read the trace for what was possible and did not happen.

**Possible.** For an action `A`, `ENABLED A` is a state predicate: it is true in a state exactly when some step from that state satisfies `A`. `ENABLED Release(B)` is true in every state where `B` is in its critical section.

**Did not happen, for real.** A stuttering step changes nothing. If it counted as "taking" `Release(B)`, the scheduler could claim it served `B` while doing nothing. So the rule talks about `<<A>>_v`, read "an `A` step that changes `v`". You met it in 04-01; this is what it is for.

**At every moment from some point on.** `<>[]P` is read "eventually always `P`": from some point on, `P` holds in every state. The word for that is *continuously*.

Put the three together and you have the rule from the first question, for any action: if an `act` step that changes `vars` is continuously enabled, then such steps happen infinitely often. `[]<>` is read "infinitely often". TLA+ has a name for this rule, `WF_vars(act)`, *weak fairness* of `act`, and the Core exercise asks you to turn the sentence into a formula yourself. The exact definition is printed after the exercises, below; write yours first.

:::fold Write something before opening: the rule switches on when the action is possible "from some point on". Why not "from the very first state"?
Because most actions are not possible in the first state. `Release(B)` is not: nobody holds the lock yet. A rule that applied only to actions possible from the very first state would never apply to it, and the behavior from the first question, where `B` sits in its critical section for ever, would escape. "From some point on" lets the rule switch on whenever an action becomes possible for good, however late. The promise needs "infinitely often" and not "once" for a similar reason: after one step the action may become possible again and stay so for ever, and the promise has to cover that stretch too.
:::

Now look at the lasso TLC printed under `WFSpec`:

{{trace 10-fairness/specs/FairLock.wfstarve.live}}

:::lying
`WFSpec` puts weak fairness on every `Acquire(p)`. In the loop above, the waiting process's `Acquire` is possible in some of the states, and the process never takes it. Is TLC ignoring your fairness? Predict before reading on.

It is honouring it to the letter. In the state where the other process holds the lock, the waiting process's `Acquire` is not enabled. So it is not enabled *continuously*, the left side of `WF` is false, and `WF` asks for nothing. The scheduler only has to slam the door once per round. In the lab, that is the gap in the shaded band.
:::

:::fold Write something before opening: why does Progress hold under WFSpec, when NoStarvation does not?
Suppose someone waits and from then on nobody ever holds the lock. Then the lock is free in every state from there on. Nothing but `Acquire` moves a waiting process, so the waiter keeps waiting, and its `Acquire` is enabled in every state: continuously. Weak fairness on that `Acquire` forces it, and that contradicts "nobody ever holds the lock". So someone gets the lock. Nothing in the argument says the waiter is the one who gets it while others compete, which is why `NoStarvation` escapes.
:::

The same three words fit any system. The lift in `specs/Elevator.tla` gets weak fairness on each of the car's own actions and none on the people pressing buttons; `Elevator.live.cfg` finds no violation of `CallsAnswered` in {{fact 10-fairness/specs/Elevator.live distinct}} distinct states, and `Elevator.nofair.live.cfg` shows the car stopping for good without it. The Warm-up asks you to write that fairness.

Notice what the lift's fairness does not say. It does not say the car is quick, or that it answers calls in the order they came, or that anyone presses a button at all. It says only that the car does not stop for good while it has something it could do. Every stronger promise about the lift needs a property of its own, checked on its own, not more fairness.

:::fold Write something before opening: why put fairness on each Acquire(p) separately, instead of one WF on \E p \in Procs : Acquire(p)?
`WF_vars(\E p \in Procs : Acquire(p))` is satisfied whenever *some* process acquires infinitely often. A process whose acquire stays enabled while others keep acquiring gets nothing from it. With the quantifier outside, `\A p \in Procs : WF_vars(Acquire(p))`, each process has its own promise. Where the quantifier sits is the difference between "the system makes progress" and "every process does".
:::

:::did-not-show
TLC checked two processes and one lock under weak fairness on each `Acquire(p)` and `Release(p)`. It did not check a version with the quantifier inside `WF`, or other numbers of processes. `Progress` passing says the lock keeps being used; it says nothing about who uses it, how soon, or whether a real scheduler gives weak fairness at all. Lesson 10-05 asks that last question.
:::

## IN YOUR EDITOR

Check this lesson's exercises and the specs it uses with:

```sh
./tla check 10-02
```

The passing run:

{{output 10-fairness/specs/FairLock.wf.live}}

When you add fairness, write one conjunct per action and per process, and next to each one, in a comment, the sentence it stands for: "a process in its critical section eventually leaves it". If you cannot write the sentence, you do not yet know why the conjunct is there.

## PRACTICE

**Warm-up.** The lift stops for good. Give the car's own actions weak fairness, and nobody else's.

**Core.** Write weak fairness by hand, from `ENABLED`, `<<act>>_vars`, `[]` and `<>`. Two cfgs check that it means exactly `WF_vars`, one direction each.

:::exercises

Read the callout below only once your Core passes both cfgs, and compare it with what you wrote.

:::math src=chapters/10-fairness/specs/FairLock.tla
`WF_v(A)` is defined as `<>[](ENABLED <<A>>_v) => []<><<A>>_v`. It is equivalent to `[]<>(~ENABLED <<A>>_v) \/ []<><<A>>_v`: either the action is disabled infinitely often, or it is taken infinitely often. Weak fairness says nothing about an action that keeps being disabled, however briefly.
:::

## EXPLAIN IT

Open `NOTES.md` and answer the three prompts under 10-02, about the Core exercise.

```text
What I built, and why it is correct:
Which assumption, if false, breaks it:
What TLC did not check here:
```

Compare your answers with "10-02 check your explanation" in `HINTS.md`.

## CARDS

```card
id: 10-02-a
q: Write `WF_v(A)` in terms of `ENABLED`, `<<A>>_v`, `[]` and `<>`, and say it in words.
a: `<>[](ENABLED <<A>>_v) => []<><<A>>_v`. If an A step that changes v is possible at every moment from some point on, such steps happen infinitely often.
```

```card
id: 10-02-b
q: `FairLock` under weak fairness on every `Acquire(p)` still lets a process starve. Which word in the definition of WF lets the scheduler do it?
a: "Continuously". The other process keeps taking the lock, so the waiting process's Acquire is disabled once per round, and `WF` asks nothing of an action that is not continuously enabled.
```
