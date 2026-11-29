<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# Hints: 06 · Concurrency is interleaving

Three hints per exercise, review, AI item and gate. Open one at a time, and try again after each. Hint 3 is nearly the answer but never the whole formula. A gate passed with hint 3 open counts as "passed with help".

Each lesson also has "check your explanation": a good answer and a weak answer to its EXPLAIN IT prompts, with a line on why the weak one is weak. You grade your own notes; nobody else does.

### 06-01-ex1 hint 1

Read the starter's last state: every client that passed its check is sitting at `"book"`, and the starter's `Book` can never happen, so nobody can move. Your action must take a client out of `"book"`.

### 06-01-ex1 hint 2

`Book` changes two things: the number of seats sold, and the client's own program counter. `Check` shows how to change one entry of `pc` with `EXCEPT`.

### 06-01-ex1 hint 3

Keep the guard on `pc[c]`. Replace both `\* GAP` lines with two conjuncts: one gives `sold'` as one more than `sold`, the other gives `pc'` as `pc` with client `c` moved to `"done"`.

### 06-01-ex2 hint 1

The second check is the same question as the first, asked one line later. Look at `Check` and ask what changes: only the two labels it can send the client to.

### 06-01-ex2 hint 2

`Recheck` changes only the client's `pc`, and leaves `sold` alone. A free seat leads to `"book"`; a full flight leads to `"late"`.

### 06-01-ex2 hint 3

Write `pc'` as `pc` with client `c` moved to an `IF … THEN "book" ELSE "late"`, testing the same condition `Check` tests, and say that `sold` is unchanged. Then read the trace: where do both rechecks fall, relative to the two bookings?

### 06-02-ex1 hint 1

The starter's deadlock is in the initial state: both workers are at `"pick"`, `Pick` never happens, and `GiveUp` needs a full board. Your `Pick` gives every worker a first step.

### 06-02-ex1 hint 2

`Pick` reads the board and writes only the worker's own variables: `mine[w]` gets a task, and `pc[w]` moves to `"claim"`. Which task? Any task whose owner is `None`: use `\E t \in Tasks`.

### 06-02-ex1 hint 3

Inside `\E t \in Tasks :`, put two conjuncts: the task has no owner, and `mine'` is `mine` with worker `w`'s entry set to `t`. Outside it, move `pc[w]` to `"claim"` and leave `owner` unchanged.

### 06-02-ex2 hint 1

The database's test is part of the same step as its write. So the test belongs in `Claim`'s guard, next to `pc[w] = "claim"`, not in a step of its own.

### 06-02-ex2 hint 2

`Claim` may happen only when the picked task, `mine[w]`, has no owner. `BackOff` is the other case: the picked task already has one. Between them, a worker at `"claim"` always has exactly one way forward.

### 06-02-ex2 hint 3

g1 is one conjunct about `owner[mine[w]]`. g2 is four: the opposite test, `mine'` with worker `w`'s entry set back to `None`, `pc'` with `w` back at `"pick"`, and the board unchanged.

### 06-02-ex3 hint 1

Start from the labels. A worker can be interrupted before `pop_head()` and before `run(job)`, and nowhere else that matters, so there are two working labels plus `"done"`. `Take` and `Quit` both start at `"take"`; they are the two outcomes of one indivisible call.

### 06-02-ex3 hint 2

`Take` needs a non-empty queue, puts `Head(queue)` into `job[w]` and leaves `Tail(queue)` behind, in one step. `Run` adds one to `runs` at the job the worker holds, and sets `job[w]` back to 0. The cfg needs `SPECIFICATION`, the constants, and three `INVARIANT` lines.

### 06-02-ex3 hint 3

`NoJobTwice` says every job's run count is at most one. `NoJobLost` is an implication: if every worker is at `"done"`, then every job's count is exactly one. `TypeOK` gives each variable its set; `Seq(S)` is the set of sequences of elements of `S`.

### 06-03-ex1 hint 1

The starter's deadlock is in the initial state: both transfers are at `"debit"`, and `Debit` can never happen. Look at `Credit` right below it.

### 06-03-ex1 hint 2

In one step: the payer's balance, `acct[From[t]]`, goes down by `Amount[t]`, and the transfer moves on to `"credit"`. Both are `EXCEPT` updates.

### 06-03-ex1 hint 3

Copy `Credit`, change the account it touches to `From[t]`, the sign to a minus, and the label it moves to to `"credit"`. Keep its guard on `"debit"`.

### 06-03-ex2 hint 1

The teammate's `Read` does all the work and `Write` does none. In the code, the first call only fetches a value. Where does the fetched value live until the second call?

### 06-03-ex2 hint 2

`Read` copies `count` into this server's entry of `seen`, and changes nothing shared. `Write` sets `count` from what this server saw, not from what `count` is now.

### 06-03-ex2 hint 3

g1: `seen'` is `seen` with server `s`'s entry set to `count`, and `count` is unchanged. g2: `count'` is this server's entry of `seen` plus one, and `seen` is unchanged. If your `Write` mentions `count` on the right-hand side, it is reading the counter again.

### 06-04-ex1 hint 1

The claim is about two processes at once. Look at how `pc` names where each process is, and at `Other(p)`.

### 06-04-ex1 hint 2

"Never both inside" can be said as: for every process, if it is inside, then the other one is not. `=>` is read "implies".

### 06-04-ex1 hint 3

Write `\A p \in Procs :` followed by an implication. Its left side says `p`'s program counter is `"inside"`; its right side says the program counter of `Other(p)` is something else.

### 06-04-ex2 hint 1

Read the starter trace from the bottom. The second process to walk in did so because `turn` named it. Who wrote that value, and was that process's flag already up when it wrote it?

### 06-04-ex2 hint 2

`Enter` lets a process in when the other's flag is down. A flag that is still down while its owner is already competing tells the other process "nobody is competing", which is false.

### 06-04-ex2 hint 3

Swap what the two steps write, and nothing else: each step still writes one shared variable, and only the order changes.

### 06-05-ex1 hint 1

Read the last state of the failing trace: both workers are at `"done"`, and the board is cleared. Nothing is wrong except that `Next` has no step there.

### 06-05-ex1 hint 2

`Finished` needs a guard and a frame. The guard says when this step is allowed: only when the run is really over. The frame says what it changes: nothing.

### 06-05-ex1 hint 3

Two conjuncts: every worker's `pc` is `"done"` (use `\A w \in Workers`), and `UNCHANGED vars`. A guard that needs only some worker at home, or no guard, hides the stubborn worker in `MCTaskBoard.cfg`.

### 06-05-ex2 hint 1

In the deadlock, each transfer holds the lock the other wants. Ask what would have to be true for one transfer to wait for a lock without already holding another that someone wants.

### 06-05-ex2 hint 2

What must a transfer that waits for its first lock already hold? Find an order of taking locks under which the answer is "nothing", for every transfer.

### 06-05-ex2 hint 3

Neither definition needs to look at `From[t]` or `To[t]`.

### 06-mx hint 1

This is a claim about steps, not states: it compares the board before a step with the board after it. `owner` is before, `owner'` is after.

### 06-mx hint 2

Inside, say: for every task, if it has an owner now, its owner after the step is the same. Then put that inside `[][ … ]_owner`, read "always, every step either does this or leaves owner unchanged", so steps that do not touch the board pass.

### 06-mx hint 3

The inner formula is `\A t \in Tasks :` followed by an implication whose left side tests `owner[t]` against `None` and whose right side compares `owner'[t]` with `owner[t]`. Wrap it in `[]` and the square brackets with subscript `_owner`.

### 06-review hint 1

Chapter 03's third question: if deadlock checking is off, does the comment give a reason about the system? "Quiet periods" is a claim about the system that TLC never checked. Run the model with deadlock checking on and read the last state of the trace, `locked` included.

### 06-review hint 2

An idle pipeline in front of a free slot can always take it, so "both idle" alone is never a deadlock. Something put the slot in a state nobody can undo. Which action took a pipeline out of `"deploy"` last?

### 06-review hint 3

Compare `Succeed` and `Fail` line by line: both leave `"deploy"`, and only one gives the slot back. The fix is one line in one action, plus a decision about the teammate's `CHECK_DEADLOCK FALSE`.

### 06-ai1 hint 1

Every fact in the message is true, so checking the facts again will not help. Ask chapter 00's question instead: could this check have failed?

### 06-ai1 hint 2

Look at the constants in `output/SeatReserve.cfg`. Take the unfixed `SeatReserve` from lesson 06-01, give it those constants, and ask whether any order of steps could overbook it. If none could, what would the model need before it could?

### 06-ai1 hint 3

With two seats and two clients, each client books at most once, so `sold` can never pass `Seats`, lock or no lock. Change only the constants line, so that there are fewer seats than clients. Then read where `Acquire` sits in the trace relative to the two `Check` steps.

### 06-ai2 hint 1

A check-then-act is a race when someone else can make the check false before the act. Find the act in this spec, and ask what it checks at the moment it writes.

### 06-ai2 hint 2

`ClaimLost` fires where lesson 06-01's overbooking began: another client sold after this one looked. Coverage says it fires, so the dangerous interleaving is in the model. What happens next in it?

### 06-ai2 hint 3

For g1, picture a `compareAndSet` emulated by a client library that skips the compare: the claim wins whatever the counter holds now. Then read the trace and name the bug: you met it in 06-03.

### 06-gate hint 1

Start with `Init` and `TypeOK`, then one action at a time, each guarded by its own label on `pc[s]` and moving `pc[s]` to the next label. Run your cfg after each action; a deadlock usually means some seller has a label with no way out.

### 06-gate hint 2

Only `Acquire` and `Release` touch `locked`; only `Sell` touches the tickets. Write every new value from unprimed values. `Check` changes nothing but the seller's `pc`, and has two possible next labels.

### 06-gate hint 3

For `Safety`, think about what the owner can see: the variable `sold` and the constant `Tickets`. Ask what a broken box office would make true of them. A property about the lock or the program counter describes the mechanism, not the owner's sentence, and some mutants break the sentence without breaking the mechanism you would think of.

### 06-gate-twin hint 1

Start with `Init` and `TypeOK`, then one action at a time, each guarded by its own label on `pc[p]` and moving `pc[p]` to the next label. Run your cfg after each action; a deadlock usually means some picker has a label with no way out.

### 06-gate-twin hint 2

Only `Lock` and `Unlock` touch `locked`; only `Pick` touches the units. Write every new value from unprimed values. `Look` changes nothing but the picker's `pc`, and has two possible next labels.

### 06-gate-twin hint 3

For `Safety`, think about what the manager can see: the variable `picked` and the constant `Units`. Ask what a broken warehouse would make true of them. A property about the lock or the program counter describes the mechanism, not the manager's sentence, and some mutants break the sentence without breaking the mechanism you would think of.

### 06-01 check your explanation

**A good answer.** "I modelled the teammate's second check as its own step, `Recheck`, which sends a client to `"book"` or `"late"`. It is not correct as a fix: TLC still finds overbooking, with both clients passing both checks before either books. It would be correct only if nothing that writes `sold` could come between the second check and the booking, which is what the exercise's `MCSeatReserve.cfg` models: no other client may recheck or book in between. TLC did not check more clients or seats, or whether `sold = sold + 1` is itself indivisible."

**A weak answer.** "I added the recheck and TLC found a violation, so the fix doesn't work. It breaks if there are more clients."

**Why it is weak.** It reports the verdict without the mechanism (the check and the act are still separate steps), and the assumption it names is not the one that matters.

### 06-02 check your explanation

**A good answer.** "`Claim` now tests that the picked task has no owner in the same step as it writes, and `BackOff` sends a worker whose task was taken back to `"pick"`. With two workers and two tasks, TLC found no violation of `ClaimsHold`, every action fires, and `Bumped` shows the race still happens and is handled. It rests on the database running the test and the write as one operation; if the conditional update were a read then a write, the model would need two steps and the race would return. TLC did not check more workers, failures, or tasks added later."

**A weak answer.** "I made the claim atomic, so two workers can't claim the same task. It breaks if the database is slow."

**Why it is weak.** "Slow" is not the assumption: speed never matters in an interleaving model. Indivisibility of the conditional update does.

### 06-03 check your explanation

**A good answer.** "I split the increment into `Read`, which copies the counter into `seen[s]`, and `Write`, which writes `seen[s] + 1`, matching the code's two network calls. TLC then finds a lost like: both servers read 0 and both write 1. The teammate's pass rested on the assumption that the increment is one indivisible step, which two network calls are not. TLC did not check more servers, the cache's own atomic operations, or retries."

**A weak answer.** "The split version fails because of a race condition. The coarse version was wrong."

**Why it is weak.** The coarse version was not "wrong"; it was a correct model of a different program. The answer never says which assumption separated the two.

### 06-04 check your explanation

**A good answer.** "Peterson's entry is: raise my flag, then give the turn to the other process, then wait until its flag is down or the turn is mine. In that order, a process that sees the other's flag down knows the other had not started competing when it looked; if the other starts afterwards, it will give the turn away and wait. When both compete, the last to write the turn waits. With the writes swapped, a process can give the turn away while its flag is still down, and both get in. The result assumes every write is seen by the other process at once and in order, which real hardware needs fences for. TLC did not check that a waiting process eventually gets in."

**A weak answer.** "I swapped the two lines and now it passes. Order matters in concurrent code."

**Why it is weak.** It is true and explains nothing: which order, and what does the flag tell the other process?

### 06-05 check your explanation

**A good answer.** "Both transfers now lock `"a"` before `"b"`. A deadlock needs a circle of waiting, each transfer holding a lock the other wants; with one global order, a transfer waiting for `"a"` holds nothing, so no circle can form. TLC found no deadlock and no violation, every action fired, both transfers finished, and `Contended` shows real waiting. It assumes every piece of code that takes these locks uses the same order. TLC did not check timeouts, livelock, or more accounts."

**A weak answer.** "I changed the lock order and the deadlock went away, so it is deadlock-free."

**Why it is weak.** "Deadlock-free" claims more than one finite model shows, and the answer never says why one order prevents the circle.
