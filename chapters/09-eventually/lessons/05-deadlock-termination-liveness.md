---
id: 09-05
title: Deadlock, termination, liveness
minutes: 45
track: essentials
lab: none
recall: [09-04-a, 03-05-b, 00-03-b]
skills: [counterexamples, evidence]
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->

## RECALL

One card from 09-04 (why a bare spec satisfies no liveness property), one from 03-05 (what `CHECK_DEADLOCK FALSE` changes), and one from 00-03 (the difference between a TLC error and a violation). Three kinds of report; today adds a fourth word to keep apart from them.

## COMMIT

Two teammates' copies of `specs/BoundedBuffer.tla`, each differing in one marked place. `HaltingBuffer` has no `Finished` disjunct in `Next`. `StuckBuffer` has an off-by-one: the producer stops one item short of the batch. Each is checked with the same safety cfg, deadlock checking on, and TLC reports `deadlock reached` for both.

```commit
id: a
kind: choice
prompt: Both runs report a deadlock. Which of the two buffers has a bug?
choice: x | Both. A deadlock is a state the system cannot leave, and that is always a bug. | misc=deadlock-means-bug
choice: y | Only StuckBuffer. HaltingBuffer stops exactly where the batch is done, which is where it should stop. | correct
choice: z | Neither. TLC reports a deadlock for every spec that finishes. | misc=deadlock-means-bug
feedback: x | A batch job that has moved every item has nothing left to do. Being unable to leave that state is the point of finishing. Look at where each trace stops before you call it a bug.
feedback: z | It reports one for every spec that finishes without saying so. StuckBuffer has not finished: an item is still owed. Same report, different story.
```

A third copy, `FussyBuffer`, adds a consumer that inspects items: an item that fails inspection goes back into the buffer. Its spec has the fairness assumption from 09-04, and its safety cfg, deadlock checking on, finds no violation.

```commit
id: b
kind: choice
prompt: FussyBuffer.live.cfg checks EventuallyDone against the fair spec. What does TLC report?
choice: x | No violation: there is no deadlock, and fairness keeps the buffer moving. | misc=busy-means-live
choice: y | A violation with a loop: taking an item and returning it can repeat for ever. | correct
choice: z | A violation that stutters: fairness does not cover the new action. | misc=fairness-defs-vague
feedback: x | Moving is not finishing. Fairness rules out stopping; it does not rule out going round in circles, and "take, return, take, return" never stops.
feedback: z | WF_vars(Next) covers every step of Next, the new one included. That is why the buffer cannot stop: the counterexample has to keep moving, so it loops.
```

## LAB

Five runs, one buffer each, in the order of the table in REASON:

```sh
./tla check chapters/09-eventually/specs/BoundedBuffer.cfg
./tla check chapters/09-eventually/specs/HaltingBuffer.cfg
./tla check chapters/09-eventually/specs/StuckBuffer.cfg
./tla check chapters/09-eventually/specs/FussyBuffer.cfg
./tla check chapters/09-eventually/specs/FussyBuffer.live.cfg
```

The two deadlocks:

:::expected 09-eventually/specs/HaltingBuffer

:::expected 09-eventually/specs/StuckBuffer

:::reveal a
Only `StuckBuffer`. Compare the last states. `HaltingBuffer`'s trace of {{fact 09-eventually/specs/HaltingBuffer trace_states}} states ends with every item taken: the batch is done, and there is nothing left to do. `StuckBuffer`'s trace of {{fact 09-eventually/specs/StuckBuffer trace_states}} states ends with the buffer empty and the batch not done: the consumer waits for an item the producer will never make. TLC reports both the same way, because it cannot know which stop you meant.
:::

:::reveal b
A violation, shown as a lasso of {{fact 09-eventually/specs/FussyBuffer.live trace_states}} states: the loop takes an item and returns it, and goes round again. The safety run of the same buffer reports no violation and no deadlock in {{fact 09-eventually/specs/FussyBuffer distinct}} distinct states. A system can be busy for ever and never finish.
:::

## REASON

If you called both deadlocks bugs, you treated a TLC report as a verdict on the design. It is a question: "the system cannot take another step here; did you mean that?" You are the only one who can answer it.

Three words get mixed up, and each names something different.

- **Deadlock** is a TLC report: a reachable state in which no `Next` step is possible. It is not part of the logic: the behavior stutters there for ever. TLC checks for it by default, because an unexpected stop is so often a bug. Chapter 06 met it as a stuck mutex.
- **Termination** is a design intent: the system reached the state where its work is done. In TLA+ a terminated behavior stutters for ever in its final state (chapter 01). TLC cannot tell that from a deadlock unless the spec says so.
- **Liveness** is a property you write: something good eventually happens. It is checked only if a cfg names it.

:::fold Write something before opening: BoundedBuffer has a Finished disjunct and does not deadlock. What exactly does Finished tell TLC?
That a stuttering step is a `Next` step in one kind of state: where `Done` holds. TLC's deadlock check asks whether some `Next` step is possible; at `Done`, `Finished` is. Everywhere else it is not, so a stop before `Done` is still reported. The guard is the whole point. PlusCal's translator writes the same disjunct for you and calls it `Terminating` (chapter 07).
:::

Now put the four buffers side by side. The safety cfg keeps deadlock checking on; the liveness cfg uses the fair spec.

| Buffer | Deadlock check | `<>Done` |
|---|---|---|
| `BoundedBuffer` | {{fact 09-eventually/specs/BoundedBuffer verdict}} | {{fact 09-eventually/specs/BoundedBuffer.live verdict}} |
| `HaltingBuffer` | {{fact 09-eventually/specs/HaltingBuffer verdict}} | {{fact 09-eventually/specs/HaltingBuffer.live verdict}} |
| `StuckBuffer` | {{fact 09-eventually/specs/StuckBuffer verdict}} | {{fact 09-eventually/specs/StuckBuffer.live verdict}} |
| `FussyBuffer` | {{fact 09-eventually/specs/FussyBuffer verdict}} | {{fact 09-eventually/specs/FussyBuffer.live verdict}} |

Every combination you might have assumed impossible is in that table. `HaltingBuffer` deadlocks and is live: it reaches `Done` and stops there. Its liveness cfg turns deadlock checking off to get that answer, and its comment says what else the switch would hide. `FussyBuffer` never deadlocks and is not live. `StuckBuffer`'s liveness run does not even reach the property: TLC stops at the first deadlock it meets while exploring, and on a model this small that is before any liveness check runs.

:::fold Write something before opening: could an invariant have caught StuckBuffer, instead of the deadlock check?
Not an invariant over the values of `buf`, `made` and `taken` alone. Look at the last state of its trace: the buffer empty, two items made and two taken. The working `BoundedBuffer` passes through a state with exactly the same values, one step before the producer makes the last item, so no predicate over those values can tell the two apart. What differs is what can happen next: in the working buffer a `Put` follows, and in the stuck one nothing does. A state predicate can say that too: `Done \/ ENABLED Next` is a legal invariant, it catches `StuckBuffer`, and it is in effect what the deadlock check is (TLC evaluates `ENABLED` by looking for a successor). Liveness is different again: it judges whole behaviors, which no state predicate can do.
:::

:::math src=chapters/09-eventually/specs/FussyBuffer.tla
No deadlock means: from every reachable state, some `Next` step is possible. Liveness means: every behavior allowed by `Spec` eventually does the good thing. A behavior can take a `Next` step in every state and never do it. Under `WF_vars(Next)` a counterexample to `<>Done` cannot stop in a state where a real step is possible. In a finite model, it must therefore either reach a deadlock or loop. A loop that avoids the goal, with steps all the way round, is often called a livelock.
:::

So read the end of a failing liveness trace like this, starting from `./tla`'s summary line. `then stuttering forever` in a state where a step is possible: an assumption is missing (09-04). `then stuttering forever` in a state where none is: a deadlock, which the safety cfg should already have reported. `looping back to state k`, with `back to state k` as the trace's last line: a loop, and the bug is in the loop.

The same reading works on claims an AI writes or summarises. Say an assistant builds you an agent that retries a failed tool call "until it succeeds", and calls the result "eventually consistent". Write the claim as a liveness property and model the retry. With no fairness, TLC answers with a stutter in a state where the retry is enabled: the assumption from 09-04 is missing. With fairness and a tool that may fail every time, it answers with a loop of call and fail, the flaky network of this lesson's Core. Neither trace is a bug in the retry code. Each names an assumption the claim left out, and the shape of the trace tells you which one.

:::tlc src=chapters/09-eventually/specs/BoundedBuffer.tla
A `Finished` disjunct needs a guard. `Finished == UNCHANGED vars`, with no condition, is a `Next` step in every state, so TLC never reports a deadlock again, including the ones that are bugs. It is `CHECK_DEADLOCK FALSE` written inside the spec, where a reviewer is less likely to look. This chapter's review is about exactly that.
:::

:::lying
**TLC says:** `deadlock reached` in `HaltingBuffer`, after a trace in which the producer made every item and the consumer took every item.

**Predict before you read on:** the buffer did everything right. Why is TLC complaining?

**What is going on:** TLC is not complaining about the buffer. It is asking whether you meant to stop. Without a `Finished` disjunct, the spec does not say that `Done` is the intended end, so TLC treats the stop like any other. The answer is not `CHECK_DEADLOCK FALSE`, which would also silence `StuckBuffer`. It is a guarded `Finished` step that says where stopping is allowed.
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
q: TLC reports "deadlock reached". Is the spec wrong?
a: Not necessarily. Deadlock means no Next step is possible. If that state is the intended end, add a guarded Finished disjunct (Done /\ UNCHANGED vars); if not, it is a bug.
```

```card
id: 09-05-b
q: A spec never deadlocks and has WF_vars(Next). Can a liveness property still fail? How would the trace end?
a: Yes, with a loop: the system keeps taking steps that never reach the goal. The trace ends with "back to state k".
```
