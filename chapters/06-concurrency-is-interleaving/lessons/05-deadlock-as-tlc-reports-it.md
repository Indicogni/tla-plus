---
id: 06-05
title: Deadlock as TLC reports it
minutes: 43
track: essentials
lab: none
recall: [06-04-a, 03-05-b, 00-04-a]
skills: [counterexamples, evidence]
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->

## RECALL

One card from 06-04 on attempt 2's deadlock, one from chapter 03 on what `CHECK_DEADLOCK FALSE` changes, and one from chapter 00 on the question to ask of any piece of evidence.

## COMMIT

Every model in lessons 06-01 to 06-04 ends `Next` with a step called `Finished`:

```tla src=chapters/06-concurrency-is-interleaving/specs/CoarseBankTransfer.tla
Finished ==
    /\ \A t \in Transfers : pc[t] = "done"
    /\ UNCHANGED vars
```

It changes nothing. Time to find out what it is for. `specs/MCCoarseBankTransfer.tla` takes `CoarseBankTransfer`, which passed in 06-03, and removes `Finished` from `Next`. Nothing else changes.

```commit
id: a
kind: choice
prompt: CoarseBankTransfer passed. Without the Finished step, and nothing else changed, what does TLC report?
choice: x | No violation, as before: a step that changes nothing cannot matter. | misc=tlc-checks-only-logic
choice: y | A deadlock, in the state where both transfers are done. | correct
choice: z | A deadlock: the two transfers block each other halfway. | misc=deadlock-means-bug
feedback: x | In the logic you are right, and this lesson will show why. But TLC runs a check that is not in the formula. Ask what TLC sees in the state where both transfers are done.
feedback: z | Nothing in the coarse model waits for anything: every step that is not done can always go. Look for a state where no transfer has a step left at all.
```

`specs/LockedTransfer.tla` fixes 06-03's lost updates with a lock per account. A transfer takes its two locks one per step, payer first, moves the money in one step while it holds both, and releases both locks in one step. Its cfg also checks `LocksHeld`: a transfer that moves money holds both locks. It keeps `Finished`.

```commit
id: b
kind: choice
prompt: TLC checks LockedTransfer, deadlock checking on. What does it report?
choice: x | No error: the locks stop lost updates, and Finished marks the end. | misc=lock-fixes-everything
choice: y | A deadlock: each transfer holds one lock and waits for the other's. | correct
choice: z | A deadlock in the finished state, the same report as commit a. | misc=finished-still-reported
feedback: x | The locks do stop lost updates. Now play the first moves: one transfer locks "a", the other locks "b". What does each need next?
feedback: z | Finished is in Next here, so the finished state has a step and is never reported. A deadlock TLC reports in this model is a state where someone still has work to do.
```

## LAB

```sh
./tla check chapters/06-concurrency-is-interleaving/specs/MCCoarseBankTransfer.cfg
./tla check chapters/06-concurrency-is-interleaving/specs/LockedTransfer.cfg
```

Before you open the reveals, look at the last state of each trace. Where is each process, and does it have a step left that it is waiting to take?

:::expected 06-concurrency-is-interleaving/specs/MCCoarseBankTransfer

:::reveal a
A deadlock, after {{fact 06-concurrency-is-interleaving/specs/MCCoarseBankTransfer trace_states}} states. The last state has both transfers at `"done"` and the books balanced. Nothing went wrong; the run ended.
:::

:::expected 06-concurrency-is-interleaving/specs/LockedTransfer

:::reveal b
A deadlock, after {{fact 06-concurrency-is-interleaving/specs/LockedTransfer trace_states}} states. The transfer paying from `"a"` holds the lock on `"a"` and waits for `"b"`; the other holds `"b"` and waits for `"a"`. Neither can ever move.
:::

## REASON

If you picked "no violation" for commit a, you reasoned about the formula, and the formula agrees with you. TLC's report is about something else.

Write out what a spec says:

```tla src=chapters/06-concurrency-is-interleaving/specs/MCCoarseBankTransfer.tla
EndlessSpec == Init /\ [][EndlessNext]_vars
```

`[EndlessNext]_vars` allows two kinds of step: an `EndlessNext` step, or a step that leaves `vars` unchanged, a *stuttering* step. Stuttering is allowed in every state. So in the logic, no behavior ever gets stuck: when the transfers are done, the behavior goes on stuttering for ever, which is what chapter 01 said termination is.

:::math src=chapters/06-concurrency-is-interleaving/specs/MCCoarseBankTransfer.tla
With or without `Finished`, the two specs allow exactly the same behaviors: a `Finished` step changes nothing, so it is a stuttering step, and `[][Next]_vars` allows those already. So deadlock is not a property of the behaviors a spec allows. It depends on how `Next` is written: these two specs allow the same behaviors, and TLC reports a deadlock in only one. In the logic, freedom from deadlock would be a claim of its own: the state predicate `ENABLED Next` true in every reachable state.
:::

:::tlc src=chapters/06-concurrency-is-interleaving/specs/LockedTransfer.cfg
Deadlock is a check TLC adds by default. It reports a reachable state in which `Next` itself is not enabled. The stuttering that `[Next]_vars` adds does not count. A `Next` disjunct that happens to change nothing, like `Finished`, does count. TLC cannot tell a run that ended from a system that jammed: both are states where `Next` has nothing to offer.
:::

So TLC's deadlock report is a question, not a verdict: "the system can stop here; did you mean it to?" Lesson 03-05 met the question once. Here it comes in both of its forms. In commit a the answer is yes: done is done. In commit b the answer is no: two transfers with work left are frozen. TLC printed the same word for both.

Read a deadlock trace from the last state up. For each process, write where its `pc` is and what its next step waits for:

{{trace 06-concurrency-is-interleaving/specs/LockedTransfer}}

The transfer paying from `"a"` waits for `"b"`, which the other transfer holds; that one waits for `"a"`. A circle of waiting is a real deadlock. A state where every process is finished is an ending.

:::fold Write something before opening: the circle needs each transfer to hold one lock while it waits for another. Name two ways to break that.
Take both locks in one step, so that nobody ever holds one while waiting for the other. That is a coarser step, and 06-03 says what it costs: you must name the mechanism that really takes two locks at once. Or keep one lock per step and make every transfer take them in the same order. Then a transfer only ever waits for a lock later in the order than every lock it holds. Follow a chain of waiting: each lock in it comes later than the one before, so the chain can never come back to where it started. Lock ordering is the standard discipline.
:::

Why have a deadlock check at all, if the logic has no such idea? Many of the systems you will model, such as servers and workers, are not meant to stop, so a stuck state in them is a bug. A check that costs nothing and catches lock circles, missing branches and forgotten wake-ups is worth having on by default, even though it asks you a question every time a model is meant to end.

You have three ways to answer the report, and they are not equal:

| Answer | What TLC still reports |
|---|---|
| Fix the cause | everything |
| Add `Finished`, guarded by "everyone is done" | every stuck state except the intended end |
| `CHECK_DEADLOCK FALSE` | no stuck state at all |

:::fold Write something before opening: Finished and CHECK_DEADLOCK FALSE both silence the report in commit a. Why does the course always prefer Finished?
Because `Finished` says which state is the proper end, and only that one. `CHECK_DEADLOCK FALSE` says "no state is ever a problem", which also hides commit b's circle. One is a sentence about your system; the other is a sentence about TLC.
:::

Here is how bad the switch can look. A teammate saw commit a's report on an early version, added `CHECK_DEADLOCK FALSE`, and kept it when the locks arrived:

```sh
./tla check chapters/06-concurrency-is-interleaving/specs/LockedTransfer.masked.cfg
```

{{output 06-concurrency-is-interleaving/specs/LockedTransfer.masked}}

No violation, every action fired, the witness `AllDone` was reached, in {{fact 06-concurrency-is-interleaving/specs/LockedTransfer.masked distinct}} distinct states. Every green light chapter 03 taught you to ask for is on, and the model still freezes whenever each transfer takes its first lock before either takes its second. The default cfg's trace above shows how little that takes: {{fact 06-concurrency-is-interleaving/specs/LockedTransfer trace_states}} states, one first lock per transfer, and nothing else. The witness was reached by the runs that did not jam. The same move is easy to accept from a coding agent: one that "fixes" a deadlock report by adding `CHECK_DEADLOCK FALSE` has made a check pass by editing the check.

:::fold Write something before opening: which of chapter 03's three questions about a pass would have caught this?
The third: if deadlock checking is off, does the comment give a reason about the system? "TLC reports a deadlock when the transfers are finished" was true once. With `Finished` in the spec, the finished state is no longer a deadlock, so the switch can only hide something else.
:::

When you meet PlusCal next chapter, look at its translation for a step it adds on its own. Its job is the job `Finished` does here.

:::did-not-show
Two transfers, two accounts, these amounts. Deadlock checking finds states with no `Next` step; it does not find livelock, where processes keep stepping without progress, or starvation of one process. Lock timeouts and retries are abstracted away, and neither is a fix TLC checked.
:::

## IN YOUR EDITOR

The models are in `chapters/06-concurrency-is-interleaving/specs/`. Check this lesson's exercises with:

```sh
./tla check 06-05
```

The rule this course follows, from here to the last chapter: deadlock checking stays on. When a spec's processes are meant to stop, it says so with a guarded `Finished` step. A cfg that turns the check off needs a comment naming the system's reason, and the real deadlock that the switch would also hide. The one exception is a deliberate safety-only run, like 06-04's `FlagMutex.safety.cfg`, whose reason is about TLC: its comment names the deadlock it hides and the cfg that still reports it.

When your own model reports a deadlock, answer TLC's question in writing before you change anything. Either "this is the intended end", and a guarded `Finished` step now says so in the spec, or the name of the real bug you are about to fix. If you cannot write either sentence, you do not understand the stuck state yet. Read its trace from the last state up until you can.

## PRACTICE

**Warm-up.** The task board has lost its `Finished` step. Write it so that it marks the proper end and nothing else.

**Core.** Make `LockedTransfer` deadlock-free by changing the order in which transfers take their locks.

**Mixed** (off the core clock). The task board's rule, restated as a property of steps.

:::exercises

## EXPLAIN IT

Open `NOTES.md` and answer the three prompts under 06-05, about the Core exercise.

```text
What I built, and why it is correct:
Which assumption, if false, breaks it:
What TLC did not check here:
```

Compare your answers with "06-05 check your explanation" in `HINTS.md`.

## CARDS

```card
id: 06-05-a
q: Is deadlock part of what a TLA+ spec says?
a: No. Init /\ [][Next]_vars allows stuttering in every state, so no behavior is ever stuck. Deadlock is a check TLC adds: a reachable state where Next itself is not enabled. Two specs with the same behaviors can differ in whether TLC reports one, and it reports finished runs and jammed systems alike.
```

```card
id: 06-05-b
q: Why mark a proper end with a guarded Finished step rather than CHECK_DEADLOCK FALSE?
a: Finished silences the report only in the intended end state, so every other stuck state is still reported. CHECK_DEADLOCK FALSE hides them all.
```
