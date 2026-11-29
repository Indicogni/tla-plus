---
id: 02-02
title: UNCHANGED and the frame
minutes: 45
track: essentials
lab: state-graph
lab_model: 02-actions-are-formulas/specs/LooseAlarm.explore
recall: [02-01-a, 02-01-b, 01-03-b]
skills: [intent]
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->

## RECALL

Two cards from 02-01 (what a primed variable stands for, and why TLC wants it on the left) and one from chapter 01 on why a behavior never ends.

## COMMIT

`specs/AlarmClock.tla` adds an alarm to the hour clock. The alarm is "off", "on" (set for 7) or "ringing". It may start ringing while the hand is at 7 and the alarm is on, and then it rings until someone stops it. Nothing forces it to ring: the hand may also move on silently. This is its `Tick`:

```tla
Tick ==
    /\ alarm # "ringing"
    /\ hour' = IF hour = 12 THEN 1 ELSE hour + 1
    /\ UNCHANGED alarm
```

`#` is read "is not equal to". `specs/ForgetfulAlarm.tla` is the same clock with the last line of `Tick` deleted. Nothing else changed.

```commit
id: a
kind: choice
prompt: In ForgetfulAlarm, Tick no longer mentions alarm. As a formula, what does it allow the alarm to be after a tick?
choice: x | Whatever it was before. An action leaves alone every variable it does not mention, as a program would. | misc=unmentioned-prime-unchanged
choice: y | Anything at all. No conjunct says anything about alarm', so every value makes the action true. | correct
choice: z | Nothing: an action that does not mention every variable is not a well-formed formula. | misc=frame-is-syntax
feedback: x | That is how a program works: a statement that does not touch a variable leaves it alone. An action is not a list of changes. It is a claim about two states, and it claims nothing about the new alarm.
feedback: z | An action may mention as few variables as it likes. It is still a formula, true or false of each pair of states. What a missing variable changes is which pairs make it true.
```

```commit
id: b
kind: choice
prompt: TLC checks ForgetfulAlarm against the same two claims as AlarmClock: values in range, and the alarm rings only at 7. What does it report?
choice: x | No violation: the alarm stays as it was, as in AlarmClock. | misc=unmentioned-prime-unchanged
choice: y | It tries every value for the alarm, and reports that the alarm can ring at the wrong hour. | misc=tlc-fans-out
choice: z | It stops with an error at the first tick it computes. | correct
feedback: x | TLC does not fill in what you left out. If it guessed "unchanged" for you, it would be checking a spec you did not write.
feedback: y | That is what the formula means, so it is a reasonable guess. But "every value" is not a finite list TLC can try: it includes numbers, strings, sets and anything else. TLC refuses instead of picking a list for you.
```

## LAB

Run the forgetful clock first:

```sh
./tla check chapters/02-actions-are-formulas/specs/ForgetfulAlarm.cfg
```

:::expected 02-actions-are-formulas/specs/ForgetfulAlarm

:::reveal b
TLC stops at the first `Tick` it computes: "Successor state is not completely specified by action Tick". It names the variable, `alarm`, and the trace shows the new alarm as `null`, TLC's marker for "no value". It did not assume the alarm stayed put, and it did not try every value.
:::

TLC refused to show you what the formula means, so here is the closest picture it can draw. `specs/LooseAlarm.tla` replaces `UNCHANGED alarm` in `Tick` with "the new alarm is any of its three values": `alarm' \in {"off", "on", "ringing"}`, read "alarm prime is an element of" that set. Everything else is `AlarmClock`, whose graph has the ringing state only at the hour the alarm is set for.

:::lab state-graph model=02-actions-are-formulas/specs/LooseAlarm.explore caption="What you're looking at: the same clock with Tick's frame replaced by any alarm value. Count the arrows that leave each state by Tick, and find the ringing states."
:::

:::reveal a
Anything at all. In the loose clock, every tick may leave the alarm off, set it, or start it ringing, so each state where the alarm is not ringing has three `Tick` arrows instead of one. TLC reached {{fact 02-actions-are-formulas/specs/LooseAlarm.explore distinct}} states against {{fact 02-actions-are-formulas/specs/AlarmClock distinct}} for the real clock, and the extra ones include an alarm ringing at hours other than 7. The math allows even more than the loose clock shows: values that are not alarm settings at all.
:::

Now check the loose clock against the requirement:

```sh
./tla check chapters/02-actions-are-formulas/specs/LooseAlarm.cfg
```

:::expected 02-actions-are-formulas/specs/LooseAlarm

## REASON

If you picked "whatever it was before", you assumed what every programmer assumes: a line of code that does not touch a variable leaves it alone. In a program that is true, because a program is a list of changes and everything not on the list stays put. An action is not a list of changes. It is a claim about a pair of states, and it constrains only what it says.

Check that with pairs, as in 02-01. Here is the forgetful `Tick` judged on three steps out of the state where the hour is twelve:

| Old state | New state | Forgetful `Tick` |
|---|---|---|
| `hour = 12`, `alarm = "off"` | `hour = 1`, `alarm = "off"` | true |
| `hour = 12`, `alarm = "off"` | `hour = 1`, `alarm = "ringing"` | true |
| `hour = 12`, `alarm = "off"` | `hour = 2`, `alarm = "off"` | false |

<!-- lint-allow: number reason=hour values on the clock face, not counts of states or steps -->
The second row is the bug, stated as mathematics: a tick past 12 that starts the alarm ringing at 1 is a step this spec allows. Nothing in the formula rules it out.

:::fold Write something before opening: what would you have to add to the forgetful Tick to make the second row false and keep the first row true?
A conjunct that ties the new alarm to the old one: `alarm' = alarm`. That is exactly what `UNCHANGED alarm` means. For several variables, `UNCHANGED << b, c, open >>` says each of them keeps its value, as `DialLock`'s actions do in 02-03.
:::

The conjuncts that say which variables an action leaves alone are called its *frame condition*, or its *frame* for short. Most of the time, most actions leave most variables alone, and TLA+ makes you say so, line by line. In return, every action states its whole effect on the world. Nothing happens off the page.

:::fold Write something before opening: a language could have made "unchanged" the default for anything an action does not mention. Why might TLA+ refuse to?
Because an action is a formula, and a formula means what it says and nothing more. A default would be a hidden conjunct. It would also get in the way later. In chapter 06, two processes share one spec, and `Next` is "the first process takes a step, or the second one does". Each process's action must say that it leaves the *other* process's variables alone, and a reader can check that by looking at the action. With a hidden default, the most important fact about the step, what it does not touch, would be the one fact you cannot see.
:::

:::math src=chapters/02-actions-are-formulas/specs/LooseAlarm.tla
An action that does not mention `alarm'` puts no condition on it. Any value at all for the new alarm, including values that are not alarm settings, satisfies the action. `UNCHANGED alarm` is the formula `alarm' = alarm`.
:::

:::tlc src=chapters/02-actions-are-formulas/specs/ForgetfulAlarm.cfg
TLC must give every variable a value in every next state it computes. If no conjunct gives `alarm'` a value, it stops with "Successor state is not completely specified by action Tick of the next-state relation. The following variable is not defined: alarm." It never fans out over every value.
:::

:::fold Write something before opening: why does TLC refuse, instead of trying every value the way the math says?
Because "every value" has no end. TLC can only try the elements of a finite set, and nothing in the formula says which finite set you meant. It could guess the values `TypeOK` allows, but then it would be checking a spec you did not write and hiding your mistake. Refusing is the honest move.
:::

Notice what kind of help that refusal is. It is not a check of your design. It is TLC's machinery hitting a limit, and the limit happens to fall exactly on the mistake this lesson is about. Write the loose version on purpose, with `alarm' \in {"off", "on", "ringing"}`, and TLC runs it without a word of complaint. Then only a claim about the system, such as `RingsAtSeven`, stands between you and an alarm that rings at 1.

:::fold Write something before opening: the loose clock's violation trace is as short as a trace can be while still taking a step. Why does TLC stop so soon?
<!-- lint-allow: number reason=hour values on the clock face, not counts of states or steps -->
The very first tick from 12 may set the alarm to "ringing", and in that state the hour is 1, so `RingsAtSeven` is false. An invariant fails in the first state where it is false, and TLC stops there: a trace of {{fact 02-actions-are-formulas/specs/LooseAlarm trace_states}} states, {{fact 02-actions-are-formulas/specs/LooseAlarm trace_steps}} step.
:::

A worked example with more variables. `DialLock`, in the next lesson, has four variables: three wheels and the shackle. Its `TurnA` turns the first wheel, so it gives `a'` a value and adds `UNCHANGED << b, c, open >>` for the rest. Delete `c` from that tuple and you have the forgetful clock's mistake again: in the logic, the third wheel could spin to anything every time you touch the first.

:::did-not-show
TLC checked one alarm clock with twelve hours and three alarm settings, against two claims (values in range, ringing only at 7) and its own check that no reachable state is a dead end. It refused the forgetful clock rather than checking it, so the refusal tells you about the frame, not about the alarm's design. Nothing here models minutes, snoozing, a sleeper who never presses stop, or the firmware of a real clock.
:::

## IN YOUR EDITOR

The specs are in `chapters/02-actions-are-formulas/specs/`: `AlarmClock.tla`, `ForgetfulAlarm.tla` and `LooseAlarm.tla`. One command checks this lesson's exercises and the specs it uses:

```sh
./tla check 02-02
```

The real alarm clock on its own prints:

{{output 02-actions-are-formulas/specs/AlarmClock}}

When TLC says "not completely specified", read the variable it names, then the last line of the trace: the `null` shows which variable no conjunct gave a value. Then find the action (the message names it when `Next` is a disjunction of named actions; with a single action it says "the next-state action") and ask, for that variable, which line was supposed to say what happens to it.

## PRACTICE

**Warm-up.** A front door whose `Open` forgets the deadbolt. TLC refuses; give it the missing line.

**Core.** A kettle with three variables and no way to pour. Write `Pour` with its guards and its frame.

:::exercises

## EXPLAIN IT

Open `NOTES.md` and answer the three prompts under 02-02. Write about the kettle you finished in the Core exercise.

```text
What I built, and why it is correct:
Which assumption, if false, breaks it:
What TLC did not check here:
```

If you answer the optional fourth prompt in `NOTES.md`, try this question: which fields does a handler in your own system leave alone, and where is that written down?

Compare your answers with "02-02 check your explanation" in `HINTS.md`.

## CARDS

```card
id: 02-02-a
q: An action never mentions the variable alarm. In the logic, what may alarm be after a step of that action?
a: Anything at all. An action constrains only what it says, so with no conjunct about alarm', every value makes it true. UNCHANGED alarm, which means alarm' = alarm, is how you say it stays.
```

```card
id: 02-02-b
q: What does TLC do with an action that leaves a variable without a value, and how do you spot the variable?
a: It stops with "Successor state is not completely specified" and names the variable. In the trace's last state that variable is shown as null. TLC never tries every value.
```
