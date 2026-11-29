<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# Concepts: 05 · Just enough set theory

A recap of each lesson in plain words, for when you come back later. It is not a replacement for the lessons: they have the predictions, the runs and the derivations. The error messages quoted here are the real ones, from the course's generated output on the pinned tools.

## 05-01 · Sets and quantifiers as queries

**The idea.** A set is a collection of distinct values with no order. The only question a set answers directly is membership: `x \in S`, read "x is an element of S". Every other question is a query built on that one. `\E x \in S : P`, read "there exists an x in S such that P", is true when at least one element satisfies `P`. `\A x \in S : P`, read "for all x in S, P", is true when every element does. Over a finite set, `\E` is a big disjunction and `\A` a big conjunction, and TLC evaluates them one element at a time. Over the empty set, `\E` is `FALSE` and `\A` is `TRUE`.

Sets also make new sets. `S \cup T` is the union, `S \ T` the elements of `S` not in `T`, and `S \X T` (read "S cross T") the set of every pair `<<s, t>>`. `{x \in S : P}` filters, like SQL's `WHERE`, and `{e : x \in S}` maps, like `SELECT e`. `Cardinality(S)`, from the standard module `FiniteSets`, counts a finite set.

The lesson's failure: sales stored as a set of `<<seat, guest>>` pairs, with the guard `<<s, g>> \notin bookings`. That asks whether this guest holds this seat, not whether anyone does, so a second guest can buy a sold seat. The fix is a query: `~\E h \in Guests : <<s, h>> \in bookings`. Even fixed, the representation can express a double booking; only the guard keeps it out.

**A worked example (not from the exercises).** A team's on-call rota is a set of `<<day, engineer>>` pairs. "Every day has someone on call" is `\A d \in Days : \E e \in Engineers : <<d, e>> \in rota`. "Nobody is on call two days running" is `\A e \in Engineers : \A d \in Days : <<d, e>> \in rota => <<DayAfter(d), e>> \notin rota`, given an operator `DayAfter` on days. Each is a sentence you could say to the team first.

**Real mistakes.**

- *Testing a pair when you meant its first part.* TLC's trace for the teammate's box office ends with `bookings = {<<aisle, g1>>, <<aisle, g2>>}`: one seat, two guests.
- *Counting what `TypeOK` allows instead of what is reachable.* With only `TypeOK` checked, the teammate's model reaches every one of the sets of pairs; the fixed guard reaches far fewer. `TypeOK` describes kinds of values; actions decide reachability.
- *Expecting `\A` over an empty set to be false.* It is `TRUE`: a claim about every seat of a theatre with no seats has nothing to refute it. A witness such as `HouseFull` is only evidence when the set it ranges over is not empty.

**Read more.** Sets, quantifiers and the operators above are introduced in [*Specifying Systems*](https://lamport.azurewebsites.net/tla/book.html), whose first chapter covers the simple math, and whose summary of TLA+ near the end lists every operator (free to download from that page).

## 05-02 · Functions are total maps

**The idea.** A function `f` has a domain, `DOMAIN f`, and exactly one value `f[x]` for every `x` in it. That is what "total" means: no missing keys, no key with two values. `[S -> T]` is the set of every function from `S` to `T`; it has |T| to the power |S| elements, one independent choice per element of `S`. `[x \in S |-> e]` builds the function that maps each `x` to `e`. `[f EXCEPT ![x] = v]` is the function equal to `f` everywhere except that `x` now maps to `v`; inside it, `@` stands for the old value `f[x]`. A function of two arguments is a function whose domain is a set of pairs: `[Floors \X Rooms -> T]` is the set of them, `[x \in Floors \X Rooms |-> e]` builds one (there `x` is a pair, with parts `x[1]` and `x[2]`), `light[f, r]` means `light[<<f, r>>]`, and `[light EXCEPT ![f, r] = v]` changes the one entry at that pair.

Storing the seats as `seat \in [Seats -> Guests \cup {Free}]` makes the double booking unwritable: a seat has one value. Rules that are still expressible, such as one guest holding two seats, still need a guard and an invariant.

**A worked example.** A thermostat per room: `target \in [Rooms -> 15..25]`. With three rooms that is 11 × 11 × 11 = 1331 possible settings, before any other variable. Raising one room by one degree is `target' = [target EXCEPT ![r] = @ + 1]`. Writing `target'[r] = target[r] + 1` instead describes only room `r` and leaves the rest unspecified.

**Real mistakes.**

- *Assigning to one entry.* `seat'[s] = g` stops TLC. The terminal says "TLC threw an unexpected exception.", and the raw log gives the cause: "In evaluation, the identifier seat is either undefined or not an operator." Here "undefined" means that `seat'` has no value yet when TLC meets it.
- *Applying a function outside its domain.* "Attempted to apply function: (aisle :> Free @@ window :> Free) to argument `<<matinee, aisle>>`, which is not in the domain of the function." A chart of seats was asked about a pair of a show and a seat.
- *Reading TLC's printing of functions.* `(aisle :> g1 @@ middle :> Free)` is read "aisle maps to g1, joined with middle maps to Free".

**Read more.** Functions, `EXCEPT` and `[S -> T]` are covered in [*Specifying Systems*](https://lamport.azurewebsites.net/tla/book.html); its index and its summary of TLA+ point to each one.

## 05-03 · Records, sequences, SUBSET

**The idea.** `SUBSET S`, read "the set of all subsets of S", contains every subset, including `{}` and each element on its own. `\E R \in SUBSET S` lets TLC try every combination, which is how you model a dialog where a user ticks any boxes they like. `R \subseteq S` is read "R is a subset of S", and `R \in SUBSET S` means the same thing.

A record is a function from field names to values: `[from |-> u, to |-> v]` with `r.from` meaning `r["from"]`. The set of all records with given fields is written with colons: `[from: Users, to: Users]`. A sequence is a function with domain `1..n`, and `s[i]` is its element at position `i`, counting from 1. The standard module `Sequences` gives `<< >>`, `Append(s, e)`, `Len(s)`, `Head(s)` (the first element), `Tail(s)` (all but the first) and `Seq(S)`, the set of all finite sequences over `S`. `Seq(S)` is infinite for every nonempty `S`, so TLC can test membership in it but cannot enumerate it.

The lesson's failure: `Share` allowed any nonempty subset of the sharer's rights, including `{"write"}` alone, which breaks `WriteNeedsRead`. The fix filters the combinations.

**A worked example.** A pizza order is a record `[size |-> "large", toppings |-> T]` with `T \in SUBSET Toppings`, and the cfg makes the toppings model values. "No order has both pineapple and anchovies" is `~({pineapple, anchovies} \subseteq o.toppings)`. Writing `\in` there instead of `\subseteq` asks whether that two-element set is itself one of the toppings. With model values TLC answers `FALSE` without complaint, so the property can never fail: the trap in 05-ai1.

**Real mistakes.**

- *A record where a set of records was meant.* TypeOK with `[from |-> Users, ...]` stops TLC with "Attempted to check if element: [from |-> owner, ...] is in the record: [from |-> {...}, ...]".
- *Starting from an infinite set.* `Init` with `queue \in Seq(Passengers)` stops TLC with "In computing initial states, the right side of \IN is not enumerable."
- *Forgetting single-element subsets.* The sharing bug.
- *Counting from 0.* `log[0]` asks a sequence for a point outside its domain `1..Len(log)`, the same mistake as asking a chart of seats about a show.
- *Taking from an empty sequence.* `Head(<< >>)` and `Tail(<< >>)` have no defined value, so an action that takes from a queue needs a guard that the queue is not empty.

**Read more.** Records, tuples and the `Sequences` module are in [*Specifying Systems*](https://lamport.azurewebsites.net/tla/book.html), including its chapter on the standard modules.

## 05-04 · CHOOSE is deterministic

**The idea.** `CHOOSE x \in S : P` denotes one element of `S` that satisfies `P`. Which one is unspecified, but given the same values of `S` and `P` it always denotes the same element. It is not random, and it is not "any". When `S` and `P` mention only constants, it is one value for the whole spec; when they mention variables, it can change as they do, but it never offers TLC a choice of next states. If nothing satisfies `P`, TLC stops with an error. To model a choice the world makes, write `\E x \in S : ...`, which allows one step per choice. Use `CHOOSE` when every possible pick gives the same result.

`LET name == e IN body` names a value inside a formula. `RECURSIVE Op(_)` announces an operator that refers to itself, such as a sum over a set: pick an element with `CHOOSE`, add the sum of the rest, stop at `{}`. There the pick does not matter, so `CHOOSE` is safe.

The lesson's failure: deliveries of "some size" written with `CHOOSE`. TLC explored one size, the guard's bug needs the other, and the model passed with every action firing and the witness reached.

**A worked example.** A load balancer "sends the request to some healthy server". `CHOOSE s \in healthy : TRUE` sends every request to the server it picks for the current `healthy` set, so it never explores the alternatives, and a bug that needs two servers busy at once may never appear. `\E s \in healthy : Send(s)` explores all of them. By contrast, `Max(S) == CHOOSE x \in S : \A y \in S : x >= y` is fine: only one element qualifies.

**Real mistakes.**

- *`CHOOSE` for an environment choice.* Passes silently; only a witness that needs the missing choice, or a claim that it never happens, exposes it.
- *A recursion that never shrinks.* `qty[b] + Total(S)` instead of `Total(S \ {b})` (`specs/RunawayTotal.tla`) stops TLC with "This was a Java StackOverflowError."
- *Forgetting `RECURSIVE`.* Without the declaration (`specs/UndeclaredTotal.tla`), SANY reports "Unknown operator: `Total'." at the line where `Total` calls itself.

**Read more.** [*Specifying Systems*](https://lamport.azurewebsites.net/tla/book.html) covers `CHOOSE` in section 6.6 and recursive *function* definitions in sections 5.5 and 6.3. The book predates `RECURSIVE` operator definitions, which came with TLA+ version 2 and are described in Lamport's [TLA+ Version 2: A Preliminary Guide](https://lamport.azurewebsites.net/tla/tla2-guide.pdf).

## 05-05 · Constants and model values

**The idea.** TLA+ is untyped. Every value lives in one universe, and a function may map one seat to a guest and the next to 0. `TypeOK` is not a declaration; it is an invariant you write and name in the cfg, and nothing else checks kinds of values. A *constant* is a name the module declares and the cfg defines; a different cfg is a different model. A *model value* is a value TLC invents for a cfg line such as `Free = Free`: equal to itself and unequal to everything else. An untyped one, which is every model value in this chapter, can be compared with anything without error. TLC stops with an error when an operator gets a value of the wrong kind, such as `<` given a string or `=` between a number and a string: the logic does not say what the answer is, and TLC will not guess. `ASSUME P`, where `P` mentions only constants, is checked once, before any state, and turns a cfg mistake into an error.

**A worked example.** A spec of a parking garage declares `CONSTANTS Levels, SpacesPerLevel` and assumes `Levels # {} /\ SpacesPerLevel \in 1..50`. A cfg with `Levels = {}` would otherwise pass every invariant of the form `\A l \in Levels : ...`, because each is true when there are no levels; with the `ASSUME` it stops at once with an assumption error. A comment above the `ASSUME` says what such a cfg got wrong.

**Real mistakes.**

- *A sentinel of the wrong kind.* Without `TypeOK`, a cancelled seat holding `0` is never free again, and TLC finds nothing wrong. With it, `TypeOK` is violated at the step that wrote the `0`.
- *Two constants with one value.* With `Free = g1`, the initial state already gives `g1` every seat.
- *A string among numbers.* "The first argument of < should be an integer, but instead it is:" followed by the string, raised in an action that did nothing wrong.
- *A string as a sentinel.* With `Free = "free"` instead of a model value, a 0 in a seat stops TLC in `Book`'s guard: "Attempted to check equality of integer 0 with non-integer:" followed by the string (`specs/SentinelChart.stringfree.cfg`).

**Read more.** Constants, `ASSUME` and model values in TLC are described in [*Specifying Systems*](https://lamport.azurewebsites.net/tla/book.html), chapter 14 on the TLC model checker.
