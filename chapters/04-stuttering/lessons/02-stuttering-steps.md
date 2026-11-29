---
id: 04-02
title: Stuttering steps
minutes: 43
track: essentials
lab: none
recall: [04-01-a, 02-02-a, 01-03-b]
skills: [abstraction, intent]
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->

## RECALL

One card from 04-01 (unpacking `[Next]_vars`), one from chapter 02 (what an action says about a variable it never mentions), and one from chapter 01 (why every behavior is infinite). Keep the chapter 02 card in mind. It is the whole of today's lesson, seen from the other side.

## COMMIT

Two clocks, one question: is this a valid hour clock?

The first is `specs/GluedClock.tla`. Someone glued its hour hand at 12. It has the same variable `hr` and the same `Init` as `HourClock`, and its only action is

```tla
Stay ==
    /\ UNCHANGED hr
```

To ask the question, the module brings in `HourClock`'s spec under a prefix, and names it:

```tla
Hour == INSTANCE HourClock
HourSpec == Hour!Spec
```

`Hour!Spec` is `HourClock`'s `Spec`, with its `hr` read as this module's `hr`. The cfg lists `PROPERTY HourSpec`, which asks TLC: does every behavior of the glued clock satisfy the hour clock's spec?

```commit
id: a
kind: choice
prompt: TLC checks PROPERTY HourSpec on GluedClock. What does it report?
choice: x | A violation: an hour clock must move on, and this hand never does. | misc=may-is-must
choice: y | A deadlock: the hand can never move, so nothing can happen next. | misc=deadlock-is-logic
choice: z | No violation. | correct
feedback: x | Look for the word "must" in HourClock.tla. Init says where the hand starts. The box says which steps are allowed. Neither says that any step has to happen.
feedback: y | TLC reports a deadlock when a state has no Next step at all. Stay is a Next step: it leads from the state back to itself. And deadlock is TLC's own check on Next, not a verdict on HourSpec.
```

The second is the chapter's main spec, `specs/HourMinuteClock.tla`. It has `hr` and `min`. Its `TickMinute` moves the minute hand and leaves `hr` alone; its `TickHour` fires at minute 59, sets `min` back to 0 and moves the hour hand on. The cfg `HourMinuteClock.hourspec.cfg` checks the same `PROPERTY HourSpec`.

```commit
id: b
kind: choice
prompt: TLC checks PROPERTY HourSpec on HourMinuteClock. What does it report?
choice: x | No violation. | correct
choice: y | A violation on the first minute tick. A stuttering step of the hour clock changes nothing, and that step changes min. | misc=stutter-freezes-universe
choice: z | An error: HourClock has one variable and this module has two, so the specs cannot be compared. | misc=refinement-is-renaming
feedback: y | "Changes nothing" was too big a promise. Unpack HourClock's box and ask which variables it constrains.
feedback: z | INSTANCE matches HourClock's variable hr with this module's hr, by name. HourSpec is then an ordinary formula about this module's behaviors, and min is a variable it never mentions.
```

## LAB

```sh
./tla check chapters/04-stuttering/specs/GluedClock.cfg
./tla check chapters/04-stuttering/specs/HourMinuteClock.hourspec.cfg
```

:::expected 04-stuttering/specs/HourMinuteClock.hourspec

:::reveal a
No violation, in {{fact 04-stuttering/specs/GluedClock distinct}} distinct state. A glued hand is a valid hour clock. Its only behavior starts at `12` and stutters for ever, and `HourClock`'s spec allows exactly that: the first state satisfies `Init`, and every step leaves `hr` unchanged. The cfg names no witness, and its header says why: this model reaches nothing, on purpose.
:::

:::reveal b
No violation, in {{fact 04-stuttering/specs/HourMinuteClock.hourspec distinct}} distinct states, with both actions firing. Every `TickHour` step is an `Advance` step of the hour clock. Every `TickMinute` step leaves `hr` where it was, so to the hour clock it is a stuttering step, even though `min` changed.
:::

## REASON

If you expected a violation on the first minute tick, you gave stuttering a bigger meaning than it has. "A step that changes nothing" sounds as if the whole world freezes for a moment. Let us see what the formula says.

`HourClock`'s box is `[Advance]_vars` with `vars == << hr >>`. Unpacked:

```text
Advance \/ (<< hr >>' = << hr >>)
```

The second disjunct mentions one variable, `hr`. Recall the card from chapter 02: an action says nothing about a variable it does not mention. In the logic, such a variable may take any value at all. So the stuttering disjunct of the hour clock allows any step in which `hr` keeps its value, and says nothing about `min`, or the temperature in the room, or anything else in the universe.

:::fold Write something before opening: a minute tick takes min from 7 to 8 and leaves hr at 3. Which disjunct of the hour clock's box allows it?
The second. `hr` is the same before and after, so `<< hr >>' = << hr >>` is true of the step. `Advance` is false of it: it wants `hr' = 4`.
:::

So "stuttering" is always relative to a subscript. A stuttering step of `[Next]_v` is a step that leaves the variables in `v` unchanged. Variables outside `v` may do anything. A minute tick is a stuttering step of the hour clock. It is not a stuttering step of the minute clock, whose subscript is `<< hr, min >>`.

:::math src=chapters/04-stuttering/specs/HourMinuteClock.tla
`[A]_v` is `A \/ (v' = v)`. The formula constrains only the variables that occur in it. A behavior of `HourMinuteClock` satisfies `Hour!Spec` when its first state has `hr = 12` and each step either is an `Advance` step for `hr` or leaves `hr` unchanged. What `min` does is not part of the question.
:::

Why would anyone design a logic this way? Picture the alternative. If a stuttering step had to freeze every variable in the universe, the hour clock's spec would be a claim about the whole world: nothing else may ever change between two hours. No real system satisfies that, because something else always changes. Every spec would have to list every variable of every other part of the system, and you could never write a spec of one part and later put it inside a bigger one. Stuttering relative to a subscript lets a spec talk about its own variables and leave everyone else alone. That is the price of being able to compose specs, and it is a small one.

The glued clock shows the other side of the same coin. A formula of this shape says which steps are *allowed*. It never says that a step must happen. A clock that never moves, a server that never answers, a queue that never delivers: each one satisfies a spec of this shape, as long as it starts right and does nothing wrong. Everything in this chapter is a *safety* claim, "nothing bad happens", and after a correct start, doing nothing is always safe. That is not a flaw in the hour clock. It is a choice about what the spec promises, and later chapters add the other kind of promise on purpose, in a separate formula, so you can see exactly which assumption buys it.

:::fold Write something before opening: then how will you ever say "the clock keeps going"?
With a different kind of formula, one that talks about the whole infinite behavior: "eventually the hand moves", and fairness, which says that an action that stays possible, or keeps becoming possible, must eventually take a step that changes something. That is Part III, chapters 09 and 10. A spec's box will never say it.
:::

How did TLC check `HourSpec` at all? Look at `INSTANCE` once more. `Hour == INSTANCE HourClock` reads `HourClock.tla` and makes its definitions available under the prefix `Hour!`. Its variable `hr` is matched with the variable of the same name in this module. `Hour!Spec` is then a formula about this module's behaviors. `PROPERTY HourSpec` asks TLC to check that every behavior of `Spec` satisfies it. In logic, that is the implication `Spec => HourSpec` (read "`Spec` implies `HourSpec`"). Chapter 11 gives this a name, refinement, and lets the two specs have different variables. Here they share one, and that is all you need.

:::tlc src=chapters/04-stuttering/specs/HourMinuteClock.hourspec.cfg
A `PROPERTY` line can name a formula of the form `Init /\ [][A]_v` built from the module's variables. TLC checks it on every behavior of the cfg's `SPECIFICATION`: the initial part on each initial state, and the boxed action on each step of the state graph.
:::

One more consequence before you practise. When you write an action, the stuttering steps of the whole spec are already there. Writing `Wait == UNCHANGED side` in a ferry spec does not add "the ferry may wait": `[Next]_vars` allowed waiting already. Worse, it says nothing about the ferry's other variable, so TLC cannot tell what happens to it. That is the Warm-up.

:::did-not-show
TLC checked that every behavior of each clock satisfies `HourSpec`, for clocks that start at 12. It did not check that any clock ever moves: the glued clock passed. It did not compare the hour hand with the minute hand: `HourSpec` mentions only `hr`, so it cannot say when the hour hand moves relative to `min`. And a step here is one move of a hand, not a unit of time.
:::

## IN YOUR EDITOR

The specs are `chapters/04-stuttering/specs/GluedClock.tla` and `HourMinuteClock.tla`. Check this lesson's exercises with:

```sh
./tla check 04-02
```

The glued clock, checked against the hour clock's spec:

{{output 04-stuttering/specs/GluedClock}}

Then check the minute clock against nothing but its own spec, `./tla check chapters/04-stuttering/specs/HourMinuteClock.cfg`, and compare the two runs. They report the same states, because adding a `PROPERTY` line never changes the graph: it adds a question TLC asks of every step.

Read `HourMinuteClock.tla` to the end. Below the clock itself are the properties the next two lessons check, each with a comment. None of them is part of the clock. They are questions you can ask of it.

## PRACTICE

**Warm-up.** A teammate gave the ferry a `Wait` action that says only that the ferry stays on its bank. TLC refuses to run it. Make it a real stuttering step, then ask whether it was needed at all.

**Core.** A clock radio's mute button does something to the clock that it should not. Find it with the hour clock's spec, and fix the button.

:::exercises

## EXPLAIN IT

Open `NOTES.md` and answer the three prompts under 04-02, about the Core exercise.

```text
What I built, and why it is correct:
Which assumption, if false, breaks it:
What TLC did not check here:
```

Compare your answers with "04-02 check your explanation" in `HINTS.md`.

## CARDS

```card
id: 04-02-a
q: A step of the minute clock takes min from 7 to 8 and leaves hr unchanged. Is it a stuttering step?
a: For the hour clock's spec, subscript hr, yes: hr is unchanged. For the minute clock's spec, subscript << hr, min >>, no: min changed. Stuttering is always relative to a subscript.
```

```card
id: 04-02-b
q: A clock whose hand never moves satisfies Init /\ [][Advance]_hr when Init holds in its first state. Why?
a: Every step of its behavior leaves hr unchanged, and the box allows every such step. A formula of this shape says which steps are allowed, never that a step must happen.
```
