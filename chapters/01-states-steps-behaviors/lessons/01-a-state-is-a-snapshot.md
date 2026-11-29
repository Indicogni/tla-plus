---
id: 01-01
title: A state is a snapshot
minutes: 35
track: essentials
lab: state-graph
lab_model: DialLock
recall: [00-02-a, 00-01-a, 00-03-a]
skills: [abstraction]
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->

## RECALL

Three cards from chapter 00: the difference between a state and an interleaving, what has to happen for the transfer race to lose money, and how many steps a trace of numbered states has. The first one is this lesson's starting point.

## COMMIT

This chapter has no TLA+ in it. It builds the four ideas the language is made of, using things you can hold in your hand. The first is a luggage lock.

The lock has three wheels. Each wheel shows a digit from 0 to 9, so in the course's notation Digits = 10. It also has a shackle, the metal loop that holds the bag shut. The shackle is either open or closed. It pulls open only when the wheels show the code, `2-0-1`. You can push it closed whenever you like. The wheels turn whether the shackle is open or closed. When you buy the lock, it reads `0-0-0` with the shackle closed.

```commit
id: a
kind: number
prompt: Three wheels from 0 to 9, a shackle that is open or closed, and wheels that turn whether the shackle is open or not. How many different states can this lock be in?
answer: {{fact 01-states-steps-behaviors/specs/DialLock.real distinct}}
band: exact | Right. Every combination of the three wheels, once with the shackle closed and once with it open.
band: close | Close, but not the count. A state picks one value for each wheel and one for the shackle, and a near miss usually means one of those choices was counted a little differently from the rest. Recount them one variable at a time before you open the reveal.
band: low | Under by more than half. You may have counted the shackle's two positions, or the wheels' digits one wheel at a time (10 + 10 + 10). A state fixes every wheel and the shackle at once, so the choices multiply. | misc=state-is-one-variable
band: high | More than double. You may have counted the order in which the wheels reached their digits, or the direction they turned. A state records what the lock shows now, not how it got there. | misc=counts-orderings
band: other | If you said 1000, you counted the wheels and left out the shackle. The same three digits with the shackle open and with it closed are two different states. | misc=forgets-a-variable
```

```commit
id: b
kind: choice
prompt: The lock is open. Is "open" a state of this lock?
choice: x | Yes. Open is one special state, the one the lock enters when the wheels show the code. | misc=predicate-is-state
choice: y | No. Open is an event, the moment the shackle pops; afterwards the lock is in an ordinary state. | misc=step-is-state
choice: z | Neither. Open is a condition, true of every state with the shackle up, whatever the wheels show. | correct
feedback: x | Turn a wheel while the shackle is up. The lock is still open, but the snapshot has changed: one wheel shows a different digit. So "open" cannot be a single snapshot. It is a condition, and many snapshots meet it.
feedback: y | The moment of opening is real, and lesson 01-02 gives it a name. But afterwards the shackle is up, and that is something you can read off the lock at a glance. Open is something a state can be; opening is something that happens between two states.
feedback: z | Right. Keep the two apart: a condition on states, and a change between states, which is what the event is. The whole course leans on the difference.
```

## LAB

:::lab state-graph model=DialLock caption="What you're looking at: the dial lock with three digits a wheel, 0 to 2, instead of ten, so that every state fits on screen. Each box is one state. Click a box to see its value for every variable."
:::

This is the builder. On the left is the lock written as a table: four variables, each with the values it can take, and five actions, each saying when it may happen and what it changes. On the right is every state those rules can reach from the start. The shackle's two values are written `"open"` and `"closed"`, with quotation marks, because they are words rather than numbers. You will write a table from scratch in 01-04; in this lesson you only read this one and, in the Core, add to it.

1. Click the box at the top. That is the start. Its table has four rows, one per variable: `a`, `b` and `c` for the wheels, and `shackle`.
2. Find a box where the shackle is open and the wheels do not show `2-0-1`. How did the lock get there?
3. Read the number of states the builder reports. TLC, run on a TLA+ copy of this smaller lock, counted {{fact 01-states-steps-behaviors/specs/DialLock distinct}}. The two should agree.

:::reveal a
<!-- lint-allow: number reason=product of the domain sizes, each named in the sentence and confirmed by the TLC fact beside it -->
TLC, run on a TLA+ copy of the lock with Digits = 10, counted {{fact 01-states-steps-behaviors/specs/DialLock.real distinct}} states. You can see where the number comes from: each wheel has 10 positions and the shackle has 2, and a state picks one of each, so there are 10 × 10 × 10 × 2 combinations. The count and the product agree, which means every combination can actually happen: open the lock, then turn the wheels to anything you like. The builder's smaller lock works the same way, with 3 × 3 × 3 × 2 combinations and {{fact 01-states-steps-behaviors/specs/DialLock distinct}} states.
:::

:::reveal b
"Open" is a condition that a state either meets or does not: the shackle is up. Every state with `shackle` set to `"open"` meets it, one for each setting of the wheels. In the builder you found such a state with the wheels off the code: the lock was opened at `2-0-1`, and then someone turned a wheel. Pulling the shackle is a different kind of thing. It is a change, from a state where the shackle is closed to one where it is open, and lesson 01-02 calls it a step.
:::

## REASON

If you said 1000, you did what almost everyone does first. You described the lock by the part you find interesting, the wheels, and dropped the part that seemed too obvious to count. The shackle is not decoration. A lock at `2-0-1` with its shackle closed is in a different situation from a lock at `2-0-1` with its shackle open: you can pull one bag open and not the other.

So here is the first idea of the course, stated carefully. **A state is a value for every variable, all at the same instant.** Not the variables you care about at the moment. Every one of them. Think of a photograph taken with the shutter open for no time at all. It catches the wheels and the shackle together, whether or not you were looking at the shackle.

Two snapshots are the same state exactly when every variable has the same value in both. Change one wheel by one click and you have a different state, even though the lock "means" the same thing to you.

:::math src=chapters/01-states-steps-behaviors/specs/DialLock.tla
A state assigns a value to each variable. Two states are equal when they agree on every variable. Strictly, TLA+'s semantics gives a state a value for every variable name there is, and a spec only ever looks at its own variables. The lock's are `a`, `b`, `c` and `shackle`.
:::

Who decides what the variables are? You do. That is less obvious than it sounds.

:::fold Write something before opening: the code `2-0-1` is part of the lock. Is it part of the state?
Not in this model. The code never changes, so it is part of the rules: it appears in the condition for opening, not in any snapshot. Now imagine a lock with a button that lets you set a new code. The code can change, so it has to become a variable, and every state must say what the code currently is. Same object, different model. The Core below builds that lock and asks you how many states it has.
:::

The same goes for everything you leave out. The model has no colour, no bag, no thumb on the wheel, no clock. Each of those is a decision: either it never changes, or you have decided it does not matter for the question you are asking. Choosing the variables is choosing what your model can talk about. Choose too few and you cannot state the bug you are hunting. Choose too many and the number of states explodes. This course calls that skill **abstraction**, and you will practise it in every chapter.

Programs have states too, and they hide a variable that is easy to forget. Here is a short one:

```text
count = 0
while count < 2:          # line 2
    count = count + 1     # line 3
print(count)              # line 4
```

:::fold Write something before opening: the program has count equal to 2 at line 2, right before the loop test fails, and again at line 4. Same state or not?
Different states. The data is the same, but the program is somewhere else, and what can happen next is different: at line 2 the test runs, at line 4 the program prints. Where the program is, its *program counter*, is part of the snapshot.
:::

There is nothing special about a program counter. It is one more variable, often called `pc`, whose values are places in the code. Write it down, and the program's states are pairs: `pc` and `count`. Leave it out, and two moments that behave differently look identical, which is the forgotten-shackle mistake again. The lock, on the other hand, has no program counter at all. Nobody missed it. A model needs a `pc` only when "where we are in a procedure" matters, and chapter 07 shows a language that adds one for you.

Now the second question. "Open" is not a state, because many states have the shackle up. It is not an event either, because you can look at a lock and see that it is open. It is a *condition on states*: true of some, false of others. The event, pulling the shackle, is a change from one state to another. Lesson 01-02 gives that change its name.

:::did-not-show
The builder showed one lock with three digits a wheel; TLC counted that lock, the ten-digit one and the Core's lock with a code button. Neither looked at a real lock. In these models the wheels click forward only, and nothing covers force, wear or a wheel stuck between digits. A count of states is a fact about the model you chose, not about the lock on your suitcase.
:::

## IN YOUR EDITOR

The counts on this page come from TLC, run on TLA+ copies of the locks in `chapters/01-states-steps-behaviors/specs/`: `DialLock.tla` for the lock on this page, and `RecodableDialLock.tla` for the Core's lock. You do not need to read them yet; chapter 02 writes a close variant of the dial lock and reads it line by line. If you set up the tools in 00-03, run this from the repository root:

```sh
./tla check 01-01
```

It checks both sizes of the lock, then the Core's lock. That last block contains the Core's answer, so do the Core before you read it. The ten-digit lock's block reads:

{{output 01-states-steps-behaviors/specs/DialLock.real}}

Read it as one long sentence: TLC found no violation of `TypeOK` in the model with `Digits = 10`, in which every action fired and the witness was reached. That is all it was asked. `TypeOK` says only that each wheel shows one of its digits and the shackle is open or closed, so the pass is no surprise. The number of distinct states is the count you predicted. The coverage line says every one of the five actions happened at least once, and the witness line says TLC reached an open lock with the wheels off the code. Lesson 03-03 explains why the course always asks for those two lines.

## PRACTICE

**Warm-up: a worked example, then your turn.** The lock shows `2-0-1` and someone has pulled the shackle. Its state is `a = 2`, `b = 0`, `c = 1`, `shackle = "open"`. Four variables, four values.

Now someone turns wheel B one click. Write the new state, all four values.

:::fold Write something before opening: the four values.
`a = 2`, `b = 1`, `c = 1`, `shackle = "open"`. Only `b` changed, but you still write all four: a state is every variable, not the one that moved. The lock is still open, in a different state.
:::

**Core.** Give the builder's lock a code button. Many luggage locks have one: with the shackle open, you set the wheels to a new code and press the button, and from then on the lock opens at that code. The code can now change, so it has to be part of the state.

1. Add three variables, `ka`, `kb` and `kc`, each with the values 0..2, starting at 2, 0 and 1. Together they are the current code.
2. In each of the five existing actions, set the three new variables to "unchanged". If you skip one, the builder warns that TLC would refuse to run the model.
3. Add an action SetCode, allowed when the shackle is open, that sets `ka` to `a`, `kb` to `b` and `kc` to `c`, and leaves the wheels and the shackle unchanged.
4. Change Open's condition so that it compares the wheels with `ka`, `kb` and `kc` instead of with 2, 0 and 1.

Before you look at the builder's count, write down how many states you expect, and why. Then open the fold to compare. The graph is now too big to draw, so the builder shows a table instead.

:::fold Write something before opening: what did you expect, and why?
<!-- lint-allow: number reason=product of the domain sizes of the Core's lock, each named in the sentence and confirmed by the TLC fact beside it -->
TLC, run on a TLA+ copy of this lock, counted {{fact 01-states-steps-behaviors/specs/RecodableDialLock distinct}} states. That is 27 × 27 × 2: every setting of the wheels, times every code, times the two shackle positions. Every combination can happen: open the lock, turn the wheels to any code, press the button, turn the wheels to anything else, and close it. If you expected {{fact 01-states-steps-behaviors/specs/DialLock distinct}}, you kept the code in the rules, where it was before the button existed. If the builder disagrees with TLC, check the "unchanged" updates first: the builder computes the states your rules reach, not the states you meant.
:::

## EXPLAIN IT

Open `NOTES.md` in this chapter's folder and answer the three prompts under 01-01. If the file is missing, `./tla notes 01` writes it. Then compare your answers with "01-01 check your explanation" in `HINTS.md`. You grade yourself.

```text
What I built, and why it is correct:
Which assumption, if false, breaks it:
What TLC did not check here:
```

For the first prompt, explain your count of the Core lock's states and why it is right.

## CARDS

```card
id: 01-01-a
q: What is a state?
a: A value for every variable of the model, all at one instant. Two states are the same only if every variable has the same value in both.
```

```card
id: 01-01-b
q: A program reaches two different lines with exactly the same data. Is that one state or two?
a: Two. Where the program is, its program counter, is one more variable, and it differs. What can happen next differs too.
```
