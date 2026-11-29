---
id: 06-02
title: Program counters by hand
minutes: 44
track: essentials
lab: none
recall: [06-01-a, 06-01-b, 00-02-a]
skills: [abstraction, counterexamples]
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->

## RECALL

Two cards from 06-01, on why a check is a fact about the past and on what `\E c` says about who runs next, and one from chapter 00 on states versus interleavings.

## COMMIT

Meet `TaskBoard`, the system that comes back in chapters 08, 10, 11, 12 and 16. A team keeps a shared board of tasks. Workers take tasks from it with this loop:

```text
def worker(me):
    while True:
        free = [t for t in TASKS if board[t] is None]   # pick: read the board
        if not free:
            return                                      # nothing left: go home
        t = choose(free)
        board[t] = me                                   # claim: write my name
        work(t)                                         # work, then come back
```

Two workers run it at once, on two operating-system threads, on a board with two tasks.

```commit
id: a
kind: choice
prompt: While worker w1 runs this loop, where can worker w2 take a step?
choice: x | Only between iterations of w1's loop, when w1 is back at the top. | misc=assumes-atomic-steps
choice: y | Between any two of w1's steps, including between w1's pick and w1's claim. | correct
choice: z | Only while w1 is blocked on something slow, such as the work itself. | misc=scheduler-is-polite
feedback: x | A loop body is not one step. Threads are switched between instructions, not between iterations, and nothing in this code asks for more.
feedback: z | An operating-system scheduler may preempt w1 between any two instructions; nothing waits for a blocking call. Cooperative runtimes such as Python's asyncio do switch only at `await` points, and a model of one would cut its steps there. These workers are threads, so a model that waits for convenient moments tests a kinder scheduler than the one they run on.
```

`specs/TaskBoard.tla` models the loop with three variables: `owner`, the board; `mine`, the task each worker picked; and `pc`, each worker's next line. The cfg checks `ClaimsHold`: a worker busy with a task is the one whose name is on it.

```commit
id: b
kind: choice
prompt: A teammate says only owner is real state; mine and pc are bookkeeping and could be deleted. What could the spec then no longer express?
choice: x | Nothing that matters: TLC would find the same double claim from owner alone. | misc=local-state-not-state
choice: y | A worker that has picked a task but not yet claimed it, and which task it picked. | correct
choice: z | Which worker is running at this moment. | misc=pc-is-scheduler
feedback: x | Look at the state after both workers have picked and neither has claimed. The board is exactly as it was at the start. Only pc and mine say that two claims are on their way.
feedback: z | No variable says who runs now: any worker may take the next step. pc says where each worker is in its own code, for all workers at once.
```

## LAB

Run the board with `ClaimsHold`:

```sh
./tla check chapters/06-concurrency-is-interleaving/specs/TaskBoard.cfg
```

Read the trace before you open the reveals. Find the first state from which the double claim can no longer be avoided. Is the board already wrong in that state?

:::expected 06-concurrency-is-interleaving/specs/TaskBoard

:::reveal a
Between any two. In TLC's trace, both workers pick the same task before either one claims it: the second pick falls between the first worker's pick and its claim. Then both claim, and the second name overwrites the first. `ClaimsHold` breaks after {{fact 06-concurrency-is-interleaving/specs/TaskBoard trace_states}} states.
:::

:::reveal b
The third state of the trace is the one to look at. `owner` is still empty on both tasks, exactly as in the initial state. What has changed is `pc`, both workers at `"claim"`, and `mine`, both holding the same task. Delete those two variables and TLC cannot tell this state from the start, so it cannot represent the double claim that is about to happen.
:::

## REASON

If you picked "only `owner` is real", you were thinking of the state as the data a program stores. A state in a spec is more than that. It is everything that decides what can happen next. Chapter 01 called a state a snapshot of every variable, with nothing special about a program counter. This lesson cashes that in.

Here is the trace again:

{{trace 06-concurrency-is-interleaving/specs/TaskBoard}}

The board changes only at the claims. Everything before them happens in `mine` and `pc`, the variables the teammate wanted to delete. That is where concurrency bugs live: in what a process remembers between two of its steps.

Follow one worker's column down the trace and its story is sensible: it looked, saw a free task, wrote its name, started work. Follow the other worker's column and its story is just as sensible. Neither worker did anything wrong by its own lights. The bug exists only in the merge of the two stories, which is why reading one function at a time, as code review usually does, misses it.

Turning code into a spec like this is a recipe, and you can follow it by hand.

1. **List the shared variables.** Here, the board: `owner`.
2. **Cut the code into steps.** A step is something that happens indivisibly. Put a cut wherever another process could act, at the least before every read or write of shared data. `pick` reads the board; `claim` writes it; `work` is done by the worker alone.
3. **Name each cut.** Those names are the labels: `"pick"`, `"claim"`, `"work"`, plus `"done"` for a worker that went home.
4. **Give every process a program counter.** `pc` is a function from workers to labels.
5. **Keep local variables that live across a cut.** `t` is chosen at `pick` and used at `claim`, so it must be in the state: `mine[w]`.
6. **Write one action per step.** Each is guarded by `pc[w]` and moves `pc[w]` on:

```tla src=chapters/06-concurrency-is-interleaving/specs/TaskBoard.tla
Claim(w) ==
    /\ pc[w] = "claim"
    /\ owner' = [owner EXCEPT ![mine[w]] = w]
    /\ pc' = [pc EXCEPT ![w] = "work"]
    /\ UNCHANGED mine
```

`[owner EXCEPT ![mine[w]] = w]` is read "owner, except that task `mine[w]` now maps to w". Notice that `Claim` never looks at the board before writing. It writes whatever `Pick` told it, however long ago.

7. **Join the actions with `\E`.** `Next` is "some worker takes one of its steps".

One line of the Python has no counterpart yet: `t = choose(free)`. The code picks some free task by a rule you may not know, or that may change next release. The spec does not guess the rule. It lets the worker pick *any* free task, and TLC follows every choice. That is nondeterminism used on purpose: when you do not know what the code will choose, the model allows all of it. You will write that pick yourself in the Warm-up.

:::fold Write something before opening: run the recipe on 06-01's SeatReserve. The check's result crosses a cut, yet SeatReserve has no local variable for it. Where did it go?
Into the program counter. A client that saw a free seat moves to `"book"`; one that saw a full flight moves to `"done"`. The label it lands on *is* the remembered answer. When a local value has only a few possible outcomes and each leads to different code, the pc can carry it. When the value is data that a later step uses, like the task `t` that the claim writes, it needs its own variable.
:::

:::fold Write something before opening: pick has two outcomes, a task or nothing. Why are they two actions, Pick and GiveUp, with the same label?
Because they are two different steps from the same place in the code. Both start at `"pick"`; one leads to `"claim"`, the other to `"done"`. Giving each outcome its own named action lets coverage tell you whether both really happen, and lets the trace say which one did.
:::

:::math src=chapters/06-concurrency-is-interleaving/specs/TaskBoard.tla
`pc` and `mine` are ordinary variables. TLA+ has no built-in notion of a process or a current line. A process is a convention, a set of actions that share a guard on one entry of `pc`. Anything the convention needs, including "where is this worker", has to be a variable, or the spec cannot talk about it.
:::

:::fold Write something before opening: the recipe put the whole board scan into one step. Is that honest?
It is a choice, and it is generous to the code. A real scan reads one task at a time, so another worker could write between two reads. Treating the scan as one step allows fewer interleavings than the code has. Here the coarse model still finds the bug, and that is good news: if fewer interleavings already break the claim, more will too. A pass on a coarse model would say much less. Lesson 06-03 is about exactly this.
:::

The recipe is mechanical, and that is its value. A local variable that crosses a cut is a stale copy waiting to happen, so every one of them is worth a second look.

:::did-not-show
This model has two workers and two tasks. It treats the board scan and each claim as indivisible, and it says nothing about how long work takes, failures, or tasks added later. It shows one bad interleaving exists, not how often the scheduler picks it.
:::

## IN YOUR EDITOR

The model is `chapters/06-concurrency-is-interleaving/specs/TaskBoard.tla`. Check this lesson's exercises with:

```sh
./tla check 06-02
```

The board's run, as `./tla` prints it:

{{output 06-concurrency-is-interleaving/specs/TaskBoard}}

When you translate code yourself, write the labels into the code as comments first, one per cut, before you write any TLA+. If two labels sit with nothing shared between them, merge them. If one label covers a read and a later write of shared data, split it.

## PRACTICE

**Warm-up.** The first step of the worker's loop is missing. Write `Pick`.

**Core.** The board moves into a database, whose conditional update tests and writes in one step. Change the claim to match.

**Stretch.** A job queue, from a blank page: translate a worker loop into a spec with a hand-written program counter, including the cfg.

:::exercises

## EXPLAIN IT

Open `NOTES.md` and answer the three prompts under 06-02, about the Core exercise.

```text
What I built, and why it is correct:
Which assumption, if false, breaks it:
What TLC did not check here:
```

Compare your answers with "06-02 check your explanation" in `HINTS.md`.

## CARDS

```card
id: 06-02-a
q: When you model concurrent code by hand, which local variables must become part of the state?
a: Every local variable whose value is set in one step and used in a later one. It carries a view of shared data across a gap where other processes can act.
```

```card
id: 06-02-b
q: What does pc[w] = "claim" say about the system?
a: That worker w's next step is the claim. It says nothing about who runs next: any process may take the next step.
```
