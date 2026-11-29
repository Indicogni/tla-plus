---
id: 04-04
title: The frame-rate test and the shadow
minutes: 44
track: core
lab: none
recall: [04-03-a, 04-02-b, 03-03-b]
skills: [abstraction, intent]
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->

## RECALL

One card from 04-03 (why `[]Next` is rejected), one from 04-02 (why a glued clock is a valid hour clock), and one from 03-03 (how a witness check works). The last one is a reminder that a pass needs evidence; this lesson ends with a pass that needs it badly.

## COMMIT

A teammate wants to say "the hour hand moves at every step". They know `[]` needs the square form now, so they write

```tla
HourAlwaysMoves == [][hr' # hr]_hr
```

and check it on `HourMinuteClock`, where most steps are minute ticks that leave `hr` alone.

```commit
id: a
kind: choice
prompt: TLC checks PROPERTY HourAlwaysMoves on HourMinuteClock. What does it report?
choice: x | No violation. | correct
choice: y | A violation on the first minute tick, which leaves hr where it was. | misc=stuttering-blind
choice: z | A violation on the first TickHour, which changes min as well as hr. | misc=stutter-freezes-universe
feedback: y | Unpack the box. A step that leaves hr where it was satisfies one of its two disjuncts. Which one?
feedback: z | The subscript is hr, so the property never looks at min. A TickHour step changes hr, and hr' # hr is true of it.
```

`specs/TravelClock.tla` is the minute clock with two time-zone buttons. `ZoneForward` moves the hour hand one hour on; `ZoneBack` moves it one hour back. Neither touches the minute hand. `TravelClock.cfg` checks `HourSteps`, the step half of the hour clock's spec: every step is an hour clock step, or leaves `hr` alone. With both buttons the check fails, and TLC prints the shortest trace it can find.

```commit
id: b
kind: number
prompt: How many states will the trace of TravelClock.cfg have, counting the first state?
answer: {{fact 04-stuttering/specs/TravelClock trace_states}}
band: exact | Right. ZoneBack is possible in the very first state, and a step from 12 back to 11 is no hour clock step.
band: close | Close. Find the first state in which a bad step is possible, and count the states up to the end of that step.
band: low | Under. A trace always starts with the first state, and a violated action property needs at least one step after it. | misc=states-vs-steps
band: high | Over. The buttons do not wait for the minute hand, and TLC prints a shortest trace. Which button press breaks the rule, and how soon can it happen? | misc=shadow-sees-everything
band: other | If you said 1, you counted the bad step instead of the states: a trace of one step has two states. If you said 3 or 4, ask whether anything has to happen before the hand can go back. | misc=states-vs-steps
```

## LAB

```sh
./tla check chapters/04-stuttering/specs/HourMinuteClock.moves.cfg
./tla check chapters/04-stuttering/specs/TravelClock.cfg
```

:::expected 04-stuttering/specs/TravelClock

:::reveal a
No violation, in {{fact 04-stuttering/specs/HourMinuteClock.moves distinct}} states. The property says "every step changes `hr`, or leaves `hr` unchanged". Every step there is does one or the other, so the property is true of every behavior of every spec. It says nothing at all, and the run looks exactly like a pass that means something.
:::

:::reveal b
{{fact 04-stuttering/specs/TravelClock trace_states}} states: the first state, and one `ZoneBack` step that moves the hand from `12` back to `11`. No hour clock does that, and the back button is there from the start. Nothing about the minute hand had to happen first: `HourSteps` does not know the minute hand exists.
:::

## REASON

If you expected `HourAlwaysMoves` to fail, you assumed TLA could count steps. It cannot, and that is a feature. To see why, pretend you are filming the minute clock.

Film it at one frame per minute and watch only the hour hand. It stands still for fifty-nine frames, then moves. Film it at one frame per second: it stands still for thousands of frames, then moves. Film it at one frame every time anything in the room changes, a fly, a cloud, and it stands still for even more. The story of the hour hand is the same in every film: `12`, then `1`, then `2`. Only the number of repeated frames changes.

A TLA formula is a judge who cannot tell these films apart. Adding or removing repeated frames, steps that leave the formula's variables alone, never changes its verdict. That is *stuttering invariance*. Two things make it hold: every box allows the steps that leave its subscript alone, so a few more or a few fewer of them cannot matter, and TLA has no temporal operator that means "in the next state": a primed variable may appear only inside an action, and an action may sit under `[]` only as `[A]_v`. So no formula can point at the frame after this one. Call it the frame-rate test. Every TLA formula passes it, by construction.

:::fold Write something before opening: "the hour hand moves at every step" fails the frame-rate test. Why?
Film the same clock at a faster rate and the hour hand no longer moves at every frame. The claim would be true of one film and false of another, though the clock is the same. TLA has no way to write it: `[]` refuses the bare action (04-03), and the square form forgives the extra frames, which is how `HourAlwaysMoves` came to mean nothing.
:::

It is worth being clear about what the teammate got. Not an error, not a warning: a pass, with full coverage and a reached witness, because the witness and coverage are facts about the spec, and the spec is fine. The only thing wrong is the property, and a property that cannot fail looks exactly like one that holds. When you write a property, break the spec on purpose once and watch the property catch it.

So some sentences cannot be written as TLA formulas: "at every step", "within three steps", "exactly once every sixty steps". All of them count frames, and frames are not time. A step in a spec is one change, not one tick of a real clock. When a requirement really is about time, you model time: a variable that counts minutes, as `min` does. Then "the hour hand moves every sixty minutes" becomes a statement about `min` and `hr`, and the frame rate stops mattering.

:::math src=chapters/04-stuttering/specs/HourMinuteClock.tla
`[hr' # hr]_hr` unpacks to `(hr' # hr) \/ (hr' = hr)`, which is true of every step, so `[][hr' # hr]_hr` is equivalent to `TRUE`. In general, for any action `B`, `[B \/ (v' # v)]_v` holds of every step.
:::

Now the payoff. Take any behavior of the minute clock and keep only the hour hand in each state. Call what is left the *shadow* of the behavior: `12, 12, 12, …, 12, 1, 1, 1, …`. Each shadow is a behavior of the hour clock with stuttering steps inserted: at least fifty-nine between one hour and the next, and, in a behavior that stops ticking, infinitely many at the end. Because the hour clock's spec passes the frame-rate test, the extra frames do not matter, and every shadow satisfies `HourSpec`. That is what TLC confirmed in 04-02, when it checked `PROPERTY HourSpec` on `HourMinuteClock`.

This is the precise version of "the minute clock is still an hour clock": `Spec => HourSpec`, every behavior of the detailed spec has a shadow that the simple spec allows. Chapter 11 calls it *refinement*, lets the shadow be computed rather than read off a shared variable, and makes it the subject of the whole chapter. Without stuttering invariance it could not work at all: the detailed spec usually takes steps that the simple spec has no counterpart for, and only steps the simple spec forgives make room for them.

:::fold Write something before opening: TravelClock.cfg checks HourSteps, not HourSpec. What is HourSteps, and why is that enough?
`HourSteps == [][Hour!Next]_hr`, the step half of `HourSpec`. `HourSpec` is `Hour!Init /\ [][Hour!Next]_Hour!vars`, and `Hour!vars` is `<< hr >>`, so its box is the same as `[][Hour!Next]_hr`. The first half only says the hand starts at 12, which `TravelClock`'s `Init` already says. Checking the step half on its own gives a verdict that names it. Check the whole `HourSpec` instead, and TLC names the violated part by its position in `HourClock.tla`, not by a name.
:::

:::fold Write something before opening: take the travel clock with only the forward button (`EastSpec`, checked by `TravelClock.east.cfg` against `HourSpec`). Is its hour hand still a valid hour clock?
Yes. TLC finds no violation in {{fact 04-stuttering/specs/TravelClock.east distinct}} distinct states, with all three actions firing and the witness reached. Every `ZoneForward` step moves `hr` forward one hour, which is an hour clock step, even when it happens in the middle of an hour. The hour clock's spec mentions only `hr`. It does not know minutes exist, so it cannot object to an hour that arrives early.
:::

The travel clock shows both edges of the idea. With the back button, the shadow contains a step from `12` to `11`, which the hour clock forbids: TLC finds it in one step. With only the forward button, the hour hand sometimes jumps in the middle of an hour, and the check passes anyway. A shadow check checks the shadow. If you want "the hour hand moves only when the minute hand passes 59", that is a property about both hands, and you must write it.

:::did-not-show
TLC checked one model of each clock, starting at noon, and found no step that breaks the hour clock's step rule, except the back button's. A passing shadow check says the shadow is allowed by the simple spec. It says nothing about how the shadow lines up with the other variables, nothing about real time, and nothing about whether the clock keeps going. `HourAlwaysMoves` passed because it cannot fail.
:::

## IN YOUR EDITOR

The specs are `chapters/04-stuttering/specs/HourMinuteClock.tla` and `TravelClock.tla`. Check this lesson's exercises with:

```sh
./tla check 04-04
```

The forward-only travel clock from the last fold, passing:

{{output 04-stuttering/specs/TravelClock.east}}

Read the counts as well as the verdict. The distinct count is the same as the minute clock's, so the forward button reaches no new combination of hands; it only reaches them sooner. Its depth is {{fact 04-stuttering/specs/TravelClock.east depth}}, against {{fact 04-stuttering/specs/HourMinuteClock depth}} for the clock without buttons: the forward button reaches every hour long before the minute hand would. Read `TravelClock.tla`: `EastSpec` is a second behavior formula in the same module, with its own next-state action, and `TravelClock.east.cfg` names it in `SPECIFICATION`.

## PRACTICE

**Warm-up.** A clock with an "am/pm" window flips the window at the wrong hour. Fix the hand's action so that the window changes only between 11 and 12, and the hour hand stays an hour clock.

**Core.** Add a second hand to the minute clock. Every hand on its own must still behave like a clock hand, and the minute hand must move only as the second hand passes 59.

:::exercises

## EXPLAIN IT

Open `NOTES.md` and answer the three prompts under 04-04, about the Core exercise.

```text
What I built, and why it is correct:
Which assumption, if false, breaks it:
What TLC did not check here:
```

Compare your answers with "04-04 check your explanation" in `HINTS.md`.

## CARDS

```card
id: 04-04-a
q: What is stuttering invariance, and which piece of syntax makes every TLA formula have it?
a: Adding or removing steps that leave a formula's variables unchanged never changes whether the formula is true. The subscript in [A]_v, since the box always allows those steps; and TLA has no temporal "next" operator that could count them: a primed variable may appear only inside an action.
```

```card
id: 04-04-b
q: The minute clock satisfies the hour clock's spec. What exactly was checked?
a: That every behavior of the minute clock, with only hr kept (its shadow), is a behavior the hour clock's spec allows, stuttering included: Spec => HourSpec. Nothing about how hr lines up with min.
```
