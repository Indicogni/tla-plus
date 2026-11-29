---
id: 01-04
title: A spec is a filter
minutes: 45
track: essentials
lab: state-graph
lab_model: TrafficLightStarter
recall: [01-03-a, 01-03-b, 01-02-a]
skills: [abstraction]
milestone: 1
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->

## RECALL

Two cards from 01-03 on why a behavior never ends, and one from 01-02 on steps versus actions. This lesson puts states, steps and behaviors together.

## COMMIT

A traffic light at a pedestrian crossing has two variables. `light` is the car light: red, green or yellow. `walk` is the pedestrian signal: on or off. The light starts red, with walk off. Write a state as `light/walk`, so the start is `red/off`.

| Action | Allowed when | What changes |
|---|---|---|
| Go | light is red and walk is off | light becomes green |
| Slow | light is green | light becomes yellow |
| Stop | light is yellow | light becomes red |
| Walk | light is red and walk is off | walk comes on |
| EndWalk | walk is on | walk goes off |

```commit
id: a
kind: choice
prompt: Each behavior below starts as shown and goes on in the same pattern forever. Which one does the traffic light allow?
choice: w | red/off, red/on, green/on, yellow/on, red/on, green/on, … | misc=ignores-guard
choice: x | red/on, red/off, green/off, yellow/off, red/off, green/off, … | misc=forgets-init
choice: y | red/off, green/off, yellow/off, green/off, yellow/off, green/off, … | misc=unlisted-step-allowed
choice: z | red/off, red/on, red/off, green/off, yellow/off, red/off, … | correct
feedback: w | The step from `red/on` to `green/on` makes the change Go describes, but Go is allowed only when walk is off. Check when an action may happen, not only what it does.
feedback: x | Every step after the first state is fine. The first state is not: the light starts at `red/off`. A behavior has to start right as well as move right.
feedback: y | From yellow, the only action is Stop, to red. Nothing in the table goes from yellow to green. A spec allows the steps its actions describe, plus steps that change nothing, and nothing else; it does not need to forbid the rest.
feedback: z | Right. Walk, EndWalk, Go, Slow, Stop, and round again: every step is in the table, and it starts where the light starts.
```

```commit
id: b
kind: choice
prompt: Does the traffic light allow a behavior in which the walk signal never comes on?
choice: x | No. Walk is one of its actions, so it has to happen at some point. | misc=may-is-must
choice: y | Yes. Walk is allowed, but nothing requires it. | correct
feedback: x | An action says a step *may* happen when its condition holds. It never says the step must. A light that cycles red, green, yellow forever, with nobody ever crossing, takes only allowed steps.
feedback: y | Right. Each action is permission, not obligation.
```

## LAB

:::lab state-graph model=TrafficLightStarter caption="What you're looking at: a half-built traffic light with both variables but only two actions, Go and Slow. You add the other three from the table above."
:::

The builder opens with Go and Slow already written; read them against the table. In the builder, walk on and off are written `TRUE` and `FALSE`, and colours are words in quotation marks, such as `"red"`.

1. Look at the graph as it is. Where does the light end up, and what does its behavior do once it gets there? Answer in the first fold below.
2. Add Stop, Walk and EndWalk, each with its condition and its change from the table. Every variable an action does not change must stay unchanged.
3. When all five actions are in, compare the builder's counts with TLC's for its copy of the finished light: {{fact 01-states-steps-behaviors/specs/TrafficLight distinct}} states and {{fact 01-states-steps-behaviors/specs/TrafficLight generated}} generated, which is the start plus one per step, so the builder should show one step fewer. If the builder warns that an action does not mention a variable, fix that first. If your counts differ, open the hints below one at a time.
4. Walk the behavior you picked in the first question along your graph: does it start at the start, and does every step follow an arrow (or stay put)? The reveal does the same for all four.

:::fold Write something before opening: where the light ends up, and what happens after.
With only Go and Slow, the light goes red, green, yellow, and no arrow leaves yellow. If it takes a step whenever it can, its behavior is red, green, then yellow forever: a light frozen on yellow. (It may also stutter earlier, at red or green; nothing forces a step.) TLC, asked about the same half-built light, reports yellow as a deadlock:

{{output 01-states-steps-behaviors/specs/TrafficLightStarter}}
:::

:::fold Write something before opening: what your graph shows so far. Builder hint 1.
Build one action at a time, and look at the graph after each. With Stop added, the light should go round in a circle and no new state should appear: Stop leads to red, which was already there. If a state appears that the table never mentions, the last action you added is the culprit.
:::

:::fold Write something before opening: which action you suspect. Builder hint 2.
Every action needs a value or "unchanged" for both variables: Stop, Go and Slow leave `walk` unchanged, and Walk and EndWalk leave `light` unchanged. In the builder, a variable an action does not mention can become any value in its list, and the builder warns you, because TLC would stop with an error on such a model.
:::

:::fold Write something before opening: your conditions for Walk and EndWalk. Builder hint 3.
Walk has the same condition as Go: the light is red and walk is off. It sets `walk` to `TRUE`. EndWalk's condition mentions only `walk`, and it sets `walk` back to `FALSE`. If your count is too high, check that Go still requires walk to be off.
:::

:::reveal a
Only the last one. The first breaks at `red/on` to `green/on`: Go needs walk off. The second breaks at its very first state, because the light starts at `red/off`. The third breaks at `yellow/off` to `green/off`: no action goes from yellow to green. The fourth starts at the start, and every step is one of Walk, EndWalk, Go, Slow and Stop, round and round.
:::

:::reveal b
Yes. Red, green, yellow, red, green, yellow, and so on, with walk off in every state, takes only allowed steps: Go, Slow and Stop. The spec permits Walk; it never demands it. That is not a flaw in this light. It is what a list of allowed steps can and cannot say.
:::

## REASON

If you picked the first behavior, you checked what Go does and not when it may happen. If you picked the second, you checked every step and forgot the first state. If you picked the third, you assumed that anything the table does not forbid is allowed. Each wrong answer skips one part of a test, and the test has exactly two parts.

Here is the idea. Imagine every infinite sequence of states you could ever write down for the traffic light: sensible ones, and absurd ones that start green or flicker between red and yellow. Each of them is a behavior. Pour all of them into a sieve. **A spec is a filter: it lets through the behaviors the system may have, and holds back all the others.** The sieve has two meshes.

1. **The first state.** It must be a state the spec allows to start in. Here, only `red/off`.
2. **Every step.** Each pair of consecutive states must be a step one of the actions allows, or a step that changes nothing.

:::fold Write something before opening: which mesh caught each of the three wrong behaviors?
The second behavior was caught by the first mesh: it starts at `red/on`. The first and third were caught by the second mesh, at one bad step each. One of them broke a condition (Go when walk is on); the other made a change no action describes (yellow to green).
:::

:::math src=chapters/01-states-steps-behaviors/specs/TrafficLight.tla
A spec is a formula that is true or false of a behavior. For a spec made only of an initial condition and actions, like every spec in this chapter, it is true exactly when the first state satisfies the initial condition and every step either satisfies one of the actions or leaves all of the spec's variables unchanged. The behaviors a spec allows are the behaviors it is true of. Chapter 02 writes this formula for the traffic light; chapter 10 adds fairness, a further condition on whole behaviors.
:::

Notice something about the table. It never says "pedestrians must not walk while the cars have green". Yet the conditions keep the two apart: Walk happens only on red, and Go only once walk is off. Both are needed. Without Walk's, walk could come on during green; without Go's, green could come on during a walk. You did not write the rule; the conditions produced it, and the course had TLC check it in `specs/TrafficLight.safe.cfg` (chapter 03 teaches you to write such checks). The Core deletes one condition and lets the dangerous behaviors through: not a wrong action, but a filter with a hole in it.

:::fold Write something before opening: the light sits at `red/off` and stays there forever. Does the filter let that behavior through?
Yes. Its first state is the start, and every step changes nothing, which the second mesh allows (01-03 showed that steps that change nothing are always allowed). So the traffic light's spec allows a light that never turns green, and a print job that never prints. A filter on steps can say what must not happen. It cannot say that something must happen eventually. Chapters 09 and 10 add that.
:::

The graph and the filter meet in the rule you used in the lab: a behavior is allowed exactly when it starts at an initial state and every step follows an arrow or stays put. So a finite graph describes an infinite set of behaviors. TLC works on the graph; your claims will be about behaviors.

:::did-not-show
The builder and TLC computed the reachable states of the half-built light and the finished one. The runs you see check only `TypeOK`, so their passes say nothing about cars and walkers: the careless light passes too. "Nobody walks on green" was argued here, and checked by the course in a cfg you have not read yet. The light has no timers, no request button and no other road, and nothing says any step ever happens.
:::

## IN YOUR EDITOR

The TLA+ copies are in `chapters/01-states-steps-behaviors/specs/`: `TrafficLightStarter.tla` for the half-built light and `TrafficLight.tla` for the finished one. Chapter 02 reads a copy of `TrafficLight.tla` next to the builder's table. To run the checks whose numbers this lesson quotes:

```sh
./tla check 01-04
```

The finished light's block reads:

{{output 01-states-steps-behaviors/specs/TrafficLight}}

The witness lines say TLC reached a state with walk on and one with the light yellow. The other blocks belong to the half-built light, the Core and the Stretch; do the Core and the Stretch before you read theirs. The "nobody walks on green" check is separate: `./tla check chapters/01-states-steps-behaviors/specs/TrafficLight.safe.cfg`.

## PRACTICE

**Warm-up: a worked example, then your turn.** Is `red/off`, `red/on`, `red/off`, `red/on`, … (pedestrians cross again and again, the cars never move) allowed? First mesh: it starts at `red/off`, the start. Second mesh: each step is either Walk (`red/off` to `red/on`, allowed since the light is red and walk is off) or EndWalk (`red/on` to `red/off`, allowed since walk is on). Allowed, and very annoying for the drivers.

Now judge this one, mesh by mesh: `red/off`, `green/off`, `yellow/off`, `red/off`, `red/on`, `green/on`, ….

:::fold Write something before opening: your verdict and the step that decides it.
Not allowed. The first mesh passes, and so do the first four steps (Go, Slow, Stop, Walk). The step from `red/on` to `green/on` fails: Go needs walk off. One bad step anywhere is enough to hold a behavior back.
:::

**Core.** Make a careless light. In the builder, delete "walk is off" from Go's condition, so that Go is allowed whenever the light is red. Before you look, predict two numbers: the states the light reaches now, and the arrows between them. Also write down the shortest path from the start to a state where the cars have green while walk is on: the beginning of a dangerous behavior. Then open the fold to compare.

:::fold Write something before opening: what got through the hole?
TLC's copy of the careless light reached {{fact 01-states-steps-behaviors/specs/CarelessTrafficLight distinct}} distinct states, with {{fact 01-states-steps-behaviors/specs/CarelessTrafficLight generated}} generated: the start plus one per arrow. Every combination of `light` and `walk` is now reachable. The shortest path to danger is `red/off`, `red/on`, `green/on`: someone is told to walk, then the cars are given green. Check your arrows as well as your states. Deleting Walk's "light is red" instead also reaches every combination, but TLC's copy of that light generated {{fact 01-states-steps-behaviors/specs/WalkAnyLight generated}}, so only the arrow count tells the two edits apart. One deleted condition let in a whole family of behaviors.
:::

**Stretch: build the dial lock from nothing.** Clear the builder and build 01-01's dial lock from its description: three wheels from 0 to 2, a shackle that is `"open"` or `"closed"`, and five actions. Don't look at the shipped model until you are done. Three hints are in `HINTS.md`, under "01-04 stretch hint 1" to 3. Then judge this behavior, where each state is the three wheels followed by `c` for closed or `o` for open: `000c`, `100c`, `200c`, `201c`, `201o`, `202o`, `202c`, `202o`, and then `202o` forever. Is it allowed? If not, which mesh catches it, and at which step?

:::fold Write something before opening: your verdict, and the mesh and step that decide it.
TLC's copy of the lock reached {{fact 01-states-steps-behaviors/specs/DialLock distinct}} states with {{fact 01-states-steps-behaviors/specs/DialLock generated}} generated, so your builder should show as many states and one step fewer. A mistyped code gives the same two numbers, so check also that exactly one box has an Open step out: `201c`. The behavior is not allowed. It starts at `000c`, and the next six steps are TurnA, TurnA, TurnC, Open, TurnC and Close. The step from `202c` to `202o` fails the second mesh: Open needs the wheels at `2-0-1`. Yet `202o` is reachable; the lock was there two steps earlier. The filter holds back the opening step, not the state it ends in.
:::

## EXPLAIN IT

Open `NOTES.md` and answer the three prompts under 01-04. Compare your answers with "01-04 check your explanation" in `HINTS.md`.

```text
What I built, and why it is correct:
Which assumption, if false, breaks it:
What TLC did not check here:
```

Write about the traffic light you finished in the lab: why its conditions keep cars and pedestrians apart, which conditions do the work, and what each one prevents.

## YOUR SYSTEM

Milestone 1: the state and steps of a system you work on, in a paragraph.

Run `./tla my-system init`. It copies `my-system-template/` to `my-system/`, which Git ignores. Keep that work in a private repository made with "Use this template", never in a public fork. Strip the names of your employer, customers and colleagues, and don't paste the table into third-party AI tools without your organisation's approval.

1. Pick one small part of a system you know, something with a few moving parts: a job queue, a login flow, a cache, a feature flag rollout.
2. In `my-system/TEMPLATE.md`, under "State", list the variables a snapshot needs and the values each can take. Ask yourself the 01-01 question: is there a program counter hiding in it?
3. Under "Steps", list the actions, and for each one say when it is allowed and what it changes, the way the traffic light's table does.
4. Below the steps, write one sentence about a behavior your table allows that you hope never happens. That sentence is the seed of milestone 2.

If your variables have small sets of values, you can type the table into the builder. It runs in your browser and sends your table nowhere; a reload clears it.

Tick milestone 1 in `my-system/MILESTONES.md` when the paragraph is written.

## CARDS

```card
id: 01-04-a
q: A spec made only of an initial condition and actions is a filter on behaviors. What are its two meshes?
a: The first state must be an initial state, and every step must be allowed by one of the actions or change nothing. A behavior that passes both is allowed.
```

```card
id: 01-04-b
q: The traffic light has a Walk action. Must every behavior contain a Walk step?
a: No. An action allows a step; it never requires one. Behaviors that never walk are allowed. Saying that something must eventually happen takes more than a list of allowed steps (chapters 09 and 10).
```
