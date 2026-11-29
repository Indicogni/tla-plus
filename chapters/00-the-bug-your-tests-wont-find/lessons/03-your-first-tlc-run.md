---
id: 00-03
title: Your first TLC run
minutes: 30
track: essentials
lab: none
recall: [00-01-a, 00-02-a, 00-02-b]
skills: [counterexamples, evidence]
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->

## RECALL

Three cards from the first two lessons. One asks what has to happen for the balance to go wrong, one separates a state from an interleaving, and one asks why a common bug can still be rare.

## COMMIT

`specs/Transfer.tla` describes the two transfers in a language called TLA+. You do not need to read it yet. It has one claim written in it that we care about, called `NoFreeMoney`:

```tla
NoFreeMoney == balance + paid <= Start
```

In words: the money left in the account plus the money paid out never adds up to more than the 100 the account started with (`Start = 100`). A claim that must hold in every state the system can reach is called an *invariant*. You are about to ask TLC to check this one.

```commit
id: a
kind: choice
prompt: TLC checks the invariant NoFreeMoney against Transfer.tla. What will it report?
choice: x | No violation. TLC runs one transfer, then the other, as the tests do. | misc=assumes-impossible
choice: y | A violation of NoFreeMoney, with a trace that shows how. | correct
choice: z | An error: two transfers write the same variable, and TLC cannot decide which one wins. | misc=confuses-error-violation
feedback: x | TLC runs nothing one after the other unless the spec says so. The spec says that either transfer may take its next step at any time, and TLC follows every one of those choices.
feedback: z | Two steps that write the same variable are not an error. They are two different steps, and TLC tries both orders. In this course, a violation means TLC found a reachable state where your claim is false, and it comes with a trace. An error means TLC could not evaluate, parse or configure something, so the check never got a verdict. (TLC's raw log prints both after the word "Error:"; the distinction is the course's.)
```

<!-- lint-allow: number reason=choice labels cannot take facts yet (./tla gen does not substitute them in PREDICT.md; see DECISIONS); 6 and 5 are trace_states and trace_steps of specs/Transfer, 7 is the explore depth, 4 is the start plus the three-step window; the reveal below prints the facts -->
```commit
id: b
kind: choice
prompt: TLC prints the shortest run that breaks NoFreeMoney as a numbered list of states. How many states will that list have, counting the first one?
choice: w | 4 | misc=invariant-timing
choice: x | 5 | misc=states-vs-steps
choice: y | 6 | correct
choice: z | 7 | misc=invariant-timing
feedback: w | You stopped where the bug happens: the start, then the three steps of the window from lesson 00-02. But NoFreeMoney is a claim about money. When the second transfer has read, or even when one debit has landed, nothing has been paid yet, so the account plus the payments is still no more than 100. The claim becomes false only when a payment and a lost debit have both happened.
feedback: x | You counted steps, not states. A run of n steps passes through n + 1 states, because the first state comes before any step. The fence in this lesson's REASON makes it concrete.
feedback: y | Right. The starting state, then one more state after each step: two reads, two debits and one credit.
feedback: z | That is a run that finishes both transfers. TLC checks the invariant in every state it reaches, not only at the end, and stops at the first state where it is false. That comes before the second payee is paid.
```

## LAB

This is your first run on your own machine. You need Java 21 and the pinned TLA+ tools; `START.md` in the repository root covers both, including a Codespaces option that needs nothing installed. From the repository root, check your setup first:

```sh
./tla doctor
```

It checks the Java version, the checksum of the pinned TLA+ tools, and runs TLC once on a tiny model. The last line should be "Ready.". If it is not, the line above it says what is missing. Now run the check for this lesson:

```sh
./tla check 00-03
```

Every course command starts with `./tla`. Here it ran TLC on `specs/Transfer.cfg`, the configuration that asks for `NoFreeMoney`, and on the other configurations this lesson refers to. Read only the block that names `Transfer.cfg` for now. One of the others is the Core practice at the end of this lesson, and reading it first spoils a prediction. The part about `Transfer.cfg` looks like this:

:::expected 00-the-bug-your-tests-wont-find/specs/Transfer

:::reveal a
TLC reports a violation of `NoFreeMoney`. Below that line, the course's own check says "expected outcome met": this configuration was written to fail, and it failed in the expected way. In this course a red run is often the goal. A check you have never seen fail tells you nothing.
:::

:::reveal b
The trace has {{fact 00-the-bug-your-tests-wont-find/specs/Transfer trace_states}} states, which means {{fact 00-the-bug-your-tests-wont-find/specs/Transfer trace_steps}} steps. TLC numbers the states starting from one, and the first state is where the run starts, before any step.
:::

## REASON

If you expected no violation, you pictured TLC as a very fast test runner. It is not a test runner. A test runs your code along one path. TLC takes a description of everything the system may do and visits the states that description can reach, one by one, checking the invariant in each. The spec says that at any moment either transfer may take its next step, so TLC takes both options, every time. When it finds a state where the invariant is false, it stops. States it never got to were not checked.

Now read the output from the top. Each line answers one question.

- **`00-the-bug-your-tests-wont-find/specs/Transfer  Transfer.cfg  (Start=100, …)`**: which model, which configuration file, and the constants it used.
- **`parse ok`**: SANY, the TLA+ front end, parsed the module and found no syntax or semantic errors (such as undefined names).
- **`model check: …`**: TLC's verdict. The invariant failed. The line also says how long the trace is and how many distinct states TLC had found when it stopped.
- **`expected outcome met: …`**: the course's verdict. Every configuration file says on its first line what should happen (`@expect`), and this one expected exactly this violation.
- **The numbered lines**: the trace, one state per line. For each state you see the step that led to it and only the variables that changed.

Here is the trace again as a list:

{{trace 00-the-bug-your-tests-wont-find/specs/Transfer}}

The first state is the start: the balance is 100, nothing has been paid, both transfers are about to read, and neither has seen anything. `pc` holds each transfer's next step. It is a function from `Transfers`, the set `{1, 2}`, to each transfer's next step, and TLC prints such a function as a tuple, in the order `T1`, `T2`. So `<<"debit", "read">>` means "`T1` will debit next, `T2` will read next".

:::fold Write something before opening: the trace prints "Read" twice and "Debit" twice. How can you tell which transfer took each step?
Look at which slot of `pc` changed. In the second state, one slot moves from "read" to "debit": if it is the first slot, `T1` read; if it is the second, `T2` did. In the third state the other slot moves. The trace prints the step's name without saying which transfer took it, and the variables tell you.
:::

Now find the three-step window from lesson 00-02: one transfer reads, the other reads, and only then does either debit. Look at the top of the trace. Both transfers read 100. Then one of them writes its result, and later the other writes over it, computed from its own old copy of 100. Use `pc` to tell which was which.

<!-- lint-allow: trace-order reason=true of every shortest violating trace of this model; checked in CI by solutions/chapters/00-the-bug-your-tests-wont-find/specs/MCTransferTrace.cfg -->
:::fold Write something before opening: only one transfer has finished in the last state, and the other has not paid its payee yet. Why does the trace stop here instead of at the end?
Because an invariant must hold in every state, not only at the end. In the last state, add the balance to what has been paid: it comes to more than 100. TLC checks the invariant in each new state it finds and stops at the first state where it is false. Nothing after that state can repair it.
:::

**States and steps.** Counting is where most first readings go wrong. Think of a fence: the posts are states and the rails between them are steps. A fence always has one more post than it has rails, because the first post stands before any rail. TLC numbers the states starting from one, so a trace of {{fact 00-the-bug-your-tests-wont-find/specs/Transfer trace_states}} states has {{fact 00-the-bug-your-tests-wont-find/specs/Transfer trace_steps}} steps. When you describe a trace, say both, and say which one you mean.

**Why this trace and not another.** Many runs break `NoFreeMoney`. TLC printed one of the shortest.

:::tlc src=chapters/00-the-bug-your-tests-wont-find/specs/Transfer.cfg
TLC searches breadth-first: every state one step from the start, then every state two steps away, and so on. With one worker thread, which the course always uses, the first violating state it reaches is at the smallest possible depth, so no shorter trace to a violation exists in this model. With several workers, the first violation found need not be the shallowest one. Lesson 03-02 returns to this.
:::

**Why so few states.** TLC reports {{fact 00-the-bug-your-tests-wont-find/specs/Transfer distinct}} distinct states here. The configuration the lab uses, `Transfer.explore.cfg`, does not check `NoFreeMoney`, so nothing stops it early, and it finds {{fact 00-the-bug-your-tests-wont-find/specs/Transfer.explore distinct}}. A run that stops at a violation tells you about the states it saw before stopping, and nothing about the rest.

One line of the spec is the whole bug. Here is the Debit step:

```tla
Debit(t) ==
    /\ pc[t] = "debit"
    /\ balance' = seen[t] - Amount[t]
    /\ pc' = [pc EXCEPT ![t] = "credit"]
    /\ UNCHANGED << paid, seen >>
```

Read `/\` as "and", and read `balance'` (with the tick, said "balance prime") as "the value of `balance` in the next state". The third line says the new balance is the transfer's own copy, `seen[t]`, minus its amount. It does not say the current balance minus the amount. That is the same choice the Python code makes when it writes `balance - amount` using its local variable. The last two lines move `t`'s `pc` on and keep everything else as it was. Chapter 02 explains exactly what these lines mean. For now, notice that the model says the same thing as the code, and TLC found the same race.

:::did-not-show
TLC checked one model: two transfers, an opening balance of 100, amounts of 30 and 50, no failing funds check, and each credit as a single step. It did not check `transfer.py`. The claim that the Python code takes the same three steps as `Transfer.tla` is yours, made by reading both. TLC also cannot tell you how often the race happens on a real machine. It says the race is possible, and shows you how.
:::

## IN YOUR EDITOR

The spec and its configurations are in `chapters/00-the-bug-your-tests-wont-find/specs/`. From the repository root:

```sh
./tla check chapters/00-the-bug-your-tests-wont-find/specs/Transfer.cfg
```

You should see:

{{output 00-the-bug-your-tests-wont-find/specs/Transfer}}

Two more things to try. `./tla trace --full` prints the last trace with every variable in every state, not only the changed ones. And the raw TLC output is always saved: in your terminal, the last line of each block, `raw log: …`, names the file under `.tla-out/`. (The copy on this page leaves that line out.) In that raw log, TLC writes "Error:" in front of both violations and real errors.

Open `specs/Transfer.explore.cfg` too. Its last line turns off TLC's deadlock check, with a comment saying why: when both transfers are done, no step is possible, and here that is the end of the run, not a bug. That switch also hides real deadlocks, such as a transfer stuck waiting for a lock, so a cfg that uses it must say why. Chapter 06 returns to deadlock.

## PRACTICE

<!-- lint-allow: trace-order reason=holds for every shortest violating trace of this model, not only the one TLC prints; checked in CI by solutions/chapters/00-the-bug-your-tests-wont-find/specs/MCTransferTrace.cfg -->
**Warm-up: a worked example, then your turn.** Worked example, for the first Debit in the trace. The second slot of `pc` changed, from "debit" to "credit", so `T2` took this step. Its copy `seen` says 100, its amount is 50, so it writes 100 − 50 = 50.

Your turn, for the second Debit: T__ debits. Its copy says ____, its amount is ____, so it writes ____. Which earlier write disappears?

:::fold Write something before opening: your answers.
<!-- lint-allow: trace-order reason=holds for every shortest violating trace of this model (T2 debits first, T1 second); checked in CI by solutions/chapters/00-the-bug-your-tests-wont-find/specs/MCTransferTrace.cfg -->
`T1` debits: the first slot of `pc` changed. Its copy says 100, because it read before anyone wrote. Its amount is 30, so it writes 70. `T2`'s earlier write of 50 disappears: the balance no longer shows that `T2`'s 50 ever left.
:::

**Core: equal amounts.** The configuration `specs/Transfer.equal.cfg` checks the same model with `Amt1 = 30` and `Amt2 = 30`. Predict before you run it: does TLC still find a violation? Is the trace longer, shorter or the same length? Can you still tell from the final balance whose debit was lost? Then run it:

```sh
./tla check chapters/00-the-bug-your-tests-wont-find/specs/Transfer.equal.cfg
```

:::fold Write something before opening: what changed, and why?
TLC still finds a violation, but the trace has {{fact 00-the-bug-your-tests-wont-find/specs/Transfer.equal trace_states}} states instead of {{fact 00-the-bug-your-tests-wont-find/specs/Transfer trace_states}}. With equal amounts, the lost write leaves 70 in the account no matter who wrote last, and 70 + 30 is not more than 100. The invariant only breaks once both payees have been paid. Look at the second Debit in the trace: `balance` is not listed at all, because writing 70 over 70 changes nothing you can see. You can no longer tell whose debit was lost, which is why `Transfer.tla` says the amounts differ on purpose.
:::

## EXPLAIN IT

Open `NOTES.md` and answer the three prompts under 00-03. For the first, explain what the trace shows, step by step, in plain words. Then compare with "00-03 check your explanation" in `HINTS.md`.

```text
What I built, and why it is correct:
Which assumption, if false, breaks it:
What TLC did not check here:
```

## CARDS

```card
id: 00-03-a
q: A TLC trace lists states numbered 1 to k. How many steps does it contain?
a: k - 1. The first state is where the run starts, before any step, like the first post of a fence.
```

```card
id: 00-03-b
q: What is the difference between a TLC error and a violation?
a: A violation means TLC found a reachable state where your invariant is false (or a deadlock), and it shows a trace to it. An error means TLC could not evaluate, parse or configure something, so there is no verdict. TLC's raw log prints both after "Error:"; the distinction is the course's.
```
