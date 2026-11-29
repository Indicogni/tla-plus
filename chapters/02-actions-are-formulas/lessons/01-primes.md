---
id: 02-01
title: Primes
minutes: 44
track: essentials
lab: state-graph
lab_model: 02-actions-are-formulas/specs/HourClock
recall: [01-03-a, 00-02-a, 00-03-b]
skills: [intent]
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->

## RECALL

Three cards from earlier chapters: why a behavior never ends, what separates a state from an interleaving, and the difference between a TLC error and a violation. You will meet several TLC errors in this chapter, so the last one matters. If you work in the terminal, the same cards are in `drills/CARDS.md`.

## COMMIT

In chapter 01 you described systems with a table of guards and updates. From here on you write them in TLA+. This is the line that makes a clock tick in `specs/HourClock.tla`, a clock face that shows only the hour:

```tla
    /\ hour' = IF hour = 12 THEN 1 ELSE hour + 1
```

The tick mark after `hour` is a *prime*. `hour'` is read "hour prime". Strip away the wrap from 12 to 1, and the heart of the line is `hour' = hour + 1`.

```commit
id: a
kind: choice
prompt: In TLA+, what is hour' = hour + 1?
choice: x | An instruction, run once per step: compute hour + 1 from the current value, then store the result in hour. | misc=action-is-assignment
choice: y | A claim about a pair of states, an old one and a new one: true when the new hour is one more than the old. | correct
choice: z | A contradiction, false in every state: no number equals itself plus one, so nothing can ever satisfy it. | misc=prime-means-same-state
feedback: x | Most languages you have programmed in taught you to read = with a variable on the left as "store". TLA+ has no store. The formula does not do anything; it describes which steps count as a tick.
feedback: z | You read hour' as hour. They are different values: hour is the hour now, hour' is the hour after the step. 3 = 3 + 1 is false, but "the new hour is 4 and the old one was 3" is true.
```

Now the same equation, mirrored. `specs/MirroredClock.tla` is `HourClock` with one line changed:

```tla
    /\ (IF hour = 12 THEN 1 ELSE hour + 1) = hour'
```

In arithmetic, `a = b` and `b = a` say the same thing.

```commit
id: b
kind: choice
prompt: TLC checks MirroredClock with the same cfg as HourClock. What happens?
choice: x | The same result as HourClock: a = b means b = a, so it is the same clock. | misc=tlc-solves-equations
choice: y | SANY rejects the module: a primed variable must be on the left of =. | misc=action-is-assignment
choice: z | The module parses. TLC stops with an error at the first step it tries to compute. | correct
feedback: x | As mathematics, you are right: it is the same clock. But TLC does not solve equations. It computes next states with a simple rule about where the primed variable stands, and this line breaks the rule.
feedback: y | If = were assignment, the mirror image would be a syntax error. It is not: the module is well-formed TLA+ and SANY accepts it. The trouble comes later, when TLC tries to compute with it.
```

## LAB

:::lab state-graph model=02-actions-are-formulas/specs/HourClock caption="What you're looking at: every state of HourClock that TLC reached, one per row in order of distance from the start, with an arrow for every pair of states that makes Next true."
:::

Click a state to see its value, then follow its arrow. Each arrow is one pair of states: an old hour and a new hour. Now run the clock in the terminal:

```sh
./tla check chapters/02-actions-are-formulas/specs/HourClock.cfg
```

:::expected 02-actions-are-formulas/specs/HourClock

:::reveal a
A claim about a pair of states. The graph above is that claim drawn out: TLC found {{fact 02-actions-are-formulas/specs/HourClock distinct}} states, and each arrow joins an old state to a new state for which the formula is true. Nothing is stored anywhere. TLC asked "which new states make this true?" and drew an arrow to each.
:::

Then the mirror image:

```sh
./tla check chapters/02-actions-are-formulas/specs/MirroredClock.cfg
```

:::expected 02-actions-are-formulas/specs/MirroredClock

:::reveal b
SANY said "parse ok". Then TLC computed the initial state, tried the first tick, and stopped with an error. In your terminal, open the file on the `raw log:` line: TLC says "the identifier hour is either undefined or not an operator", and points at `hour'` on the right of the equation. The summary line in your terminal says "TLC threw an unexpected exception". That is how TLC reports an error it hit while evaluating a formula, not a crash: the reason is always in the raw log. Same formula, different verdict. The rest of this lesson explains why both facts are true at once.
:::

## REASON

If you picked "an instruction", you read `=` the way most mainstream languages taught you to: the thing on the left receives the value on the right. That habit will cost you in TLA+, so take it apart slowly. Habits from code can also put `:=` or `!=` into a spec, whether a person or a language model wrote it. TLA+ formulas give neither a meaning: `:=` is a spare operator symbol that no standard module defines, and `!=` is not TLA+ at all (not-equal is `#`). `02-ai1` has both.

Start from chapter 01. A *state* gives every variable a value. In `HourClock` there is one variable, so a state is one number: `hour = 3`, say. A *step* is a pair of states, an old one and a new one. To write a claim about a step, you need names for the variable's value in both states. TLA+ uses `hour` for the old state and `hour'` for the new one.

So `hour' = hour + 1` is not a command. It is an equation between two numbers, and you cannot say whether it is true until somebody hands you a pair of states. Hand it one:

| Old state | New state | `hour' = hour + 1` |
|---|---|---|
| `hour = 3` | `hour = 4` | true |
| `hour = 3` | `hour = 5` | false |
| `hour = 3` | `hour = 3` | false |
| `hour = 12` | `hour = 1` | false |

<!-- lint-allow: number reason=hour values on the clock face, not counts of states or steps -->
The last row is why `HourClock` writes `IF hour = 12 THEN 1 ELSE hour + 1`: without the `IF`, the step from 12 to 1 would not count as a tick. Formulas that mention both `hour` and `hour'` are the ones this course calls *actions*. Hand one a pair of states and it says yes or no, so each action picks out a set of pairs: the steps it allows.

:::fold Write something before opening: is the pair "old hour = 12, new hour = 13" a step of Tick? Does it matter that 13 is not on any clock face?
It is not a step of `Tick`: with `hour = 12`, the `IF` gives 1, and 13 is not 1. The clock face plays no part in the answer. The action alone decides which pairs are steps. If `Tick` had said `hour' = hour + 1` with no `IF`, the pair 12 to 13 would be a step, and the spec would describe a clock that runs off its own face. Claims such as `TypeOK` only report on it afterwards.
:::

Now look at the lab again. `Init` picks the states a behavior may start in; here, `hour = 12`. `Next` is the action that says which steps the system may take. The graph is what you get by starting from `Init` and adding an arrow for every pair that makes `Next` true, again and again, until no new state appears. Nothing in it was "executed". It is the set of pairs, drawn.

:::math src=chapters/02-actions-are-formulas/specs/HourClock.tla
An action is a formula whose free variables are unprimed (the old state) and primed (the new state). It is true or false of each pair of states. Because it is a formula, `hour' = e` and `e = hour'` are the same action: they are true of exactly the same pairs.
:::

That settles the meaning. It does not settle what TLC does, and the mirrored clock shows the two can part ways. TLC cannot test every possible new state against the formula: there are infinitely many values `hour'` could have. So TLC uses a shortcut. It reads the action from left to right, and when it meets `hour' = e` with `hour'` still lacking a value, it does not test the equation. It computes `e` and gives `hour'` that value. That is the one place where TLC treats `=` a little like assignment, and it works only with the primed variable alone on the left.

:::tlc src=chapters/02-actions-are-formulas/specs/MirroredClock.cfg
TLC reads an action from left to right and gives `x'` a value only when it reaches `x' = e` with `x'` still unset. Lessons 02-02 and 02-04 add the other two forms that do this, `UNCHANGED x` and `x' \in S`. Any earlier use of `x'`, such as `e = x'`, is evaluated as an ordinary expression, finds no value, and stops TLC with "In evaluation, the identifier x is either undefined or not an operator."
:::

:::fold Write something before opening: the module declares hour. Why does TLC call it undefined?
TLC was not evaluating `hour`; it was evaluating `hour'`, the new state's value, which no conjunct had given yet. The message names the variable without its prime. Read "undefined" here as "has no value in the state TLC is building".
:::

So both of your instincts were half right. The mathematician who said "same clock" was right about the meaning. The programmer who said "the prime goes on the left" was right about TLC. Keep both: write the meaning you intend, in the order TLC can compute. Lesson 02-04 comes back to this with filters.

A worked example of reading pairs. Take the action `hour' = hour`, with no `IF` and no `+ 1`. Which pairs is it true of? Every pair where the hour does not change: 3 to 3, 12 to 12. It describes a step in which nothing happens. That is a perfectly good action, and chapter 04 shows that every TLA+ spec allows such steps on purpose.

:::did-not-show
TLC explored every state of one tiny model, a clock with one variable and twelve values. It checked that every reachable state satisfies `TypeOK` and that no reachable state is a dead end (a deadlock). It says nothing about the code of any real clock, nothing about minutes, about how long a tick takes, or about a clock that stops: a behavior that ticks forever and one that stops after a while are both allowed by this spec, and chapter 04 explains why.
:::

## IN YOUR EDITOR

The spec is `chapters/02-actions-are-formulas/specs/HourClock.tla`. One command checks this lesson's exercises and the specs it uses:

```sh
./tla check 02-01
```

The working clock on its own prints:

{{output 02-actions-are-formulas/specs/HourClock}}

You do not write cfg files in this chapter; chapter 03 teaches them. Each exercise comes with one. Read its verdict line and, for errors, the raw log.

## PRACTICE

**Warm-up.** An egg timer whose countdown is written the mirrored way. Turn it around.

**Core.** Two cups, three sugar lumps, and a swap written like a programmer's swap. Find out what it does to the lumps, then fix it.

:::exercises

## EXPLAIN IT

Open `NOTES.md` and answer the three prompts under 02-01. Write about the cups you fixed in the Core exercise.

```text
What I built, and why it is correct:
Which assumption, if false, breaks it:
What TLC did not check here:
```

Compare your answers with "02-01 check your explanation" in `HINTS.md`.

## CARDS

```card
id: 02-01-a
q: In an action, what does a primed variable such as hour' stand for?
a: The variable's value in the new state of a step. The unprimed hour is its value in the old state. The action is a true-or-false claim about that pair of states, not an instruction.
```

```card
id: 02-01-b
q: hour' = e and e = hour' are the same formula. Why does TLC accept only the first?
a: TLC reads an action left to right and gives hour' a value only when it reaches hour' = e, hour' \in S or UNCHANGED hour with hour' still unset. Any earlier use of hour', such as e = hour', or a test like hour' > 0 written first, is evaluated, finds no value, and stops TLC with an error. In the logic the order does not matter.
```
