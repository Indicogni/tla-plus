---
id: 00-01
title: Predict the balance
minutes: 25
track: essentials
lab: interleavings
lab_model: 00-the-bug-your-tests-wont-find/specs/Transfer.explore
recall: []
skills: [counterexamples, evidence]
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->

## RECALL

This is the first lesson, so there is nothing to recall yet. Later lessons open with up to three short review cards from earlier lessons. You can always skip them.

## COMMIT

Here is a function from a payments service. It moves money between accounts kept in memory.

```text
def transfer(ledger, src, dst, amount):
    ...                                   # rejects amount <= 0 and src == dst
    balance = ledger.balance(src)                           # Read
    if balance < amount:
        raise InsufficientFunds(...)
    ledger.set_balance(src, balance - amount)               # Debit
    ledger.set_balance(dst, ledger.balance(dst) + amount)   # Credit
```

Account `a` holds 100. Two requests arrive at the same moment. One sends 30 from `a` to `b`. The other sends 50 from `a` to `c`. The server runs each request on its own thread, so both calls to `transfer()` are in flight at once. The test suite has 200 tests, and every one of them passes. They are in `impl/py/test_transfer.py`: four checks (the source loses the amount, the destination gains it, the total stays the same, and two transfers in a row add up), each run over ten opening balances and five amounts.

```commit
id: a
kind: choice
prompt: Account `a` holds 100. Two calls to transfer() run at once: one sends 30 from `a` to `b`, the other sends 50 from `a` to `c`. Both finish without raising an error. Which final balances of `a` are possible?
choice: w | 20, 50 or 70. | correct
choice: x | Only 20. Each transfer takes its amount out, 100 - 30 - 50 = 20, and 200 passing tests would have caught anything else. | misc=assumes-atomic-steps
choice: y | 20 or 70, but never 50. | misc=assumes-impossible
choice: z | 20, 50, 70, or even less than 20: working from a stale balance, the funds checks can let the account be overdrawn. | misc=assumes-impossible
feedback: w | Right. Two of those three balances are wrong, and both come from the same gap in the code.
feedback: x | The arithmetic is right, but it treats each transfer as one event that runs from its first line to its last with nothing in between. And tests only report on the situations they create. Look for a gap between the line that reads the balance and the line that writes it.
feedback: y | You saw that the 50 can go missing when the other transfer writes last. Now swap the roles. Which transfer writes last is up to the scheduler, so either debit can be the one that disappears.
feedback: z | Both funds checks do pass on the same stale balance. But each write is that transfer's own copy minus its own amount, and its check made sure the copy covered the amount, so no write goes below zero. Here the stale read loses a debit. With amounts that add up to more than 100, the same stale read would let both checks pass and pay out more than the account held, still without a negative balance.
```

```commit
id: b
kind: choice
prompt: How many of the 200 tests ever have two calls to transfer() in flight at the same time?
choice: x | None of them. | correct
choice: y | A quarter of them: the "two transfers in a row" tests make two transfers from the same account. | misc=tests-cover-interleavings
choice: z | Most of them: the suite is large. | misc=tests-cover-interleavings
feedback: x | Right. Every test calls transfer() and waits for it to return before doing anything else.
feedback: y | Those tests make two transfers, but one after the other: the second call starts after the first has returned. Two calls in a row are not two calls at once.
feedback: z | Size is not the same as reach. A thousand tests that each call transfer() once explore the same single situation a thousand times, with different numbers.
```

## LAB

:::lab interleavings model=00-the-bug-your-tests-wont-find/specs/Transfer.explore caption="What you're looking at: every order in which the two transfers' steps can happen, as TLC found them. Each path from the top is one run. Each leaf shows the state when both have finished."
:::

The tree starts with both transfers about to read. Each branch is a choice of which transfer takes its next step. Open a few leaves and look at `balance` in each. Then answer this for yourself before you read on: is every leaf at the same balance?

:::reveal a
The leaves show three different final balances. The expected one is 20, which is `Start - Amt1 - Amt2` with `Start = 100`, `Amt1 = 30` and `Amt2 = 50`. Some leaves end at 70, which is `Start - Amt1`: the 50 was never taken out. Others end at 50, which is `Start - Amt2`: the 30 was never taken out. In every one of those runs both payees were still paid. The bank paid out 80 and kept more than 20, so money appeared from nowhere.
:::

:::reveal b
None. Open `impl/py/test_transfer.py` and look at the four checks. Each one builds a fresh ledger, calls `transfer()`, waits for it to return, and then checks the result. The two-in-a-row check calls it two times, one after the other. No test ever has two calls running at once, so no test can see what happens when they overlap.
:::

## REASON

If you picked "only 20", you did the arithmetic correctly on a picture of the program that is not true. In that picture, a transfer is one event. It happens all at once, and the other transfer happens before it or after it. Two events in some order give 100 − 30 − 50 either way.

The program is not one event. Read it as the computer runs it, one line at a time.

:::fold Write something before opening: between which two lines can the other transfer change the account, and why does that matter?
Between the Read line and the Debit line. The Read line copies the balance into a local variable, `balance`. The Debit line writes back `balance - amount`, computed from that copy. If the other transfer changes the account in between, the copy is out of date, and the Debit line writes an answer based on old information.
:::

Picture two clerks who share one ledger book. Each copies the balance onto a sticky note, subtracts their amount on the note, and writes the result into the book without looking at the book again.

Now walk through it with real numbers. Call the first transfer `T1` (30 to `b`) and the second `T2` (50 to `c`).

| Who acts | What happens | Account a |
|---|---|---|
| `T1` reads | `T1`'s note says 100 | 100 |
| `T2` reads | `T2`'s note says 100 | 100 |
| `T2` debits | writes 100 − 50 | 50 |
| `T1` debits | writes 100 − 30 | 70 |
| both credit | `b` gets 30, `c` gets 50 | 70 |

`T2`'s debit happened, and then `T1` wrote over it. Nothing raised an error. The funds check passed both times, because both clerks saw 100 on their notes. The payees received 80, and the account still holds 70. Swap who debits last and the account ends at 50 instead.

:::fold Write something before opening: what has to be true about the order of steps for the balance to come out wrong?
Both reads must happen before either debit. Then both transfers compute from the same starting balance, and the second write erases the first. If one transfer's debit lands before the other transfer reads, the second reader sees the updated balance and everything adds up.
:::

So why does a suite of 200 passing tests say nothing about this? Because a test only reports on the situations it creates. Every test here runs one call to `transfer()` to completion before the next starts. Of all the ways the two transfers' steps can be ordered, the tests only ever produce the two where one transfer runs from start to finish before the other begins. The bad orders need a second transfer to start while the first is still between its Read and its Debit. No sequential test can make that happen.

Be honest about the other side too. Stress tests do catch some races. If you started thousands of threads that all called `transfer()` and checked the total afterwards, you might see a wrong balance. You might also not. The window is narrow: the other transfer has to read after this one reads and before this one writes, and that gap lasts a tiny fraction of the time each request takes. Whether a stress run lands in it depends on the machine, the interpreter and the load. A test that fails once in a while looks flaky, and a rerun that passes says nothing about the race.

A test samples the possible orders. The model checker you will meet in this course, TLC, covers all of them, within the model's bounds. It does not list the orders one by one. It visits every state the model can reach and checks a claim you give it, such as "the account plus what was paid out never exceeds 100", in each one. A claim about single states that holds in every reachable state holds along every order, because every order passes only through reachable states. The tree in the lab was not drawn by hand. It is TLC's state graph of `specs/Transfer.tla`, a short description of the same three steps, unfolded so that each path appears on its own.

:::tlc src=chapters/00-the-bug-your-tests-wont-find/specs/Transfer.tla
In `Transfer.tla`, each transfer has three named steps, `Read(t)`, `Debit(t)` and `Credit(t)`, and the next step of the whole system is a step by either transfer. TLC starts from the initial state, tries every step that is possible in it, and repeats for every new state it finds, until no new states appear. That is why the lab can show you all the orders: TLC has visited every state reachable from the start.
:::

:::did-not-show
The lab shows one model: two transfers, an opening balance of 100, and amounts of 30 and 50. It leaves out the funds check, which never fails with these numbers, and it treats each credit as one indivisible step. It says nothing about three or more transfers, and nothing about `transfer.py` itself. Matching the code's three lines to the model's three steps is a claim you make, and the model cannot check it for you.
:::

## IN YOUR EDITOR

The code and its tests are in `chapters/00-the-bug-your-tests-wont-find/impl/py/`. If you have Python 3.10 or newer, run the tests from that folder:

```sh
python3 -m unittest
```

The last lines say that 200 tests ran and the result is OK. Python is optional in this course. If you do not have it, read the test file instead.

The lab's data comes from this command, run from the repository root. Lesson 00-03 sets up the tools and walks you through it, so you can wait until then.

```sh
./tla check 00-01
```

It runs the configuration behind the lab and prints:

{{output 00-the-bug-your-tests-wont-find/specs/Transfer.explore}}

## PRACTICE

**Warm-up: a worked example, then your turn.** Here is one order, worked out: `T1` reads 100, `T1` debits to 70, `T2` reads 70, `T1` credits 30, `T2` debits to 20, `T2` credits 50. The steps of the two transfers mix, but `T2` read after `T1` had written, so the balance ends at 20 and nothing is lost.

Now fill in the two blanks for this order: `T2` reads, `T1` reads, `T1` debits, `T1` credits, `T2` debits, `T2` credits. `T2`'s note says ____. The final balance is ____.

:::fold Write something before opening: your two numbers.
`T2`'s note says 100, because it read before anyone wrote. `T1` then writes 70, and `T2` writes over it with 100 − 50 = 50. The final balance is 50, and `T1`'s 30 was lost. Both reads came before both debits, which is the pattern from the second fold above.
:::

**Core.** Find, in the lab, a leaf that ends at 70 and a leaf that ends at 20 whose paths both start with `T1` reading. Write down each path as a list of steps. Then say in one sentence what the two paths do differently.

:::fold Write something before opening: what separates the two paths?
In the path to 70, `T2` reads before `T1` debits, so both transfers work from 100 and `T2` debits first, then `T1` writes over it. In the path to 20, `T1` debits before `T2` reads. Whether the balance goes wrong depends only on whether `T2`'s read lands inside `T1`'s window between Read and Debit. Which wrong value you get depends on which debit lands last.
:::

## EXPLAIN IT

Open `NOTES.md` in this chapter's folder and answer the three prompts under 00-01. If the file is missing, `./tla notes 00` writes it. Then compare your answers with "00-01 check your explanation" in `HINTS.md`. You grade yourself here: the point is to put the idea in your own words.

```text
What I built, and why it is correct:
Which assumption, if false, breaks it:
What TLC did not check here:
```

In this lesson you built nothing yet, so for the first prompt explain why the balance can end at 70.

## CARDS

```card
id: 00-01-a
q: In transfer(), what must happen for the final balance to be wrong?
a: Both transfers read the balance before either one writes it back. Then both compute from the same old value, and the second write erases the first.
```

```card
id: 00-01-b
q: Why can a suite of sequential tests never see this race?
a: Each test runs one call to completion before starting the next, so two calls are never in flight at once, and the bad orders of steps never happen.
```
