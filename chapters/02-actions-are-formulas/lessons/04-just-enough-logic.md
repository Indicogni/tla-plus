---
id: 02-04
title: Just enough logic
minutes: 45
track: essentials
lab: state-graph
lab_model: 02-actions-are-formulas/review/TrafficLight
recall: [02-03-a, 02-03-b, 02-02-a]
skills: [intent]
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->

## RECALL

Two cards from 02-03 (what `\/` does inside an action, and why each disjunct must settle its variables) and one from 02-02 on unmentioned variables.

## COMMIT

`specs/CheckFirstClock.tla` is the hour clock with one extra conjunct in `Tick`, written first:

```tla
Tick ==
    /\ hour' # hour
    /\ hour' = IF hour = 12 THEN 1 ELSE hour + 1
```

The first line says the hand must move. Every tick moves it anyway, so in the logic this is the same clock as `HourClock`.

```commit
id: a
kind: choice
prompt: TLC checks CheckFirstClock with the same cfg as HourClock. What does it report?
choice: x | The same result as HourClock: the extra conjunct is true of every tick, so it changes nothing at all. | misc=tlc-solves-equations
choice: y | A deadlock: hour' # hour cannot be true before hour' has a value, so no tick is ever possible. | misc=error-as-deadlock
choice: z | An error at the first tick: TLC tries to evaluate hour' before anything has given it a value. | correct
feedback: x | As logic, yes: and does not care about order, and the conjunct holds on every tick. TLC, though, reads the conjuncts left to right, and the first one needs a value that only the second one supplies.
feedback: y | A deadlock would be a fact about the system: a reachable state with no next state. This is a fact about TLC: it cannot evaluate the first conjunct at all, so it reports an error, not a property of the clock.
```

`specs/GappyClock.tla` writes `Tick` as an implication, read "implies", and forgets one case:

```tla
Tick ==
    /\ hour # 12 => hour' = hour + 1
```

It starts at 1.

```commit
id: b
kind: choice
prompt: GappyClock starts at 1 and ticks with hour # 12 => hour' = hour + 1. What does TLC report?
choice: x | A deadlock at 12: the implication cannot fire there, so the clock stops. | misc=implies-is-if
choice: y | It ticks up to 12, then stops with an error: nothing gives hour' a value there. | correct
choice: z | No violation: at 12 the clock stays where it is. | misc=unmentioned-prime-unchanged
feedback: x | You read => as "if hour is not 12, do the tick". An implication does nothing. At 12 its left side is false, which makes the whole implication true, for every possible new hour. That is not a stopped clock. It is a clock that may jump to any value at all, staying put included.
feedback: z | Nothing in the formula says the hour stays. At 12 the implication is true whatever hour' is, so in the logic the hour may become anything. TLC will not guess "unchanged" for you.
```

## LAB

Run the clock with the filter first, then the same two conjuncts in the other order:

```sh
./tla check chapters/02-actions-are-formulas/specs/CheckFirstClock.cfg
./tla check chapters/02-actions-are-formulas/specs/CheckSecondClock.cfg
```

:::expected 02-actions-are-formulas/specs/CheckFirstClock

:::expected 02-actions-are-formulas/specs/CheckSecondClock

:::reveal a
The filter-first clock stops at the first tick with a TLC error, and the raw log names the identifier `hour`, as the mirrored clock's did in 02-01. The summary's "unexpected exception" is the same wrapper you met there, not a crash. Swap the two conjuncts and TLC finds no violation in {{fact 02-actions-are-formulas/specs/CheckSecondClock distinct}} states, the same as `HourClock`. One formula, two orders, two verdicts.
:::

The smallest case of the same thing is a switch whose `Set` action is `x' > 0 /\ x' = 1`, in `specs/PositiveFirst.tla`, next to `specs/PositiveSecond.tla` with the conjuncts swapped:

```sh
./tla check chapters/02-actions-are-formulas/specs/PositiveFirst.cfg
./tla check chapters/02-actions-are-formulas/specs/PositiveSecond.cfg
```

:::expected 02-actions-are-formulas/specs/PositiveFirst

:::expected 02-actions-are-formulas/specs/PositiveSecond

Now the clock with a missing case:

```sh
./tla check chapters/02-actions-are-formulas/specs/GappyClock.cfg
```

:::expected 02-actions-are-formulas/specs/GappyClock

:::reveal b
TLC ticks happily from 1 up to 12. Then it stops: "not completely specified", with `hour` shown as `null` in the last state of a trace of {{fact 02-actions-are-formulas/specs/GappyClock trace_states}} states. At 12 the implication allowed every new hour, and TLC refused to pick one, exactly as it refused the forgetful alarm in 02-02.
:::

## REASON

If you picked "a deadlock at 12", you read `=>` as a guarded command: "if the hour is not 12, tick". That reading feels natural and it is backwards. To see why, stop reading formulas as things that run, and read them as filters.

Picture every candidate as a card: a state, when the formula is a claim about states, or a pair of states, when it is an action. A formula is a sieve. A card passes or it does not. Each connective builds a sieve from smaller ones:

| Written | Read | Passes a card when |
|---|---|---|
| `P /\ Q` | "P and Q" | both pass it |
| `P \/ Q` | "P or Q" | at least one passes it |
| `~P` | "not P" | P rejects it |
| `P => Q` | "P implies Q" | P rejects it, or Q passes it |
| `\E x \in S : P` | "there exists x in S such that P" | P passes it for at least one x in S |
| `\A x \in S : P` | "for all x in S, P" | P passes it for every x in S |

Two consequences you will use every day. Adding a conjunct can only narrow the sieve; adding a disjunct can only widen it. And `P => Q` is a sieve that only looks inside P: every card that fails P walks straight through.

:::fold Write something before opening: GappyClock's Tick, at hour = 12. Which pairs pass it?
Every pair whose old hour is 12, whatever the new hour is: 12 to 1, 12 to 7, 12 to 99, 12 to a string. The left side `hour # 12` rejects the card, so the implication passes it. A guard would have rejected those cards; an implication waves them through.
:::

That is why implications are the natural shape for conditional requirements and the wrong shape for actions. A requirement says "whenever P, Q": `RingsAtSeven == alarm = "ringing" => hour = 7` in 02-02, `SafeCrossing` in 02-03. Read it as a query: is there any reachable state where the alarm rings and the hour is not 7? States where the alarm is quiet are not part of the question, and the implication lets them pass. An action written as an implication lets through every step where its left side is false. `specs/ImpliedClock.tla` covers both cases, `hour = 12 => hour' = 1` and `hour # 12 => hour' = hour + 1`, and TLC accepts it with {{fact 02-actions-are-formulas/specs/ImpliedClock distinct}} states. The pair of implications says what an `IF ... THEN ... ELSE` says.

:::fold Write something before opening: DialLock's TypeOK says each wheel shows 0, 1 or 2 and the shackle is open or shut. How many states pass that filter, and how many can the lock reach?
<!-- lint-allow: number reason=derived from the domains in TypeOK, next to the fact for the reachable count -->
Three digits on each of three wheels, times two shackle positions: 54 states pass `TypeOK`. The lock reaches only {{fact 02-actions-are-formulas/specs/DialLock distinct}} of them, because the shackle opens only at the code. A filter tells you which states are acceptable, not which ones happen. That is why a passing `TypeOK` says so little, a point chapter 03's AI item makes with a lift.
:::

Quantifiers are the same connectives, stretched over a set. For a finite S, `\E x \in S : P` is a long `\/`, one disjunct per element of S, and `\A x \in S : P` is a long `/\`. `DialLock`'s `TypeOK` uses one: `\A w \in {a, b, c} : w \in 0..2`, "every wheel shows a digit". `specs/DialLockExists.tla` writes each turn as `\E click \in {1, 2} : a' = (a + click) % 3` instead of two disjuncts, and TLC finds the same {{fact 02-actions-are-formulas/specs/DialLockExists distinct}} states as `DialLock`.

:::fold Write something before opening: rewrite `TypeOK`'s `\A w \in {a, b, c} : w \in 0..2` as a conjunction. Then: which states pass `\E w \in {a, b, c} : w = 2`?
`a \in 0..2 /\ b \in 0..2 /\ c \in 0..2`: one conjunct per wheel, with `w` replaced by each in turn. The `\E` version unrolls to `a = 2 \/ b = 2 \/ c = 2`, so it passes every state in which at least one wheel shows 2, whatever the others show and whether the lock is open or shut. Read a quantifier as a query over a set: `\A` asks whether every element passes, `\E` whether any one does.
:::

:::math src=chapters/02-actions-are-formulas/specs/CheckFirstClock.tla
`/\` is commutative: `P /\ Q` and `Q /\ P` pass exactly the same cards. So `hour' # hour /\ hour' = e` and `hour' = e /\ hour' # hour` are the same action, and in the same way `x' > 0 /\ x' = 1` and `x' = 1 /\ x' > 0` are the same action.
:::

Now the TLC half, which you have met twice already. TLC does not hold every candidate pair up to the sieve, because there are infinitely many. It reads an action's conjuncts left to right. A conjunct `x' = e`, or `x' \in S`, where `x'` has no value yet, *produces* candidates: one value, or one per element of S. Every other conjunct that mentions `x'` can only *test* a candidate, so it must come after something has produced one.

:::tlc src=chapters/02-actions-are-formulas/specs/PositiveFirst.cfg
TLC evaluates the conjuncts of an action from left to right. A conjunct that reads `x'` before any earlier conjunct has given `x'` a value is an error: "the identifier x is either undefined or not an operator". So `x' > 0 /\ x' = 1` stops TLC (`specs/PositiveFirst.tla`), and `x' = 1 /\ x' > 0` does not (`specs/PositiveSecond.tla`). The order matters to TLC and not to the logic.
:::

:::fold Write something before opening: specs/RangeFirstClock.tla puts hour' \in 1..12 before the equation. Will TLC accept it?
Yes. `hour' \in 1..12` is a producer: TLC tries each of the twelve values in turn, and the equation after it keeps the one that fits. TLC finds no violation in {{fact 02-actions-are-formulas/specs/RangeFirstClock distinct}} states. Membership produces; comparison tests.
:::

Notice that the rule is about TLC, not about meaning. Two people can write the same action in two orders and mean exactly the same thing; only one of them will see a verdict. So here is the working rule for this course: in every action, give each primed variable its value with `x' = e`, `x' \in S` or `UNCHANGED x` before any line that tests it. Write conditional requirements ("whenever P, Q") as implications; write actions as guards and values. When TLC says "undefined" about a variable you declared, look for a test that came before its producer.

:::did-not-show
TLC checked tiny clocks and a three-wheel lock, against `TypeOK` and its own check that no reachable state is a dead end. Its errors here say what it cannot compute, not what is wrong with the clocks: the filter-first clock is a correct clock that TLC cannot run. Nothing here checks a requirement written with `=>` against a broken design (the Core exercise does that), and nothing checks the code of a real clock or lock.
:::

## IN YOUR EDITOR

The specs are in `chapters/02-actions-are-formulas/specs/`. One command checks this lesson's exercises and every spec it names:

```sh
./tla check 02-04
```

The clock with the filter in the right place prints:

{{output 02-actions-are-formulas/specs/CheckSecondClock}}

## PRACTICE

**Warm-up.** A scoreboard whose filter comes first. Put it second.

**Core.** Write the dial lock's requirement as an implication, and watch three broken locks fail it.

**Stretch.** A car park with a barrier and a "full" sign: three actions from prose, nothing to copy.

:::exercises

**Review (optional, mastery path).** A teammate's junction lights, `02-review`, pass every check they ran. Their pull request states a rule: a road may get green only while the other road has red. That rule is about steps. The state claim it implies is "at least one road shows red": read that as a filter on states, then find a state in this graph that the filter rejects, and the arrow that leads into it. The task is in `chapters/02-actions-are-formulas/review/REVIEW.md`.

:::lab state-graph model=02-actions-are-formulas/review/TrafficLight caption="What you're looking at: every state of the teammate's junction spec that TLC reached, nearest to the start at the top. One of them breaks the rule in their pull request."
:::

**AI item (optional, mastery path).** `02-ai1` gives you eight short specs an assistant wrote, with a confident message that they all run. Six carry this chapter's mistakes or their cousins: `=` read as assignment, a missing frame, an operator nobody defined. Read them first, then let SANY and TLC settle it. The task is in `chapters/02-actions-are-formulas/ai/1-spot-the-hallucination/README.md`.

## EXPLAIN IT

Open `NOTES.md` and answer the three prompts under 02-04. Write about the requirement you wrote in the Core exercise.

```text
What I built, and why it is correct:
Which assumption, if false, breaks it:
What TLC did not check here:
```

Compare your answers with "02-04 check your explanation" in `HINTS.md`.

## CARDS

```card
id: 02-04-a
q: Read /\ and \/ as filters on candidate states or steps. What does each do?
a: P /\ Q lets a candidate through only if both pass it, so adding a conjunct can only narrow the set. P \/ Q lets it through if either passes it, so adding a disjunct can only widen it. P => Q lets through every candidate that P rejects.
```

```card
id: 02-04-b
q: Read \A w \in {a, b, c} : w \in 0..2 and \E w \in {a, b, c} : w = 2 as filters. What does each pass?
a: \A is a long /\: it passes a state only if every wheel shows 0, 1 or 2. \E is a long \/: it passes a state if at least one wheel shows 2, whatever the others show. A quantifier is a query over a set: does every element pass, or does any one?
```
