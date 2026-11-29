---
id: 09-05
title: Deadlock, termination, liveness
minutes: 45
track: essentials
lab: none
recall: [09-04-a, 06-05-b, 00-03-b]
skills: [counterexamples, evidence]
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->

## RECALL

One card from 09-04 (why a bare spec satisfies no liveness property), one from 06-05 (why a guarded `Finished` beats `CHECK_DEADLOCK FALSE`), and one from 00-03 (the difference between a TLC error and a violation). TLC has three kinds of bad news: a violation, an error and a deadlock. Today adds a word that is not a report at all: termination.

## COMMIT

Two teammates' copies of `specs/BoundedBuffer.tla`, each differing in one marked place. `HaltingBuffer` has no `Finished` disjunct in `Next`. `StuckBuffer` has an off-by-one: the producer stops one item short of the batch. Each is checked with the same safety cfg, deadlock checking on, and TLC reports `deadlock reached` for both. Lesson 06-05 taught you to read the last state: `HaltingBuffer` stops with the batch done, a finished run; `StuckBuffer` stops with an item still owed, a jammed one.

`HaltingBuffer.live.cfg` turns deadlock checking off, and its comment says why and what the switch would also hide. It checks `EventuallyDone == <>Done` against the fair spec.

```commit
id: a
kind: choice
prompt: HaltingBuffer has no Finished step and deadlocks where the batch is done. HaltingBuffer.live.cfg turns deadlock checking off and checks EventuallyDone == <>Done against the fair spec. What does TLC report?
choice: x | A violation: the behavior stops for ever, and a system that stops makes no progress. | misc=deadlock-means-bug
choice: y | No violation: every behavior reaches Done, and <>Done asks for nothing after that. | correct
choice: z | A deadlock again: switching the check off in one cfg does not remove it from the spec. | misc=deadlock-is-logic
feedback: x | Stopping is how a TLA+ behavior terminates: it stutters for ever in its last state. <>Done asks only that Done holds somewhere, and here it holds in that last state.
feedback: z | The deadlock check is something TLC adds, per cfg; it is not part of the spec. With CHECK_DEADLOCK FALSE, this cfg judges only the property.
```

A third copy, `FussyBuffer`, adds a consumer that inspects items: an item that fails inspection goes back into the buffer. Its spec has the fairness assumption from 09-04, and its safety cfg, deadlock checking on, finds no violation.

```commit
id: b
kind: choice
prompt: FussyBuffer.live.cfg checks EventuallyDone against the fair spec of a buffer whose consumer may send an item back after inspecting it. What does TLC report?
choice: x | No violation: there is no deadlock, and fairness keeps the buffer moving. | misc=busy-means-live
choice: y | A violation that stutters: fairness does not cover the new action. | misc=fairness-defs-vague
choice: z | A violation with a loop: taking an item and returning it can repeat for ever. | correct
feedback: x | Moving is not finishing. Fairness rules out stopping; it does not rule out going round in circles, and "take, return, take, return" never stops.
feedback: y | WF_vars(Next) covers every step of Next, the new one included. That is why the buffer cannot stop: the counterexample has to keep moving, so it loops.
```

## LAB

Six runs, in the order of the table in REASON:

```sh
./tla check chapters/09-eventually/specs/BoundedBuffer.cfg
./tla check chapters/09-eventually/specs/HaltingBuffer.cfg
./tla check chapters/09-eventually/specs/HaltingBuffer.live.cfg
./tla check chapters/09-eventually/specs/StuckBuffer.cfg
./tla check chapters/09-eventually/specs/FussyBuffer.cfg
./tla check chapters/09-eventually/specs/FussyBuffer.live.cfg
```

The halting buffer, judged twice:

:::expected 09-eventually/specs/HaltingBuffer

:::expected 09-eventually/specs/HaltingBuffer.live

:::reveal a
No violation, in {{fact 09-eventually/specs/HaltingBuffer.live distinct}} distinct states, with both witnesses reached. The same buffer that the safety cfg reports as a deadlock is live. Its deadlock trace of {{fact 09-eventually/specs/HaltingBuffer trace_states}} states ends with every item taken, and `<>Done` needs nothing after that. A deadlock is about what can happen next in one state; liveness is about what has happened in a whole behavior.
:::

:::reveal b
A violation, shown as a lasso of {{fact 09-eventually/specs/FussyBuffer.live trace_states}} states: the loop takes an item and returns it, and goes round again. The safety run of the same buffer reports no violation and no deadlock in {{fact 09-eventually/specs/FussyBuffer distinct}} distinct states. A system can be busy for ever and never finish.
:::

## REASON

If you said a buffer that stops makes no progress, you treated a TLC report as a verdict on the behavior. A deadlock report is a question about one state: "the system cannot take another step here; did you mean that?" Liveness asks about the behavior that led there.

Three words get mixed up, and each names something different.

- **Deadlock** is a TLC report: a reachable state in which no `Next` step is possible. It is not part of the logic: the behavior stutters there for ever. TLC checks for it by default, because an unexpected stop can be a bug. Lesson 06-05 told a finished run from a jammed one with a guarded `Finished` step.
- **Termination** is a design intent: the system reached the state where its work is done. In TLA+ a terminated behavior stutters for ever in its final state (chapter 01). TLC cannot tell that from a deadlock unless the spec says so.
- **Liveness** is a property you write: something good eventually happens. It is checked only if a cfg names it.

Now put the four buffers side by side. The safety cfg keeps deadlock checking on; the liveness cfg uses the fair spec.

| Buffer | Deadlock check | `<>Done` |
|---|---|---|
| `BoundedBuffer` | {{fact 09-eventually/specs/BoundedBuffer verdict}} | {{fact 09-eventually/specs/BoundedBuffer.live verdict}} |
| `HaltingBuffer` | {{fact 09-eventually/specs/HaltingBuffer verdict}} | {{fact 09-eventually/specs/HaltingBuffer.live verdict}} |
| `StuckBuffer` | {{fact 09-eventually/specs/StuckBuffer verdict}} | {{fact 09-eventually/specs/StuckBuffer.live verdict}} |
| `FussyBuffer` | {{fact 09-eventually/specs/FussyBuffer verdict}} | {{fact 09-eventually/specs/FussyBuffer.live verdict}} |

Two combinations you might have thought impossible are in that table: `HaltingBuffer` deadlocks and is live, and `FussyBuffer` never deadlocks and is not live. `StuckBuffer`'s liveness entry comes back at the end of REASON.

:::fold Write something before opening: could an invariant have caught StuckBuffer, instead of the deadlock check?
Not an invariant over the values of `buf`, `made` and `taken` alone. Look at the last state of its trace: the buffer empty, two items made and two taken. The working `BoundedBuffer` passes through a state with exactly the same values, one step before the producer makes the last item, so no predicate over those values can tell the two apart. What differs is what can happen next: in the working buffer a `Put` follows, and in the stuck one nothing does. A state predicate can say that too: `Done \/ ENABLED Next` is a legal invariant, it catches `StuckBuffer`, and it is in effect what the deadlock check is (TLC evaluates `ENABLED` by looking for a successor). Liveness is different again: it judges whole behaviors, which no state predicate can do.
:::

:::math src=chapters/09-eventually/specs/FussyBuffer.tla
No deadlock means: from every reachable state, some `Next` step is possible. Liveness means: every behavior allowed by `Spec` eventually does the good thing. A behavior can take a `Next` step in every state and never do it. Under `WF_vars(Next)` a counterexample to `<>Done` cannot stop in a state where a real step is possible. In a finite model, it must therefore either stop in a state where no step changes `vars`, or loop. A loop that avoids the goal, with steps all the way round, is often called a livelock.
:::

So read the end of a failing liveness trace like this, starting from `./tla`'s summary line.

- `then stuttering forever`, and a real step is possible in the last state: an assumption is missing, the case lesson 09-04 is about.
- `then stuttering forever`, no real step is possible, and the work is not done: a deadlock that something silenced, `CHECK_DEADLOCK FALSE` or an unguarded `Finished`. With the check on and nothing silencing it, TLC reports the deadlock instead.
- `then stuttering forever` where a guarded `Finished` lets the system rest: it terminated as designed, and the property wanted something the run never delivered. Look in the stem for what went wrong.
- `looping back to state k`: the system keeps taking real steps and never gets there. Read the loop. It is a design bug, or an environment the requirement has to assume away, as in this lesson's Core.

The same reading works on claims an AI makes. Say an assistant writes an agent that retries a failed tool call "until it succeeds", and says the call always succeeds in the end. Model the retry and check the claim. With no fairness, TLC answers with a stutter where a retry is enabled. With fairness and a tool that may fail every time, it answers with a loop of call and fail, the shape of this lesson's Core, `FlakyLink`. Neither trace is a bug in the retry code. Each names an assumption the claim left out.

:::tlc src=chapters/09-eventually/specs/BoundedBuffer.tla
A `Finished` disjunct needs a guard. `Finished == UNCHANGED vars`, with no condition, is a `Next` step in every state, so TLC never reports a deadlock again, including the ones that are bugs. It is `CHECK_DEADLOCK FALSE` written inside the spec, where a reviewer is less likely to look. This chapter's review is about exactly that.
:::

:::lying
**TLC says:** `StuckBuffer.live.cfg` names `PROPERTY EventuallyDone` and reports `deadlock reached`, with a trace of {{fact 09-eventually/specs/StuckBuffer.live trace_states}} states. Nothing in the output mentions `EventuallyDone`.

**Predict before you read on:** did `EventuallyDone` pass, fail, or neither?

**What is going on:** neither. TLC stops at the first deadlock it meets while exploring, and in this model that comes before it judges the property. The run is evidence about the deadlock and none about liveness. To judge the property, fix the deadlock first, or turn the check off as `HaltingBuffer.live.cfg` does and accept what that hides.
:::

:::did-not-show
These runs cover one batch of three items through a buffer of two, with no crashes, timeouts or second consumer. "No deadlock" means only that some step is always possible in this model; it says nothing about progress. The liveness runs assume the fairness in `FairSpec`, and `HaltingBuffer.live.cfg` turns deadlock checking off, so its pass says nothing about where it stops.
:::

## IN YOUR EDITOR

The four buffers are in `chapters/09-eventually/specs/`, each with a `.cfg` and, where it matters, a `.live.cfg`. Check this lesson's exercises with:

```sh
./tla check 09-05
```

The buffer with a guarded `Finished`:

{{output 09-eventually/specs/BoundedBuffer}}

## PRACTICE

**Warm-up.** A printer that finishes its job is reported as a deadlock. Say where the printer may rest, and nowhere else. The course checks that two jammed printers are still reported.

**Core.** A client retries a request over a network that can lose it, and the retries can go on for ever. Write the liveness property, read the loop, then write down, as a bound in the model, the assumption about the network that makes the property hold.

**Stretch.** A launch countdown with holds, from a skeleton, including both cfgs.

Before the Core, decide: when TLC shows you the loop, is it a bug in the client, or a fact about the network that the requirement has to assume away?

:::exercises

## EXPLAIN IT

Open `NOTES.md` and answer the three prompts under 09-05, about the Core exercise.

```text
What I built, and why it is correct:
Which assumption, if false, breaks it:
What TLC did not check here:
```

Compare your answers with "09-05 check your explanation" in `HINTS.md`.

## CARDS

```card
id: 09-05-a
q: A spec deadlocks in its goal state. Can it still satisfy a liveness property such as <>Done?
a: Yes. A deadlock is about what can happen next in one state; <>Done is about what has happened in a behavior. A behavior that reaches Done and then stutters there for ever satisfies it, as HaltingBuffer does with deadlock checking off.
```

```card
id: 09-05-b
q: A spec never deadlocks and has WF_vars(Next). Can a liveness property still fail? How would the trace end?
a: Yes, with a loop: the system keeps taking steps that never reach the goal. The trace ends with "back to state k".
```
