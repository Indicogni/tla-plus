---
id: 12-01
title: Inside TLC
minutes: 42
track: core
lab: none
recall: [03-04-a, 09-04-b, 10-01-b]
skills: [evidence]
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->

## RECALL

One card from 03-04 on generated versus distinct states, one from chapter 09 on a liveness trace that ends in stuttering, and one from chapter 10 on what weak fairness takes away from a hostile scheduler. This lesson opens TLC up and shows where each of those three comes from.

## COMMIT

This chapter's running example is two-phase commit, `specs/TwoPhaseCommit.tla`. One coordinator, a set of participants, one transaction. Each participant votes yes or gives up; the coordinator commits only with a yes from everyone, and may abort at any time before that. The requirement `Consistent` says no participant commits while another aborts. The liveness property `Termination` says every participant eventually learns the outcome.

The folder has two cfgs for the same model with three participants. `TwoPhaseCommit.n3.cfg` checks `TypeOK` and `Consistent` against `Spec`. `TwoPhaseCommit.live.cfg` checks `Termination` against `FairSpec`, which is `Spec` plus weak fairness on `Next`.

```commit
id: a
kind: choice
prompt: The safety cfg and the liveness cfg of TwoPhaseCommit use the same three participants. Compared with the safety run, how many distinct states will the liveness run report?
choice: x | The same number. | correct
choice: y | More: a liveness check also has to store the loops it searches. | misc=liveness-adds-states
choice: z | Fewer: fairness rules out the behaviors that stall, so their states go too. | misc=fairness-changes-states
feedback: y | It does search loops, and it does use more memory for that. But "distinct states" counts the states of the system, and the two runs reach the same ones. The extra work is done on top of the same graph.
feedback: z | Fairness never removes a state. It rules out infinite behaviors that stall forever, and every state on them is still reachable by some fair behavior. Chapter 10 met this with FairLock.
```

```commit
id: b
kind: choice
prompt: TLC does not store each state it has seen. It stores a fingerprint, a 64-bit hash of the state. What can go wrong because of that?
choice: x | Nothing: a hash of the whole state identifies it exactly, so two different states never share one. | misc=fingerprint-is-exact
choice: y | Two different states may share a fingerprint; TLC then never explores one of them and may miss a violation. | correct
choice: z | Two different states may share a fingerprint; TLC may then report a violation in a state no behavior reaches. | misc=fingerprint-invents-violation
feedback: x | Many different states map to each hash value, so two reachable states can collide; the odds grow with the number of states found and the number generated. For the models in this course they are tiny but never zero, so TLC prints an estimate rather than ignoring them.
feedback: z | A collision makes TLC believe it has already seen a state it has not. The effect is a state it never explores, so the risk runs the other way: a violation missed, never one invented.
```

## LAB

```sh
./tla check chapters/12-state-space-and-evidence/specs/TwoPhaseCommit.n3.cfg
./tla check chapters/12-state-space-and-evidence/specs/TwoPhaseCommit.live.cfg
```

:::expected 12-state-space-and-evidence/specs/TwoPhaseCommit.n3

:::expected 12-state-space-and-evidence/specs/TwoPhaseCommit.live

:::reveal a
The same: {{fact 12-state-space-and-evidence/specs/TwoPhaseCommit.n3 distinct}} distinct states in the safety run and {{fact 12-state-space-and-evidence/specs/TwoPhaseCommit.live distinct}} in the liveness run, with the same generated count and the same depth. Both runs build the same state graph. The liveness run then does a second job on that graph, and the summary line does not count it.
:::

:::reveal b
Two states can collide. TLC keeps one fingerprint per distinct state; if a new state's fingerprint is already in the set, TLC treats the state as seen and never explores it. When a breadth-first run finishes without finding an error, the end of its raw log estimates the probability that this happened. A run that stops at a violation, and a simulation run, print no estimate. For this course's models the estimate is tiny, but it is never zero, and a good claim says the search was "fingerprint-based".
:::

## REASON

If you picked "more", you had the right instinct about cost and the wrong idea about where the cost lands. Let us build TLC from its parts.

TLC has two data structures. The first is a **set of fingerprints**: one short, fixed-size hash for each distinct state it has found. The second is a **queue** of states it has found but not yet explored. It starts by computing every initial state, checking the invariants in each, and putting them on the queue. Then it repeats one move until the queue is empty: take the state at the front, compute every successor allowed by `Next`, and for each successor, compute its fingerprint and look it up in the set. If it is new, TLC adds it to the set, checks the invariants in the state, and puts the state at the back of the queue. A known one is dropped unchecked. Remember that order; 12-03 depends on it.

That loop is **breadth-first search**. Every state one step from the start is explored before any state two steps away.

:::fold Write something before opening: why does breadth-first search with one worker always print a shortest counterexample to an invariant?
Because the states come off the queue in order of distance from the start. The first state that breaks an invariant is found while TLC is expanding the level immediately before it, so no state that breaks it can be closer. TLC also records, for each new state, the fingerprint of the state it was found from, so it can walk back to the start and rebuild the trace by re-running the steps. With several workers the levels overlap, and the course runs one worker for exactly this reason.
:::

Now the counts make sense. "States generated" is every successor TLC computed, the known ones included. "Distinct states" is the size of the fingerprint set. "Depth" is the number of levels. A fingerprint is much smaller than a state, which is why TLC can remember millions of them; the queue holds whole states, and TLC moves it to disk when it grows.

<!-- lint-allow: number reason=64-bit is the width of TLC's fingerprint, not a count of states -->
:::tlc src=chapters/12-state-space-and-evidence/specs/TwoPhaseCommit.n3.cfg
TLC identifies a state by a fingerprint, a 64-bit hash of the values of all its variables. Two different states with the same fingerprint count as one, and the second is never explored. A breadth-first run that finishes without an error ends its raw log with TLC's estimate of the probability that such a collision happened; a run stopped by a violation, and a simulation run, print none.
:::

An invariant fits this loop perfectly: it is a claim about one state, so TLC checks it the moment it computes the state, and stops at the first failure.

`Termination` does not fit. It is a claim about infinite behaviors, and chapter 09 showed what refutes one: a lasso, a path that ends in a loop of states in which the property never comes true. You cannot see a loop from one state. TLC needs the graph's edges as well as its nodes.

:::fold Write something before opening: why can't the liveness check stop at the first bad state, the way the invariant check does?
There is no bad state. Every state on a stuttering lasso of the starter in 12-01-ex1 is a perfectly good state; what is wrong is staying there for ever. Whether some fair behavior stays for ever depends on which states loop back to which, and on which actions are enabled around the loop. That is a property of the whole graph.
:::

So a liveness check has two phases. The first is the same breadth-first search, building the same graph, which is why the numbers in the summary line agree. While it builds the graph, TLC also records the edges. Then it combines the graph with, when the property needs one, a small automaton for the negation of the property, called a tableau, and searches the combination for a loop that is fair and never satisfies the property. That second phase is what the summary line leaves out. Your raw log shows where the final search starts: a line beginning "Checking temporal properties for the complete state space". On a model big enough to run past a progress report, TLC also searches the graph built so far at each report ("for the current state space"); this course's models finish too soon for that.

:::lying
The liveness run reports exactly the same distinct count, generated count and depth as the safety run. It looks as if checking `Termination` cost nothing. Before you read on, predict where the extra work went and how you would see it.
:::

:::fold Write something before opening: if the numbers are the same, what did the liveness check pay for?
Memory for the edges, and time for the second phase, which grows with the graph times the tableau. On a model with millions of states it can be the difference between minutes and hours, and a liveness check can run out of memory where the safety check of the same model finishes. The summary counts states; the cost of liveness is in what TLC does with them afterwards.
:::

That cost is the practical reason for the rule you have followed since chapter 09: **safety and liveness go in separate cfgs.** The safety cfg can be fast. It can use the reductions of 12-02 and 12-03, and it reports a broken invariant without waiting for a loop search. The liveness cfg is slower, uses fewer reductions, and carries the fairness the property needs. Fairness belongs there only: in the safety cfg it changes no invariant result, only the reader's idea of what was assumed.

The worked example is the pair you ran. TLC found no violation of `TypeOK` or `Consistent` in the model with three participants, with every action firing and `AllCommitted` reached; and it found no violation of `Termination` in the same model under weak fairness on `Next`.

:::did-not-show
These runs checked one model: three participants, one transaction, a network that never loses a message. The liveness result holds under weak fairness on `Next`; without it, `Termination` fails. Fingerprinting leaves a tiny chance that a state was never explored, which TLC estimates at the end of both raw logs, because both runs finished without an error. Nothing here says how the search scales, or how long it takes on your machine.
:::

## IN YOUR EDITOR

Check this lesson's exercises with:

```sh
./tla check 12-01
```

Then open the raw log of the liveness run and find the line that starts its second phase.

## PRACTICE

**Warm-up.** The liveness cfg of `TwoPhaseCommit` fails, because the spec it checks has no fairness. Add the fairness, and compare the safety run's numbers with the liveness run's.

**Core.** The task board needs a liveness property: every task in progress is eventually finished or dropped. You write the property and pick the specification its cfg checks, and the course's grader checks that your property fails without fairness.

:::exercises

## EXPLAIN IT

Open `NOTES.md` and answer the three prompts under 12-01, about the Core exercise.

```text
What I built, and why it is correct:
Which assumption, if false, breaks it:
What TLC did not check here:
```

Compare your answers with "12-01 check your explanation" in `HINTS.md`.

## CARDS

```card
id: 12-01-a
q: Why can TLC check an invariant the moment it computes a state, but not a liveness property?
a: An invariant is a claim about one state. A liveness property is refuted by a loop of states, so TLC needs the graph's edges and a second search over the whole graph.
```

```card
id: 12-01-b
q: An AI summary says "the liveness run reported the same distinct count as the safety run, so liveness checking is free here." Is it accurate?
a: No. Both runs build the same state graph, so the counts agree. The liveness check then searches that graph for fair loops, which costs memory and time the summary line does not show.
```
