---
id: 98-01
title: Every directive
minutes: 30                       # core minutes, <= 45
track: essentials
lab: trace-theater
lab_model: 98-fixture-every-directive/specs/TeaTimer
recall: []
skills: [counterexamples, intent]
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->

## RECALL

This is the first fixture lesson, so there is nothing to recall yet. The site shows due cards here once you have rated some.

## COMMIT

A kitchen timer has two buttons. One adds a minute while the timer is stopped, up to `Max = 3`. The other starts it. While it runs, each tick takes a minute off, and when nothing is left it rings and stops.

Someone wrote an invariant claiming the timer never runs with the dial at its largest setting.

```commit
id: a
kind: choice
prompt: TLC checks **NeverRunsLong** against this spec. What will it report?
choice: x | No violation: the timer starts ticking down at once. | misc=assumes-impossible
choice: y | A violation, with a short trace. | correct
choice: z | An error: the invariant is not well-formed. | misc=confuses-error-violation
feedback: x | Ticking down happens one step *after* starting. The state between the two steps is reachable, and the invariant is checked in every reachable state.
feedback: y | Right. The state just after Start, before any Tick, breaks the invariant.
feedback: z | `NeverRunsLong` is a state predicate, which is exactly what `INVARIANT` expects. Nothing is malformed; the claim is false.
```

```commit
id: b
kind: number
prompt: How many distinct states will TLC report before it stops?
answer: {{fact 98-fixture-every-directive/specs/TeaTimer distinct}}
band: exact | Exactly what TLC found.
band: close | Within 10 %. You counted almost every reachable state.
band: low   | Under by more than half. You probably counted only the stopped states. | misc=counts-paths-not-states
band: high  | More than double. You probably counted different button orders as different states. | misc=counts-orderings
band: other | Count the stopped states, then the running ones, and remember TLC stops at the first violation. | misc=counts-paths-not-states
```

## LAB

:::lab trace-theater model=98-fixture-every-directive/specs/TeaTimer caption="What you're looking at: the reachable states of TeaTimer as TLC found them, with the counterexample path marked. Step through it with the arrow keys."
:::

:::reveal a
TLC reports that `NeverRunsLong` is violated. The trace has {{fact 98-fixture-every-directive/specs/TeaTimer trace_states}} states ({{fact 98-fixture-every-directive/specs/TeaTimer trace_steps}} steps): add a minute until the dial is full, then press Start.
:::

:::reveal b
TLC found {{fact 98-fixture-every-directive/specs/TeaTimer distinct}} distinct states before it stopped at the violation. The passing configuration, which checks only `TypeOK`, reaches {{fact 98-fixture-every-directive/specs/TeaTimer.ok distinct}} distinct states with a search depth of {{fact 98-fixture-every-directive/specs/TeaTimer.ok depth}}.
:::

## REASON

If you picked "no violation", you pictured the timer as one smooth motion: press Start and it is already counting down. The spec does not say that. It says Start is one step and Tick is another.

:::fold Write something before opening: which state breaks the invariant?
The state right after Start. Here `running` is `TRUE` and `left` still equals `Max`, because no Tick has happened yet.
:::

:::fold Write something before opening: why does the trace begin with three button presses?
The dial starts at zero, and each AddMinute step adds one. Only after the dial is full can Start produce the bad state.
:::

Here is the trace TLC printed, with only the changed variables shown:

{{trace 98-fixture-every-directive/specs/TeaTimer}}

The action that matters is Start. Its guard asks only that the timer is stopped and has time on it:

```tla
Start == /\ ~running
         /\ left > 0
         /\ running' = TRUE
         /\ UNCHANGED left
```

:::math src=chapters/98-fixture-every-directive/specs/TeaTimer.tla
An action is a formula about a pair of states. `left' = left + 1` is true of a step exactly when the value after the step is one more than the value before. Nothing is assigned; a step either satisfies the formula or it does not.
:::

:::tlc src=chapters/98-fixture-every-directive/specs/TeaTimer.tla
TLC evaluates `UNCHANGED left` as `left' = left`. Every variable must be determined by each action, or TLC refuses to run.
:::

:::lying
The passing run reports {{fact 98-fixture-every-directive/specs/TeaTimer.ok generated}} states generated but only {{fact 98-fixture-every-directive/specs/TeaTimer.ok distinct}} distinct ones. Did TLC count some states twice? It did, on purpose. *Generated* counts every successor TLC computed, including ones it had already seen.
:::

A few things to notice about the spec itself:

1. Every action is its own named operator.
2. `Next` is a disjunction of those names.
3. `TypeOK` comes first among the invariants.

| Action | Guard | Effect |
|---|---|---|
| AddMinute | stopped, `left < Max` | one more minute |
| Start | stopped, `left > 0` | running |
| Tick | running, `left > 0` | one minute less |
| Ring | running, `left = 0` | stopped |

> A check you have never seen fail tells you nothing.

<!-- lint-allow: number reason=demonstrates the marker; the count is the size of 0..Max with Max = 3 -->
When stopped, the dial can show 4 states of `left`, from zero up to `Max`.

:::did-not-show
This run covered every reachable state of one model, with `Max = 3`, and stopped at the first violation. It said nothing about larger dials, about real time (one Tick stands for a minute), or about any timer firmware. It checked no liveness: a timer that never rings would pass every invariant here. See the evidence table on the reference page.
:::

:::doesnt-buy
A green check on this spec does not make a real timer ring on time. The spec abstracts away clocks, power and buttons that bounce.
:::

## IN YOUR EDITOR

The spec lives at [TeaTimer.tla](../specs/TeaTimer.tla). Run the passing configuration from the repository root:

```sh
./tla check chapters/98-fixture-every-directive/specs/TeaTimer.ok.cfg
```

You should see:

{{output 98-fixture-every-directive/specs/TeaTimer.ok}}

The failing configuration prints its trace:

:::expected 98-fixture-every-directive/specs/TeaTimer

Its cfg is short:

```cfg
SPECIFICATION Spec
CONSTANTS Max = 3
INVARIANT TypeOK
INVARIANT NeverRunsLong
```

## PRACTICE

**Warm-up.** Fill the one gap.

:::exercises

## EXPLAIN IT

Open `NOTES.md` and answer the three prompts for this lesson. Then read the next one, {{lesson 98-02}}, or the [TLA+ home page](https://lamport.azurewebsites.net/tla/tla.html) for the language's own reference.

```text
What I built, and why it is correct:
Which assumption, if false, breaks it:
What TLC did not check here:
```

## CARDS

```card
id: 98-01-a
q: Why is the state right after Start reachable even though Tick follows it?
a: Start and Tick are separate steps, and an invariant is checked in every reachable state, including the one between them.
```

```card
id: 98-01-b
q: What does TLC's *generated* count include that *distinct* does not?
a: Successor states TLC computed again after it had already seen them.
```
