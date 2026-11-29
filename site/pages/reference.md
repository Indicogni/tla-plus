<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->

## TLC OUTPUT

Every line quoted here was printed by the pinned TLC jar. Letters such as N stand for numbers that change from model to model; the course never asks you to remember them.

| TLC prints | What it means |
|---|---|
| `Model checking completed. No error has been found.` | TLC explored every reachable state of this one finite model and none broke a configured check. It says nothing about checks you did not configure, or about bigger models. |
| `N states generated, M distinct states found, K states left on queue.` | *Generated* counts every successor TLC computed, repeats included. *Distinct* counts the different states it found. *Left on queue* is work not yet done when TLC stopped, often because it found a violation. |
| `The depth of the complete state graph search is D.` | The number of breadth-first levels TLC explored, with the initial states as the first level. |
| `Error: Invariant NeverFive is violated.` | Some reachable state makes the invariant false. The trace that follows leads to that state. |
| `Error: Temporal property Reach was violated.` | Some behavior allowed by the spec breaks the property. The counterexample is usually a lasso. |
| `State 1: <Initial predicate>` | The first state of a trace. TLC numbers states from 1. <!-- lint-allow: number reason=TLC numbering convention, not a model result --> |
| `Back to state 2: <Wrap ...>` | The end of a lasso: the action named here leads back to an earlier state, and the behavior loops from there forever. |
| `State 6: Stuttering` | The end of a lasso in which the behavior stops changing and repeats its last state forever. |
| `Error: Deadlock reached.` | A reachable state in which no `Next` step is possible. Deadlock is a report TLC makes, not part of the logic: a stuttering step is always allowed. |
| `Error: Successor state is not completely specified by action Bad of the next-state relation. The following variable is not defined: y.` | An action did not say what the named variable becomes. In the math it could become anything; TLC refuses to guess. |
| `Error: The constant parameter Big is not assigned a value by the configuration file.` | The module declares a constant that the `.cfg` never sets. |
| `[] followed by action not of form [A]_v.` | SANY rejects a box applied to an action without a subscript. |

## EVIDENCE

This table is the one canonical source for what each kind of evidence covers. Every "What this run did not show" box in the course draws on it.

| Method | What it covers | Bound it leaves |
|---|---|---|
| TLC BFS | every reachable state of one finite model | constants, constraints, symmetry |
| TLC simulation | sampled behaviors | coverage (unknown) |
| Apalache | symbolic, bounded | behavior length, data types |
| TLAPS | unbounded proof of what is stated | none in the claim, but high effort and the spec may still be wrong |
| Trace validation | observed runs conform to the spec | only the runs and logged variables observed |
