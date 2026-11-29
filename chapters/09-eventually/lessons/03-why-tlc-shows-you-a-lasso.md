---
id: 09-03
title: Why TLC shows you a lasso
minutes: 44
track: essentials
lab: none
recall: [09-02-a, 09-01-b, 03-05-a]
skills: [counterexamples, evidence]
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->

## RECALL

One card from 09-02 (where a predicate must hold on a lasso), one from 09-01 (bounded response is safety), and one from 03-05 (a pass covers only what the cfg names). The last one returns today in a sharper form.

## COMMIT

A new spec: `specs/Elevator.tla`. One lift car on floors 1 to `Floors`, with a call button on each floor. Calls wait in a queue and the car serves the oldest one first, one floor per step. The safety cfg, `Elevator.cfg`, checks invariants; the liveness cfg, `Elevator.live.cfg`, checks `EveryCallAnswered`, which says that every waiting floor stops waiting, sooner or later.

A teammate wrote their own liveness cfg, `Elevator.trap.cfg`, before they had read 09-02. Its only check is `PROPERTY AllAnswered`, where:

```tla
AllAnswered == queue = << >>
```

```commit
id: a
kind: choice
prompt: TLC runs Elevator.trap.cfg, whose only check is PROPERTY AllAnswered, with AllAnswered == queue = << >>. What does it report?
choice: x | A violation: the first call puts a floor in the queue. | misc=property-without-box
choice: y | An error: a state predicate is not allowed after PROPERTY. | misc=confuses-error-violation
choice: z | No violation, plus a warning that the formula was checked in the initial state only. | correct
feedback: x | That is what INVARIANT AllAnswered would report. Under PROPERTY, a formula is a claim about a whole behavior, and a state predicate on its own is a claim about the behavior's first state. The queue is empty there.
feedback: y | TLC accepts it, and that is the trouble. It does warn, in one long line among the rest of the output. A cousin of this formula gets no warning at all; see REASON.
```

A second teammate changed one line, in `specs/NearestElevator.tla`: the car heads for the nearest waiting floor instead of the oldest call, "because that is what real lifts do". The safety cfg still passes.

```commit
id: b
kind: choice
prompt: NearestElevator.live.cfg checks EveryCallAnswered on the lift that heads for the nearest waiting floor. What does TLC print?
choice: x | A trace that ends in a state where the top floor has waited too long. | misc=liveness-trace-finite
choice: y | A stem, then a loop in which the top floor waits in every state. | correct
choice: z | No violation: every action fires and the car never stops moving. | misc=busy-means-live
feedback: x | "Too long" is a deadline, and the property has none. No finite trace can refute "sooner or later": the car might reach the top floor in the very next state.
feedback: z | Moving is not arriving. A car that shuttles for ever between two floors takes a step in every state and still never reaches the third.
```

## LAB

Four runs. The teammate's cfg, the nearest-first lift, the same lift judged by a formula you will meet in REASON, and the real lift:

```sh
./tla check chapters/09-eventually/specs/Elevator.trap.cfg
./tla check chapters/09-eventually/specs/NearestElevator.live.cfg
./tla check chapters/09-eventually/specs/NearestElevator.nobox.cfg
./tla check chapters/09-eventually/specs/Elevator.live.cfg
```

The nearest-first lift:

:::expected 09-eventually/specs/NearestElevator.live

:::reveal a
No violation, in {{fact 09-eventually/specs/Elevator.trap distinct}} distinct states, every action firing and both witnesses reached. In between sits a `TLC warning:` line saying that `AllAnswered` "is a state-level formula" used as a PROPERTY, and that such formulas "are only checked in the initial state". Nothing about the elevator was checked after its first state.
:::

:::reveal b
A lasso of {{fact 09-eventually/specs/NearestElevator.live trace_states}} states. The stem puts the top floor in the queue; the loop has the car go between the bottom two floors, answering new calls there, while the top floor waits in every state. A separate cfg, `NearestElevator.lower.cfg`, checks the same property for every floor but the top one and finds no violation: in this model, the top floor is the one that starves. REASON says why it is the top one.
:::

## REASON

If you expected a trace that ends, you were thinking of invariants, where the bad state is the end of the story. A liveness violation has no bad state. It has a bad *forever*, and TLC has to show you a forever on a finite screen.

:::fold Write something before opening: TLC's state graph for this lift is finite. Why must any infinite behavior in it revisit a state?
Count. The graph has a fixed number of distinct states, and an infinite behavior visits a state at every position. After as many steps as there are states, some state has come up twice. That is the pigeonhole principle.
:::

A revisited state alone does not give a counterexample: the first cycle a behavior closes may contain the good thing, and then repeating it satisfies the property. So TLC pairs each state with a node of a tableau, a small graph built from the negated property, and searches the product for a reachable cycle that breaks the property and respects the fairness in `Spec`. Such a cycle exists whenever any violation does. That is why a finite model that breaks a liveness property always has a counterexample shaped like a lasso: a stem from an initial state to the cycle, then the cycle repeated. TLC prints the stem and one turn of the loop. The `back to state` line is the knot.

Read a lasso from the loop backwards. A loop of real steps is the part that happens for ever, so start there. In the nearest-first lift, the loop is two floors trading calls; the stem only explains how the top floor got into the queue. Ask of the loop: what keeps the good thing from happening here? `Target` heads for the nearest waiting floor. At the bottom floor, the middle floor is nearer than the top one. At the middle floor, the bottom and top floors are equally near, and `CHOOSE` settles a tie the same way every time it meets it; TLC's choice is the bottom floor. So on every turn of the loop the top floor is either farther away or loses the tie. Which floor loses depends on how `CHOOSE` settles ties, which the spec does not pin down. What the spec does settle is that nothing in `Target` stops one floor from losing for ever.

Check the knot yourself, because it is the one line of the trace that shows no values. The last printed state has the car at the bottom floor, with the top floor and the bottom floor waiting. The closing step is `Arrive`: the car answers the bottom floor, which leaves only the top floor in the queue and the car where it was. That is exactly the state the `back to state` line names, every variable equal. Checking it by hand makes sure you read the loop TLC meant.

**The split.** From this chapter on, safety and liveness go in separate cfgs: `<Module>.cfg` for invariants, with deadlock checking on, and `<Module>.live.cfg` for temporal properties, where the spec has any. Here they are `Elevator.cfg` and `Elevator.live.cfg`. Three reasons:

- A temporal formula after `INVARIANT` is an error: TLC says it "is not a state predicate". A state predicate after `PROPERTY` is not an error, and that is worse.
- A liveness check searches the state graph for bad cycles, which is more work than checking invariants state by state. A safety check can stop at the first bad state. Kept apart, the cheap check stays cheap.
- A liveness verdict depends on the fairness assumption in `Spec`; a safety verdict does not, because fairness never changes which states can be reached (for weak or strong fairness on actions of `Next`, the only kind this course writes). Two cfgs keep the difference visible. Chapter 10 makes it precise.

:::math src=chapters/09-eventually/specs/Elevator.tla
A state predicate on its own is evaluated at the first state of the behavior. `AllAnswered` holds of every behavior of the lift, since every behavior starts with an empty queue. `P => <>Q` asks about P only in the first state: TLC checks the `<>Q` over the whole behavior, but the formula says "if P holds initially, then Q holds at some point". The requirement "whenever P, eventually Q" is `[](P => <>Q)`, which is `P ~> Q`.
:::

That last line is the trap with no warning. `NearestElevator.tla` defines `TopAnsweredNoBox == Waiting(Floors) => <>~Waiting(Floors)`. It is temporal, so TLC does not warn. It is about the first state, where nobody waits, so it is true of every behavior. `NearestElevator.nobox.cfg` checks it on the lift that starves the top floor and reports no violation. Put a `[]` in front, or write `~>`, and the same lift fails.

:::tlc src=chapters/09-eventually/specs/Elevator.trap.cfg
On the pinned TLC, a state predicate after `PROPERTY` produces a normal "no error" result and a warning that begins: "The formula AllAnswered is a state-level formula, but it was used as a PROPERTY (or PROPERTIES), where a temporal formula is typically expected. State-level formulas used as PROPERTY or PROPERTIES are only checked in the initial state." It goes on to suggest `INVARIANT AllAnswered` or a `[]` in front. `./tla` prints it on a line starting `TLC warning:`. Read every one.
:::

:::lying
**TLC says:** no violation of `PROPERTY AllAnswered` in the elevator, with every action firing. Its witness `TopWaitsBehindAnother` is reached: a state with two floors in the queue. So TLC has seen a state where `AllAnswered` is false, and still reports no violation of it.

**Predict before you read on:** which of the two results is wrong?

**What is going on:** neither. The witness is checked as an invariant, state by state. The property is a claim about each behavior, and a state predicate, taken as a claim about a behavior, speaks only of the first state. Both answers are correct answers to different questions. Only one of them is the question your teammate meant.
:::

:::did-not-show
The lift has three floors, no doors and no passengers, and calls cannot repeat while they wait. `EveryCallAnswered` passed under the assumption in `Spec`, `WF_vars(Next)`, which covers the people pressing buttons as well as the car: `Elevator.callers.cfg` checks that it makes them keep calling. The starvation lasso shows one way the nearest-first rule fails; it does not show how often, or whether a real lift with timers would ever take that loop.
:::

## IN YOUR EDITOR

The lifts are `chapters/09-eventually/specs/Elevator.tla` and `NearestElevator.tla`, each with a `.cfg` and a `.live.cfg`. Check this lesson's exercises with:

```sh
./tla check 09-03
```

The real lift's liveness run:

{{output 09-eventually/specs/Elevator.live}}

## PRACTICE

**Warm-up.** A teammate put a liveness formula in the safety cfg. Read TLC's error, and move the check to where it belongs.

**Core.** A garage door's requirement was written as `pressed => <>(door = "open")`. It passes, with no warning, on the real door and on a door whose motor stalls. Write it so that it passes on the real door, and on one where nobody has to press, and fails on two broken ones.

Before you start the Core, write down what `pressed => <>(door = "open")` claims about the first state of a behavior. Then look at `Init`.

:::exercises

## EXPLAIN IT

Open `NOTES.md` and answer the three prompts under 09-03, about the Core exercise.

```text
What I built, and why it is correct:
Which assumption, if false, breaks it:
What TLC did not check here:
```

Compare your answers with "09-03 check your explanation" in `HINTS.md`.

## CARDS

```card
id: 09-03-a
q: PROPERTY P, where P is a state predicate with no temporal operator. What does TLC check?
a: Only that P holds in the initial states. TLC warns about it. INVARIANT P, or PROPERTY []P, checks every reachable state.
```

```card
id: 09-03-b
q: An AI assistant summarises a run as "TLC found no violation of PROPERTY Responds, so every request gets a response." Here `Responds == req => <>resp`. Is the summary accurate?
a: No. With no `[]` in front, `Responds` is a claim about the first state only, and TLC gives no warning for it. The requirement is `req ~> resp`, which is `[](req => <>resp)`.
```
