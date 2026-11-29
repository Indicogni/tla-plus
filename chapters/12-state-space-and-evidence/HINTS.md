<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
<!-- lint-allow: number reason=the chapter number in the title, not a count -->
# Hints: 12 · Taming the state space, choosing your evidence

Three hints per exercise, review, AI item and gate. Open one at a time, and try again after each. Hint 3 is nearly the answer but never the whole formula. A gate passed with hint 3 open counts as "passed with help".

Each lesson also has "check your explanation": a good answer and a weak answer to its EXPLAIN IT prompts, with a line on why the weak one is weak. You grade your own notes; nobody else does. The gates add "check your claim" for `CLAIM.md`.

### 12-01-ex1 hint 1

Read the lasso's last line. The trace ends in a state where some step is still possible, and then nothing happens for ever. What in `Spec` says that a possible step must eventually happen?

### 12-01-ex1 hint 2

Nothing does: `Init /\ [][Next]_vars` allows stopping anywhere. Chapter 10's weak fairness, `WF_vars(A)`, says that an action that stays enabled eventually takes a step.

### 12-01-ex1 hint 3

`FairSpec` is `Spec` conjoined with weak fairness on the whole next-state relation, with `vars` as the subscript. One conjunct, written with `WF_`.

### 12-01-ex2 hint 1

`P ~> Q` holds when every state satisfying `P` is followed, then or later, by one satisfying `Q`. Say it for one task, then for all of them.

### 12-01-ex2 hint 2

The property quantifies over `Tasks`: "a task in progress" leads to "that task not in progress". Against `Spec`, the lasso stutters while a worker holds a task. `TaskBoard.tla` already defines a specification that rules that out.

### 12-01-ex2 hint 3

Write `\A t \in Tasks :` followed by a leads-to between two statements about `status[t]`, one with `=` and one with `#`, both mentioning `"doing"`. In the liveness cfg, point `SPECIFICATION` at the spec with fairness on `Finish`.

### 12-02-ex1 hint 1

Which actions read `ticks`? Can the value of any invariant depend on it? If both answers are "no", two states that differ only in `ticks` have the same future and the same verdicts.

### 12-02-ex1 hint 2

A view is a tuple of the variables TLC should compare. It is used in the cfg as `VIEW Name`, in place of the constraint.

### 12-02-ex1 hint 3

`Protocol` is a tuple of the three protocol variables of `TwoPhaseCommit`, and the cfg's gap becomes one `VIEW` line naming it.

### 12-02-ex2 hint 1

Go through the actions one by one and list every variable each one *reads*, in guards or on the right of an update. A variable on nobody's list can go.

### 12-02-ex2 hint 2

`clock` is written everywhere and read nowhere. `reopens` is read by one guard. If you drop it, which states would TLC merge, and do they have the same futures?

### 12-02-ex2 hint 3

`BoardView` keeps three of the four variables: the two that describe each task's place on the board, and the counter that `Reopen`'s guard reads.

### 12-03-ex1 hint 1

Read the constants in the cfg. Which of them name a particular worker or task? Swapping that worker with another would change what the invariant says.

### 12-03-ex1 hint 2

`Juniors` singles out some workers. The workers that no constant singles out can still be swapped among themselves.

### 12-03-ex1 hint 3

`Permutations` of the set of workers with the juniors removed. Set difference is `\`.

### 12-03-ex2 hint 1

The requirement is a liveness property: something good happens eventually. It mentions only `written`.

### 12-03-ex2 hint 2

Read TLC's warning about symmetry and liveness. Then remember 12-03: the reduced graph may not contain the loop the real graph has.

### 12-03-ex2 hint 3

`WriteLands` is "eventually" applied to one variable. The `SYMMETRY` line goes from the liveness cfg; replace it with a comment saying why.

### 12-04-ex1 hint 1

The bug needs every participant to vote yes before anything ends the transaction. With ten participants, how many lucky choices is that?

### 12-04-ex1 hint 2

Fewer participants means fewer lucky choices needed. You do not need many to have one voter recant and another commit.

### 12-04-ex1 hint 3

Try the smallest size at which the bug can exist at all, and count the lucky choices it needs. Write it as a set of model values, as the starter does.

### 12-04-ex2 hint 1

Work out by hand how many votes "at least half" demands in clusters of three, four and five nodes, and whether two candidates could each get that many.

### 12-04-ex2 hint 2

With an odd cluster, half is not a whole number, and "at least half" rounds up to a strict majority. With an even one it does not.

### 12-04-ex2 hint 3

Check the smallest even cluster bigger than staging's: one more model value in `Nodes`.

### 12-05-ex1 hint 1

Read the first state of the induction check's trace. One worker is inside. What does the lock word say?

### 12-05-ex1 hint 2

In every reachable state, a worker inside is named by the lock word, because `Acquire` writes the name when it lets the worker in.

### 12-05-ex1 hint 3

Add a conjunct that quantifies over `Workers`: being inside implies that `lock` equals that worker.

### 12-05-ex2 hint 1

In the trace's first state, one node holds the token and a message carries a token to another. `OneHolder` is happy with that. Is the ring?

### 12-05-ex2 hint 2

The token is in exactly one place, a holder or a message, never both and never two messages. `OneHolder` counts only holders.

### 12-05-ex2 hint 3

Count the token in every place it can be: the nodes that hold it, and the messages that carry it. `Inv` says something about that count, besides `OneHolder`. `Cardinality` counts a set.

### 12-05-ex3 hint 1

Start with `IndInv == Consistent` and read the counterexample to induction. Its first state has a combination of messages and participant states the protocol could never produce.

### 12-05-ex3 hint 2

Relate each variable to its cause: a decision message to the coordinator's decision, a commit to every yes vote, each participant's state to the message that explains it. Your cfg is the 12-05 induction check with deadlock checking off.

### 12-05-ex3 hint 3

The reference uses seven conjuncts besides `Consistent`. Two say a decision message exists exactly when the coordinator has decided; one says a commit needs every yes vote; the rest relate "committed", "ready", a sent yes vote and "aborted" to messages.

### 12-06-ex1 hint 1

Read the counterexample's first state: how much is in flight, and what is the payee?

### 12-06-ex1 hint 2

In every reachable state, money in flight always has a payee: `Debit` sets both at once and `Credit` clears both. `MoneyConserved` alone does not know that.

### 12-06-ex1 hint 3

Add one conjunct: an implication from "no payee" to "nothing in flight".

### 12-06-ex2 hint 1

Count the tickets: with `MaxId` numbers, after how many openings does the counter hand out number 0 again, if none is closed?

### 12-06-ex2 hint 2

The bug needs one more opening than there are numbers. Then count states, not steps, and read how `Shallow` counts levels and what TLC checks one level past the bound.

### 12-06-ex2 hint 3

The bug's trace has one state more than the number of openings it needs. TLC checks invariants one level past the bound, so the smallest `Bound` is one less than that trace's length.

### 12-mx hint 1

Read the trace: two workers check the same payment. What lets the second one check it, when the first is already about to charge it?

### 12-mx hint 2

The check and the charge are separate steps, and a repeated call keeps the payment available. The guard must look at what the other workers hold, not only at `done`.

### 12-mx hint 3

Add a guard that quantifies over `Workers`: no worker already holds `p`.

### 12-review hint 1

Both cfgs pass as shipped, because your cfg still repeats the teammate's bound. Make your cfg stop assuming it, run again, and read the trace of the one that fails. How many decision messages does the coordinator send?

### 12-review hint 2

Count the messages in that trace's states, and compare with the bound in `OneDecision`. Then read `Abort`'s guard: when can the timer fire?

### 12-review hint 3

The timer must fire only while the coordinator is still collecting votes. As for the bound: a claim you believe always holds belongs in an `INVARIANT` line of your cfg, where TLC checks it, and that line also catches a fix that hides the second decision from the participants instead of stopping it.

### 12-ai1 hint 1

The spec and constants are the same in both cfgs, and one finds a bug the other does not. Which file is different?

### 12-ai1 hint 2

Read the cfg's constants. Do any of them name a particular task? A worker?

### 12-ai1 hint 3

Keep the permutations of the set that no constant names, and drop the other one.

### 12-gate hint 1

Start with the reductions. Which variable makes the state space infinite, and does any action or property read it? Then ask whether any constant, action or property names a particular node. If your cfg breaks `WithinBudget`, it keeps more states than the protocol has once the counter and the node names stop mattering; if it misses `ReleaseWhileAllWait`, something in it cuts the search or merges states that differ.

### 12-gate hint 2

For `Safety`, run the grader with `Safety == OneHolder` and read the counterexample to induction. Its first state has a combination of `pc`, `server` and messages that the protocol could never produce. For one node, list the places the lock can be while that node has it or is about to: then ask what `server` says during each, and which of those places can exist at the same time.

### 12-gate hint 3

For a node `n`, the lock can be in three places: `pc[n] = "holding"`, `GrantMsg(n) \in net`, `ReleaseMsg(n) \in net`. Your `Safety` says something about `server` for each of them. The reductions use `events` and `Nodes`.

### 12-gate check your claim

**A good claim:** "TLC found no violation of `TypeOK` or `OneHolder` in the model with three nodes, with a view that drops `events` and symmetry over `Nodes`, every action firing and `HeldWhileOthersWait` and `ReleaseWhileAllWait` reached; the view is sound because no action reads `events` and the only property that mentions it, `TypeOK`'s `events \in Nat`, holds in every state, and the symmetry because no constant, action or property names a node. It does not cover lease expiry, crashes, message loss, more nodes, or any liveness property; `Safety` was checked inductive within the typed states of this model only."

**A weak claim:** "The lock service is verified for three nodes." It names neither the reductions nor why they lose no violation of `OneHolder`, and "verified" claims more than a finite model check.

### 12-gate-twin hint 1

The counter makes the state space infinite; does anything read it? Do the initial states, the actions or `OnePrimary` single out a replica? If your cfg breaks `WithinBudget`, it keeps more states than the protocol has once the counter and the replica names stop mattering; if it misses `HandoffToWithdrawn`, something in it cuts the search or merges states that differ.

### 12-gate-twin hint 2

For `Safety`, start with `OnePrimary` and read the counterexample to induction. Its first state has a combination of roles, directory and messages that no handoff could produce. For one replica, list the places the primary role can be while that replica has it or is about to: then ask what `directory` says during each, and which of them can exist at the same time.

### 12-gate-twin hint 3

For a replica `r`, the primary role can be in two places: `role[r] = "primary"` and `HandoffMsg(r) \in net`. Your `Safety` says something about `directory` for each of them. The reductions use `changes` and `Replicas`.

### 12-gate-twin check your claim

**A good claim:** "TLC found no violation of `TypeOK` or `OnePrimary` in the model with three replicas, with a view that drops `changes` and symmetry over `Replicas`, every action firing and `HandoffWithRival` and `HandoffToWithdrawn` reached; the view is sound because no action reads `changes` and the only property that mentions it, `TypeOK`'s `changes \in Nat`, holds in every state, and the symmetry because the initial states, actions and property treat replicas alike. It does not cover crashes, elections, message loss or more replicas; `Safety` was checked inductive within this model's typed states only."

**A weak claim:** "Handoff is safe; TLC passed with reductions." It does not say which reductions, why they lose no violation of `OnePrimary`, or what the model leaves out.

### 12-01 check your explanation

**A good answer:** "`NoTaskStuck` says every task in progress later leaves that state, and the live cfg checks it against `FairSpec`, which has weak fairness on each `Finish(w, t)`. It relies on workers who hold a task eventually acting; a worker who can sit on a task for ever breaks it, which is why the grader, without fairness, fails. TLC checked one board of three workers and three tasks, without symmetry, and did not check deadlines, priorities or anything about how long a task takes."

**A weak answer:** "I added `~>` and `FairSpec` and both cfgs did what they should." It describes the edit, not why it is right, and names no assumption.

### 12-02 check your explanation

**A good answer:** "`BoardView` keeps `status`, `owner` and `reopens` and drops `clock`, because no guard or update reads `clock` and the only property that mentions it, `TypeOK`'s `clock \in Nat`, holds in every state, so states that differ only in it have the same futures and the same verdicts. It relies on nothing reading `clock`; a timeout rule that did would make the view hide behaviors. TLC checked one board of two workers, two tasks and two reopens per task, and the view says nothing about the dashboard that reads the clock."

**A weak answer:** "I removed the counters from the view, and when that failed I put one back." It does not say why `reopens` matters, so the next view will be a guess too.

### 12-03 check your explanation

**A good answer:** "`WriteLands == <>written`, checked without symmetry, fails with a lasso in which replicas take over from one another for ever, each acting again and again, so weak fairness is satisfied. It relies on takeovers being always possible while the write waits; a design that forbids them while the leader is alive passes, as the grader shows. The safety cfg keeps its symmetry, but no symmetric check here says anything about liveness, and the model has no terms or timers."

**A weak answer:** "TLC said symmetry was dangerous, so I removed it." It obeys the warning without saying why the reduced graph lost the loop.

### 12-04 check your explanation

**A good answer:** "With four nodes, two candidates each reach two votes and "at least half" counts both as quorums. It depends on the cluster size being even; every odd size passes. The staging check covered one term with three nodes and votes counted instantly; it never covered an even cluster, so "leader election verified" was a claim about a model that could not contain this bug."

**A weak answer:** "TLC found a bug with four nodes, so the election is broken." True, but it misses the point: why three nodes could never show it, and what the original claim should have said.

### 12-05 check your explanation

**A good answer:** "`Inv` says the number of holders plus the number of token messages in flight is one, so no step can copy the token. It relies on `Pass` and `Receive` each moving exactly one token; a duplicating network would break it. TLC checked one step from every typed state of a three-node ring, plus the ordinary check from `Init`; it did not check larger rings or a lossy network."

**A weak answer:** "I added conjuncts until the induction check passed." It does not say why the invariant is true, and it never mentions the check from `Init`, which catches an `Inv` that passes the one-step check but is false in a reachable state.

### 12-06 check your explanation

**A good answer:** "A bound of seven meets the bug: the counter reuses a number on the seventh ticket opened, a trace of eight states, and TLC checks invariants one level past the bound. The teammate's run belongs to the bounded row of the evidence table, like Apalache: it explored states up to level four and checked their successors, so it covered every behavior of at most five states (four steps) and nothing longer. Neither run says anything about a counter of another size."

**A weak answer:** "I raised the bound until it failed." It does not say how deep the bug is or which kind of evidence the original run was.
