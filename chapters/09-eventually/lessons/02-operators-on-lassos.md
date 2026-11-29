---
id: 09-02
title: Operators on lassos
minutes: 44
track: essentials
lab: lasso
lab_model: 09-eventually/specs/Lighthouse.settles-on-north
recall: [09-01-a, 01-03-b, 03-03-a]
skills: [intent, counterexamples]
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->

## RECALL

One card from 09-01 (safety and liveness, precisely), one from chapter 01 (why a behavior never ends), and one from 03-03 (what a pass in zero states shows). Today's operators all talk about infinite behaviors; keep the second card in view.

## COMMIT

A new spec: `specs/Lighthouse.tla`. The lamp is switched on, warms up, and then the beam turns round the compass for ever: north, east, south, west, north again. Nothing else ever happens, and its `Spec` carries the same `WF_vars(Next)` assumption as the traffic light, so, apart from stuttering steps, the spec has exactly one behavior. `On` says the lamp is on; `North` says the beam points north.

Two operators to read before you predict. `[]P` is read "always P": P holds in every state of the behavior. `<>P` is read "eventually P": P holds in some state of it.

```commit
id: a
kind: choice
prompt: TLC checks `SettlesOnNorth == <>[](On /\ North)`, read "eventually always on and north". What does it report?
choice: x | No violation: the beam comes back to north for ever, so it is eventually always there. | misc=eventually-always-confused
choice: y | A violation, with a trace that loops: the beam never stays on north. | correct
choice: z | A violation, with a trace that ends in the first state where the beam has left north. | misc=liveness-trace-finite
feedback: x | "Comes back for ever" is []<>, read "always eventually": again and again. <>[] asks for more: from some point on, north in every state. A beam that keeps turning never gives you that point.
feedback: z | No finite trace can refute <>[]: after any finite stretch, the beam might settle on north for good in the next state. TLC has to show a whole behavior in which it never settles, and that takes a loop.
```

```commit
id: b
kind: choice
prompt: TLC checks AlwaysOn == []On as a PROPERTY. What does it report?
choice: x | A violation in the very first state: the lamp starts off. | correct
choice: y | No violation: once warm, the lamp stays on for ever, which is what "always" means. | misc=eventually-always-confused
choice: z | A violation, with a trace that loops, since temporal properties fail with loops. | misc=safety-liveness-vague
feedback: y | "Always" means every state, the first ones included. "Stays on from some point on" is <>[]On, which holds here. The two differ only in the stem, and that is where the lamp is off.
feedback: z | []On is a safety property: a single state with the lamp off refutes it, whatever comes after. A temporal operator does not make a property liveness; what it claims does.
```

## LAB

Six properties, each checked in its own cfg against the same lighthouse. The two you predicted:

```sh
./tla check chapters/09-eventually/specs/Lighthouse.settles-on-north.cfg
./tla check chapters/09-eventually/specs/Lighthouse.always-on.cfg
```

:::expected 09-eventually/specs/Lighthouse.settles-on-north

:::expected 09-eventually/specs/Lighthouse.always-on

:::lab lasso model=09-eventually/specs/Lighthouse.settles-on-north caption="What you're looking at: the lighthouse's whole state graph, which is also its one behavior. Find the stem and the loop, then judge each formula in the REASON table against them."
:::

The other four, `eventually-on`, `north-again-and-again`, `stays-on` and `east-leads-to-north`, run the same way. Predict each verdict before you run it, using the table in REASON.

:::reveal a
A violation, shown as a lasso of {{fact 09-eventually/specs/Lighthouse.settles-on-north trace_states}} states that loops back to an earlier one. The loop is the sweep: north, east, south, west, and back. `On /\ North` is true in one state of the loop and false in the other three, so it is true again and again but never for good.
:::

:::reveal b
A violation in the first state: `./tla` reports a trace of {{fact 09-eventually/specs/Lighthouse.always-on trace_states}} state. Notice the wording: TLC's own line is `Invariant On is violated by the initial state`, and `./tla` reports `invariant On violated`. TLC turned your `PROPERTY []On` into the invariant `On`, which is exactly what `[]P` means for a state predicate `P`, and checked it the way it checks every invariant, state by state.
:::

## REASON

If you said `<>[]` holds because north keeps coming back, you swapped two words, an easy swap to make. The cure is a picture.

Every liveness counterexample TLC prints is a **lasso**: a stem of states, then a loop of states that repeats for ever. A stutter is a loop of one unchanged state. The lighthouse's one behavior is a lasso too. Here it is, as TLC printed it for `SettlesOnNorth`:

{{trace 09-eventually/specs/Lighthouse.settles-on-north}}

The stem is the switch-on and the warm-up. The loop is the sweep, and "back to state" closes it. Now every operator becomes a question about where in the lasso a predicate holds.

| Formula | Read | True on a lasso when |
|---|---|---|
| `P` | P | P holds in the first state |
| `[]P` | always P | P holds in every state, stem and loop |
| `<>P` | eventually P | P holds in some state, stem or loop |
| `[]<>P` | always eventually P | P holds in at least one state of the loop |
| `<>[]P` | eventually always P | P holds in every state of the loop |
| `P ~> Q` | P leads to Q | every P state has a Q state at or after it |

:::fold Write something before opening: why does the stem not matter for []<>P and <>[]P?
The stem is visited once. The loop is visited for ever. "Again and again" can only be satisfied by states that come round again, and those are the loop's. "From some point on" lets you choose the point, and the best choice is the start of the loop: everything before it is forgiven.
:::

The first row deserves a second look. A state predicate on its own, such as `On`, is a claim about a behavior too, but only about its first state. Hold on to that; it is the trap in lesson 09-03.

`P ~> Q` is the operator for requirements like "every request is answered". It is shorthand for `[](P => <>Q)`: always, if P holds now, Q holds now or later. On a lasso, a P in the loop needs a Q in the loop, because the P comes round again; a P in the stem can be answered anywhere later.

:::math src=chapters/09-eventually/specs/Lighthouse.tla
For a behavior `s1`, `s2`, `s3`, … and a state predicate P: `[]P` holds when P holds in every `si`; `<>P` is `~[]~P`, so it holds when P holds in some `si`. `[]<>P` holds when P holds for infinitely many i, and `<>[]P` when P holds for all i from some point on. `P ~> Q` is defined as `[](P => <>Q)`. Each formula is about the whole infinite behavior; the lasso is how a finite graph shows one.
:::

Now the whole table for the lighthouse, with the outcome of each of the six cfgs. `pass` means TLC found no violation; `property` means a temporal property was refuted, with a lasso; `violation` means an invariant was refuted.

| Property | Formula | Outcome |
|---|---|---|
| `AlwaysOn` | `[]On` | {{fact 09-eventually/specs/Lighthouse.always-on verdict}} |
| `EventuallyOn` | `<>On` | {{fact 09-eventually/specs/Lighthouse.eventually-on verdict}} |
| `NorthAgainAndAgain` | `[]<>(On /\ North)` | {{fact 09-eventually/specs/Lighthouse.north-again-and-again verdict}} |
| `SettlesOnNorth` | `<>[](On /\ North)` | {{fact 09-eventually/specs/Lighthouse.settles-on-north verdict}} |
| `StaysOn` | `<>[]On` | {{fact 09-eventually/specs/Lighthouse.stays-on verdict}} |
| `EastLeadsToNorth` | `(On /\ East) ~> (On /\ North)` | {{fact 09-eventually/specs/Lighthouse.east-leads-to-north verdict}} |

Read each row against the lasso until the verdict feels unsurprising. East is in the loop, and north follows it in the loop, so east leads to north. The lamp is on throughout the loop, so it stays on. It is off in the stem, so it is not always on.

:::fold Write something before opening: a lamp warms up, sweeps round a few times, then fails and stays dark for ever. Draw its lasso. Which of the six rows still hold?
The stem now holds everything interesting: the warm-up and every sweep. The loop is a single dark state that repeats. `EventuallyOn` still holds, because the lamp was on somewhere in the stem. `AlwaysOn`, `StaysOn`, `NorthAgainAndAgain` and `SettlesOnNorth` all fail: each asks something of the loop, and the loop is dark. `EastLeadsToNorth` depends on where the lamp dies. If its last lit state faces east, that east has no north after it, and the property fails. If it dies right after facing north, every east was followed by a north, and the property holds. Of the six rows, `~>` is the one that cares about the order of the states in the stem, not only about which states are in it.
:::

:::tlc src=chapters/09-eventually/specs/Lighthouse.settles-on-north.cfg
TLC checks a liveness property by searching the reachable state graph for a cycle in which the property fails, then printing the path to that cycle and the cycle itself. That is why its liveness counterexamples are lassos, and why, on models this small, it explores the whole state space before it reports one. A `PROPERTY []P`, where P is a state predicate, is a safety property; TLC checks it as the invariant P and reports it as one.
:::

:::lying
**TLC says:** `StaysOn == <>[]On` holds. Yet in the first state of every behavior of this spec, the lamp is off.

**Predict before you read on:** how can "the lamp stays on" pass when the lamp starts off?

**What is going on:** `<>[]` reads "eventually always". It asks for one point after which the lamp is on in every state, and it does not care what happens before that point. The warm-up is the stem; the lamp is on throughout the loop. If you wanted "on in every state", that is `[]On`, and TLC refutes it in the first state.
:::

:::did-not-show
These verdicts are about one behavior of one lighthouse, under the `WF_vars(Next)` assumption in its `Spec`. Real lamps fail, and real beams take time to turn; the model has no time, so "eventually" means at some later step, however late. A property that holds here says nothing about a lighthouse with a second, faulty lamp.
:::

## IN YOUR EDITOR

The lighthouse is `chapters/09-eventually/specs/Lighthouse.tla`; its six cfgs sit next to it. Check this lesson's exercises with:

```sh
./tla check 09-02
```

The run of `NorthAgainAndAgain`, which passes:

{{output 09-eventually/specs/Lighthouse.north-again-and-again}}

## PRACTICE

**Warm-up.** A harbour master's requirement was written with the operators the wrong way round. Change the operators, not the predicate, until it passes, and until a jammed beam the course supplies fails it.

**Core.** A dishwasher program, and two lines from its product sheet. Write each one as a temporal formula, so that both pass on the real program, and each fails on at least one of the broken programs the course supplies.

Before the Core, draw each broken program as a lasso on paper and mark where your formula's predicate holds. The table above does the rest. Afterwards, reread the help desk's liveness half from 09-01-ex2, `\A k \in 1..Max : (asked >= k) ~> (answered >= k)`: a `\A` in front of `~>` says "leads to" of every question at once.

:::exercises

## EXPLAIN IT

Open `NOTES.md` and answer the three prompts under 09-02, about the Core exercise.

```text
What I built, and why it is correct:
Which assumption, if false, breaks it:
What TLC did not check here:
```

Compare your answers with "09-02 check your explanation" in `HINTS.md`.

## CARDS

```card
id: 09-02-a
q: On a lasso (a stem, then a loop), where must P hold for []<>P, and where for <>[]P?
a: []<>P: in at least one state of the loop. <>[]P: in every state of the loop. The stem does not matter to either.
```

```card
id: 09-02-b
q: What does P ~> Q abbreviate, and how is it read?
a: `[](P => <>Q)`, read "P leads to Q": whenever P holds, Q holds then or at some later state.
```
