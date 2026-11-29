---
id: 07-02
title: Labels are steps
minutes: 45
track: core
lab: interleavings
lab_model: 07-pluscal/specs/HitCounter.explore
recall: [07-01-a, 00-02-a, 02-01-a]
skills: [abstraction, counterexamples]
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->

## RECALL

One card from 07-01 on the disjunct PlusCal adds, one from chapter 00 on states versus interleavings, and one from chapter 02 on what a primed variable means. You will need the last one to read today's translation.

## COMMIT

Two web servers count page hits in one shared counter, `hits`. The real code makes two database calls per request: read the counter, then write the new value. The model, `specs/HitCounter.tla`, gives each call its own label:

```tla
  Read:  while served < Requests do
           seen := hits;
  Write:   hits := seen + 1;
           served := served + 1;
         end while;
```

A label is a name followed by a colon. For the first question, each server handles one request (`Requests = 1`).

```commit
id: a
kind: choice
prompt: Two servers, one request each, labels Read and Write as shown. Which final values of hits can a complete run end with?
choice: x | Only 2: each server adds one. | misc=assumes-atomic-steps
choice: y | 1 or 2. | correct
choice: z | Only 1: two servers on one counter always lose a hit. | misc=race-always-fires
feedback: x | Each server does add one to the value it read. But the read and the write are separate steps, and the other server can run in between. If both read 0, both write 1.
feedback: z | A race needs a bad order of steps, and only some orders are bad. If one server finishes its Write before the other does its Read, the second server reads 1 and writes 2.
```

Now two requests per server (`Requests = 2`). A *step* is one move from one state to the next. Count the steps of one complete run, from the start until both servers have left the loop.

```commit
id: b
kind: number
prompt: Two servers, two requests each. How many steps does one complete run take, from the initial state until both servers are done?
answer: {{fact 07-pluscal/specs/HitCounter.finish trace_steps}}
band: exact | Right. Each label a server executes is one step, and leaving the loop takes one more.
band: close | Within 10 %. If you were one over, you counted states, not steps: the initial state comes before any step. If you were one under, you forgot one server's loop exit.
band: low | Under by more than half. You probably counted one step per request, as if the read and the write were one step. Each label executed is one step. | misc=labels-are-names
band: high | More than double. You probably counted orderings of the steps, the way chapter 00 warned against counting orderings as states. Every run, whatever its order, takes the same number of steps; the orderings only change which states it passes through. | misc=counts-orderings
band: other | If you were two under, you forgot that leaving a while loop is a step: the label in front of the loop runs once more, finds the condition false, and moves on. Otherwise count per server: steps per request, times requests, plus the exit. | misc=loop-exit-free
```

## LAB

:::lab interleavings model=07-pluscal/specs/HitCounter.explore caption="What you're looking at: every run of two servers handling one request each, as a tree from the initial state. Each edge is one label executing. Open branches to the leaves and read hits at each."
:::

Open branches until you have found a leaf with each final value of `hits`. Then find the first step where the two branches part ways, and say which server did what. For the second question, `HitCounter.finish.cfg` breaks a claim on purpose, as in 03-03: `NeverFinished` says no run ever finishes, so TLC prints a complete run.

```sh
./tla check chapters/07-pluscal/specs/HitCounter.finish.cfg
```

:::expected 07-pluscal/specs/HitCounter.finish

:::reveal a
Both. A run ends with `hits = 2` when one server finishes its `Write` before the other does its `Read`, and with `hits = 1` when both servers read 0 first. With `Requests = 2`, `HitCounter.cfg` checks `AllCounted` and TLC reports a lost hit after a trace of {{fact 07-pluscal/specs/HitCounter trace_states}} states.
:::

:::reveal b
{{fact 07-pluscal/specs/HitCounter.finish trace_steps}} steps, in a trace of {{fact 07-pluscal/specs/HitCounter.finish trace_states}} states. Every complete run has that length, whatever the order, so the shortest one TLC prints is any of them.
:::

## REASON

If you picked "only 2", you read `seen := hits` and `hits := seen + 1` as one increment. In the code they are two database calls, and the labels say so. Here is the rule that makes PlusCal useful: **a step runs from one label to the next.** Everything between two labels happens in one atomic step, which no other process can interrupt. A label marks a place where another process may get a turn.

Picture each process walking down its own corridor, and the labels as doors. Between two doors you walk alone: nobody can step in, and nobody sees you halfway. At a door, anyone may cut in front of you, as often as the schedule allows. The corridor does not say how long the walk takes or who goes first. It says only where cutting in is possible, and TLC tries every way of doing it.

Read the translation of `Write`:

```tla
Write(self) == /\ pc[self] = "Write"
               /\ hits' = seen[self] + 1
               /\ served' = [served EXCEPT ![self] = served[self] + 1]
               /\ pc' = [pc EXCEPT ![self] = "Read"]
               /\ seen' = seen
```

Two assignments, one action. Each primed variable is a value in the *next* state: that is the chapter 02 meaning of a prime, and it is why everything inside one label happens at once. Inside one label the statements still run in order, and the translator writes the result as one action. A right-hand side reads the current state, unless an earlier statement in the same label already assigned that variable; then the translator writes the primed value. `L: a := a + 1; b := a;` becomes `a' = a + 1 /\ b' = a'`, so `b` gets the new `a`. In `Write` the two assignments touch different variables, so each one reads the current state.

:::fold Write something before opening: the while loop belongs to the Read label. What does one Read step do when served = Requests?
It tests the condition, finds it false, and moves `pc` to `"Done"`. The translation of `Read` is an `IF`: the `THEN` branch reads `hits` and goes to `Write`, the `ELSE` branch goes to `"Done"`. Both branches are the same action. That is the step you may have left out of your count: leaving the loop costs one step.
:::

So the step count is arithmetic on labels. Each request runs `Read` once and `Write` once, and each server runs `Read` once more to leave the loop: per server, twice the requests plus one, and twice that for two servers. <!-- lint-allow: number reason=derives the step count from Requests = 2 and two servers; the fact below confirms it --> With `Requests = 2` that is 10, and TLC's trace has {{fact 07-pluscal/specs/HitCounter.finish trace_steps}}.

Why must the `while` have a label at all? Delete `Read:` and see. `specs/HitCounterUnlabelled.tla` is `HitCounter` without it:

:::expected 07-pluscal/specs/HitCounterUnlabelled

The translator refuses before SANY runs. This `while` is also the process's first statement, which needs a label under a second rule, but a `while` needs one wherever it stands. A loop jumps back to its test, and the translator needs a value of `pc` that means "at the test". The label is that value.

:::tlc src=chapters/07-pluscal/specs/HitCounterUnlabelled.cfg
The PlusCal translator rejects an algorithm with "Missing label at the following location", giving the line and column. Among the rules: a label is required on the first statement of a process, on every `while`, on a statement that follows an `if` or `either` containing a label, after a `goto`, after a `call` or `return` (procedures, not used in this chapter), and between two assignments to the same variable.
:::

:::math src=chapters/07-pluscal/specs/HitCounter.tla
One label becomes one action, and in the action each variable gets at most one primed value: `hits' = seen[self] + 1` is an equation about the next state, not a command. PlusCal allows at most one assignment to a variable in each step (the exception is `||`, which can assign two parts of one function in a single statement). So the translator writes one `x' = ...` per variable, and when you assign the same variable twice it asks for a label instead of combining the two writes for you.
:::

Those rules are about translation. The choice that matters is yours: where you put labels is where you claim the real system can be interrupted. Put one between the read and the write, and TLC explores every run in which the other server sneaks in. Leave it out, and the model promises an atomic increment the database never gave you.

:::fold Write something before opening: the update of `served` sits inside the Write step. Would giving it a label of its own add a race?
No. `served` is the server's own local variable, and no other process reads or writes it. A race needs two processes touching the same thing, with a decision in between. A label in front of that update would add states and interleavings for TLC to explore, and no new way to go wrong. Labels around purely local work cost state space and buy nothing. Labels around every touch of shared state are where the bugs live.
:::

:::fold Write something before opening: suppose the database offered one call that adds one to the counter in place. How would the model change, and what would TLC say?
The read and the write would sit under one label, since one call is one atomic step, and no other server could get between them. That is exactly the Core exercise's starter, `LikeCounter.tla`, and TLC finds no violation in it. The model is right for that database and wrong for the code you have, which makes two calls. A label is a claim about the real system, and the starter's claim is false.
:::

:::fold Write something before opening: the lab shows more leaves than distinct final states. Is the tree the state space?
No. A leaf is the end of one interleaving, and many interleavings end in the same state. TLC stores each state once: {{fact 07-pluscal/specs/HitCounter.explore distinct}} distinct states for this model. The tree is the set of runs; the state graph is the much smaller set of places those runs pass through.
:::

:::did-not-show
TLC checked two servers with one or two requests each. It assumed each database call is atomic. A database makes a single statement atomic, but another server's calls can run between two separate calls unless a transaction with suitable isolation, or a lock, wraps them. Nothing here models retries, connection failures, or a server crashing between its read and its write. A model with more servers has more ways to lose hits; this one shows that losing one is possible.
:::

## IN YOUR EDITOR

The specs are in `chapters/07-pluscal/specs/`. Check this lesson's exercises with:

```sh
./tla check 07-02
```

The lost update, with two requests per server:

{{output 07-pluscal/specs/HitCounter}}

When you are unsure where the steps of an algorithm are, do not guess from the indentation. Read the translation: find the operators whose first conjunct is a guard such as `pc[self] = "Read"`, one per label, and read each one's update of `pc`. The translation is short, and it is what TLC checks.

## PRACTICE

**Warm-up.** A label printer's loop that the translator refuses. Give it the label it asks for.

**Core.** A like counter whose model says a like is one step, while the code makes two database calls. Change the model to match the code, and let TLC show what the atomic version was hiding.

:::exercises

## EXPLAIN IT

Open `NOTES.md` and answer the three prompts under 07-02, about the Core exercise.

```text
What I built, and why it is correct:
Which assumption, if false, breaks it:
What TLC did not check here:
```

Compare your answers with "07-02 check your explanation" in `HINTS.md`.

## CARDS

```card
id: 07-02-a
q: In PlusCal, what is one step?
a: Everything from one label to the next. The translator turns it into one action, so no other process can run in the middle of it.
```

```card
id: 07-02-b
q: Why does the PlusCal translator insist on a label in front of every while loop?
a: The loop jumps back to its test, and pc needs a value that means "at the test". The label provides it. Leaving the loop is one more step of that label.
```
