---
id: 11-05
title: When no mapping exists
minutes: 45
track: core
lab: none
recall: [11-04-a, 10-03-a, 04-04-b]
skills: [abstraction, intent]
milestone: 5
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->

## RECALL

One card from 11-04 on reading a refinement trace, one from chapter 10 on the difference between weak and strong fairness, and one from chapter 04 on what the hour clock's check really covered. Fairness comes back in the second half of this lesson.

## COMMIT

A store keeps a primary and a lazily synced replica, `specs/LazyKV.tla`. A read may go to either copy, so it may return an old value. The product promise is `specs/LooseKV.tla`: "a read returns some value that was written to that key at some point, or `NoVal` if it was never written". To state "at some point", `LooseKV` keeps a variable `seen`: for each key, every value it has ever held. `LazyKV` keeps only current values.

`specs/MCLazyKV.tla` tries the obvious mapping: `seen` is whatever the two copies hold now, plus `NoVal`.

```commit
id: a
kind: choice
prompt: MCLazyKV's mapping fails. Could a cleverer expression over primary, replica and got serve as seen, so that the check passes?
choice: x | Yes: add the replica's old values to the set as well. | misc=mapping-always-exists
choice: y | Yes: map seen to every value, so any read is allowed. | misc=mapping-always-exists
choice: z | No: after two writes to one key with no sync and no read between them, the first value is in no variable at all. | correct
choice: w | Yes: add got to every key's set, so a value that was read is kept. | misc=mapping-always-exists
feedback: x | The replica holds one value per key, its current one. Once a key is written twice with no sync and no read between, the first value was never copied anywhere.
feedback: y | Then LooseKV's Init fails: before any write, seen must hold NoVal alone. And a write must add exactly the written value, so seen cannot jump.
feedback: w | got holds one value, from the last read, and only a read sets it. Write v1 and then v2 to one key with nobody reading, and v1 was never in got. A read records what it saw, not what was written.
```

The alternating bit protocol passed its safety refinement in 11-03. `ReliableChannel` also has a liveness half, `Liveness == WF_vars(Deliver)`: weak fairness on `Deliver`, which together with the safety part means that every message handed over is eventually delivered. `specs/MCAlternatingBit.live.cfg` checks `Chan!Liveness` on the protocol's `Spec`, with no fairness of its own.

```commit
id: b
kind: choice
prompt: The protocol refines ReliableChannel's safety part. What does TLC report for Chan!Liveness on the protocol's Spec, which has no fairness?
choice: x | No violation: the refinement carries the abstract fairness over. | misc=fairness-carries-over
choice: y | A violation: the protocol may stop after taking a message and never deliver it. | correct
choice: z | An error: fairness cannot be checked through a mapping. | misc=confuses-error-violation
feedback: x | WF_vars(Deliver) is part of ReliableChannel's FairSpec, a separate conjunct. The protocol's Spec says what steps may happen, never that any must. Nothing makes the receiver act.
feedback: z | Chan!Liveness is an ordinary temporal formula over the protocol's variables, with Pending substituted for q, and TLC checks it like any other PROPERTY. Inside WF, ENABLED is computed over the protocol's variables after the substitution; for Deliver it comes to Pending # << >>.
```

## LAB

```sh
./tla check chapters/11-refinement/specs/MCLazyKV.cfg
./tla check chapters/11-refinement/specs/HistoryLazyKV.cfg
./tla check chapters/11-refinement/specs/MCAlternatingBit.live.cfg
./tla check chapters/11-refinement/specs/MCAlternatingBit.fair.cfg
```

:::expected 11-refinement/specs/MCLazyKV

:::reveal a
No expression works. `MCLazyKV` fails after a trace of {{fact 11-refinement/specs/MCLazyKV trace_states}} states: two writes to one key, with different values. After the second, the first is gone from `primary`, from `replica` and from `got`. `HistoryLazyKV` adds one variable that remembers, and passes in {{fact 11-refinement/specs/HistoryLazyKV distinct}} distinct states with the shadow witness reached.
:::

:::reveal b
`ChanLiveness` is violated: a trace of {{fact 11-refinement/specs/MCAlternatingBit.live trace_states}} states, then stuttering forever. The sender takes the first message and nothing else ever happens. `MCAlternatingBit.fair.cfg` checks the same property on `FairSpec`, which adds the protocol's own fairness, a first attempt with weak fairness on sending and on receiving. It is still violated, this time with a lasso: a loop that repeats forever, not a stop. The Warm-up asks why, and changes one conjunct; with that change, the same check reports {{fact solutions/11-refinement/exercises/05-ex1-strong-enough/MCAlternatingBit.live verdict}}.
:::

## REASON

If you picked "yes", you assumed a mapping always exists if you are clever enough. Here is why none does. Take two runs of `LazyKV`. In the first, a client writes `v2` to key `k1`. In the second, it writes `v1` and then `v2`, with no sync between them. Both end in the same state: `primary[k1]` is `v2`, the replica is empty, and nothing was read. A mapping is a function of the state, so it must give `seen` the same value in both. But in the first run `seen[k1]` can only be `{NoVal, v2}`, and in the second it must also contain `v1`, because `LooseKV`'s `seen` never forgets. One state, two required answers. No expression exists.

:::fold Write something before opening: so is LazyKV wrong? Does it break the promise?
No. Every read returns `primary[k]` or `replica[k]`, and both were written at some point. By that argument the promise holds in every behavior of `LazyKV`; the history-variable check below confirms it only for two keys, two values and one reader. What fails is the proof technique: the information needed to *name* the abstract state was thrown away by the implementation, because the implementation never needed it. `LooseKV`'s `seen` is bookkeeping for the statement, not something any store keeps.
:::

The fix is an *auxiliary variable*: a variable added to the implementation purely so the mapping has something to point at. The simplest kind is a *history variable*, which records the past. `specs/HistoryLazyKV.tla` adds `written`, the set of values ever written to each key, updated only by writes:

```tla
HWrite(k, v) ==
    /\ Write(k, v)
    /\ written' = [written EXCEPT ![k] = @ \cup {v}]
```

and maps `seen <- written`. Now the check passes. But you changed the implementation to make it pass, and this chapter has spent four lessons warning you about exactly that. Why is this allowed?

:::fold Write something before opening: what rule must written obey so that a pass with it still tells you something about the original LazyKV?
It must not change what `LazyKV` can do. No guard reads it, no other variable's new value is computed from it, and every `LazyKV` step can still happen with some update to it. Then the behaviors of `HistoryLazyKV`, with `written` erased, are exactly the behaviors of `LazyKV`. A variable that blocked a step, or steered a choice, would be a design change smuggled in as bookkeeping.
:::

:::math src=chapters/11-refinement/specs/HistoryLazyKV.tla
`\EE x : F` is read "there exists a way to fill in x along the behavior such that F holds". It hides `x`. The real intent is `\EE seen : LooseKV!Spec`: some history of `seen` explains what the store does. TLC cannot check `\EE` directly. Adding a history variable to the implementation, and mapping `seen` to it, exhibits one such history. Hiding a history variable gives back the original spec, so the check covers `LazyKV` itself. Hiding works on the implementation side too. If `primary` is what `ReplicatedKV` shows the world, its spec with the rest hidden is `\EE net, busy, backup : Spec`; `KV!Spec` does not mention those variables, so checking `Spec => KV!Spec` is the same as checking the hidden version.
:::

:::lying
`written` changes no behavior of `LazyKV`. Yet TLC reports {{fact 11-refinement/specs/LazyKV distinct}} distinct states for `LazyKV` and {{fact 11-refinement/specs/HistoryLazyKV distinct}} for `HistoryLazyKV`. A variable that does nothing grew the state space. Predict why before you open the fold.
:::

:::fold Write something before opening: why does a variable that changes no behavior add states?
A state is a value for every variable. Two `LazyKV` states that look alike now can have different pasts, and `written` tells those pasts apart, so they become different states. That is the same split that made the mapping impossible: the history variable stores exactly the information the abstract spec needed and `LazyKV` discarded. The behaviors did not change. The states got more detailed.
:::

Sometimes the past is not enough. If the abstract spec makes a choice *earlier* than the implementation does, say an abstract read that fixes its answer when the request arrives while the real store decides later, no record of the past can say which choice the abstract spec made. Then you need a *prophecy variable*, which guesses the future and is checked when the future arrives. Lamport and Merz show how to write them in ordinary TLA+, but this course does not exercise them. When you meet a refinement that fails because the abstract side commits too early, you will know the name to look up.

The second COMMIT is about the other half of a spec. `Spec => Chan!Spec` covered safety because `Chan!Spec` has no fairness. Liveness does not come for free: the protocol's `Spec` permits stopping, so it cannot imply that anything is delivered. You check liveness through the mapping like any property, and you supply the implementation's own fairness, stated in its own terms: which of *its* actions must keep happening. The Warm-up asks which kind of fairness the receiver needs on a lossy channel.

:::tlc src=chapters/11-refinement/specs/MCAlternatingBit.fair.cfg
Liveness through a mapping is checked as `PROPERTY Chan!Liveness` (here named `ChanLiveness`) with `SPECIFICATION` pointing at a spec that includes the implementation's fairness. A liveness cfg is kept separate from the safety cfg, as from chapter 09 on. TLC's warning about a missing fairness constraint, printed with the stuttering trace of `MCAlternatingBit.live.cfg`, is right this time. With fairness that is present but too weak, as in `MCAlternatingBit.fair.cfg`, TLC prints a lasso, and reading which action is enabled in which state of the loop is your job.
:::

:::did-not-show
`HistoryLazyKV` was checked with two keys and two values, one reader, and no failures. The fairness check used three messages and channels of two, and assumed that a resend and a receive happen when the fairness says so; a real timer and a real network have to provide that. Nothing here checked a prophecy variable.
:::

## IN YOUR EDITOR

The store, the intent and both checks are in `chapters/11-refinement/specs/`. Check this lesson's exercises with:

```sh
./tla check 11-05
```

The history variable, passing:

{{output 11-refinement/specs/HistoryLazyKV}}

When a refinement check of your own fails and the trace shows two different pasts reaching one state, stop looking for a cleverer mapping. Add a history variable, update it in the actions that create the information, and check that no guard or other update reads it. Then write in the module comment what it records and why the mapping needs it, so a reviewer can confirm it changes nothing.

## PRACTICE

**Warm-up.** The protocol's fairness, written by someone who reached for weak fairness first. Make `Chan!Liveness` pass by changing only the receiver's fairness conjunct.

**Core.** A feature-flag client keeps only current values; the rollout promise talks about every value ever published. Add the history variable and the mapping.

:::exercises

## EXPLAIN IT

Open `NOTES.md` and answer the three prompts under 11-05, about the Core exercise.

```text
What I built, and why it is correct:
Which assumption, if false, breaks it:
What TLC did not check here:
```

Compare your answers with "11-05 check your explanation" in `HINTS.md`.

## YOUR SYSTEM

Milestone 5: the abstract spec your system should refine.

Keep this work in `my-system/`, in your private repository. Strip identifiers from anything you share, and do not paste proprietary designs, customer data, credentials or unreleased specs into a third-party AI tool without your organisation's approval. Prefer a local model for sensitive work.

1. Write the promise your system makes to its users in one sentence, with no mechanism in it. "A job submitted is run at most once and is eventually run" is a promise. "The worker takes a lease" is a mechanism.
2. Write that sentence as a module of its own, with only the variables the sentence mentions. Give it a witness that needs real work, such as "two jobs have run".
3. In a wrapper `MC<YourModule>.tla`, map each abstract variable to an expression over the model you built at milestones 2 to 4. Check the two halves of the abstract `Spec` as properties, with a witness on the shadow.
4. If the check fails, read the trace as in 11-04 and decide: is it the design, the mapping or the intent? If two pasts reach one state, add a history variable and say in a comment why it changes nothing.

Tick milestone 5 in `my-system/MILESTONES.md` when the refinement passes with the shadow witness reached, or when you have a trace that shows your design breaks its own promise. Then write in `my-system/DECISIONS.md` the constants, constraints and fairness the result depended on, the bounds column of the evidence table, so that nobody later quotes "it refines" without them.

## CARDS

```card
id: 11-05-a
q: When does no refinement mapping exist, and what do you add?
a: When two implementation states that are equal now need different abstract values because of their pasts: the implementation discarded information the abstract spec keeps. Add a history variable that records it, without letting any guard or update read it, and map to that.
```

```card
id: 11-05-b
q: An AI summary says "TLC confirms AlternatingBit refines ReliableChannel, so every message is eventually delivered." The cfg checked ChanInit and ChanStep on Spec. Is the summary accurate?
a: No. Those properties are the safety half. The protocol's Spec has no fairness and allows it to stop, so delivery was not checked; checking Chan!Liveness on Spec fails. It passes only on a spec that adds enough of the protocol's own fairness, and the summary should say which.
```
