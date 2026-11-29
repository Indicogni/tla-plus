---
id: 90-01
title: Counting up
minutes: 10
track: core
lab: state-graph
lab_model: 90-selftest/specs/Counter
recall: []
skills: [counterexamples]
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->

## RECALL

No cards yet: this is the fixture's first lesson.

## COMMIT

```commit
id: a
kind: choice
prompt: TLC checks the counter with the invariant NeverMax. What will it report?
choice: x | No violation: the counter never gets to Max. | misc=assumes-impossible
choice: y | A violation, with a short trace that climbs to Max. | correct
choice: z | An error: NeverMax is not a state predicate. | misc=confuses-error-violation
feedback: x | Inc fires while count is below Max, so the state count = Max is one step away from count = Max - 1.
feedback: z | NeverMax mentions only unprimed variables, so it is a state predicate, which is what INVARIANT wants.
```

```commit
id: b
kind: number
prompt: How many distinct states will TLC report for Counter.cfg?
answer: {{fact 90-selftest/specs/Counter distinct}}
band: exact | Right: TLC counts each pair of values once, however many paths reach it.
band: close | Within 10 %: recount the states where count is at Max.
band: low | Under by more than half: you may have counted only one round of the counter. | misc=counts-one-round
band: high | More than double: you probably counted paths, not states. | misc=counts-paths-not-states
band: other | Draw the graph by hand for Max = 1 first, then scale up.
```

## LAB

:::expected 90-selftest/specs/Counter

## REASON

The counter's state is the pair of `count` and `resets`. TLC explores every reachable pair once.

## IN YOUR EDITOR

`./tla --root scripts/selftest check 90-01`

## PRACTICE

:::exercises

## EXPLAIN IT

Write the three answers in NOTES.md.

## CARDS

```card
id: 90-01-a
q: What does an INVARIANT line ask TLC to check?
a: That a state predicate holds in every reachable state.
```

```card
id: 90-01-b
q: Why does the counter's cfg set CHECK_DEADLOCK FALSE?
a: The counter stops on purpose after its last reset, and that final state is not a bug.
```
