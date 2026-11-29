---
id: 05-05
title: Constants and model values
minutes: 45
track: core
lab: none
recall: [05-04-a, 03-05-a, 03-01-b]
skills: [abstraction, intent]
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->

## RECALL

One card from 05-04 on what `CHOOSE` explores, one from 03-05 on what a `TypeOK`-only check says, and one from 03-01 on what a cfg tells TLC. Today both halves of a model can lie: the module, and the cfg that gives its constants their values.

## COMMIT

Back to the seating chart from 05-02. A teammate changed one line of `Cancel`, "because 0 means empty", and saved it as `specs/SentinelChart.tla`:

```tla
\* Whoever holds seat s gives it back. The teammate's version writes 0.
Cancel(s) ==
    /\ seat[s] # Free
    /\ seat' = [seat EXCEPT ![s] = 0]
```

`TypeOK` is unchanged: `seat \in [Seats -> Guests \cup {Free}]`, and the cfg names it.

```commit
id: a
kind: choice
prompt: TLC checks SentinelChart, with TypeOK and AtMostOneSeat named in the cfg. What will it report?
choice: x | SANY rejects the module: 0 is not a guest. | misc=tla-is-typed
choice: y | A violation of TypeOK, after a booking and a cancel. | correct
choice: z | A TLC error: a number cannot be stored in a chart of guests. | misc=tla-is-typed
feedback: x | SANY checks that names are defined and used with the right number of arguments. It has no idea what kind of value a seat should hold, because TLA+ has no types to tell it.
feedback: z | Nothing in TLA+ stops a function from holding 0 next to guests. TLC stores the new chart without complaint. Only an invariant you wrote says it is wrong.
```

Now a mistake in the cfg rather than the module. The real `SeatChart` cfg says `Free = Free`. Here is `specs/SeatChart.samefree.cfg`:

```cfg
CONSTANTS Seats = {aisle, middle, window}  Guests = {g1, g2, g3}  Free = g1
```

```commit
id: b
kind: choice
prompt: TLC checks SeatChart with Free = g1. What will it report?
choice: x | An error: a cfg cannot give one constant the value of another. | misc=confuses-error-violation
choice: y | A violation of AtMostOneSeat, in the initial state. | correct
choice: z | No violation. Free and g1 have different names, so the box office works as before. | misc=distinct-names-distinct-values
feedback: x | The cfg may give a constant any value it can write, including a model value it has already named. TLC accepts the line and builds the model.
feedback: z | A name is not a value. With Free = g1, "free" and "held by g1" are the same value. Look at what that makes the initial state.
```

## LAB

The teammate's `Cancel`, with and without `TypeOK` named, then the cfg mistake:

```sh
./tla check chapters/05-just-enough-set-theory/specs/SentinelChart.cfg
./tla check chapters/05-just-enough-set-theory/specs/SentinelChart.notype.cfg
./tla check chapters/05-just-enough-set-theory/specs/SeatChart.samefree.cfg
```

:::expected 05-just-enough-set-theory/specs/SentinelChart

:::reveal a
`TypeOK` is violated after a trace of {{fact 05-just-enough-set-theory/specs/SentinelChart trace_states}} states: a booking, then a cancel that writes 0. Without `TypeOK` in the cfg, TLC finds no violation at all, in {{fact 05-just-enough-set-theory/specs/SentinelChart.notype distinct}} distinct states, more than the {{fact 05-just-enough-set-theory/specs/SeatChart distinct}} of the real chart.
:::

:::expected 05-just-enough-set-theory/specs/SeatChart.samefree

:::reveal b
`AtMostOneSeat` is violated by the initial state. With `Free = g1`, "every seat is free" is "every seat belongs to `g1`", so guest `g1` holds all three seats before anyone has booked.
:::

## REASON

If you picked an answer where SANY or TLC refuses the 0, you expected types. TLA+ has none.

:::math src=chapters/05-just-enough-set-theory/specs/SentinelChart.tla
TLA+ is untyped. Every value, whether a number, a string, a set, a function or a model value, belongs to one universe, and a function may map different arguments to values of different kinds. `TypeOK` is not a type declaration. It is an ordinary invariant that you choose to write and choose to check, like any other.
:::

So the teammate's `0` is a legal value, and the run without `TypeOK` passes. Its extra states are charts with a `0` in them. Read `Book`'s guard, `seat[s] = Free`, against a seat holding `0`: it is false, so a cancelled seat can never be sold again. Nothing failed; the box office quietly shrank. The witness suffers too: a seat holding `0` is not `Free`, so `HouseFull` counts it as sold, and it now also holds in states where seats hold `0` and nobody sits in them. The predicate no longer means what its name says. `TypeOK` turned all of that into a violation, at the step that wrote the `0`.

Why did TLC not stop at `seat[s] # Free` with an error, when `seat[s]` was `0`? Because of what `Free` is. The cfg line `Free = Free` makes it a *model value*: a value TLC invents, equal to itself and unequal to every other value.

:::tlc src=chapters/05-just-enough-set-theory/specs/SentinelChart.stringfree.cfg
TLC compares an untyped model value with anything, including a number, and the answer is "not equal": the run without `TypeOK` evaluates `seat[s] # Free` with a `0` in the seat and finds no error. Values of other kinds are less forgiving. TLC stops with an error when an operator gets a value of the wrong kind. `<` given a string reports "The first argument of < should be an integer, but instead it is:" (the Core exercise's starter). `=` between a number and a string reports "Attempted to check equality of integer 0 with non-integer:" followed by the string: `SentinelChart.stringfree.cfg` is the same chart with `Free = "free"`, and `Book`'s guard stops on the first cancelled seat. In both cases the logic does not say what the answer is, and TLC will not guess. The model value is the exception, because TLC defines it as unequal to everything.
:::

Model values are the course's default for sets of things that have no arithmetic: seats, guests, bins, keys. `Seats = {aisle, middle, window}` gives three distinct values that TLC cannot add, order or confuse with a string. A spec over them can only compare them for equality, which is exactly what a seat is for. Chapter 12 shows one more benefit, symmetry, and its warning.

Compare the alternatives. Numbers, `Seats = 1..3`, invite arithmetic the system does not have: nothing stops an action from writing `s + 1` and inventing a fourth seat. Strings, `{"aisle", "middle", "window"}`, are safe from arithmetic, but an action can spell them too, and a misspelt `"aisel"` in an action is a new value rather than an error. The module cannot spell a model value at all: it reaches the seats only through the constant `Seats`, and SANY rejects a misspelt constant name. The cfg is another matter. Every bare name on the right of its `CONSTANTS` line is a model value, so a typo there makes a new value without complaint, exactly like a misspelt string; that is one more job for `ASSUME`. TLC prints a model value bare, as `aisle`, so you can tell it from the string `"aisle"` in a trace.

:::fold Write something before opening: the module says CONSTANTS Seats, Guests, Free. Which of the cfg's values were wrong in the second commit, and could TLC have known?
`Free = g1`. Each value on its own is fine, and TLC cannot know what you meant by the names. The module did have an expectation about how `Free` relates to the guests, but it lived only in a comment. TLC reads formulas, not comments.
:::

A *constant* is a name the module declares and the cfg defines. Change the values and you have a different model; the module is the same. That makes the cfg half of every result, and a cfg can be wrong in ways the module never sees. The cure was in 03-01: `ASSUME`, a formula about the constants that TLC checks before it computes a single state. The Warm-up asks you to write the one the box office needs.

:::fold Write something before opening: an ASSUME and an invariant are both formulas TLC checks. What is the difference?
An `ASSUME` must mention only constants, so it is true or false of the model as a whole, and it is part of the module: TLC checks it under every cfg that uses the module, before any state exists. An invariant is checked only when a cfg names it, and then in every reachable state. One that mentions only constants has the same value in every state, and TLC warns that it is a constant-level formula and suggests an `ASSUME` (the 05-01 Core's starter prints that warning). An `ASSUME` that fails means "this cfg does not describe the system the module is about"; an invariant that fails means "the system can reach a bad state".
:::

Put the two halves together and the habit of this chapter is complete. Choose representations that make bad states unwritable: a function, not a set of pairs. Write `TypeOK` and name it in the cfg, because nothing else checks kinds of values. Use model values for things without arithmetic. And state what the constants must satisfy with `ASSUME`, so that the cfg is checked as well as the module.

:::did-not-show
TLC checked three seats and three guests, in one model per cfg. It cannot check that a constant's name matches your intent; only an `ASSUME` you write turns that intent into a check. The run without `TypeOK` passed in a model where cancelled seats are lost forever: a pass says nothing about requirements the cfg did not name.
:::

## IN YOUR EDITOR

The specs are in `chapters/05-just-enough-set-theory/specs/`. Check this lesson's exercises with:

```sh
./tla check 05-05
```

The run without `TypeOK`, which finds nothing wrong:

{{output 05-just-enough-set-theory/specs/SentinelChart.notype}}

Before you trust a cfg, read its `CONSTANTS` line as if a stranger wrote it. Is each set the size the module's comments promise? Is any model value used for two constants? Then ask what the module assumes about its constants, and whether an `ASSUME` says so.

Read the cfg's own notation slowly the first few times. `Free = Free` reads "the constant `Free` is a fresh model value, also named `Free`". `Seats = {aisle, middle, window}` makes three fresh model values in one line and gives the constant the set of them. `Cap = 3` gives an ordinary number. The right-hand sides are values, not formulas: a cfg cannot say "some set of three seats", only which one.

Look for three shapes of assumption. Two constants that must not overlap. A set that must not be empty, because a quantifier over `{}` makes every `\A` true and every `\E` false (05-01). A number in a range, such as `MaxDelivery \in 1..Cap` for the storeroom of 05-04: a delivery bigger than a bin could never be put away, so a correct guard would never let it happen, and no check would tell you that a size you configured is dead. Write each one as an `ASSUME` next to the `CONSTANTS` it constrains, and a wrong cfg costs you one error message instead of a misleading pass. TLC's message names a failed assumption by its line and column in the module, not by what it means, so put a comment above each `ASSUME` saying, in words, what a cfg that breaks it got wrong.

## PRACTICE

**Warm-up.** A teammate's cfg gives `Free` the same model value as a guest. Write the `ASSUME` that stops TLC before it explores a single state.

**Core.** A teammate's storeroom marks empty bins with the string "empty", and its `TypeOK` checks only that every bin has an entry. Make `TypeOK` say what a bin holds, and keep numbers in the bins.

:::exercises

## EXPLAIN IT

Open `NOTES.md` and answer the three prompts under 05-05, about the Core exercise.

```text
What I built, and why it is correct:
Which assumption, if false, breaks it:
What TLC did not check here:
```

Compare your answers with "05-05 check your explanation" in `HINTS.md`.

## CARDS

```card
id: 05-05-a
q: A teammate's action writes 0 into a chart of guests. SANY accepts it and TLC runs. Why?
a: TLA+ is untyped: any value can go anywhere. Only an invariant such as TypeOK, named in the cfg, says the 0 is wrong.
```

```card
id: 05-05-b
q: How does an ASSUME differ from an invariant that mentions only constants?
a: The ASSUME is part of the module, so TLC checks it under every cfg; the invariant is checked only when a cfg names it. A failed ASSUME means the cfg is wrong, not the system.
```
