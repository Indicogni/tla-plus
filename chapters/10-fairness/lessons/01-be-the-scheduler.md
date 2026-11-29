---
id: 10-01
title: Be the scheduler
minutes: 42
track: essentials
lab: scheduler
lab_model: 10-fairness/specs/FairLock.live
recall: [09-04-a, 09-02-a, 03-05-b]
skills: [hostile-env, counterexamples]
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->

## RECALL

One card from 09-04 on why doing nothing is a legal behavior, one from 09-02 on reading a lasso, and one from 03-05 on what `CHECK_DEADLOCK FALSE` changes. All three are about the same suspicion: a check that passes, or fails, for a reason other than the one you had in mind.

## COMMIT

This chapter will feel like TLC is lying to you. It isn't. That feeling is the lesson.

Two processes, `A` and `B`, share one lock. A process asks for the lock (`Request`), takes it when it is free (`Acquire`), and gives it back (`Release`). That is `specs/FairLock.tla`. The requirement is that nobody waits for ever:

```tla
NoStarvation == \A p \in Procs : (pc[p] = "waiting") ~> (pc[p] = "cs")
```

`~>` is read "leads to": whenever the left side is true, the right side is true then or at some later moment. The spec is the shape you know, `Spec == Init /\ [][Next]_vars`, with nothing added.

```commit
id: a
kind: choice
prompt: FairLock.live.cfg checks NoStarvation against Spec, which has no fairness. What does TLC report?
choice: x | No violation: every step a waiting process needs is always possible sooner or later. | misc=liveness-without-fairness
choice: y | A violation of NoStarvation, with a lasso. | correct
choice: z | A deadlock: two processes and one lock get stuck. | misc=deadlock-is-logic
feedback: x | Possible is not the same as bound to happen. Spec says what each step may do, and nothing about whether steps keep coming. A behavior that stops for good is one of the behaviors Spec allows.
feedback: z | FairLock never runs out of steps: whoever holds the lock can always release it, and an idle process can always ask. TLC finds no state without a successor. What it finds is a behavior that stops even though it could go on.
```

A teammate reads that counterexample and adds one conjunct: the system as a whole may not stop while some step is possible.

```tla
WFNextSpec == Spec /\ WF_vars(Next)
```

```commit
id: b
kind: choice
prompt: FairLock.wfnext.live.cfg checks NoStarvation against WFNextSpec. What does TLC report?
choice: x | No violation: the system can no longer stop, so every waiting process gets in. | misc=never-stops-is-live
choice: y | A violation: a lasso in which steps keep happening, and one process waits for ever. | correct
choice: z | A violation: the same kind of lasso as before, ending with nothing happening for ever. | misc=fairness-defs-vague
feedback: x | "The system never stops" and "every process gets in" sound alike and are not. The first is about the steps as a whole; the second is about one process's step. Play the lab with the no-stopping rule and see who moves.
feedback: z | That ending is exactly what the new conjunct forbids. In every reachable state some step is possible, so a behavior that stutters for ever from some point on breaks WF_vars(Next). The scheduler needs a different trick.
```

## LAB

:::lab scheduler model=10-fairness/specs/FairLock.live caption="What you're looking at: every state FairLock can reach and every step between them. You choose each step. Try to keep process B waiting for ever."
:::

You are the scheduler, and you are hostile. Play twice, and write your strategy down each time before you read on.

1. Keep `B` waiting for ever, any way you like.
2. Play again under one rule: you may never stop while some step is possible.

The lab also shows the verdicts TLC gave for each fairness assumption. Read only the "no fairness" one for now. Then run both checks:

```sh
./tla check chapters/10-fairness/specs/FairLock.live.cfg
./tla check chapters/10-fairness/specs/FairLock.wfnext.live.cfg
```

:::expected 10-fairness/specs/FairLock.live

:::reveal a
TLC reports that `NoStarvation` is violated and prints a lasso: {{fact 10-fairness/specs/FairLock.live trace_states}} states, then "nothing changes from here on, forever". It also prints its own warning that a stuttering counterexample "may be caused by the absence of a fairness constraint". The process waiting in the last state never gets the lock, because nothing ever happens again.
:::

:::reveal b
Still violated. This time the lasso has {{fact 10-fairness/specs/FairLock.wfnext.live trace_states}} states and loops back to an earlier one: every step in the loop is a real step, and one process waits through all of them. The other process asks, takes the lock, gives it back, and asks again. The system never stops. It never gets round to the waiting process.
:::

## REASON

If you picked "no violation" for the first question, you read "every step is possible" as "every step will happen". A spec is a formula that is true of the behaviors you allow. `Spec` allows every behavior that starts in `Init` and takes only `Next` steps or stuttering steps, including one that takes a few steps and then stutters for ever. Chapter 09 showed you that doing nothing is legal. Here it is again, with a lock.

Here is TLC's first lasso:

{{trace 10-fairness/specs/FairLock.live}}

:::math src=chapters/10-fairness/specs/FairLock.tla
`Init /\ [][Next]_vars` constrains each step and nothing else. Any behavior whose steps all satisfy `[Next]_vars` satisfies it, and a behavior that stutters for ever after some prefix is one of those. To rule such behaviors out you must add a conjunct about the infinite behavior as a whole. Such a conjunct is a *fairness* condition.
:::

So the scheduler has two weapons. In the lab you probably found both.

| Weapon | What the scheduler does | Ruled out by `WF_vars(Next)`? |
|---|---|---|
| Stop | After some point, takes no step at all | Yes |
| Favourites | Keeps choosing other steps, so the victim's step never comes | No |

`WF_vars(Next)` is the teammate's conjunct. `WF` stands for *weak fairness*; the next lesson takes it apart. For now, read it as the rule you played under in round two: if some `Next` step stays possible, such steps keep happening, infinitely often. Any `Next` step. The rule never says whose. A scheduler that runs whichever thread it likes, as long as it runs something, satisfies it. So does one that always picks the thread with the lowest number. Neither is what you meant by fair, and the formula did not say what you meant.

:::fold Write something before opening: in TLC's second lasso, which steps does the waiting process take inside the loop?
None. A waiting process has exactly one possible step, `Acquire`, and taking it would end its wait. So inside a loop that starves it, it never moves. Every step in the loop belongs to the other process, which goes round `Request`, `Acquire`, `Release`. That holds for any counterexample to `NoStarvation` under `WFNextSpec`, not only the one TLC printed: the starving process must wait in every state of the loop, and the rule forces the loop to contain real steps, so someone else has to take them.
:::

:::lying
`FairLock.wfnext.live.cfg` reports a starvation lasso in which the system never stops: every step in the loop is a real step. Isn't a system that never stops a live one? Predict before reading on.

It is live in exactly the sense you asked for. `WF_vars(Next)` is one conjunct about one action, `Next`, and `Next` keeps happening. `NoStarvation` asks for something per process. A promise about the whole cannot be cashed in by one part of it. TLC checked the formula you wrote; the formula was weaker than the sentence in your head.
:::

:::tlc src=chapters/10-fairness/specs/FairLock.live.cfg
For a temporal property, TLC searches the reachable state graph for an infinite behavior that the spec allows and the property forbids. It prints that behavior as a lasso: a stem from an initial state, then a loop. A loop of one state with a stuttering step is how `./tla` shows "nothing changes from here on, forever".
:::

What would it take to beat favouritism? A rule about one process's step, not about the system's. That rule is the next lesson. Notice where the evidence for it came from: not from reading the spec, but from losing to a hostile scheduler twice. Every fairness condition in this chapter is a cheat that you take away from the scheduler, one at a time, because you watched it win.

:::fold Write something before opening: in round two of the lab, could you starve B without ever letting B ask for the lock?
You could keep `B` idle for ever, but that is not starvation: `NoStarvation` only speaks about a process while it waits. An idle process is not owed anything. That is deliberate. Nothing in `FairLock` forces a process to want the lock, and no fairness in this chapter will either. Forcing users, clients or philosophers to act is a different kind of assumption, and lesson 10-04 shows what it can hide.
:::

:::did-not-show
TLC checked two processes and one lock, under two assumptions: no fairness, and weak fairness on `Next` as a whole. It did not check three processes, a lock with a queue, or what any real scheduler does. Each lasso is one counterexample, not a list of all of them. Nothing here is about time: "eventually" means at some later step, however many steps that takes.
:::

## IN YOUR EDITOR

The specs are in `chapters/10-fairness/specs/`. Check this lesson's exercises and the specs it uses with:

```sh
./tla check 10-01
```

The second run, with the system never allowed to stop:

{{output 10-fairness/specs/FairLock.wfnext.live}}

Read a liveness counterexample from the bottom. The last line says where the loop closes. The states from there down are the part that repeats for ever; everything above it is the stem that gets you there. Ask who moves inside the loop and who never does.

## PRACTICE

**Warm-up.** Write `NoStarvation` yourself and watch TLC refute it under `WFNextSpec`.

**Core.** Be the scheduler for real. Write your hostile strategy as an action, and let TLC confirm that it is legal under the no-stopping rule and that `B` starves.

:::exercises

## EXPLAIN IT

Open `NOTES.md` and answer the three prompts under 10-01, about the Core exercise.

```text
What I built, and why it is correct:
Which assumption, if false, breaks it:
What TLC did not check here:
```

Compare your answers with "10-01 check your explanation" in `HINTS.md`.

## CARDS

```card
id: 10-01-a
q: FairLock's Spec is Init /\ [][Next]_vars, with no fairness. Why can TLC show a behavior in which a waiting process never gets the lock, even though the lock is free?
a: Spec only constrains each step. A behavior that stops and stutters for ever satisfies it, so nothing forces the step the waiting process needs.
```

```card
id: 10-01-b
q: What does WF_vars(Next) take away from a hostile scheduler, and what does it leave?
a: It takes away stopping while some step is possible. It leaves favouritism: the scheduler can keep choosing other processes' steps for ever.
```
