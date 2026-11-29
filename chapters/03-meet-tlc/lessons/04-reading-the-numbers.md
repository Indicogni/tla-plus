---
id: 03-04
title: Reading the numbers
minutes: 44
track: essentials
lab: none
recall: [03-03-a, 02-02-a, 00-03-a]
skills: [evidence]
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->

## RECALL

One card on vacuous passes from 03-03, one from chapter 02 on what an action says about a variable it does not mention, and one from 00-03 on counting the steps of a trace. Keep that last one in mind: this lesson leans on it.

## COMMIT

Every TLC run ends with a few numbers. This lesson is about why you should predict them first.

Take the passing check from 03-01: `KitchenMeasures.cfg`, with `Small = 3` and `Big = 7`, checking `TypeOK` and `EmptyOrFull`. Each jug holds a whole number of cups, from empty to full.

```commit
id: a
kind: number
prompt: TLC explores KitchenMeasures.cfg and nothing fails. How many distinct states will it report?
answer: {{fact 03-meet-tlc/specs/KitchenMeasures distinct}}
band: exact | Right. You counted the states the moves can reach, not the ones the jugs could hold in principle.
band: close | Within 10 %. Recount the states where one jug is partly full: the other must then be empty or full.
band: low | Under by more than half. You probably ruled out odd or partial amounts. Pours leave all sorts of amounts behind; the trace in 03-02 passes through several. | misc=assumes-impossible
band: high | More than double. You probably counted the same pair of amounts once for every way of reaching it. TLC counts it once. | misc=counts-orderings
band: other | If you multiplied the sizes of the two ranges, you counted every pair TypeOK allows. Moves never reach most pairs with both jugs partly full. | misc=typeok-is-reachable-set
```

```commit
id: b
kind: number
prompt: The same run reports a depth: the number of states on a shortest path from the start to the reachable state farthest from it. What depth will it report?
answer: {{fact 03-meet-tlc/specs/KitchenMeasures depth}}
band: exact | Right. Some pair of amounts is farther from the start than five cups, and TLC counts the path to it in states.
band: close | Within 10 %. If you were one under, you counted moves; TLC counts depth in states, so an initial state is at depth one.
band: low | Under by more than half. You probably measured the distance to one state you had in mind, such as a full jug. Depth is about the farthest reachable state, whichever it is. | misc=counts-paths-not-states
band: high | More than double. You probably counted a long route that visits states more than once. Depth follows a shortest path to each state, and no state appears twice on one. | misc=counts-orderings
band: other | Compare with the five-cup recipe from 03-02. If your answer is its length, you measured the distance to five cups; depth measures the distance to the farthest state, which need not be the one with five cups. | misc=counts-paths-not-states
```

## LAB

```sh
./tla check chapters/03-meet-tlc/specs/KitchenMeasures.cfg
```

:::expected 03-meet-tlc/specs/KitchenMeasures

The summary line holds three numbers. The raw log, `.tla-out/03-meet-tlc__specs__KitchenMeasures.log`, holds TLC's own wording of them: "states generated", "distinct states found", and "the depth of the complete state graph search".

:::reveal a
TLC found {{fact 03-meet-tlc/specs/KitchenMeasures distinct}} distinct states. The reasoning section bounds that number with `EmptyOrFull`, and warns that the bound is not always reached.
:::

:::reveal b
The depth is {{fact 03-meet-tlc/specs/KitchenMeasures depth}}. TLC counts it in states, with an initial state at depth one, so the farthest state needs one move fewer than that to reach. The five-cup recipe is not the longest shortest path.
:::

## REASON

If you multiplied the two ranges, you counted the states `TypeOK` allows. That is a box drawn around the reachable states, not the states themselves. If you counted more than that, you probably counted routes.

Start with **distinct states**. A state is one value for every variable; here, one pair of amounts. TLC stores each pair once, however many routes lead to it.

:::math src=chapters/03-meet-tlc/specs/KitchenMeasures.tla
Two states are equal exactly when every variable has the same value in both. "Distinct states" counts the different assignments of values to `small` and `big` that are reachable from `Init` by `Next` steps.
:::

You can bound the count with the invariant you already trust. `EmptyOrFull` says one jug is always empty or full, so count the states it allows: those with the small jug empty or full, plus those with the small jug partly full and the big one empty or full.

<!-- lint-allow: number reason=derivation from the constants Small = 3 and Big = 7, checked against the fact on the next line -->
With the small jug at 0 or 3, the big jug can hold any of 0 to 7 cups: 2 × 8 = 16 states. With the small jug at 1 or 2, the big jug must be at 0 or 7: 2 × 2 = 4 more. So at most 20 states are reachable.

TLC reports {{fact 03-meet-tlc/specs/KitchenMeasures distinct}}, so with these jugs every state `EmptyOrFull` allows is reachable. That is a finding, not a given: an invariant says which states are allowed, not which ones the moves reach. With the Warm-up's jugs, the same kind of bound overshoots. When your count and TLC's disagree, one of you has misunderstood the spec. Sometimes it is you, and the disagreement teaches you something about the system. Sometimes it is the spec, and you have found a bug before any invariant failed.

Next, **states generated**: {{fact 03-meet-tlc/specs/KitchenMeasures generated}}. That is bigger than the distinct count, and it is not double counting by mistake.

:::tlc src=chapters/03-meet-tlc/specs/KitchenMeasures.cfg
"States generated" counts every state TLC computed: the initial states plus every successor of every state it explored, including successors it had already seen. "Distinct states found" counts each state once. TLC keeps a fingerprint of every distinct state so that it can recognise a repeat and not explore it again.
:::

:::fold Write something before opening: what does the gap between generated and distinct tell you about the jugs?
Each state has several moves out of it, and many lead back to states TLC already knows: refilling, emptying, pouring back and forth. A large gap means a densely connected graph.
:::

Then **depth**: {{fact 03-meet-tlc/specs/KitchenMeasures depth}}. For every reachable state there is a shortest path to it from an initial state. Depth is the length of the longest of those shortest paths, counted in states.

:::fold Write something before opening: the 5-cup recipe in 03-02 was the shortest possible. Why is the depth bigger than its trace?
The depth belongs to the farthest state, and the farthest state is not the one with 5 cups. The recipe's trace has {{fact 03-meet-tlc/specs/KitchenMeasures.neverfive trace_states}} states; some other pair of amounts needs a longer shortest path. Depth bounds every invariant or deadlock trace TLC prints for this model: no shortest path is longer.
:::

<!-- lint-allow: number reason=k - 1 is the general rule for any trace, not a count from a run -->
Last, **states versus steps**, because it is easy to get wrong. A trace of k states has k − 1 steps: the first state comes before any move. The 03-02 trace had {{fact 03-meet-tlc/specs/KitchenMeasures.neverfive trace_states}} states and {{fact 03-meet-tlc/specs/KitchenMeasures.neverfive trace_steps}} steps. The course always says which one it means.

:::fold Write something before opening: if you reorder the disjuncts of Next, can the failing NeverFive run report a different distinct count? A different trace length?
The trace length cannot change: it is the shortest distance from the start to a five-cup state, a fact about the graph. The distinct count can, because TLC stops in the middle of a level, and how much of that level it has explored depends on the order in which it generates successors. `specs/ReorderedKitchen.tla` lists the six disjuncts of `Next` in reverse order. Checked against `NeverFive`, the original stops after {{fact 03-meet-tlc/specs/KitchenMeasures.neverfive distinct}} distinct states with a trace of {{fact 03-meet-tlc/specs/KitchenMeasures.neverfive trace_states}} states; the reordered spec stops after {{fact 03-meet-tlc/specs/ReorderedKitchen distinct}} distinct states with a trace of {{fact 03-meet-tlc/specs/ReorderedKitchen trace_states}} states. A failing run's counts record how far TLC got, which is one more reason the course quotes them only from generated facts.
:::

The raw log also reports "states left on queue", found but not yet explored (none, after a complete run), and the estimated chance that two distinct states shared a fingerprint, which would make TLC skip one. At this size that chance is negligible.

Try the habit once more on the other spec of this chapter, `specs/Thermostat.tla`, before you run it. The heater is on or off, and `Comfortable` says the room stays within `Band = 2` degrees of `Target = 20`.

<!-- lint-allow: number reason=prediction derived from the constants Target = 20 and Band = 2, checked against the fact that follows -->
That is five temperatures and two heater positions, so at most 5 × 2 = 10 states. Are they all reachable? The room starts at the target with the heater off, cools to the bottom of the band, switches on, warms to the top, switches off, and cools again, passing every temperature both ways.

TLC reports {{fact 03-meet-tlc/specs/Thermostat distinct}} distinct states and a depth of {{fact 03-meet-tlc/specs/Thermostat depth}}. The depth is worth a second look: the whole graph is one long loop, so the farthest state is a long way round.

Put together, the numbers are a cheap vacuity check that TLC gives you for free. A model with zero distinct states (03-03) is empty. A model with far fewer states than you predicted is probably stuck somewhere. A model with far more is probably letting something vary that you meant to pin down. Predict first, every time, and treat a surprise as a finding.

:::did-not-show
These numbers describe one model with `Small = 3` and `Big = 7`. They say nothing about time: the same counts take different times on different machines, and the course never quotes durations. They depend on what the spec stores in a state: a spec that also recorded the last move would count more states for the same jugs. A count that matches your prediction confirms your picture of the model, not the model's picture of a kitchen.
:::

## IN YOUR EDITOR

Check this lesson's exercises with:

```sh
./tla check 03-04
```

Before each run, write your predicted distinct count and depth in `NOTES.md`. Afterwards, write down what TLC said and, if they differ, why.

## PRACTICE

**Warm-up.** Change the jugs to a 4-cup and a 6-cup jug. Predict the distinct count, and whether five cups is still possible, before you run.

**Core.** Add a move that tips one cup out of the big jug. Predict what happens to the count and to `EmptyOrFull`.

Write every prediction down before you run, even the ones you are sure of. A prediction you only thought about is easy to revise afterwards without noticing.

:::exercises

## EXPLAIN IT

Open `NOTES.md` and answer the three prompts under 03-04, about the Core exercise.

```text
What I built, and why it is correct:
Which assumption, if false, breaks it:
What TLC did not check here:
```

Compare your answers with "03-04 check your explanation" in `HINTS.md`.

## CARDS

```card
id: 03-04-a
q: TLC reports more states generated than distinct states. Did it count something twice by mistake?
a: No. Generated counts every successor it computed, including repeats; distinct counts each state once.
```

```card
id: 03-04-b
q: What does the depth in TLC's summary line measure, and in what unit?
a: The length of a shortest path from an initial state to the reachable state farthest from it, counted in states: an initial state is at depth one, so the farthest state is one step fewer than the depth away.
```
