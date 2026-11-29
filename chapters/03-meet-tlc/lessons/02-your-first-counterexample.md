---
id: 03-02
title: Your first counterexample
minutes: 44
track: essentials
lab: trace-theater
lab_model: 03-meet-tlc/specs/KitchenMeasures.neverfive
recall: [03-01-a, 03-01-b, 02-04-a]
skills: [intent, counterexamples]
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->

## RECALL

Two cards from 03-01 (what SANY does, what a cfg adds) and one from chapter 02 on reading `/\` and `\/` as filters.

## COMMIT

Back to the jugs: a 3-cup jug (`Small = 3`), a 7-cup jug (`Big = 7`), and a recipe that needs exactly 5 cups. Only the big jug can hold 5. So write down the pessimist's claim and let TLC judge it:

```tla
NeverFive == big # 5
```

`#` is read "is not equal to". `specs/KitchenMeasures.neverfive.cfg` checks `NeverFive` as an invariant, in every reachable state.

```commit
id: a
kind: choice
prompt: TLC checks NeverFive as an invariant. What will it report?
choice: x | No violation: 5 cups is impossible with a 3 and a 7. | misc=assumes-impossible
choice: y | A violation, with a trace. | correct
choice: z | An error: an invariant cannot mention a specific number like 5. | misc=confuses-error-violation
feedback: x | You trusted arithmetic intuition over enumeration. TLC does not reason about whether 5 cups is possible; it visits every reachable state and looks.
feedback: z | NeverFive is an ordinary claim about one state: it compares a variable with a number. That is exactly what INVARIANT wants. Nothing is malformed; the claim is false somewhere.
```

```commit
id: b
kind: number
prompt: If 5 cups is reachable, the trace is a recipe. How many moves (steps, not states) does it take?
answer: {{fact 03-meet-tlc/specs/KitchenMeasures.neverfive trace_steps}}
band: exact | Right. That is the shortest recipe there is, and the lesson explains why TLC's recipe is always a shortest one.
band: close | Within 10 %. Recount: a move is one fill, one empty, or one pour, and the starting state is not a move.
band: low | Under by more than half. You probably poured "about two cups" at some point. Unmarked jugs only let you pour until one jug is empty or the other is full. | misc=missing-enabling-condition
band: high | More than double. You found a recipe, but a long one. TLC prints a shortest one, and a recipe is a single path, not a tour of every state. | misc=counts-paths-not-states
band: other | A move is one fill, one empty, or one pour. If your answer was one more than the number of moves in TLC's trace, you counted states, not steps: the first state is where you start, before any move. Otherwise, compare your recipe with the trace move by move. If yours is longer, find where the trace takes a shortcut; if shorter, find the move the rules do not allow. | misc=states-vs-steps
```

## LAB

:::lab trace-theater model=03-meet-tlc/specs/KitchenMeasures.neverfive caption="What you're looking at: the trace TLC printed when NeverFive failed, one card per state, changed variables only. Step through it with the arrow keys."
:::

Before you step through it, cover the trace with your hand and try the puzzle yourself for two minutes. Then step through TLC's answer one card at a time and, at each card, ask which move you would have made instead. The places where your instinct and the trace disagree are the places where a shortest path does something unobvious, such as pouring water away to make room.

Or in the terminal:

```sh
./tla check chapters/03-meet-tlc/specs/KitchenMeasures.neverfive.cfg
```

:::expected 03-meet-tlc/specs/KitchenMeasures.neverfive

:::reveal a
TLC reports that `NeverFive` is violated and prints how: a trace of {{fact 03-meet-tlc/specs/KitchenMeasures.neverfive trace_states}} states. The last state has five cups in the big jug. The pessimist was wrong.
:::

:::reveal b
The trace has {{fact 03-meet-tlc/specs/KitchenMeasures.neverfive trace_steps}} steps, one per move. It has one more state than steps, because the first state is where you start, before any move.
:::

## REASON

If you picked "no violation", you ran the numbers in your head, found it hard, and concluded it was impossible. TLC has no head. It enumerates.

Here is the trace again, as `./tla` prints it, with only the variables that changed:

{{trace 03-meet-tlc/specs/KitchenMeasures.neverfive}}

A *counterexample* is a behavior, or the start of one, that shows a claim is false. For an invariant, the start is enough: once a state breaks the claim, nothing that happens later can repair it. So TLC prints the path from an initial state to the first bad state it found, and stops.

Read it as a recipe. Fill the big jug, pour off what the small jug takes, empty the small jug, and repeat until a single cup is left in the big one. Park that cup in the small jug, fill the big jug again, and top up the small one. What stays behind in the big jug is the answer. Every line names the action that produced the state, so the trace is also a list of which parts of your spec fired, in order.

:::fold Write something before opening: the trace shows only the variables that changed. When could that hide something you need?
When the variable you care about is one that did not change. Here both jugs change often, so nothing hides. In a spec with ten variables, the one that stayed put while everything else moved can be the whole story: the lock nobody released, the message nobody sent. `./tla trace --full` prints every variable in every state.
:::

:::fold Write something before opening: TLC found this recipe. Is there a shorter one?
No. TLC searches *breadth-first*: first every state one move from the start, then every state two moves away, and so on. It checks the invariant in each state as it finds it. The first state with five cups that it meets is therefore at the smallest possible number of moves. Any shorter recipe would have ended in a state TLC had already checked, and none of those held five cups.
:::

That fold depends on one detail of how the course runs TLC. `./tla` always passes `-workers 1`: one thread does all the exploring, taking states strictly in the order it found them.

:::tlc src=chapters/03-meet-tlc/specs/KitchenMeasures.neverfive.cfg
With one worker, TLC's search is strictly level by level, so the first violation it reports is at the smallest depth and its trace is a shortest one. With several workers exploring in parallel, TLC no longer promises that, or that two runs print the same trace. The course trades speed for traces that are short and identical on every machine.
:::

:::fold Write something before opening: this run reports fewer distinct states than the passing run in 03-01. Why?
TLC stops at the first violation. This run found {{fact 03-meet-tlc/specs/KitchenMeasures.neverfive distinct}} distinct states before it stopped; the passing run, which had nothing to stop it, found all {{fact 03-meet-tlc/specs/KitchenMeasures distinct}}. A failing run's numbers describe how far TLC got, not the size of the model.
:::

:::math src=chapters/03-meet-tlc/specs/KitchenMeasures.tla
`NeverFive` is a *state predicate*: a formula with no primes and no temporal operators, so it is true or false of a single state. `NeverFive` mentions the variable `big`. An invariant is a state predicate that should be true in every reachable state. A single reachable state where it is false refutes it, and the path to that state is the evidence.
:::

Compare the other invariant from 03-01, `EmptyOrFull`:

```tla
EmptyOrFull ==
    \/ small \in {0, Small}
    \/ big \in {0, Big}
```

`\in` is read "is an element of". This one holds everywhere, and for a reason you can say out loud: every move ends by filling, emptying, or pouring until a jug is empty or full. The two invariants show the two jobs an invariant can do. `EmptyOrFull` states something the design must keep true; a violation would be a bug. `NeverFive` states something you suspect is false, so that TLC will show you how. The next lesson turns that second job into a rule.

So "counterexample" does not mean "bug". It means "a behavior that contradicts the claim you wrote". Whether that is bad news depends on why you wrote the claim. Before every run, say which job your invariant is doing. You will read the result differently, and you will notice when a result does not fit either job.

:::did-not-show
The run stopped at the first violation, so it saw only part of the state graph. It showed one shortest recipe; there may be others of the same length. It covered one model, `Small = 3` and `Big = 7`, and only the moves the spec allows: no spills, no pouring by eye, no third container. A recipe that works here says nothing yet about other jug sizes.
:::

## IN YOUR EDITOR

The failing cfg is `chapters/03-meet-tlc/specs/KitchenMeasures.neverfive.cfg`. Check this lesson's exercises with:

```sh
./tla check 03-02
```

The failing run prints its verdict, then the trace:

{{output 03-meet-tlc/specs/KitchenMeasures.neverfive}}

After any check that printed a trace, two more commands help. `./tla trace --full` prints the last trace again with every variable in every state, not only the changed ones. `./tla trace --json` writes `.tla-out/trace-theater.json`, which you can open in the Trace Theater lab on the course site, by file picker or by dragging it onto the lab. The file stays on your machine: the lab parses it in your browser and uploads nothing.

If your own spec's trace is long, read it backwards. Start at the bad state and ask which variable makes the claim false. Then walk up until you find the step that set that variable. That step's action is where to look first.

## PRACTICE

**Warm-up.** Ask TLC a new question: can the big jug hold exactly 4 cups? Write the claim and read the recipe.

**Core.** A teammate replaced both pours with "one cup at a time" and says nothing important changed. `TypeOK` agrees. Write the invariant that disagrees.

In both exercises, the starter passes. That is not a mistake in the exercise: a claim of `TRUE` holds everywhere, and TLC says so (it even warns you that the claim mentions no variables). Your answer turns a check that cannot fail into one that can.

:::exercises

## EXPLAIN IT

Open `NOTES.md` and answer the three prompts under 03-02, about the Core exercise.

```text
What I built, and why it is correct:
Which assumption, if false, breaks it:
What TLC did not check here:
```

Compare your answers with "03-02 check your explanation" in `HINTS.md`.

## CARDS

```card
id: 03-02-a
q: Why does a TLC trace for an invariant violation stop at the bad state instead of showing a whole infinite behavior?
a: Once a state breaks an invariant, nothing later can repair it, so the path to that state is all the evidence needed.
```

```card
id: 03-02-b
q: Why are the course's TLC traces always shortest ones?
a: The course runs TLC with one worker, so the search is strictly breadth-first and the first violation found is at the smallest depth.
```
