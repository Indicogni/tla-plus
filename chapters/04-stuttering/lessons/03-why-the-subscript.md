---
id: 04-03
title: Why the subscript
minutes: 44
track: core
lab: none
recall: [04-02-a, 04-01-b, 02-01-a]
skills: [intent, abstraction]
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->

## RECALL

One card from 04-02 (stuttering is relative to a subscript), one from 04-01 (the angle form), and one from chapter 02 (what a primed variable stands for). Today the subscript stops being decoration.

## COMMIT

If stuttering steps cause so much thought, why not drop them? A teammate does exactly that. `specs/BareClock.tla` is `HourClock` with the subscript taken off the box:

```tla
Spec == Init /\ []Next
```

"Every step is a `Next` step. No stuttering, no surprises."

```commit
id: a
kind: choice
prompt: You run ./tla check on BareClock.cfg. What happens?
choice: x | TLC checks a stricter spec, in which the hand moves at every step. | misc=box-action-wellformed
choice: y | TLC checks it exactly like HourClock, since its graph comes from Next anyway. | misc=box-action-wellformed
choice: z | SANY rejects the module before TLC starts. | correct
feedback: x | That stricter spec is what your teammate meant. Ask whether TLA lets you say it: which kinds of formula may follow []?
feedback: y | TLC's graph does come from Next. But TLC never gets that far: the module has to be well formed first.
```

Now two claims about `HourMinuteClock`. Both use the hour clock's step, written for this module:

```tla
HourNext == hr' = IF hr = 12 THEN 1 ELSE hr + 1
```

They differ only in their subscripts:

```tla
WatchesBoth == [][HourNext]_<< hr, min >>
WatchesHour == [][HourNext]_hr
```

A formula of the form `[][A]_v` that is not the whole spec, but a claim about it, is an *action property*. It goes in the cfg on a `PROPERTY` line.

```commit
id: b
kind: choice
prompt: TLC checks WatchesBoth and WatchesHour on HourMinuteClock, one cfg each. What does it report?
choice: x | Both hold: minute ticks do not change the hour, so they are stuttering steps for both. | misc=stuttering-blind
choice: y | WatchesHour holds. WatchesBoth is violated on the first minute tick. | correct
choice: z | Both are violated: a minute tick is not an HourNext step. | misc=box-forces-steps
feedback: x | A stuttering step leaves the subscript's variables unchanged. List the variables in each subscript, then ask what a minute tick does to each one.
feedback: z | A minute tick is not an HourNext step, true. But the box has a second disjunct. For one of the two subscripts, the minute tick satisfies it.
```

## LAB

```sh
./tla check chapters/04-stuttering/specs/BareClock.cfg
./tla check chapters/04-stuttering/specs/HourMinuteClock.both.cfg
./tla check chapters/04-stuttering/specs/HourMinuteClock.hour.cfg
```

:::expected 04-stuttering/specs/BareClock

:::reveal a
SANY rejects it: "[] followed by action not of form [A]_v." TLC never starts. The only way TLA lets you put an action under `[]` is the square form, `[A]_v`, which always allows a step that leaves `v` alone. There is no way to write "every step is a `Next` step" in TLA at all.
:::

:::expected 04-stuttering/specs/HourMinuteClock.both

:::reveal b
`WatchesHour` holds in all {{fact 04-stuttering/specs/HourMinuteClock.hour distinct}} states. `WatchesBoth` is violated with a trace of {{fact 04-stuttering/specs/HourMinuteClock.both trace_states}} states: the first state, and one minute tick. The tick changes `min`, which is in `WatchesBoth`'s subscript, and it is not an `HourNext` step. So neither disjunct holds.
:::

## REASON

If you picked "both hold", you read stuttering as "steps that do not change the variable I care about". It is "steps that do not change the variables *in the subscript*". `WatchesBoth` cares about `min` because its author put `min` in the subscript.

Start with the parse error, because it explains everything else. Formulas in TLA come in levels. A state predicate is about one state. An action is about a pair of states. A temporal formula is about a whole behavior. `[]` takes a temporal formula, and also a state predicate, which it reads as a claim about the first state of each suffix. What it does not take is a bare action. The one exception is the square form: `[][A]_v` is allowed, and only that.

:::fold Write something before opening: why would a logic forbid "every step is a Next step"? It sounds like the most natural claim there is.
Because no system that sits inside a bigger one can satisfy it. Put the hour clock inside the minute clock and fifty-nine of every sixty steps are minute ticks, which are not hour steps. If `[]Next` were allowed, the hour clock's spec would be false of the minute clock, and of every system that does anything besides move an hour hand. By allowing only `[A]_v`, and by having no temporal operator that means "in the next state" (a primed variable may appear only inside an action), TLA makes every formula *stuttering invariant*: adding or removing steps that leave its variables alone never changes whether it is true. Lesson 04-04 puts that to work.
:::

:::math src=chapters/04-stuttering/specs/BareClock.tla
SANY checks the level of every expression. `[]F` is well formed when `F` is a state predicate or a temporal formula, or when it is written `[A]_v` with `A` an action and `v` a state function. `[]Next`, with `Next` an action, is none of these, and SANY rejects it with "[] followed by action not of form [A]_v."
:::

This is also why chapter 03 never mentioned stuttering. Invariants are about single states, and a stuttering step repeats a state, so no invariant can tell the difference. The subscript starts to matter the moment a formula talks about steps.

So every box carries a subscript, and the subscript is a choice you make. It answers one question: which variables is this formula about? Steps that leave those variables alone are none of its business. Steps that change them must satisfy the action.

Now the two properties make sense. `WatchesHour` is about `hr`. A minute tick leaves `hr` alone, so `WatchesHour` lets it through, and an hour tick satisfies `HourNext`. `WatchesBoth` is about both hands. A minute tick changes `min`, so `WatchesBoth` judges it, and it fails `HourNext`. The two formulas share an action and disagree about the world.

:::fold Write something before opening: a requirement says "the clock's time, hour and minute together, only ever moves forward". Someone writes it with the subscript `hr`. What slips past?
Every step that leaves `hr` alone, whatever it does to `min`. A minute hand that ran back from `40` to `10` within the hour would be a stuttering step for that property, and it would pass. That is a subscript that is *too narrow*: it leaves out a variable the requirement is about. `WatchesBoth` is the opposite mistake, *too wide*: it watches a variable the requirement is not about, so legitimate steps of another part of the clock break it. The right subscript is the list of variables the requirement talks about, no more and no fewer.
:::

An action property is a different kind of check from an invariant. An invariant is a state predicate, true or false of one state; TLC evaluates it in every reachable state. An action property is about steps; TLC evaluates its action on every step of the state graph. When one fails, the trace ends with the bad step, so the last two states are the evidence. And it goes on a `PROPERTY` line. Under `INVARIANT`, TLC refuses it:

{{output 04-stuttering/specs/HourMinuteClock.asinvariant}}

:::tlc src=chapters/04-stuttering/specs/HourMinuteClock.both.cfg
`./tla` prints "action property WatchesBoth violated" and the trace up to the bad step. In TLC's raw log the same verdict reads "Action property WatchesBoth is violated." A violated invariant names a bad state. A violated action property names a bad step, so read the last two states of its trace together.
:::

Notice what changed between the two runs and what did not. The spec and the graph are the same; only the question differs. The counts differ only because TLC stops at the first violation: the failing run reports the states it reached before the bad step. That is the general pattern for a property: the spec says what the system may do, and each property is a separate claim about those behaviors, checked one cfg at a time.

Action properties are how you write requirements about *change*: "the balance changes only by a deposit or a withdrawal", "the lap display changes only when Lap is pressed", "the channel changes only when someone presses a channel button". An invariant cannot say any of those, because a single state does not know how it was reached. The gate in this chapter asks for one.

:::did-not-show
TLC checked each property on every step of one model of the clock, starting at 12. A passing action property says every reachable step satisfies `[A]_v`; it says nothing about steps the model cannot take, or about whether any step must happen. And it checks the subscript you wrote, not the one you meant: `WatchesBoth` is a precise answer to a question nobody wanted to ask.
:::

## IN YOUR EDITOR

The properties are at the bottom of `chapters/04-stuttering/specs/HourMinuteClock.tla`. Check this lesson's exercises with:

```sh
./tla check 04-03
```

The property that holds:

{{output 04-stuttering/specs/HourMinuteClock.hour}}

Open `HourMinuteClock.both.cfg` and `HourMinuteClock.hour.cfg` side by side. They differ in one line. A third cfg, `HourMinuteClock.min.cfg`, checks `WatchesMinute == [][HourNext]_min`: the hour clock's step, with the minute hand as its subscript. Write down what you expect TLC to say, then run it:

```sh
./tla check chapters/04-stuttering/specs/HourMinuteClock.min.cfg
```

:::fold Write something before opening: was your prediction right, and is `WatchesMinute` a property of the hour hand at all?
TLC reports "action property WatchesMinute violated" with a trace of {{fact 04-stuttering/specs/HourMinuteClock.min trace_states}} states: the first state and one minute tick. That tick changes `min`, the variable in the subscript, and it is not an `HourNext` step. The subscript is not narrower than `hr`; it is aimed at the wrong variable. The property watches the minute hand and asks it to move like an hour hand, and it says nothing about `hr` on the steps that leave `min` alone.
:::

## PRACTICE

**Warm-up.** The harbour master's rule for the ferry is written with a subscript that watches too much. Fix what it watches.

**Core.** A product manager's rule about a television's channel, as an action property, from a blank line. The course's checks make sure it is neither too strict nor too weak.

**Stretch.** A drawbridge from a skeleton, including the cfg: an invariant and an action property that say different things.

:::exercises

## EXPLAIN IT

Open `NOTES.md` and answer the three prompts under 04-03, about the Core exercise.

```text
What I built, and why it is correct:
Which assumption, if false, breaks it:
What TLC did not check here:
```

Compare your answers with "04-03 check your explanation" in `HINTS.md`.

(Optional, for your own system.) In `my-system/`, name one variable that only one action may change, and write that rule as an action property with that variable as its subscript. Add it on a `PROPERTY` line and run your cfg.

## CARDS

```card
id: 04-03-a
q: Why does SANY reject Spec == Init /\ []Next?
a: [] cannot be applied to a bare action. The only action form allowed under [] is [A]_v, which always permits steps that leave v unchanged. That keeps every TLA formula stuttering invariant.
```

```card
id: 04-03-b
q: WatchesBoth == [][HourNext]_<< hr, min >> fails on the minute clock, and WatchesHour == [][HourNext]_hr holds. Why?
a: A minute tick changes min. For WatchesBoth that is a change it watches, and the tick is not an HourNext step. For WatchesHour it is a stuttering step: hr is unchanged.
```
