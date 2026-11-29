---
id: 03-03
title: Break it on purpose
minutes: 45
track: essentials
lab: none
recall: [03-02-a, 02-04-a, 00-04-a]
skills: [intent, evidence]
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->

## RECALL

One card from 03-02 (why a trace stops at the bad state), one from chapter 02 (reading `/\` and `\/` as filters), and one from 00-04 (the one question to ask of any evidence). The last one is this lesson in a sentence.

## COMMIT

Two teammates changed `KitchenMeasures` on two branches. One wanted the puzzle to start with the big jug full, and added `big = Big` to `Init`. The other kept both jugs empty. The merge conflicted on `Init`, and whoever resolved the conflict kept both sides, so `specs/MergedKitchen.tla` starts like this:

```tla
Init ==
    /\ small = 0
    /\ big = 0
    /\ big = Big
```

Its cfg checks three invariants: `TypeOK`, `EmptyOrFull`, and `NeverFive`. You know from 03-02 that `NeverFive` is false in the puzzle.

```commit
id: a
kind: choice
prompt: TLC checks MergedKitchen.cfg, which includes NeverFive. What does TLC report?
choice: x | A violation of NeverFive, as in 03-02. | misc=vacuous-property
choice: y | No violation. | correct
choice: z | An error: Init contradicts itself, and TLC says so. | misc=confuses-error-violation
feedback: x | NeverFive can only fail in a state TLC reaches. Ask how TLC finds the first states, and how many there are when Init asks for big = 0 and big = 7 at once.
feedback: z | TLC refuses an Init that mentions no variables, such as FALSE: you will meet that message in the Stretch exercise. It does not solve equations to notice that big = 0 and big = Big cannot both hold. It looks for initial states, finds none, and has nothing left to check.
```

```commit
id: b
kind: choice
prompt: You ask TLC to check the invariant ~FiveCups (read "not FiveCups") on KitchenMeasures, and it reports a violation. What has it shown?
choice: x | That the spec is broken: it reaches a state it should not. | misc=confuses-error-violation
choice: y | That every behavior of the spec reaches 5 cups sooner or later. | misc=overclaimed-evidence
choice: z | That a state with 5 cups is reachable, and how to reach it. | correct
feedback: x | A violation means only that the claim is false somewhere. Whether that is a bug depends on whether you wanted the claim to be true. Here you wrote the claim so that it would fail.
feedback: y | One path to the state is enough to refute "never". It says nothing about the other behaviors: a behavior that only fills and empties the small jug never gets near 5 cups. Reachable is not the same as inevitable.
```

## LAB

```sh
./tla check chapters/03-meet-tlc/specs/MergedKitchen.cfg
```

Read every line of the output before you open the reveal. Which lines would look exactly the same for a model that works? Which would not?

:::expected 03-meet-tlc/specs/MergedKitchen

:::reveal a
No violation, after exploring {{fact 03-meet-tlc/specs/MergedKitchen distinct}} distinct states. There is no initial state, so there is nothing to check, and every claim "holds", including one you know is false. Two things give it away: the zero in the counts, and the line `expected outcome met: coverage-gap FillSmall`. The cfg's author predicted that `FillSmall`, the first action of `Next`, would never fire. With no state to start from, none of the six does.
:::

:::reveal b
A violation of `~FiveCups` is a reachable state where `FiveCups` is true, with the path to it. That is not a bug report. It is evidence you asked for: a worked example showing that 5 cups can be measured. In 03-02 you got the same evidence by checking `NeverFive`, an equivalent formula under another name.
:::

## REASON

If you expected `NeverFive` to fail again, you assumed the check still had a model to look at. It did not. And TLC said "no error" with a straight face.

That is the uncomfortable fact this lesson is built on. A green result has two possible meanings: the claim is true in every state the system can reach, or the system reaches nothing worth mentioning. TLC gives the same verdict, "no error", for both. Only the numbers, and `./tla`'s coverage and witness checks, tell them apart.

:::fold Write something before opening: NeverFive is false in the puzzle. Why does TLC report no violation of it here?
"NeverFive holds in every reachable state" is a statement about all the reachable states. When there are none, there is no state where it fails, so the statement is true. The same goes for every other invariant. Nothing was checked, and everything passed.
:::

:::math src=chapters/03-meet-tlc/specs/MergedKitchen.tla
A claim of the form "every x in S has property P" is true when S is empty. Logicians call this *vacuous truth*. An invariant is exactly such a claim, with S the set of reachable states.
:::

:::tlc src=chapters/03-meet-tlc/specs/MergedKitchen.cfg
TLC finds the initial states by evaluating `Init`. When no state satisfies it, TLC reports no error and zero distinct states. It refuses an `Init` that mentions no variables, such as `FALSE`; it does not solve `big = 0 /\ big = Big`.
:::

So how do you tell a true claim from an empty model? Turn the trick from 03-02 around. There, you wrote `NeverFive` hoping TLC would show you wrong, and the counterexample was a recipe. That generalises:

> To show that a state can happen, claim that it never does, and let TLC refute you.

A state you expect to be reachable, written as a state predicate, is a *witness*. `KitchenMeasures.tla` defines one:

```tla
FiveCups == big = 5
```

Checking the invariant `~FiveCups` is breaking your own spec on purpose. If TLC reports a violation, `FiveCups` is reachable and the trace shows how. If it reports no violation, either 5 cups is truly impossible, or your model is stuck. Either way you have learnt something you did not know.

**The witness rule.** Every passing model in this course names at least one witness, and the check is not done until each witness is reached. You never write `~FiveCups` by hand. The cfg header says `@witness: FiveCups`, and `./tla` builds a small wrapper module with `NotW == ~FiveCups`, runs TLC on it, and expects a violation. That is the line you saw in 03-01: "witness FiveCups reached".

:::fold Write something before opening: MergedKitchen fails a second check too. Which one, and what does it look for?
Coverage. A header line `@coverage: all` asks `./tla` to confirm that TLC computed at least one successor state from every action named in `Next`; this cfg says `@expect: coverage-gap FillSmall` instead, because its author knew the answer. With no initial state, no action ever fires. Had the header named the witness `FiveCups`, that check would fail too, since no state has five cups.
:::

Coverage and witnesses look for different kinds of emptiness. Coverage asks "was every action ever enabled?" It does not ask whether the step changed anything: an action that leaves every variable unchanged still counts as fired. A witness asks "did the system ever get somewhere interesting?" Neither replaces the other. In the Warm-up exercise, an action never fires while five cups stays within reach, and of the cfg's checks only coverage notices. In the Core exercise, every action fires and a weak witness is reached; only a check that needs the real work notices.

**Choosing a witness.** Not every reachable state makes a good witness. A witness reached in the initial state tells you only that the model starts; a witness that is a small variation of `TRUE` tells you nothing at all. Pick a state that the system can only reach by doing its real work. `FiveCups` is a good one: it needs fills, empties and pours, in the right order. For a thermostat, "the heater is on and the room is at the top of the band" needs the heater to switch on and the room to warm up. For a vending machine, "an item was sold" needs coins, credit and a sale. If one witness cannot exercise everything, name two.

:::fold Write something before opening: a teammate's witness for the jugs is BigEmpty == big = 0. It is reached. What has it shown?
Almost nothing. `big = 0` holds in the initial state, so `./tla` reaches it with a trace of one state and no steps. The same witness would be reached by `MergedKitchen` with its `Init` restored to both jugs empty and every action deleted. A witness earns its keep only when reaching it requires the behavior you are worried about.
:::

None of this costs much. A witness is one line in the module and one in the cfg header. The habit is the expensive part: before you trust a green result, make it go red once on purpose.

:::did-not-show
A reached witness shows that one state is reachable in this model with `Small = 3` and `Big = 7`. It does not show the invariants are strong enough, that every action matters, or that other constants behave alike. A witness that is not reached means "unreachable in this model": it does not tell you whether the model or your expectation is wrong. Coverage counts successor states an action produced, not whether they differ from where it started or are the right ones.
:::

## IN YOUR EDITOR

The vacuous model is `chapters/03-meet-tlc/specs/MergedKitchen.tla`. Check this lesson's exercises with:

```sh
./tla check 03-03
```

The passing spec with its witness:

{{output 03-meet-tlc/specs/KitchenMeasures}}

The witness line is the result of a second TLC run that `./tla` set up for you. Its raw log sits next to the main one in `.tla-out/`, with `witness_FiveCups` in the name, and its working files are under `.tla-out/work/`: a module `MCWitness_FiveCups` that extends `KitchenMeasures` and defines `NotW == ~FiveCups`, and a cfg that checks `NotW` as its only invariant, with `CHECK_DEADLOCK FALSE` so that a dead end before the witness cannot stop the run first. Open them once. There is no magic in the course's tooling, only checks you could write yourself. On a project without `./tla`, you would write the same three lines by hand: a `NotW` operator in a wrapper module, `INVARIANT NotW`, and `CHECK_DEADLOCK FALSE`, and expect the run to fail.

## PRACTICE

**Warm-up.** All the invariants pass, and one line of the output says an action never fires. Find out why, and whether five cups is still within reach.

**Core.** Every action fires, but your break-it-on-purpose check refuses to break. Find what stops the spec from reaching five cups.

Between them, the two exercises show why the course asks for both kinds of evidence. Before you fix anything, write down which check caught each bug and which check missed it.

:::exercises

## EXPLAIN IT

Open `NOTES.md` and answer the three prompts under 03-03, about the Core exercise.

```text
What I built, and why it is correct:
Which assumption, if false, breaks it:
What TLC did not check here:
```

Compare your answers with "03-03 check your explanation" in `HINTS.md`.

## CARDS

```card
id: 03-03-a
q: TLC reports no violation and zero distinct states. What has it shown about your invariants?
a: Nothing. With no reachable states, every invariant holds vacuously.
```

```card
id: 03-03-b
q: How does ./tla check that the witness W is reachable?
a: It checks ~W as an invariant in a wrapper module and expects a violation; the trace shows how W is reached.
```
