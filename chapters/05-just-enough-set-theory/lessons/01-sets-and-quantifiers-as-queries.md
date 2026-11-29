---
id: 05-01
title: Sets and quantifiers as queries
minutes: 45
track: core
lab: none
recall: [02-04-a, 03-05-a, 03-03-a]
skills: [abstraction, intent]
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->

## RECALL

One card from chapter 02 on reading `/\` and `\/` as filters, one from 03-05 on what a cfg that names only `TypeOK` has checked, and one from 03-03 on a pass with nothing in it. All three come back today: `\E` and `\A` filter a whole set the way `/\` and `\/` filter states, a cfg that names only `TypeOK` returns in the state counts, and a pass with nothing in it returns in the note on `HouseFull` in a theatre with no seats.

## COMMIT

A box office sells seats. A teammate modelled the sales as one set of pairs: `<<aisle, g1>>` in the set means guest `g1` holds the aisle seat. Here is their spec, `specs/SeatBooking.tla`, cut to the parts that matter:

```tla
TypeOK == bookings \subseteq Seats \X Guests

Init == bookings = {}

\* The teammate's guard: "this guest has not booked this seat yet".
Book(s, g) ==
    /\ <<s, g>> \notin bookings
    /\ bookings' = bookings \cup {<<s, g>>}

Cancel(s, g) ==
    /\ <<s, g>> \in bookings
    /\ bookings' = bookings \ {<<s, g>>}
```

Six pieces of notation, each with its spoken reading. `{}` is the empty set. `<<s, g>>` is a pair, read "the tuple s, g". `\X` is read "cross": `Seats \X Guests` is the set of every pair whose first part is a seat and whose second part is a guest. `\cup` is read "union", `S \ T` is read "S minus T", and `\notin` is read "is not an element of". So `Book(s, g)` adds the pair, as long as that exact pair is not there yet, and `Cancel(s, g)` takes it out again.

The cfg uses two seats, `aisle` and `window`, and two guests, `g1` and `g2`. It checks `NoDoubleBooking`: no seat is sold to two different guests.

```commit
id: a
kind: choice
prompt: TLC checks NoDoubleBooking on the teammate's SeatBooking. What will it report?
choice: x | No violation: the guard stops a seat from being sold twice. | misc=pair-for-element
choice: y | A violation: one seat ends up sold to both guests. | correct
choice: z | An error: TLC cannot check a claim about pairs inside a set. | misc=confuses-error-violation
feedback: x | Read the guard aloud: "the pair seat-and-this-guest is not in the set". It says nothing about other guests. The seat can be free for g2 while g1 already holds it.
feedback: z | A set of pairs is ordinary data for TLC, and NoDoubleBooking is an ordinary claim about one state. Nothing is malformed. The claim is false somewhere.
```

Now the fix the lesson derives. The guard should ask whether *anyone* holds the seat: `~\E h \in Guests : <<s, h>> \in bookings`. `specs/GuardedSeatBooking.tla` is the same spec with that guard.

```commit
id: b
kind: number
prompt: TLC checks GuardedSeatBooking with the same two seats and two guests. How many distinct states will it report?
answer: {{fact 05-just-enough-set-theory/specs/GuardedSeatBooking distinct}}
band: exact | Right. Each seat is free or held by exactly one of the two guests, and every combination is reachable.
band: close | Within 10 %. Count again seat by seat: what can one seat look like, and are the two seats independent?
band: low | Under by more than half. You may have counted the pairs themselves, or only one booking at a time. A state is the whole set of pairs at one moment. | misc=elements-not-sets
band: high | More than double. You probably counted orders of bookings as different states. Selling the aisle then the window ends in the same set as the reverse. | misc=counts-orderings
band: other | Count seat by seat: each seat is free or held by one of the two guests, and the two seats are independent. If you said 16, you counted every set of pairs that TypeOK allows, every subset of the four possible pairs; the guard rules out the ones with a seat sold twice. | misc=typeok-is-reachable-set
```

## LAB

Run the teammate's box office, then the fixed one:

```sh
./tla check chapters/05-just-enough-set-theory/specs/SeatBooking.cfg
./tla check chapters/05-just-enough-set-theory/specs/GuardedSeatBooking.cfg
```

:::expected 05-just-enough-set-theory/specs/SeatBooking

:::reveal a
`NoDoubleBooking` is violated, with a trace of {{fact 05-just-enough-set-theory/specs/SeatBooking trace_states}} states: two `Book` steps sell the same seat to two different guests. The teammate's guard let the second sale through, because that guest had not bought that seat before.
:::

:::reveal b
TLC reports {{fact 05-just-enough-set-theory/specs/GuardedSeatBooking distinct}} distinct states and no violation, with both actions firing and `HouseFull` reached. The teammate's version, checked with only `TypeOK` (`specs/SeatBooking.typeok.cfg`), reaches {{fact 05-just-enough-set-theory/specs/SeatBooking.typeok distinct}}: every set of pairs there is.
:::

## REASON

If you picked "no violation", you read `<<s, g>> \notin bookings` as "seat `s` is free". It says something smaller: this guest has not bought this seat. Here is how TLC took that apart:

{{trace 05-just-enough-set-theory/specs/SeatBooking}}

The first sale is fine. The second asks the guard about a different pair, finds it missing, and goes ahead. The set now holds two pairs with the same seat, and nothing in the spec ever looked.

So what does "is the seat taken?" look like, written against a set of pairs? A set answers exactly one question directly: is this thing an element? Every other question is a query you build from that one. "Is seat `s` taken?" means "is there some guest `h` with `<<s, h>>` in the set?".

:::fold Write something before opening: write "seat s is taken" as a formula over bookings.
`\E h \in Guests : <<s, h>> \in bookings`. `\E` is read "there exists": "there exists an `h` in `Guests` such that the pair is in the set". If you know SQL, it is `EXISTS (SELECT 1 FROM bookings WHERE seat = s)`. The fixed guard is its negation, `~\E h \in Guests : <<s, h>> \in bookings`, read "no guest holds seat `s`".
:::

Its partner is `\A`, read "for all". `NoDoubleBooking` is built from it:

```tla
NoDoubleBooking ==
    \A s \in Seats :
        \A g, h \in Guests :
            (<<s, g>> \in bookings /\ <<s, h>> \in bookings) => g = h
```

Read it as a query that must come back empty: look at every seat and every two guests; if both hold the seat, they are the same guest. `=>` is read "implies". TLC evaluates it the way you would by hand, one combination at a time. That only works because `Seats` and `Guests` are small finite sets, which is why every constant in this course comes with a comment saying how big the cfg makes it.

One detail repays a second look. `\A g, h \in Guests` runs over every way of picking two guests, and that includes picking the same guest twice. Nothing about two names makes them name two different things. That is why the requirement ends in `=> g = h`. Try writing "no seat is held by two guests" the obvious way instead, as `~(<<s, g>> \in bookings /\ <<s, h>> \in bookings)` under the same quantifiers. Now let `g` and `h` both be `g1`, and let `g1` hold the aisle seat. Both conjuncts now ask about the same pair, which is in the set, so the inner formula is false, and the invariant fails in a state that is perfectly fine. You would have written "no seat is ever sold", which is a claim about a theatre with no customers.

:::math src=chapters/05-just-enough-set-theory/specs/GuardedSeatBooking.tla
Over a finite set, `\E x \in S : P` is a disjunction with one disjunct per element, and `\A x \in S : P` is a conjunction. Over the empty set the disjunction is `FALSE` and the conjunction is `TRUE`. So `HouseFull`, which is `\A s \in Seats : ...`, would hold in every state of a theatre with no seats.
:::

:::fold Write something before opening: the fixed spec has a guard that refuses a double booking and an invariant that forbids one. Is one of them redundant?
They do different jobs. The guard is part of the system: it says what the box office does. The invariant is part of the claim: it says what must never happen, and TLC checks it against whatever the actions do. The teammate's guard was wrong, and `NoDoubleBooking` is what caught it. Delete the invariant and a broken guard passes in silence. That is why the Core asks for both, and why the course runs your invariant against a box office with a looser rule, where it has to fail.
:::

Sets also build new sets. `{x \in S : P}` keeps the elements of `S` that satisfy `P`; it is a filter, like `WHERE`. `{e : x \in S}` computes `e` for each element; it is a map, like `SELECT e`. For example, the guests who hold some seat:

```text
{g \in Guests : \E s \in Seats : <<s, g>> \in bookings}
```

`Cardinality`, from the standard module `FiniteSets`, counts the elements of a finite set. The Warm-up uses all three.

:::fold Write something before opening: the fixed spec reaches fewer distinct states than the teammate's spec with only TypeOK. Why, and which count does TypeOK describe?
<!-- lint-allow: number reason=derived from the constants Seats and Guests; the facts below confirm both counts -->
The four possible pairs make 2 × 2 × 2 × 2 = 16 sets of pairs, and `TypeOK` allows all of them. The teammate's spec reaches every one ({{fact 05-just-enough-set-theory/specs/SeatBooking.typeok distinct}} distinct states), because its guard never refuses a new pair. With the fixed guard, each seat is free or held by one guest, three choices per seat: 3 × 3 = 9 ({{fact 05-just-enough-set-theory/specs/GuardedSeatBooking distinct}}). `TypeOK` describes what values are allowed. The actions decide what is reachable.
:::

Notice what the fix cost. The guard went from one membership test to a quantified query, and the representation still allows a double booking: you can write the set `{<<aisle, g1>>, <<aisle, g2>>}` down, and only the guard keeps it out. That is the question the chapter opened with. If one seat must have at most one guest, a set of pairs is the wrong shape, because it says nothing about "at most one". The next lesson stores the seats so that two guests in one seat cannot even be written down.

:::did-not-show
The checks covered two seats and two guests, and only `Book` and `Cancel` as written. They did not model payment, refunds, a guest changing seats, or two box offices selling at once (chapter 06). `NoDoubleBooking` holding in the fixed model says nothing yet about larger theatres. Whether it holds with more seats is a question for a bigger cfg, not for reading the guard (05-review shows that reasoning failing).
:::

## IN YOUR EDITOR

The specs are in `chapters/05-just-enough-set-theory/specs/`. Check this lesson's exercises with:

```sh
./tla check 05-01
```

The fixed box office, with its witness and both actions:

{{output 05-just-enough-set-theory/specs/GuardedSeatBooking}}

When you write a quantifier, say the query in words first, out loud or in a comment. Most requirements fall into a handful of shapes:

| In words | As a query over `bookings` |
|---|---|
| some seat is free | `\E s \in Seats : ~\E g \in Guests : <<s, g>> \in bookings` |
| no seat has two guests | `\A s \in Seats : \A g, h \in Guests : ... => g = h` |
| the seats that are sold | `{s \in Seats : \E g \in Guests : <<s, g>> \in bookings}` |
| how many seats are sold | `Cardinality` of that set |
| everyone is seated | `\A g \in Guests : \E s \in Seats : <<s, g>> \in bookings` |

"Some" becomes `\E`, "every" and "no" become `\A`, "the ones that" becomes a filter, and "how many" becomes `Cardinality`. Swapping `\E` and `\A` is easy to miss on the page (05-review is built on that slip); reading the formula back in words catches it. Then check which variable each name is bound to. In `\A s \in Seats : \E g \in Guests : ...`, `s` and `g` exist only inside the formula. A name used outside its quantifier is an error SANY catches at once.

## PRACTICE

**Warm-up.** Write the set of seats that some guest holds, and TLC checks that it has as many elements as the set of pairs.

**Core.** The venue adds a rule: a guest may hold only one seat at a time. Write it as a guard and as an invariant. The course checks your invariant against a box office that lets a guest hold two seats, where it must fail.

:::exercises

## EXPLAIN IT

Open `NOTES.md` and answer the three prompts under 05-01, about the Core exercise.

```text
What I built, and why it is correct:
Which assumption, if false, breaks it:
What TLC did not check here:
```

Compare your answers with "05-01 check your explanation" in `HINTS.md`.

## CARDS

```card
id: 05-01-a
q: In GuardedSeatBooking, what does the guard ~\E h \in Guests : (the pair of s and h) \in bookings ask, in words?
a: Whether no guest holds seat s. The \E part is a query over the set of pairs, true as soon as one guest h is paired with s; the ~ negates it.
```

```card
id: 05-01-b
q: The teammate's guard asked whether the pair of s and g was missing from bookings. Why did TLC find a double booking?
a: The guard asks whether this guest has this seat, not whether anyone does. A second guest passes it for a seat that is already sold.
```
