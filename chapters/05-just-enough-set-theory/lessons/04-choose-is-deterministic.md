---
id: 05-04
title: CHOOSE is deterministic
minutes: 45
track: core
lab: none
recall: [05-03-a, 05-02-b, 03-03-b]
skills: [abstraction, intent]
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->

## RECALL

One card from 05-03 on the subsets of a set, one from 05-02 on `EXCEPT`, and one from 03-03 on how `./tla` checks a witness. Today a model passes every check you know, including the witness, and is still wrong.

## COMMIT

A storeroom with two bins, `left` and `right`, each holding up to `Cap = 3` units. A delivery brings between 1 and `MaxDelivery = 2` units at once. A teammate wrote `specs/ChosenDelivery.tla`, and wrote "some delivery arrives" like this:

```tla
\* "Some delivery arrives." The teammate wrote the size with CHOOSE.
Deliver(b) ==
    LET n == CHOOSE k \in 1..MaxDelivery : TRUE
    IN  /\ qty[b] < Cap
        /\ qty' = [qty EXCEPT ![b] = @ + n]
```

`LET n == ... IN ...` is read "let n be ..., in ...": it names a value for use in the formula after `IN`. `CHOOSE k \in S : P` is read "choose a k in S such that P". `1..MaxDelivery` is the set of integers from 1 to `MaxDelivery`. Look at the guard too: it checks that the bin has room for one more unit, not for the whole delivery. The requirement is `WithinCapacity`: no bin ever holds more than `Cap`.

```commit
id: a
kind: choice
prompt: TLC checks WithinCapacity on ChosenDelivery. What will it report?
choice: x | A violation: a delivery of 2 into a bin holding 2 overflows it. | misc=choose-is-random
choice: y | No violation, with every action firing and the witness reached. | correct
choice: z | An error: CHOOSE needs exactly one k that satisfies its condition, and TRUE has two. | misc=choose-needs-unique
feedback: x | That delivery would overflow, if it could happen. But CHOOSE does not pick a fresh size each time. It denotes one value, the same on every delivery. Which one? The verdict tells you.
feedback: z | CHOOSE is happy with many candidates. It denotes one of them, always the same one. When no candidate satisfies the condition, its value in the math is unspecified, and TLC reports an error. Having several candidates is never an error.
```

## LAB

The teammate's storeroom, then the same storeroom with the size written with `\E`:

```sh
./tla check chapters/05-just-enough-set-theory/specs/ChosenDelivery.cfg
./tla check chapters/05-just-enough-set-theory/specs/AnyDelivery.cfg
```

:::expected 05-just-enough-set-theory/specs/ChosenDelivery

:::reveal a
No violation, in {{fact 05-just-enough-set-theory/specs/ChosenDelivery distinct}} distinct states, with both actions firing and `BinFull` reached. `AnyDelivery.tla` changes one line, `\E n \in 1..MaxDelivery :` in place of the `LET`, and TLC finds the overflow after a trace of {{fact 05-just-enough-set-theory/specs/AnyDelivery trace_states}} states.
:::

## REASON

If you picked "a violation", you read `CHOOSE` as "pick any". That is what the teammate meant, and it is not what the formula says.

:::math src=chapters/05-just-enough-set-theory/specs/ChosenDelivery.tla
`CHOOSE x \in S : P` denotes some element of `S` that satisfies `P`. Which one is left unspecified, but given the same values of `S` and `P`, it always denotes the same element. It is not random. If `S` and `P` mention only constants, as here, it is one value for the whole spec. If they mention variables, it can change when those variables do, but it is never a choice between several next states. If no element satisfies `P`, the value is unspecified, and TLC stops with an error.
:::

So every delivery in the teammate's model has the same size.

:::fold Write something before opening: which size did TLC's CHOOSE pick here? Work it out from the verdict, without opening any file.
One unit. If it had picked 2, the first delivery to a bin would bring it to 2, which is below `Cap = 3`, so the guard would allow a second delivery and the bin would hold 4. TLC found no violation, so that never happened, so the size was not 2. The only other choice is 1. The math does not say which element `CHOOSE` denotes; TLC picks one, the same one every time, and this model happens to make the choice visible.
:::

Now look at what the passing run checked. `WithinCapacity` held. Both actions fired. The witness `BinFull` was reached: a bin did fill up, one unit at a time. Every check from chapter 03 came back green, and a delivery of two units into a nearly full bin, the one case that breaks the guard, was never even tried. Coverage counts actions, not values of `n`. A witness asks whether a state is reachable, and a full bin is reachable without the big delivery.

:::fold Write something before opening: a state cannot remember how it was reached. So how could a check from chapter 03 have caught the missing delivery?
Give the state a memory. Add a variable that records the size of the most recent delivery, and the question "did a big delivery ever happen?" becomes a question about one state. Then break it on purpose, as in 03-03: claim that no delivery is ever `MaxDelivery` units, and demand a violation. With `CHOOSE` the claim holds, and that pass is the alarm. The Core exercise ships with exactly that variable and that claim, in a cfg of its own.
:::

Here is what the one-line change finds:

{{trace 05-just-enough-set-theory/specs/AnyDelivery}}

`\E n \in 1..MaxDelivery : ...` says "for some size n, this step happens". It allows one step per size, so TLC explores them all. That is how you model a choice the world makes: the supplier, the network, the user, the scheduler. `CHOOSE` is how you name a value the *spec* fixes.

:::fold Write something before opening: the teammate's run reached every combination of bin levels. So what did CHOOSE take away?
<!-- lint-allow: number reason=0 to Cap = 3 per bin, two bins: derived from the constants; the fact in this fold confirms it -->
Steps, not states. One unit at a time still reaches every level from 0 to `Cap = 3` in each bin, so the run found {{fact 05-just-enough-set-theory/specs/ChosenDelivery distinct}} distinct states, 4 × 4, every combination there is. What never happened is the step from a bin holding 2 straight to a bin holding 4. A distinct count can look complete while a whole kind of step is missing.
:::

So is `CHOOSE` a mistake? No. It is the right tool when every possible choice gives the same answer. `specs/InventoryLedger.tla` keeps a ledger, a running total, and its requirement is that the ledger matches the shelves. Adding up the shelves needs a sum over a set of bins, and `Naturals` has no such operator, so the spec defines one:

```tla
RECURSIVE Total(_)
Total(S) ==
    IF S = {} THEN 0
    ELSE LET b == CHOOSE x \in S : TRUE
         IN  qty[b] + Total(S \ {b})
```

`RECURSIVE Total(_)` announces that `Total`, with one argument, refers to itself. Without it, SANY stops at the recursive call with "Unknown operator: `Total'." (`specs/UndeclaredTotal.tla`). `S \ {b}` is read "S minus b". Each call takes one bin out with `CHOOSE`, counts it, and adds the total of the rest, until no bins are left. Here `CHOOSE` may pick any bin it likes: addition does not care about order, so every choice gives the same sum. With `Bins = {left, right}` and `Cap = 2`, TLC finds no violation of `LedgerMatches` in {{fact 05-just-enough-set-theory/specs/InventoryLedger distinct}} distinct states, every action firing and the witness `AllFull` reached.

:::fold Write something before opening: is the b in LET b == ... a variable that each call of Total sets?
No. `LET` makes a local definition, not an assignment. Within one call, `b` means one value everywhere it appears, and nothing can change it. The next call of `Total` has a different `S`, so its `CHOOSE` may name a different bin, but that is a new definition in a new expression. TLA+ has no assignment anywhere: not in actions, not in `LET`. TLC's messages do talk about assigning `x'`: while it computes successors, TLC treats a first `x' = e` as fixing `x'`. That is how the tool evaluates the formula, not a feature of TLA+.
:::

A recursive definition must also stop. `Total` stops because each call removes one bin, so the set shrinks to `{}`, where the `THEN` branch answers without recursing. A recursion whose argument never shrinks is not a definition TLC can evaluate: `specs/RunawayTotal.tla` calls `Total(S)` on the same set, and TLC stops with "This was a Java StackOverflowError." instead of a verdict.

The rule fits in one line: use `CHOOSE` to name a value whose choice cannot matter; use `\E` for a choice the system or its environment makes.

:::did-not-show
TLC checked two bins, `Cap = 3` and `MaxDelivery = 2` for the deliveries, and `Cap = 2` for the ledger. It did not model item kinds, returns, or two workers updating the ledger at once. A pass of `ChosenDelivery` covered only deliveries of one size, which coverage and the witness could not reveal.
:::

## IN YOUR EDITOR

The specs are in `chapters/05-just-enough-set-theory/specs/`. Check this lesson's exercises with:

```sh
./tla check 05-04
```

The ledger, with its recursive total:

{{output 05-just-enough-set-theory/specs/InventoryLedger}}

Two more specs in the folder show recursion going wrong, one at each stage: `UndeclaredTotal.cfg` is rejected by SANY, and `RunawayTotal.cfg` gets past SANY and stops TLC with an error.

```sh
./tla check chapters/05-just-enough-set-theory/specs/UndeclaredTotal.cfg
./tla check chapters/05-just-enough-set-theory/specs/RunawayTotal.cfg
```

When you review someone else's spec, search it for `CHOOSE`. For each one, ask: if this picked a different element, could anything the spec checks come out differently? If yes, ask who makes the choice: if the system or its environment does, use `\E`; if the cfg should fix it, make it a constant. The same audit applies to an AI-written spec, and most of all when its summary cites green coverage and reached witnesses as evidence: this lesson's model had both.

`LET` is useful well beyond `CHOOSE`. Whenever a guard and an update both need the same expression, name it once: `LET free == {s \in Seats : seat[s] = Free} IN ...` reads better than the filter written out twice, and a reviewer can check the definition in one place. A `LET` name is visible only in the formula after `IN`. It must still be a new name: SANY rejects a `LET` that reuses a name already defined or declared in the module, with "Operator qty already defined or declared." for a `LET qty == ...` in a module whose variable is `qty` (`specs/ReusedLetName.tla`). It costs nothing in states: it is shorthand, not a variable. If you notice that the same `LET` appears in several actions, promote it to an ordinary definition at the top level, the way `SeatsOf` is in 05-02.

Recursion works the same way for any set you can take apart. A count of the empty bins or a sum of what the bins hold has the shape of `Total`: an answer for `{}`, and a step that removes one element. Before you write one, ask whether its `CHOOSE` can matter. For a sum it cannot. For "the first bin with room", it can, and you are back at the top of this lesson.

## PRACTICE

**Warm-up.** Finish the recursive `Total`, so that TLC can check that the ledger matches the shelves.

**Core.** The teammate's storeroom, with a ledger and a record of the last delivery. Make every delivery size possible, and when a delivery does not fit, keep what fits and send the rest back.

:::exercises

## EXPLAIN IT

Open `NOTES.md` and answer the three prompts under 05-04, about the Core exercise.

```text
What I built, and why it is correct:
Which assumption, if false, breaks it:
What TLC did not check here:
```

Compare your answers with "05-04 check your explanation" in `HINTS.md`.

## CARDS

```card
id: 05-04-a
q: A spec models "a delivery of some size from 1 to 3" as CHOOSE n \in 1..3 : TRUE. What does TLC explore?
a: Deliveries of one size only, the same every time: with constant arguments, CHOOSE denotes one fixed value. A choice the world makes needs \E n \in 1..3.
```

```card
id: 05-04-b
q: When is CHOOSE the right tool?
a: When every element it could pick gives the same result, as when a recursive sum takes the bins in any order.
```
