---
id: 05-02
title: Functions are total maps
minutes: 45
track: core
lab: state-space
lab_model: 05-just-enough-set-theory/specs/SeatChart
recall: [05-01-a, 03-04-a, 02-02-a]
skills: [abstraction, intent]
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->

## RECALL

One card from 05-01 on quantifiers as queries, one from 03-04 on distinct versus generated states, and one from chapter 02 on what an action says about a variable it does not mention. That last one decides today's Warm-up.

## COMMIT

The last lesson ended with a question: if a seat may have at most one guest, what shape should the data have? Here is the box office again, `specs/SeatChart.tla`, with the seats stored as a function:

```tla
TypeOK == seat \in [Seats -> Guests \cup {Free}]

Init == seat = [s \in Seats |-> Free]
```

`seat[s]` is read "seat of s": the guest in seat `s`, or `Free`, a special value that is not a guest (05-05 says exactly what it is). `[Seats -> T]` is read "the set of functions from Seats to T". `[s \in Seats |-> Free]` is read "the function that maps every s in Seats to Free". So `TypeOK` says: `seat` is one of the functions from the seats to the guests-or-free.

The cfg uses three seats (`aisle`, `middle`, `window`) and three guests (`g1`, `g2`, `g3`).

```commit
id: a
kind: number
prompt: How many functions are there in [Seats -> Guests \cup {Free}], with three seats and three guests?
answer: {{fact 05-just-enough-set-theory/specs/MCSeatChart distinct}}
band: exact | Right. Four choices for each of three seats, made independently.
band: close | Within 10 %. Recount: how many values can one seat take, and does the choice for one seat limit the next?
band: low | Under by more than half. You probably multiplied seats by values, which counts the arrows you could draw from a seat to a value, while a function picks one arrow for every seat at once. Or you forgot that Free is a value too, and raised three to the third. | misc=function-count-product
band: high | More than double. You may have counted every set of seat-value pairs, including ones that give a seat two values or none. A function gives each seat exactly one. | misc=elements-not-sets
band: other | If you said 81, you raised the wrong number to the wrong power: three to the fourth instead of four to the third. There are four values to choose from, and you choose three times, once per seat. | misc=function-count-product
```

The box office adds two rules, written into `Book`: the seat must be free, and the guest may hold only one seat at a time.

```commit
id: b
kind: number
prompt: TLC runs SeatChart from the empty house with those two rules. How many distinct states will it report?
answer: {{fact 05-just-enough-set-theory/specs/SeatChart distinct}}
band: exact | Right. Every chart where no guest holds two seats, and nothing else.
band: close | Within 10 %. Count the charts by how many seats are sold: none, one, two or three.
band: low | Under by more than half. You may have counted only the full houses, or only charts reached in a set order. TLC counts every chart on the way, too. | misc=counts-final-states-only
band: high | More than double. Different orders of booking that end in the same chart are one state, not several. | misc=counts-orderings
band: other | If you said the same number as before, you counted what TypeOK allows. The rules forbid charts where one guest holds two seats, and those are never reached. Count the charts with each guest in at most one seat. | misc=typeok-is-reachable-set
```

## LAB

:::lab state-space model=05-just-enough-set-theory/specs/SeatChart caption="What you're looking at: every seating chart TLC reached from the empty house, one node per chart, with Book and Cancel steps as edges. Count before you read the reveal."
:::

Or in the terminal. The first command counts the charts `TypeOK` allows, with a wrapper whose initial states are all of them at once; the second runs the box office from the empty house:

```sh
./tla check chapters/05-just-enough-set-theory/specs/MCSeatChart.cfg
./tla check chapters/05-just-enough-set-theory/specs/SeatChart.cfg
```

:::expected 05-just-enough-set-theory/specs/SeatChart

:::reveal a
{{fact 05-just-enough-set-theory/specs/MCSeatChart distinct}}. `MCSeatChart.tla` starts TLC from every function in `[Seats -> Guests \cup {Free}]` at once, so its distinct count is the size of that set.
:::

:::reveal b
{{fact 05-just-enough-set-theory/specs/SeatChart distinct}}, with no violation of `TypeOK` or `AtMostOneSeat`, both actions firing, and `HouseFull` reached. The other charts allowed by `TypeOK` give some guest two or three seats, and `Book` never makes one.
:::

## REASON

If you said 12, you counted arrows from a seat to a value, but a chart is not a set of arrows: it is one arrow per seat, chosen all at once. If you said 27, you had the right method and left out `Free`, which a seat can hold like any guest.

<!-- lint-allow: number reason=derived from the constants Seats and Guests; reveal a prints the fact it must equal -->
Choose the aisle seat's value: four options. For each, choose the middle seat's: four again. Then the window's. That is 4 × 4 × 4 = 64, the count in reveal a. In general there are |T| to the power |S| functions from `S` to `T`, which is why `[S -> T]` grows so fast: each seat you add to the cfg multiplies the ceiling by |T|, and each guest you add raises the number being multiplied.

:::math src=chapters/05-just-enough-set-theory/specs/SeatChart.tla
A TLA+ function is a total map: it has a domain, `DOMAIN seat`, and exactly one value for every element of that domain. `[S -> T]` is the set of every such function with domain `S` and values in `T`. Two functions are equal when they have the same domain and agree at every point.
:::

"Total" is the word that fixes the double booking. A dictionary in a program can be missing a key; a TLA+ function cannot. And a function cannot give one seat two values: `seat[s]` is one thing. The bad state from 05-01, one seat with two guests, is not a state you can write down any more. Compare the guards: the set of pairs needed a quantified query to ask "is the seat taken?", and the function asks `seat[s] = Free`. The representation does the work the query used to do.

What the representation does not do is the other rule. A guest holding two seats is still a perfectly good function, so `Book` needs a guard for it, and `AtMostOneSeat` checks it:

```tla
\* The seats a guest holds, as a set: a query over the chart.
SeatsOf(g) == {s \in Seats : seat[s] = g}

\* No guest holds two seats.
AtMostOneSeat == \A g \in Guests : Cardinality(SeatsOf(g)) <= 1
```

`SeatsOf(g)` looks like `seat[s]`, but it is a different thing. `seat` is a function: a value, stored in a variable, with a domain you can ask for. `SeatsOf` is an *operator*: a definition with a parameter, which TLC expands wherever it is used. You cannot store an operator in a variable or ask for its domain. Square brackets apply a function; round brackets apply an operator.

Two arrows, two meanings, and they are easy to swap. `[Seats -> T]`, with the plain arrow, is a set: every chart there is. `[s \in Seats |-> Free]`, with the bar, is one function: the empty house. So `TypeOK` says `seat \in [Seats -> ...]`, membership in the set, and `Init` says `seat = [s \in Seats |-> Free]`, equality with one chart. Write `Init == seat \in [Seats -> Guests \cup {Free}]` by mistake and the box office opens with every chart at once, including charts where one guest already holds all three seats. SANY has nothing to object to, because it is a well-formed spec. It is a different spec. `MCSeatChart.tla` is that spec on purpose, as a counting device.

That is the gap between the two counts: {{fact 05-just-enough-set-theory/specs/MCSeatChart distinct}} charts are functions, and {{fact 05-just-enough-set-theory/specs/SeatChart distinct}} of them are reachable: the gap between `TypeOK` and the actions from 05-01, now with functions.

TLC prints a function as a list of pairs joined together. Here is the break-it-on-purpose check from 03-03, claiming the house never sells out (`SeatChart.neverfull.cfg`):

{{trace 05-just-enough-set-theory/specs/SeatChart.neverfull}}

`:>` is read "maps to" and `@@` is read "joined with". Three bookings, and the house is full.

Now the new update. `[seat EXCEPT ![s] = g]` is read "seat, except that s now maps to g": a new function, equal to `seat` everywhere but at `s`.

:::fold Write something before opening: why not write the update as seat'[s] = g, the way you would assign to an array?
Because an action is a formula about two states, not a command. `seat'[s] = g` says one thing about the new chart: its value at `s` is `g`. It says nothing about the other seats, so in the mathematics they could become anything. TLC refuses before it gets that far. TLC works out a successor by finding a value for each primed variable, and it meets `seat'[s]` before anything has given `seat'` a value, so there is nothing to look inside. Your terminal says only "TLC threw an unexpected exception."; the raw log adds "In evaluation, the identifier seat is either undefined or not an operator." Read "undefined" as "`seat'` has no value yet", not as "you never declared `seat`". The Warm-up starts from exactly that line.
:::

:::tlc src=chapters/05-just-enough-set-theory/exercises/02-ex2-two-shows/SeatChart.cfg
Applying a function to a value outside its domain has no defined result in the mathematics. TLC stops with an error: "Attempted to apply function: ... to argument `<<matinee, aisle>>`, which is not in the domain of the function." The Core exercise's starter does exactly that, by asking a chart of seats about a pair of a show and a seat.
:::

:::did-not-show
TLC checked one model, three seats and three guests, from the empty house. It did not check larger theatres, payment, or two clerks booking at once. The wrapper's count of {{fact 05-just-enough-set-theory/specs/MCSeatChart distinct}} is a count of the charts `TypeOK` allows, not of anything the box office does.
:::

## IN YOUR EDITOR

The specs are in `chapters/05-just-enough-set-theory/specs/`. Check this lesson's exercises with:

```sh
./tla check 05-02
```

The wrapper that counts every chart `TypeOK` allows:

{{output 05-just-enough-set-theory/specs/MCSeatChart}}

Three habits help with functions in traces and cfgs:

- Read a long function value seat by seat, not as a line. Better, compare two consecutive states and find the one seat that changed: an action built with `EXCEPT` changes exactly the entries it names, so a step that changes two seats points at an action that names two, or at a mistake.
- Equal functions print equally. If two states in a trace look the same, they are the same chart, and the step between them changed some other variable or nothing at all.
- When `TypeOK` uses `[S -> T]`, work out |T| to the power |S| before you add a constant to the cfg. That number is a ceiling on what TLC may have to store.

One more piece of `EXCEPT` you will meet in the next two lessons. Inside the brackets, `@` stands for the old value at the point being changed: `[qty EXCEPT ![b] = @ + 1]` is read "qty, except that b now maps to its old value plus one". It saves writing `qty[b]` twice, and it makes a step that adds one unit look like one.

Some data needs two keys: a chart per show, a light per floor and room. TLA+ has no special functions of two arguments. A function whose domain is a set of pairs does the job, and the notation lets you leave out the pair's brackets. An office's lights, with `Floors` and `Rooms` as constants:

```tla
\* One switch for every pair of a floor and a room.
TypeOK == light \in [Floors \X Rooms -> {"on", "off"}]
Init   == light = [x \in Floors \X Rooms |-> "off"]

\* light[f, r] means light[<<f, r>>]: one entry, at one pair.
Flip(f, r) ==
    light' = [light EXCEPT ![f, r] = IF @ = "on" THEN "off" ELSE "on"]
```

`light[f, r]` is read "light of f, r". In `[x \in Floors \X Rooms |-> "off"]`, `x` is a whole pair, and `x[1]` and `x[2]` are its two parts, because a pair is a sequence of length 2 (05-03). `EXCEPT ![f, r]` changes the one entry at that pair, and `@` is its old value. The Core exercise moves the seating chart to this shape.

## PRACTICE

**Warm-up.** `Book` is written the way an array assignment would be, and TLC stops on it. Rewrite the update with `EXCEPT`.

**Core.** The box office sells two shows. Finish a teammate's change that turns the chart into a function of a show and a seat.

:::exercises

## EXPLAIN IT

Open `NOTES.md` and answer the three prompts under 05-02, about the Core exercise.

```text
What I built, and why it is correct:
Which assumption, if false, breaks it:
What TLC did not check here:
```

Compare your answers with "05-02 check your explanation" in `HINTS.md`.

## CARDS

```card
id: 05-02-a
q: How many functions does [S -> T] contain, for finite sets S and T?
a: |T| to the power |S|: one independent choice of value from T for each element of S.
```

```card
id: 05-02-b
q: Why does an action update a function with [f EXCEPT ![x] = v] and not with f'[x] = v?
a: f'[x] = v only says what the new function is at x; it says nothing about the other points. EXCEPT names the whole new function: f everywhere, except v at x.
```
