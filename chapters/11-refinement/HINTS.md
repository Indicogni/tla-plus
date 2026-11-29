<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# Hints: 11 · Refinement is implication

Three hints per exercise, review, AI item and gate. Open one at a time, and try again after each. Hint 3 is nearly the answer but never the whole formula. A gate passed with hint 3 open counts as "passed with help".

Each lesson also has "check your explanation": a good answer and a weak answer to its EXPLAIN IT prompts, with a line on why the weak one is weak. You grade your own notes; nobody else does.

### 11-01-ex1 hint 1

The question has two parts: "the client is being told done" and "the backup holds nothing, or less than the primary". Which variable holds the first part?

### 11-01-ex1 hint 2

"Told done" is an ack on its way: some message in `net` has `type` equal to `"ack"`. The claim is an implication: if that is true, then the backup is a copy of the primary.

### 11-01-ex1 hint 3

Write `AckMeansCopied` as `(\E m \in net : …) => …`, with the message's type on the left and an equality between the two maps on the right. "The backup is not empty" on the right meets both goals too; "the backup always equals the primary", with no left side, fails the course's check.

### 11-01-ex2 hint 1

Each action changes one of the two maps and leaves the other alone. Write the change first, then the `UNCHANGED`, then the guard.

### 11-01-ex2 hint 2

`Write` uses `EXCEPT` on the primary, as in `AtomicKV`. `Copy` sets the backup to the primary's whole map, not one key of it. `BackupCrash` sets the backup to `Empty`, which the module defines.

### 11-01-ex2 hint 3

The guards stop steps that change nothing: `Copy` only when `backup # primary`, `BackupCrash` only when `backup # Empty`. Without them every action still fires, but a stuttering step is not a copy or a crash.

### 11-02-ex1 hint 1

`Delete` looks like `Write` with one difference in the new value. Which value means "never written"?

### 11-02-ex1 hint 2

The guard is "the key holds a value": `store[k]` is not `NoVal`. Without it a delete of an empty key changes nothing, which is a stutter, not a delete.

### 11-02-ex1 hint 3

Two conjuncts: the guard on `store[k]`, and `store'` as `store` with key `k` set to `NoVal`, using `EXCEPT`. For the second result: does an implementation have to use every action its intent allows?

### 11-02-ex2 hint 1

One variable, `holder`. Read each gap's comment as a sentence about `holder` before and `holder'` after.

### 11-02-ex2 hint 2

`Init` is an equality, not membership. `Acquire(c)` needs the lock free before the step and held by `c` after it. `Release(c)` needs `c` to hold it before.

### 11-02-ex2 hint 3

Each action is two conjuncts: a guard comparing `holder` with `None` or with `c`, and `holder'` set to `c` or to `None`. If `NoSteal` fails, the guard of `Acquire` is missing; if `MCLockServer` fails, read which server step your intent could not explain.

### 11-03-ex1 hint 1

`AtomicKV`'s store is a function over all of `Keys`. Shard A's map is a function over `KeysA` only. A function's domain is part of its value.

### 11-03-ex1 hint 2

Build a new function with `[k \in Keys |-> …]`. For each key, the value comes from `a` or from `b`, depending on which set the key is in.

### 11-03-ex1 hint 3

Inside the function, the value for `k` depends on whether `k` is in `KeysA`. In each case, which shard's map do you read, and at which key? The whole function is what you substitute for `store`.

### 11-03-ex2 hint 1

Ask, for each slot, whether a message in it has been handed over and not yet delivered. Both slots hold such messages.

### 11-03-ex2 hint 2

The queue's head is the next message to be delivered. Which slot is nearer to the receiver?

### 11-03-ex2 hint 3

`Opt` turns one slot into a sequence of zero or one messages, and `\o` joins two sequences. `Pending` needs one `Opt` per slot. Which slot holds the older message, and so goes first?

### 11-03-ex3 hint 1

Write the queue's intent first, with no thought of the board: what a queue of tasks and a set of holders do. Then ask what on the board says "waiting, in order".

### 11-03-ex3 hint 2

A task is waiting exactly when its status is "open", and `log` keeps the order of posting. `SelectSeq(s, Test)` keeps the elements of `s` for which `Test` is true, in order. In the cfg, check `QInit` and `QStep` as properties, and the board's `TypeOK` and `OneHolder` as invariants.

### 11-03-ex3 hint 3

Map `q` to `SelectSeq` of `log` with a `LAMBDA` testing the task's status, and `holding` to `holder`. In `Queue`, `Dequeue(w)` sets `holding[w]` to `Head(q)` and `q` to `Tail(q)`; `Enqueue(t)` needs `t` neither in `q` nor held.

### 11-04-ex1 hint 1

In the starter's trace, the shadow is the pair of the primary's map and the clock. In the second state, which of the two changed?

### 11-04-ex1 hint 2

The clock may only swing on a step that `ClockedKV` can explain as a write. Every other step must leave the whole shadow alone.

### 11-04-ex1 hint 3

The clock's new value is either `Swing(clock)` or `clock`. Which comparison between the old and the new state says that the step was a write the intent can explain?

### 11-04-ex2 hint 1

Start with `Store`: for each key, which shard's map holds the value a client should read? Then the move: the mapped store reads key `k` from shard A before it and from shard B after it, and for the step to be a stutter those two must be equal.

### 11-04-ex2 hint 2

`Store` is a function over `Keys` built with `[k \in Keys |-> …]`, choosing between `a[k]` and `b[k]` by `owner[k]`. In `Migrate`, three things change in one step: the value of `k` arrives on shard B, `owner[k]` becomes "B", and shard A is left alone. Guard it so that only a key on shard A can move.

### 11-04-ex2 hint 3

`Migrate` keeps the guard `owner[k] = "A"`. Which value must `b'[k]` take so that a client reading `k` sees no change? `owner'` changes at `k` only, and `a` does not change. `MovedWithValue` combines the owner of some key with what shard B holds for it.

### 11-05-ex1 hint 1

Read the loop in the lasso. Is `RcvData` enabled in every state of the loop, or only in some of them?

### 11-05-ex1 hint 2

Weak fairness forces an action only if it is enabled continuously from some point on. The network can keep emptying the data channel, so a receive is enabled only now and then. Chapter 10 named the fairness that covers "now and then".

### 11-05-ex1 hint 3

The conjunct to change is the one on `RcvData`. Keep its subscript and its action, and change only the kind of fairness to the one from chapter 10 that still applies when an action is enabled only now and then.

### 11-05-ex2 hint 1

Look at `Rollout`'s `Init` and `Publish`. Your history variable must start and grow exactly as `published` does.

### 11-05-ex2 hint 2

`published` starts as the set holding `Unset` alone, and a publish adds the published value to it. Refresh and adopt never change it.

### 11-05-ex2 hint 3

Put `HInit` next to `Rollout`'s `Init`, and `HPublish(v)` next to `Rollout`'s `Publish`: in both, your history must do what `published` does. The mapping needs an expression for `published` and one for `flag`.

### 11-mx hint 1

`copies[o]` counts the receipts printed for order `o`. The rule is about every order.

### 11-mx hint 2

"Not two receipts" is "at most one". Quantify over `Orders` with `\A`.

### 11-mx hint 3

`PrintedOnce` quantifies over `Orders`. Which comparison of `copies[o]` with one says "at most one"? A claim that every count is zero fails the course's check: a correct printer still prints.

### 11-review hint 1

Write the primary's map next to each state of the failing trace. Find the step where a key that held a value goes back to `NoVal`.

### 11-review hint 2

At the failover, compare the backup with the primary. The backup is not empty. Is it up to date? Which message is still in flight?

### 11-review hint 3

The guard of `Failover` allows any non-empty backup. The fix is one changed guard. Which comparison between the backup and the primary rules out a backup that is behind?

### 11-ai1 hint 1

In the trace, which replica do the increments happen on, and which replica's total is the shadow?

### 11-ai1 hint 2

A replica's view of another replica lags and then jumps on a merge. One entry of each replica's view is never behind and never jumps: the one about itself.

### 11-ai1 hint 3

Count each increment once, where it was made: in each replica's own entry. The module already defines a way to add up a function's values over a set.

### 11-ai2 hint 1

What is `Empty`? Is it a variable or a constant expression?

### 11-ai2 hint 2

With a constant shadow, every step leaves the abstract store unchanged. Which kind of step is that, and does `[KV!Next]_KV!vars` allow it?

### 11-ai2 hint 3

Map `store` to the variable whose map changes when a put takes effect, as in lesson 11-02, and add a witness on the shadow to the cfg's `@witness` line. `ShadowCheck` fails only when the shadow holds both values at once.

### 11-gate hint 1

Write the actions from the requirement first, one sentence per action, and get your own cfg to pass. Then write `Safety` with one conjunct per sentence from the hardware team.

### 11-gate hint 2

For the mapping, ask: if the processor read the register right now, which value would a correct cache give it? It depends on whether the line holds a store that memory has not seen.

### 11-gate hint 3

`Safety` is over `valid`, `dirty`, `line` and `mem`. For each sentence, describe the bad state it rules out, the moment right after it went wrong, and write `Safety` so that state is excluded. `Ref` substitutes for `reg` one expression over `dirty`, `line` and `mem`: ask which of the two copies the processor's latest store is in. If the refinement step fails, run `MCCachedRegister.cfg` and read its trace.

### 11-gate-twin hint 1

Write the actions from the requirement first, one sentence per action, and get your own cfg to pass. Then write `Safety` with one conjunct per sentence from the editor's team.

### 11-gate-twin hint 2

For the mapping, ask: if the user opened the file right now, after a crash and recovery that replays a committed journal, which contents would they see?

### 11-gate-twin hint 3

`Safety` is over `present`, `committed`, `journal` and `disk`. For each sentence, describe the bad state it rules out, the moment right after it went wrong, and write `Safety` so that state is excluded. `Ref` substitutes for `file` one expression over `committed`, `journal` and `disk`: ask which of the two copies the latest save is in. If the refinement step fails, run `MCFileSave.cfg` and read its trace.

### 11-01 check your explanation

**A good answer:** "`TwoCopyKV` has a write that changes one key of the primary, a copy that replaces the backup with the whole primary map when they differ, and a crash that empties a non-empty backup. It relies on a copy being one indivisible step; a real copy that can be interrupted halfway would need more states. TLC checked two keys and two values, with every action firing and `BackupFull` reached; it said nothing about messages, clients or acks, so it cannot answer whether a client is told 'done' too early."

**A weak answer:** "I built the middle model and the counts were the same." It does not say why the actions are right, and it reports the counts without the reason, behaviors versus states, that makes them interesting.

### 11-02 check your explanation

**A good answer:** "`AtomicLock` has one variable, `holder`; a client may take a free lock and only the holder can release it. The lock server implements it under `holder <- owner`, because only `Grant` and `GetRelease` change `owner`, and each is one abstract step; every other server step is a stutter. The mapping assumes the server's view is the truth: the server still counts a client as owner after the client has sent its release, and after `Grant` a client owns the lock before it knows; the intent describes neither gap. TLC checked two clients with no message loss and no timeouts."

**A weak answer:** "My intent passes both checks, so it is correct." It does not say what each check rules out, or which assumption about the server the mapping makes.

### 11-03 check your explanation

**A good answer:** "`Pending` is the relay's message, then the outbox's, because the relay holds the older one. `Forward` moves a message between slots without changing its place in the queue, so it is a stutter of `ReliableChannel`. It relies on each slot holding one message and moving in order; a relay that could hold two, or overtake, would need a different expression. TLC checked three messages with no loss, and only safety: it did not check that a message is ever delivered."

**A weak answer:** "I wrote the queue as the two slots and TLC passed." It does not say why the order matters, and the swapped order, which fails, is also "the two slots".

### 11-04 check your explanation

**A good answer:** "`Migrate` copies the value to shard B and changes the owner in one step, so the mapped store reads the same value before and after: a stutter of `AtomicKV`. It assumes the copy and the ownership change are atomic; if they were two steps, a read between them would see the wrong shard. When I moved only the ownership, TLC's trace ended with a written key going back to `NoVal`, which no abstract step does. TLC checked two keys, moves from A to B only, and no failures."

**A weak answer:** "Migrate copies the key, so nothing is lost." It does not mention the stutter, the atomicity it relies on, or what the broken version showed.

### 11-05 check your explanation

**A good answer:** "`everPublished` starts as `{Unset}` and grows with every publish, exactly like `Rollout`'s `published`, and the mapping points `published` at it. No guard or update reads it, so the client's behaviors are unchanged and the pass is about the real client. Without it no mapping exists: after two publishes and no refresh, the first value is in no variable. TLC checked two flag values and one app, with no liveness: it did not check that the app ever adopts the latest value."

**A weak answer:** "I added a variable and now the refinement passes." It does not say why adding a variable is allowed, which is the whole question.
