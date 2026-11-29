<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# Hints: 07 · PlusCal: labels are atomicity

Three hints per exercise, review, AI item and gate. Open one at a time, and try again after each. Hint 3 is nearly the answer but never the whole formula. A gate passed with hint 3 open counts as "passed with help".

Each lesson also has "check your explanation": a good answer and a weak answer to its EXPLAIN IT prompts, with a line on why the weak one is weak. You grade your own notes; nobody else does.

In every PlusCal exercise, edit the algorithm only. `./tla check` rewrites the translation block each time it runs.

### 07-01-ex1 hint 1

Open `PettyCashByHand.tla` and find `Pay(c)`. List the variables it gives a new value, and what each new value is.

### 07-01-ex1 hint 2

Inside the process, `seen` is the clerk's own copy: the translator turns it into `seen[self]` for you. One label can hold several assignments, and they all happen in the same step.

### 07-01-ex1 hint 3

Replace the `skip` with two assignments under the `Pay` label: one for `cash`, computed from what the clerk counted and the bill, and one that adds a payment to `paid`.

### 07-01-ex2 hint 1

The trace has a single state, so nobody can take even a first step. Find each process's label in `Init`, then find that label's action in the translation and read every conjunct it has, not only the first line of the algorithm.

### 07-01-ex2 hint 2

The statements under one label are one action, and an action happens all at once or not at all. If one conjunct is false, none of the label's assignments happen, including the ones written above the `await`.

### 07-01-ex2 hint 3

The send and the wait need to be separate steps, so that the send can happen while the wait is still false. Give the `await` a label of its own, between `Submit` and `Pay`, or move it under `Pay`, above the payment.

### 07-02-ex1 hint 1

The message names a line and a column. Count to that column: which keyword starts there?

### 07-02-ex1 hint 2

A loop jumps back to its test, and the translator needs a value of `pc` that means "at the test". Only a label gives it one.

### 07-02-ex1 hint 3

Write `Print:` in front of the `while`, on the same line, and delete the `\* GAP` marker. Keep the indentation of the loop body as it is.

### 07-02-ex2 hint 1

Each label is one step. Count the database calls the real code makes for one like, and compare with the number of labels.

### 07-02-ex2 hint 2

The process already has a local variable, `seen`, that nothing uses yet. The first step stores the counter there; the second writes the counter from it.

### 07-02-ex2 hint 3

Replace the `Like` line with two labelled lines, `Read` and `Write`. Each holds one assignment: `Read` assigns to `seen`, and `Write` assigns to `likes`.

### 07-03-ex1 hint 1

In the trace, look at `holder` in the state right before the second `Claim`. What should the second packer have done there?

### 07-03-ex1 hint 2

`await P` turns into a conjunct `P` of the label's action. A packer at a false `await` takes no step at all.

### 07-03-ex1 hint 3

Replace the `TRUE` with a comparison of `holder` and one of the module's constants.

### 07-03-ex2 hint 1

Read the trace's last step: which table did the second host choose, and who was sitting there?

### 07-03-ex2 hint 2

`with t \in S` becomes "there exists `t` in `S`". If `S` holds only the tables you are willing to use, TLC never tries the others.

### 07-03-ex2 hint 3

Replace `Tables` in the `with` by a set comprehension `{x \in Tables : ...}` that keeps the tables where `seated` says nobody sits.

### 07-04-ex1 hint 1

Ask, for each place a label could go, what the other clerk can see while this clerk is between its two steps.

### 07-04-ex1 hint 2

A race needs a decision that is not yet recorded. In `Check`, which line is the decision, and which line records it?

### 07-04-ex1 hint 3

Put `Issue:` in front of the assignment to `issued`, so that the `if` and the record are in different steps.

### 07-04-ex2 hint 1

In the counterexample, find the step where one top-up writes the card balance from a value the other top-up has since changed.

### 07-04-ex2 hint 2

A race needs a value read in one step and used in a later one. The card service can do the read and the write in one call, so the model can too.

### 07-04-ex2 hint 3

Delete the `Read` line, and write the `Debit` step so that it computes the new card balance from `card` itself instead of from `seen`.

### 07-05-ex1 hint 1

Read `FitsOnTray`. The oven's `await` has to make that true after every `Bake` step.

### 07-05-ex1 hint 2

The oven adds one loaf per step. Before the step, how many loaves can the tray hold at most, so that it still fits after?

### 07-05-ex1 hint 3

Compare `Len(tray)` with `Slots`, strictly. The shop assistant's `await`, in the `assistant` process of the same file, has the same shape.

### 07-05-ex2 hint 1

In the last state of the trace, the barista is done and the pass is empty. What is the runner waiting for, and will it ever come?

### 07-05-ex2 hint 2

`Terminating` is one disjunct for the whole algorithm, possible only when every process is `"Done"`. A process whose whole body is a `while TRUE` loop is never `"Done"`, and the translator leaves `Terminating` out.

### 07-05-ex2 hint 3

Replace `TRUE` in the `while` with a condition that is true until `served` holds every order of the rush. The shop assistant process in `05-ex1` (`assistant`, in `BakeryTray.tla`) stops the same way.

### 07-05-ex3 hint 1

Start with the cfg: `SPECIFICATION`, the two constants as sets of model values, and the two invariants. Run it with `Exclusive` still `TRUE` and the processes still `skip`, so that you know the cfg works before you write anything else.

### 07-05-ex3 hint 2

`Exclusive` is an implication: if somebody is writing, then two things hold. A writer must check for readers and writers in the same step as it adds itself to `writing`, and a reader must check for writers in the same step as it adds itself to `reading`.

### 07-05-ex3 hint 3

Each process needs two labels: one that awaits its condition and adds `self` to its set, and one that removes `self` again. Name them so that no label repeats across the two processes. `Exclusive` uses `writing # {}`, `reading = {}` and `Cardinality(writing)`.

### 07-mx hint 1

Start from the translation, not the algorithm. The `VARIABLES` line lists every variable, including `pc`.

### 07-mx hint 2

A local variable of a process set (`process p \in S`) becomes a function from the processes to values. `pc` is a function too, and its values are label names, plus one label nobody wrote.

### 07-mx hint 3

Write three conjuncts. `cabinet` is a subset of `Keys`. `key` and `pc` are functions from `Clerks`: write each set of possible values out, with `NoKey` for an empty hand and the three label strings for `pc`.

### 07-review hint 1

Read the trace one step at a time and write down `latest` and `stored` after each. At the client's `Resolve` step, which installer did `latest` name, and was it in `stored`?

### 07-review hint 2

The client reads both keys, `latest` first. Between the publisher's two writes, what does a client see, and what does it do with it? Which order of the two writes leaves nothing harmful to see in between?

### 07-review hint 3

Swap the publisher's two labelled lines, so that the upload comes first and `latest` moves second. Each write keeps its own label, and the four label names stay the same.

### 07-ai1 hint 1

Number the description's steps and the algorithm's labels. Which label covers two steps?

### 07-ai1 hint 2

Everything inside one label is one atomic step. The description says the platform has no atomic test-and-set. Does the model agree with it?

### 07-ai1 hint 3

Rename `Acquire` to `Check`, and put a new label `Take:` in front of `busy := TRUE`. Then read the trace: what did each worker read at `Check`?

### 07-ai2 hint 1

07-ai1's `Acquire` read `busy` and wrote `busy` in one step. Count the shared accesses in each label here, not the statements.

### 07-ai2 hint 2

A check goes stale only if someone else can make it false. Which process writes `tail`? Which direction does `head` move?

### 07-ai2 hint 3

For g1, a classic bug in real ring buffers is publishing before writing: move the `tail` update ahead of the slot write. The slot index then needs `tail - 1`.

### 07-gate hint 1

Write the submitter first and leave each worker as `await FALSE` for now. Run your cfg: the submitter alone should fill the pool and stop. Write `TypeOK` early, from the translation's `VARIABLES` line, as in `07-mx`: while it is `TRUE` it checks nothing.

### 07-gate hint 2

When must a worker stop for good, and what must be true before it can take a job? Write both conditions in words before you write any PlusCal. Then ask, for each of the worker's two steps, which variables it changes.

### 07-gate hint 3

`Safety` has two parts. The first involves `pool` and `Capacity`. The second involves `submitted`, `pool`, `job` and `done`. Pick one job that has been handed in and ask how many of those places may hold it at the same moment. `job` is a function with one entry per worker, so "in a worker's hands" is a question about every worker.

### 07-gate-twin hint 1

Write the spooler first and leave each printer as `await FALSE` for now. Run your cfg: the spooler alone should fill the tray and stop. Write `TypeOK` early, from the translation's `VARIABLES` line, as in `07-mx`: while it is `TRUE` it checks nothing.

### 07-gate-twin hint 2

When must a printer stop for good, and what must be true before it can grab a document? Write both conditions in words before you write any PlusCal. Then ask, for each of the printer's two steps, which variables it changes.

### 07-gate-twin hint 3

`Safety` has two parts. The first involves `tray` and `Slots`. The second involves `spooled`, `tray`, `doc` and `printed`. Pick one document that has been spooled and ask how many of those places may hold it at the same moment. `doc` is a function with one entry per printer, so "in a printer" is a question about every printer.

### 07-01 check your explanation

**A good answer:** "In the starter, `Submit`'s translation is `sent' = TRUE /\ approvals = Managers`: one action, so the claim could go out only after every approval, and the managers approve only a claim that is out. Every process waited for another, and `Terminating` could not help, because it needs every process to be `"Done"`. I gave the `await` its own label, so the send is a step of its own; then the managers approve, the clerk pays, everyone reaches `"Done"`, and `Terminating` gives that last state its successor. It relies on the send being a call that does not wait for an answer. TLC checked one clerk and two managers who always approve, and nothing about a manager who rejects or never replies, which would leave the clerk waiting for good."

**A weak answer:** "I split the label and the deadlock went away." It does not say why one label could not work (the `await` guards the whole step), and making a deadlock report go away is also what `CHECK_DEADLOCK FALSE` does.

### 07-02 check your explanation

**A good answer:** "I split the like into `Read` and `Write`, one label per database call, because a label is where another server may run. With two servers, both can read the same value before either writes, so one like is lost, and TLC reports `AllCounted` violated; with one server it passes. The model assumes each call is atomic on its own: a database makes a single statement atomic, but another server can run between two separate calls unless a suitably isolated transaction wraps them. TLC checked two servers with one like each, and nothing about retries, transactions or a server that crashes between its calls."

**A weak answer:** "I added a label and now TLC finds a bug." It does not say why the label belongs there, or what the atomic model had promised that the code does not do.

### 07-03 check your explanation

**A good answer:** "The host now chooses only among free tables, `with t \in {x \in Tables : seated[x] = Nobody}`, which translates to 'there exists a free table'. If no table is free the step is not enabled, and the host waits. It relies on the choice and the seating being one step; if hosts looked at the plan and sat down in two steps, two could pick the same table. TLC checked two hosts and two tables, and coverage only says the `Seat` label ran, which is why the witness `AllTablesTaken` matters."

**A weak answer:** "I filtered the tables so hosts cannot double-book." It says what was typed, not why one step is enough, and nothing about what the model leaves out.

### 07-04 check your explanation

**A good answer:** "A top-up now has two steps: `Debit`, which subtracts `Amount` from `card` in one step, and `Credit`. No step reads a value that another top-up can change before it is used, so nothing is lost, and `MoneyConserved` holds once both are done. Between the steps the money is in flight, which is why the invariant is stated only at the end. It relies on the card service's subtract being atomic. TLC checked two top-ups of 5 from a card of 20, and nothing about a credit that fails after the debit."

**A weak answer:** "I removed the read, so there is no race." It does not say why removing the read is allowed (the service subtracts in one call), and does not mention what happens between the two steps.

### 07-05 check your explanation

**A good answer:** "The runner now loops `while Len(served) < Orders`, so once every order is served it finishes, the translator writes `Terminating`, and TLC finds no deadlock with deadlock checking on. A runner stuck with cups on the pass, or a barista stuck at a full pass, would not be `"Done"`, so those deadlocks would still be reported. It relies on the runner knowing how many orders the rush has. TLC checked one rush of three orders and a pass of two cups, and nothing about the runner eventually serving every cup, which needs fairness."

**A weak answer:** "I turned deadlock checking off because the runner is supposed to run forever." That hides every deadlock, including the real ones, and the exercise said to leave the cfg alone.
