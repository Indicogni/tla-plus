---
id: 01-02
title: Steps and the state graph
minutes: 40
track: essentials
lab: state-graph
lab_model: TinyLock
recall: [01-01-a, 01-01-b, 00-02-a]
skills: [abstraction]
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->

## RECALL

Two cards from 01-01 (what a state is, and the program counter) and one from chapter 00 (a state versus an interleaving). Today the states start to move.

## COMMIT

Meet a cheaper lock. It has two wheels, and each shows only 0 or 1. The code is `1-0`. It starts at `0-0` with the shackle closed. There are four kinds of thing that can happen:

| Action | Allowed when | What changes |
|---|---|---|
| TurnA | the shackle is closed | wheel `a` flips between 0 and 1 |
| TurnB | the shackle is closed | wheel `b` flips between 0 and 1 |
| Open | the shackle is closed and the wheels show `1-0` | the shackle opens |
| Close | the shackle is open | the shackle closes |

The one difference from the dial lock: these wheels jam while the shackle is open.

```commit
id: a
kind: number
prompt: Starting from 0-0 with the shackle closed, and using only the four actions, how many different states can the tiny lock reach?
answer: {{fact 01-states-steps-behaviors/specs/TinyLock distinct}}
band: exact | Right. You followed the rules from the start instead of listing every combination.
band: close | Close. Compare your list with the builder's box by box: a state you counted twice, or one you could not reach, shows up at once.
band: low | Under by more than half. You may have counted only "open" and "closed". The wheels are part of every state, so each setting of them is a different state. | misc=state-is-one-variable
band: high | More than double. You may have counted arrows, or routes from the start, instead of states. A state the lock can reach by two routes is still one state. | misc=counts-paths-not-states
band: other | If you said 8, you multiplied: 2 × 2 × 2 combinations. Every one of them is a good snapshot, but some can never happen. Try to open the lock with the wheels at 0-0. If you said 4, you left out the one open state the lock can reach. If you said 10, you counted arrows, not states. | misc=product-is-reachable
```

```commit
id: b
kind: choice
prompt: The state graph draws each state as a box and each possible change as an arrow. How does the action TurnA appear in the tiny lock's graph?
choice: x | As one arrow labelled TurnA, from the start to the state with wheel `a` flipped. | misc=step-is-action
choice: y | As several arrows labelled TurnA, one out of every state where the shackle is closed. | correct
choice: z | As one box labelled TurnA, standing for the state the lock is in after TurnA. | misc=step-is-state
feedback: x | That arrow is in the graph, but it is not the only one. One arrow joins two particular states, and TurnA from `0-1` leads somewhere different from TurnA from `0-0`. The action is a rule, and the rule applies in several places.
feedback: z | After TurnA, the lock could be in several different states, depending on where it was before. An action is a change, not a place you end up.
feedback: y | Right. One rule, many arrows: one for each state where its condition holds.
```

## LAB

Before you open the builder, draw the graph by hand. Use a pencil; you will want to move things.

1. Draw a box for the start: `a` 0, `b` 0, closed.
2. For each of the four actions, ask: is it allowed in this box? If yes, work out the state it leads to. If you have not drawn that state yet, draw a new box. Draw an arrow from the old box to the new one, labelled with the action.
3. Finish every box on one row before you start the next row. Stop when a row adds no new box.

Put the start on the top row, the boxes one arrow away from it on the second row, and so on. When you are done, count your boxes and compare with your prediction. Then open the builder.

:::lab state-graph model=TinyLock caption="What you're looking at: every state the tiny lock can reach from 0-0 with the shackle closed, one row per distance from the start. Each arrow is one step, labelled with the action that makes it."
:::

Compare the builder's graph with yours, box by box and arrow by arrow. The builder places each box on the row of its shortest distance from the start, which is how you were told to draw.

:::reveal a
TLC, run on a TLA+ copy of the tiny lock, counted {{fact 01-states-steps-behaviors/specs/TinyLock distinct}} states, and so does the builder: the four settings of the wheels with the shackle closed, plus `1-0` with the shackle open. The other combinations are open locks with the wheels at `0-0`, `0-1` or `1-1`. Each is a perfectly good snapshot, but no sequence of actions leads to any of them: the shackle opens only at `1-0`, and then the wheels jam.
:::

:::reveal b
Every closed box has an arrow labelled TurnA leaving it, and each one ends at the state with wheel `a` flipped and everything else the same. The open box has none, because the wheels jam. So the single rule TurnA appears as several arrows, each joining two particular states.
:::

## REASON

If you said 8, you multiplied the possibilities, which is the right way to count snapshots and the wrong way to count what a system can do. 01-01's lock hid that difference, because every combination of its wheels and shackle could happen. This lock does not.

Start with the arrows. **A step is a pair of states: the one before and the one after.** An arrow from box `0-0 closed` to box `1-0 closed` is one step. Nothing in it says how long the change took or what it felt like. It says: here is a snapshot, and here is the very next snapshot.

An *action* is something different: a rule that says which steps are allowed. TurnA says "when the shackle is closed, a step may flip wheel `a` and leave everything else alone". That rule allows a step out of each closed state. One action, many steps. Chapter 02 writes actions as formulas that are true or false of a pair of states, and the pair is exactly this: before and after.

:::math src=chapters/01-states-steps-behaviors/specs/TinyLock.tla
A step is an ordered pair of states. An action is a statement about a step, true of some pairs and false of others, so an action picks out a set of steps. TurnA is true of exactly the pairs in which the shackle is closed in the first state, the second state's `a` is `(a + 1) % 2` worked out from the first state's `a`, and `b` and `shackle` are the same in both.
:::

Now the boxes. The graph you drew contains only the states you could *reach*: start at an initial state and follow arrows. That is a much stronger condition than "is a sensible snapshot".

:::fold Write something before opening: the open lock with the wheels at `0-0` is not in your graph. Is it a state?
Yes. It gives a value to every variable, and every value is allowed. It is a state the tiny lock cannot reach from its start. Start the lock somewhere else, say already open at `0-0`, and it would be in the graph. Reachability depends on where you start and on the rules, not only on which snapshots make sense.
:::

So the *state graph* of a system is two things together: the states reachable from its initial states, and the steps between them. You built it by hand with a simple procedure: row by row, try every action in every box of the row, and put what is new on the next row. That procedure has a name, *breadth-first search*, because it finishes a whole row before starting the next.

:::tlc src=chapters/01-states-steps-behaviors/specs/TinyLock.cfg
TLC builds the same graph the same way. It computes the initial states, then every state one step away, then every state one step from those, keeping each distinct state once, until no step leads anywhere new. The number it reports as distinct states is the number of boxes in your drawing.
:::

TLC also reports a *depth*: the number of rows in your drawing, counting the start's row. For the tiny lock it is {{fact 01-states-steps-behaviors/specs/TinyLock depth}}. Mind the difference between rows and arrows. A path that visits `k` states takes `k − 1` steps, in the same way that a fence of `k` posts has `k − 1` gaps. The course always says which one it means.

:::fold Write something before opening: which states have the most arrows leaving them, and why does the open state have only one?
The closed state at `1-0` has three: TurnA, TurnB and Open are all allowed there. The other closed states have two. The open state has only Close, because the wheels jam. The number of arrows out of a box is the number of different changes that can happen next, and that is where a system's choices live.
:::

A box with two arrows out means the lock does not decide what happens next: either wheel might turn. In 00-02 the two transfers took turns in every possible order, and that was the same thing: many arrows out of one state. Chapter 02 calls it *nondeterminism* and shows how a spec says "either of these may happen".

:::did-not-show
TLC and the builder covered every reachable state of one tiny lock with two binary wheels and a fixed code. They said nothing about locks with more wheels, about a person who forces the shackle, or about the order in which a real person tries combinations. The jammed wheels are a design choice written into the rules; a real lock might jam differently, or not at all.
:::

## IN YOUR EDITOR

The TLA+ copy of the tiny lock is `chapters/01-states-steps-behaviors/specs/TinyLock.tla`. Chapter 02 reads specs like it. To check it and the Core variant below, run:

```sh
./tla check 01-02
```

The tiny lock's block reads:

{{output 01-states-steps-behaviors/specs/TinyLock}}

In the model check line, "distinct states" is the number of boxes and "depth" is the number of rows. The middle number, "generated", counts every arrow TLC followed plus the start, including arrows into boxes it had already drawn. Lesson 03-04 takes those numbers apart. The second block, for the Core variant, contains its answers, so do the Core first.

## PRACTICE

**Warm-up: a worked example, then your turn.** From the closed state at `1-0`, three actions are allowed. TurnA leads to `0-0` closed. TurnB leads to `1-1` closed. Open leads to `1-0` open. Close is not allowed, because the shackle is already closed.

Now list every next state from `1-0` with the shackle open, and say which action leads to each.

:::fold Write something before opening: the list.
Only one: Close leads to `1-0` closed. TurnA and TurnB are not allowed, because the wheels jam while the shackle is open, and Open is not allowed, because the shackle is already open.
:::

**Core.** Unjam the wheels. In the builder, delete the condition "the shackle is closed" from TurnA and from TurnB, so that the wheels turn whether the shackle is open or not. Before you look at the graph, predict two numbers: the states it reaches, and the number of rows. Then open the fold to compare.

:::fold Write something before opening: what changed, and why?
TLC's copy of the changed lock reached {{fact 01-states-steps-behaviors/specs/LooseTinyLock distinct}} states with a depth of {{fact 01-states-steps-behaviors/specs/LooseTinyLock depth}}, and the builder should agree. Every combination is now reachable: open at `1-0`, then turn the wheels to anything. The open states that were missing appear. The graph also gets deeper, because the farthest of them is reached by opening first and then turning: those extra rows are the turns after the open. One deleted condition changed what the lock can do, and nothing about the snapshots themselves changed.
:::

## EXPLAIN IT

Open `NOTES.md` and answer the three prompts under 01-02. Compare your answers with "01-02 check your explanation" in `HINTS.md`.

```text
What I built, and why it is correct:
Which assumption, if false, breaks it:
What TLC did not check here:
```

For the first prompt, write about the graph you drew by hand: why it has exactly the boxes it has.

## CARDS

```card
id: 01-02-a
q: What is a step, and how is it different from an action?
a: A step is a pair of states, before and after: one arrow in the state graph. An action is a rule that allows a set of steps, so one action can appear as many arrows.
```

```card
id: 01-02-b
q: Why can a system reach fewer states than the number of combinations of its variables' values?
a: The state graph holds only the states reachable from an initial state by allowed steps. Some combinations are good snapshots that no sequence of steps leads to.
```
