---
id: 06-03
title: Atomicity is a choice
minutes: 42
track: essentials
lab: none
recall: [06-02-a, 06-01-a, 00-01-a]
skills: [abstraction, hostile-env]
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->

## RECALL

One card from 06-02 on which local variables belong in the state, one from 06-01 on check-then-act, and one from chapter 00 on what must happen for a lost update.

## COMMIT

Two accounts, `"a"` and `"b"`, start with `Start = 10` each. Two transfers run at once in opposite directions: `Amt1 = 3` from `"a"` to `"b"`, and `Amt2 = 4` from `"b"` to `"a"`. The bank's code changes a balance like this:

```text
def debit(account, amount):
    balance = db.get(account)              # one call
    db.put(account, balance - amount)      # another call
```

and `credit` is the same with a plus. `specs/BankTransfer.tla` models it faithfully: four steps per transfer, read and write for the debit, read and write for the credit, with the value read kept in `tmp[t]`. Its invariant `Conserved` says that the two balances plus the money in flight always add up to what the bank started with.

```commit
id: a
kind: choice
prompt: TLC checks Conserved on BankTransfer, with both transfers running at once. What does it report?
choice: x | No violation: each transfer is correct on its own, and the money only moves. | misc=assumes-atomic-steps
choice: y | A violation: one transfer writes back a stale copy of a balance and erases the other's change. | correct
choice: z | No violation: the transfers go in opposite directions, so their effects cancel. | misc=assumes-impossible
feedback: x | Each transfer is correct when it runs alone, which is what your unit tests check. Together, a read in one transfer and a write in the other can land between another transfer's read and write.
feedback: z | The amounts differ, so nothing cancels exactly; and even if they matched, the problem is not arithmetic. A write made from an old copy throws away whatever happened since the copy was taken.
```

A teammate writes `specs/CoarseBankTransfer.tla`: the same two transfers, but each debit and each credit is one step, read and write together. It passes, with full coverage and both witnesses, including one in which both transfers are in flight at once.

```commit
id: b
kind: choice
prompt: CoarseBankTransfer passes. The bank's real code is the two-call debit above. What does the coarse pass tell you about that code?
choice: x | That it is correct: TLC checked every interleaving of the transfers. | misc=coarse-pass-is-evidence
choice: y | Nothing: it checked a different program, one whose balance updates are indivisible. | correct
choice: z | That it is correct as long as transfers are rare enough not to overlap. | misc=race-needs-simultaneity
feedback: x | Every interleaving of the coarse steps, yes. Not every interleaving of the code's calls: the coarse model never lets anything happen between a read and its write, and the code does.
feedback: z | The coarse model includes overlapping transfers; its witness shows both in flight at once. What it leaves out is overlap inside one balance update, and real code gets that whenever the scheduler switches between two calls.
```

## LAB

Run both models:

```sh
./tla check chapters/06-concurrency-is-interleaving/specs/BankTransfer.cfg
./tla check chapters/06-concurrency-is-interleaving/specs/CoarseBankTransfer.cfg
```

Read the failing trace with the `tmp` column next to `acct`. Find the write that uses a `tmp` value which no longer matches the balance it was copied from. That write is the lost update. Then ask which step, by the other transfer, made the copy stale.

:::expected 06-concurrency-is-interleaving/specs/BankTransfer

:::reveal a
`Conserved` is violated after {{fact 06-concurrency-is-interleaving/specs/BankTransfer trace_states}} states. In every shortest run, a debit and a credit of the same account overlap: one transfer reads the balance, the other writes it, and the first writes back its old copy. Whether money vanishes or appears depends on which of the two writes is lost; the trace in your terminal shows one case.
:::

:::reveal b
Nothing about the two-call code. The coarse model passes in {{fact 06-concurrency-is-interleaving/specs/CoarseBankTransfer distinct}} distinct states, and every word of that is true about a bank whose database changes a balance indivisibly. Your bank's code is not that bank.
:::

## REASON

If you picked "it is correct", you trusted the run and forgot to ask what was run. TLC did its job perfectly, on a model of a program you do not have.

Look at the coarse debit:

```tla src=chapters/06-concurrency-is-interleaving/specs/CoarseBankTransfer.tla
Debit(t) ==
    /\ pc[t] = "debit"
    /\ acct' = [acct EXCEPT ![From[t]] = acct[From[t]] - Amount[t]]
    /\ pc' = [pc EXCEPT ![t] = "credit"]
```

and the faithful one, in two pieces:

```tla src=chapters/06-concurrency-is-interleaving/specs/BankTransfer.tla
ReadFrom(t) ==
    /\ pc[t] = "readFrom"
    /\ tmp' = [tmp EXCEPT ![t] = acct[From[t]]]
    /\ pc' = [pc EXCEPT ![t] = "writeFrom"]
    /\ UNCHANGED acct
```

```tla src=chapters/06-concurrency-is-interleaving/specs/BankTransfer.tla
WriteFrom(t) ==
    /\ pc[t] = "writeFrom"
    /\ acct' = [acct EXCEPT ![From[t]] = tmp[t] - Amount[t]]
    /\ pc' = [pc EXCEPT ![t] = "readTo"]
    /\ UNCHANGED tmp
```

Same arithmetic. The only difference is where the step boundary falls.

:::fold Write something before opening: what does the fine model have that the coarse one has no room for?
States in the middle of an update. After `ReadFrom` and before `WriteFrom`, a transfer holds a copy of a balance in `tmp` that may already be out of date. The coarse model has no such state: its debit goes from before to after in one step. Every cut you add creates states like that, and each one is a place where the other transfer's steps can land.
:::

:::math src=chapters/06-concurrency-is-interleaving/specs/CoarseBankTransfer.tla
A step is a pair of states: before and after. There is no state in between, so nothing else can happen in the middle of a step. Writing a read and a write in one action is a claim that the system makes them *atomic*: indivisible, with no other step between them.
:::

So every action you write is a promise about the implementation, and the promise is easy to make by accident, because `balance - amount` looks like one thing. That gives you the rule: **make each step exactly as big as the implementation's real indivisible operation.** Not bigger, or you hide interleavings the code has. Not smaller either: split a single database statement into a read and a write, and TLC will report races the database rules out, over more states.

What counts as indivisible depends on where the code runs, not on how it looks:

| Line | Where it runs | Steps |
|---|---|---|
| `sold = sold + 1` | a Python thread | a read and a write |
| `UPDATE flights SET sold = sold + 1` | one SQL statement | one |
| `queue.pop_head()` | a thread-safe library call | one |
| `cache.set(k, cache.get(k) + 1)` | two network calls | two |

:::fold Write something before opening: the coarse model passes and the fine one fails. Can it ever be the other way round, the coarse one failing while the fine one passes?
No, as long as each coarse step is an honest summary of its pieces, and the question is an invariant. Every coarse behavior has a fine counterpart: replace each coarse step by its pieces, run back to back with nothing in between. So every state the coarse model reaches has a counterpart the fine model reaches, with the same shared variables, and an invariant violation on the shared variables carries over to the finer code. This is about invariants only: deadlock and liveness results do not transfer this way. And a pass in a coarse model is evidence only about the coarse program.
:::

:::fold Write something before opening: in lesson 06-01's SeatReserve, Book is one step. The airline's code is Python. What could a faithful Book do that the lesson's model cannot?
Work it out on paper. Split `Book` into a read of `sold` and a write of the copy plus one. Now both clients can read 0 and both write 1. `sold` says one seat is sold; two people hold tickets. `NoOverbooking` is `sold <= Seats`, and in that run it holds. Other orders still push `sold` past `Seats`, but this one slips by: the invariant counted with the very variable the race corrupted. A faithful model needs both the right steps and an invariant about what the airline cares about, the passengers, rather than about a counter that can lie.
:::

:::tlc src=chapters/06-concurrency-is-interleaving/specs/BankTransfer.cfg
TLC explores the interleavings your actions allow: it chooses which action fires next, between steps, never inside one. If a race can only happen inside an action, TLC will not find it, because in your model it cannot happen.
:::

Real code hides these splits well. `account.balance -= amount` followed by `account.save()` in an ORM reads like one line of intent and runs as a read, a computation and a write. So does `counter[key] += 1` on a shared dictionary, or a "get, change, put" against a key-value store. Each one is a read and a write with a gap between them. Whether anything can land in the gap depends on the mechanism underneath, not on how short the line is.

None of this makes coarse models bad. A coarse model of a system whose operations really are indivisible is the right model, and smaller. The mistake is choosing the grain to make the model pass, or never choosing it at all.

:::did-not-show
Two accounts, two transfers, these amounts. The fine model treats each database call as indivisible and the coarse model each balance change; neither is checked against the real database's isolation level. Neither checks overdrafts, a transfer that fails halfway and leaves its money in flight, or retries.
:::

## IN YOUR EDITOR

The models are in `chapters/06-concurrency-is-interleaving/specs/`. Check this lesson's exercises with:

```sh
./tla check 06-03
```

The coarse model's run, as `./tla` prints it:

{{output 06-concurrency-is-interleaving/specs/CoarseBankTransfer}}

Before you trust any concurrent model, go through its actions one at a time and ask, for each: does the real system do all of this indivisibly? Name the mechanism that makes it so: a lock, a transaction, a hardware instruction, a promise in a library's documentation. If you cannot name one, split the action.

A quick way to run that audit: next to each action, write the shared variables it reads and the shared variables it writes. An action that reads shared data and then writes shared data claims that nothing can come between the two. Put the mechanism that backs the claim in the action's comment, so the next reader can check it.

Try it once today: pick one get-modify-put in your codebase, or in a diff an assistant gave you, and write the read/write audit next to it. Name the mechanism that keeps anything out of the gap, or say that nothing does.

## PRACTICE

**Warm-up.** Write the coarse model's one-step debit, and see the pass for yourself.

**Core.** A teammate modelled a like counter's two network calls as one step. Split the step and find out what the pass was hiding.

:::exercises

## EXPLAIN IT

Open `NOTES.md` and answer the three prompts under 06-03, about the Core exercise.

```text
What I built, and why it is correct:
Which assumption, if false, breaks it:
What TLC did not check here:
```

Compare your answers with "06-03 check your explanation" in `HINTS.md`.

## CARDS

```card
id: 06-03-a
q: A model in which each balance update is one step passes. The code updates a balance with a read call and a write call. What has the pass shown about the code?
a: Nothing. The model makes each update indivisible, which the code does not. The pass is evidence only about a program whose updates really are indivisible.
```

```card
id: 06-03-b
q: How big should each step of a concurrency model be?
a: As big as the implementation's real indivisible operation: one atomic hardware instruction (such as compare-and-swap), one SQL statement or transaction at an isolation level that makes it atomic, one thread-safe call. Bigger hides interleavings; smaller reports races the system rules out.
```
