---
id: 02-03
title: Or means "may"
minutes: 45
track: essentials
lab: state-graph
lab_model: 02-actions-are-formulas/specs/TrafficLight
recall: [02-02-a, 02-02-b, 02-01-a]
skills: [intent]
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->

## RECALL

Two cards from 02-02 (what an action says about a variable it does not mention, and how TLC reacts) and one from 02-01 on primed variables.

## COMMIT

`specs/TrafficLight.tla` is a light at a pedestrian crossing: the cars' light (red, green or yellow) and a walk signal that is on (`walk = TRUE`) or off. It is the TLA+ twin of the traffic light you finished in the state-graph builder in lesson 01-04: the same five actions, the same guards, the same reachable states. Each row of your builder table became a named action, a guard became a conjunct without a prime, an update became a conjunct with one, and "unchanged" became `UNCHANGED`. Its next-state action is the list of the five joined by `\/`, read "or":

```tla
Next ==
    \/ Go
    \/ Slow
    \/ Stop
    \/ Walk
    \/ EndWalk
```

In the starting state the cars have red and the walk signal is off. `Go` (the cars get green) needs exactly that, and so does `Walk` (the pedestrians are told to walk). Both can take a step from there.

```commit
id: a
kind: choice
prompt: In the state with the cars on red and the walk signal off, both Go and Walk can happen. What does the spec say happens next?
choice: x | TLC picks one of the two at random, so each run explores one of them. | misc=or-picks-one
choice: y | Go, because it comes first in Next, as in an if/else-if chain. | misc=or-picks-one
choice: z | Either one. Both are allowed steps, and TLC explores both next states. | correct
feedback: x | A random pick would make TLC a tester, sampling one future per run. TLC is not one. It computes every next state the formula allows, so one run covers both.
feedback: y | That is how an if/else-if chain reads, and it is a different program. A disjunction has no order: a step is allowed when any disjunct is true of it.
```

`specs/DialLock.tla` is chapter 01's dial lock with two changes that make it more like a real one: three wheels, each showing 0, 1 or 2, a code of 2-0-1, and a shackle that opens only at the code. A wheel now turns one click up or down, not only forward, and the wheels are jammed while the shackle is open: you may turn them only while the lock is shut, and once it is open you may shut it again.

```commit
id: b
kind: number
prompt: How many distinct states will TLC find for DialLock, starting with every wheel at 0 and the lock shut?
answer: {{fact 02-actions-are-formulas/specs/DialLock distinct}}
band: exact | Right: every combination of the wheels with the lock shut, plus one more.
band: close | Within 10 %. If you were one short, you counted every combination of the wheels and forgot the state in which the lock is open.
band: low | Under by more than half. You may have added the wheels' digits instead of multiplying: each wheel's setting combines with every setting of the other two. | misc=adds-independent-choices
band: high | More than double. You probably counted ways of getting to a state, such as different orders of turning the wheels. TLC counts each distinct state once, however many paths lead to it. | misc=counts-paths-not-states
band: other | If you doubled the number of wheel combinations, you counted an open lock at every combination. That was chapter 01's lock, whose wheels turn while it is open. Here they are jammed, so only one open state is reachable. Otherwise, count the combinations with the lock shut first, then ask where the lock can be open. | misc=typeok-is-reachable-set
```

## LAB

:::lab state-graph model=02-actions-are-formulas/specs/TrafficLight caption="What you're looking at: every state of the crossing that TLC reached. Count the arrows leaving the starting state, and read their action labels."
:::

```sh
./tla check chapters/02-actions-are-formulas/specs/TrafficLight.cfg
```

:::expected 02-actions-are-formulas/specs/TrafficLight

:::reveal a
Either one. The starting state has two arrows, one labelled `Go` and one labelled `Walk`, and TLC followed both. Every one of the five actions fired, and the crossing reaches {{fact 02-actions-are-formulas/specs/TrafficLight distinct}} states. Nobody chose; the spec allows both futures, and TLC kept both.
:::

Then the lock. This lesson's graph is the crossing, so for the lock, read the count:

```sh
./tla check chapters/02-actions-are-formulas/specs/DialLock.cfg
```

:::expected 02-actions-are-formulas/specs/DialLock

:::reveal b
TLC found {{fact 02-actions-are-formulas/specs/DialLock distinct}} distinct states. Every combination of the wheels is reachable with the lock shut, and exactly one state has the lock open: the code, with the shackle up.
:::

## REASON

If you picked "Go, because it comes first", you read `Next` the way you read an if/else-if chain: try the first branch, and stop there if it fits. If you picked "at random", you read it as a scheduler that rolls a die. Both pictures have TLA+ deciding something. It decides nothing.

Use pairs again. A pair of states is a step of `A \/ B` when it is a step of `A`, or of `B`, or of both. Judge three candidate steps from the starting state:

| New state | `Go` | `Walk` | `Next` |
|---|---|---|---|
| green, walk off | true | false | true |
| red, walk on | false | true | true |
| yellow, walk off | false | false | false |

Two different new states make `Next` true, so the spec allows both. That is *nondeterminism*: from one state, more than one next state is allowed. Read `\/` in an action as "may": the cars may get green next, or the pedestrians may be told to walk next. The spec does not say which, because the real crossing does not either. A sensor, a button, a timer somewhere decides, and you chose to leave those out.

:::math src=chapters/02-actions-are-formulas/specs/TrafficLight.tla
A disjunction of actions is an action. A pair of states satisfies `A \/ B` exactly when it satisfies `A` or satisfies `B`. When `Next` is a disjunction of named actions, every step that changes the state is a step of at least one of them (steps that change nothing are always allowed too; chapter 04).
:::

:::tlc src=chapters/02-actions-are-formulas/specs/TrafficLight.cfg
For each state, TLC evaluates every disjunct of `Next` in that state and keeps every next state any of them yields. It never chooses between disjuncts. `./tla`'s coverage line reports which named disjuncts produced at least one next state.
:::

Why would you want a spec that refuses to choose? Because your claims must hold whichever way the world goes. `SafeCrossing`, "the walk signal is on only while the cars have red", is checked on every branch. A test runs one branch per run. TLC walks all of them.

This is also how you model a world that is not on your side. A network may deliver a message or lose it; a disk may write a block or fail; a user may press the button twice. You do not know which, so you write `\/` and let TLC try every combination that the spec allows, in this finite model. The Core exercise does this for a lossy link, and chapter 08 builds a whole network out of it.

:::fold Write something before opening: is nondeterminism the same as randomness?
No. Randomness comes with odds: a fair coin lands heads about half the time. Nondeterminism has no odds at all. It says only which next states are possible. A spec in which a message "may be lost" allows the behavior where every message is lost, however unlikely that seems, and TLC will find that behavior if it breaks a claim. When you need "eventually it gets through", you state it as a liveness property (chapter 09) and assume fairness to make it hold (chapter 10).
:::

:::fold Write something before opening: in the lab, how many arrows leave the state "green, walk off"? And the state "red, walk on"? Why fewer than from the start?
One each. From "green, walk off" only `Slow` can take a step; from "red, walk on" only `EndWalk` can, because `Go` needs the walk signal off and `Walk` needs it off too. The guards are what cut the choices down. Nondeterminism lives exactly where more than one guard is true at once.
:::

A disjunction can also sit inside one action. `DialLock` turns a wheel one click either way:

```tla
TurnA ==
    /\ ~open
    /\ \/ a' = (a + 1) % 3
       \/ a' = (a + 2) % 3
    /\ UNCHANGED << b, c, open >>
```

`~` is read "not", and `%` is the remainder after division, so `(a + 2) % 3` is one click down. Read the structure from the outside in: a shut lock, then one of two new values for `a`, then the other three variables unchanged. The guard and the frame are shared, so they sit outside the `\/`. If the two ways differed in what they leave alone, each disjunct would need its own frame, because each disjunct is a complete description of one way the step can go.

:::fold Write something before opening: why exactly one reachable state with the lock open?
`Open` needs the wheels at 2, 0 and 1, and while the lock is open no wheel can turn: every `Turn` action starts with `~open`. So the only open state is the code itself with the shackle up. The rest are the shut lock at every combination of three wheels with three digits each.
:::

A worked example that is not in the specs. `Init` can be a disjunction too. Suppose the crossing could power up showing red or flashing yellow:

```text
Init == \/ /\ light = "red"    /\ walk = FALSE
        \/ /\ light = "yellow" /\ walk = FALSE
```

Then there are two initial states, and every claim must hold in the behaviors that start from either. Same rule: "or" means "may". If you only ever test the crossing from a cold start on red, the second kind of start is exactly the one your tests never see.

:::did-not-show
TLC checked two small models: a crossing with three colours and two signals, and a lock with three wheels of three digits. It says nothing about how long a light stays green, whether pedestrians ever get to cross (that needs fairness, chapter 10), or a real lock with ten digits per wheel. Choices the spec leaves open are explored; choices it leaves out, such as a broken bulb, are not, and nothing here checks the controller code that would implement these actions.
:::

## IN YOUR EDITOR

The specs are `chapters/02-actions-are-formulas/specs/TrafficLight.tla` and `DialLock.tla`. One command checks this lesson's exercises and every model it uses:

```sh
./tla check 02-03
```

The crossing on its own prints:

{{output 02-actions-are-formulas/specs/TrafficLight}}

## PRACTICE

**Warm-up.** A robot vacuum that can only roll forward, and gets stuck. Give `Roll` a second disjunct, with its own guard.

**Core.** A network link that may deliver a message or lose it. Finish the loss disjunct, frame and all.

:::exercises

**Review (optional, mastery path).** A teammate's junction lights, `02-review`, are this lesson's idea with one guard missing. Read `chapters/02-actions-are-formulas/review/REVIEW.md`; the graph of their spec is in lesson 02-04, under PRACTICE.

## EXPLAIN IT

Open `NOTES.md` and answer the three prompts under 02-03. Write about the lossy link you finished in the Core exercise.

```text
What I built, and why it is correct:
Which assumption, if false, breaks it:
What TLC did not check here:
```

If you want the optional fourth prompt in `NOTES.md`: where in your own system does the outside world make a choice your code cannot, such as a lost message or a retry, and does anything you have written down list both outcomes?

Compare your answers with "02-03 check your explanation" in `HINTS.md`.

## CARDS

```card
id: 02-03-a
q: What does \/ do inside an action?
a: It lists the ways a step may go. A pair of states satisfies the action if it satisfies any disjunct, so when several are true the spec allows each, and TLC explores every one. Nothing is chosen.
```

```card
id: 02-03-b
q: Why does each disjunct of an action need to settle every variable that its shared part does not?
a: Each disjunct is a complete description of one way the step can go. A disjunct that leaves a variable without a value allows anything for it in the logic, and TLC stops on that branch with "not completely specified".
```
