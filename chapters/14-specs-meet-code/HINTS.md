<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# Hints: 14 · Specs meet code

Three hints per exercise, review, AI item and gate. Open one at a time, and try again after each. Hint 3 is nearly the answer but never the whole formula. A gate passed with hint 3 open counts as "passed with help".

Each lesson also has "check your explanation": a good answer and a weak answer to its EXPLAIN IT prompts, with a line on why the weak one is weak. You grade your own notes; nobody else does.

### 14-01-ex1 hint 1

The replay stops at the first `recover` record, because `FALSE` describes no step at all. Read `Crash` in the same file: your action is its mirror image.

### 14-01-ex1 hint 2

An action has three parts: when it may happen (a guard on the current state), what it changes (primed variables), and what it leaves alone. A recovery only makes sense while the server is down.

### 14-01-ex1 hint 3

Your action touches `up` twice, once in the state before and once after, and says one thing about `store`. What it says about `store` is the contract's promise about crashes; it is what makes the grader's seed 3 replay fail at the read. Both mentions of `up` are what the short hand-written log tests.

### 14-01-ex2 hint 1

The deadlock is real: after the replay stops, no step is possible. TLC reports it as a deadlock because nothing in the cfg says that stopping at the end of the log is the goal.

### 14-01-ex2 hint 2

A flush is invisible to `KVStore`. Which of `KVStore`'s variables may a step that `KVStore` cannot see change? Look at how `MatchGet` handles a record that changes nothing.

### 14-01-ex2 hint 3

`MatchFlush` is `Is("flush")`, an `UNCHANGED` over both of `KVStore`'s variables, and the step on `l`. In the cfg, add `INVARIANT` with the module's acceptance check, then `CHECK_DEADLOCK FALSE` with a comment naming the two ways a TraceSpec can stop.

### 14-02-ex1 hint 1

Seed 3 is the run that lost data, and the starter accepts it. Which record shows the loss, and what does the starter's `MatchGet` do with that record's `v` field?

### 14-02-ex1 hint 2

The spec's value for key `k` is `store[k]`. The record's key is `Entry.k` and its value is `Entry.v`.

### 14-02-ex1 hint 3

One equation between the spec's store at the record's key and the record's value. Replace the `TRUE` and delete the `\* GAP` marker.

### 14-02-ex2 hint 1

Copy the shape of the matchers in `KVTrace.tla`: `Is(...)`, then what must hold of the record, then the spec's step (or `UNCHANGED`), then `l' = l + 1`. A push line needs one more test, on its `through` field, to tell the two push matchers apart.

### 14-02-ex2 hint 2

A blocked push is not a step of `Turnstile`, so it changes nothing; but the spec allows it only when the arm is locked, so say so. A push that went through is `T!Pass`, and the controller's `count` must agree with what `Pass` makes of `passed`.

### 14-02-ex2 hint 3

`MatchThrough` needs `Entry.through`, `T!Pass` and an equation between `passed'` and `Entry.count`. `MatchBlocked` needs `~Entry.through`, `locked`, and an `UNCHANGED` over both spec variables. The cfg needs `TypeOK`, `TraceUnfinished` and the deadlock switch with its reason.

### 14-03-ex1 hint 1

Read records 7 to 10 of the seed 39 log. Was the value of `a` flushed before the crash? What does the code read after the recovery, and what does the teammate's matcher say the store holds?

### 14-03-ex1 hint 2

Compare the teammate's `MatchRecover` with `Recover` in `KVStore.tla` line by line. The code and the contract agree with each other here. Which one disagrees with both?

### 14-03-ex1 hint 3

Replace the hand-written body with the contract's own action, the way `MatchCrash` uses `KV!Crash`: `Is("recover")`, the recovery step of `KV`, and the step on `l`.

### 14-03-ex2 hint 1

Start from the four sentences in the README, one per action. Each says what changes. Then ask, for each of `mem`, `disk` and `up`, whether the sentence lets it change; if not, it goes in the frame.

### 14-03-ex2 hint 2

Reads see `mem`, crashes keep `disk`. So a put touches only memory, a flush copies memory to disk, and a crash puts back in memory what is on disk. Which actions need the server to be up?

### 14-03-ex2 hint 3

`Put` changes `mem` only. `Flush` changes `disk` only. `Crash` changes `up` and `mem`. `Recover` changes `up` only, as in `KVStore`. Every variable an action does not change goes in its frame, and each grader log fails a store that changes one it should not. Three of the four need the server to be up. The cfg is the same as every other TraceSpec cfg in this chapter.

### 14-04-ex1 hint 1

The raw log says TLC tried to select a field that the record does not have. A put record in this log has `op` and `k`. What does `MatchPut` need that the record cannot give?

### 14-04-ex1 hint 2

When a log leaves a value out, the TraceSpec has to admit every value the spec could have used, and let TLC follow each one. TLA+ says "some value in a set" with `\E`.

### 14-04-ex1 hint 3

Keep `Is("put")`, the test on `Entry.k` and the step on `l`. Replace `Entry.v` with a bound variable, and wrap the `KV!Put` in `\E` over `Vals`. Keep the key from the record.

### 14-04-ex2 hint 1

Tuesday's log has two reads before either write. In `Counter`, every increment adds one to the current value. What value does the second write log, and what would an increment have produced?

### 14-04-ex2 hint 2

Copy the shape of `KVTrace.tla`: `Init` is the contract's `Init` plus a value for `l`, and `TypeOK` the contract's plus a range for `l`. A read is like `MatchGet`: it changes nothing and compares a logged value with the spec's. A write is `Counter`'s step for the worker in the record, and the value logged must be the value after the step. The cfg needs the constant as well as the checks.

### 14-04-ex2 hint 3

Each matcher starts with `l < Len(Trace)`, a test on `Entry.op` and one on `Entry.w`. `MatchRead` then needs an equation between `Entry.x` and `x`, and `UNCHANGED x`. `MatchWrite` needs `C!Inc` applied to the record's worker and an equation between `x'` and `Entry.x`. Both end with the step on `l`. The cfg is `SPECIFICATION`, `CONSTANT Workers`, `TypeOK`, `TraceUnfinished`, and the deadlock switch with its reason.

### 14-05-ex1 hint 1

The property is about one state, so it is an invariant. Which variables say how far into the future the lease reaches?

### 14-05-ex1 hint 2

"Reaches into the future" is the distance from `now` to `expires`. "No more than `Dur` ticks" is a `<=`. Decide whether the claim needs to hold when `holder = Nobody`.

### 14-05-ex1 hint 3

The property mentions `expires`, `now` and `Dur`, and optionally `holder`. The bound is exact: the course's second test spec renews one tick too far. Replace the `TRUE` and delete the `\* GAP` marker.

### 14-05-ex2 hint 1

An action property describes a step: unprimed variables are the state before, primed ones the state after. Which change in the variables does a renewal make, and which variables does it leave alone?

### 14-05-ex2 hint 2

"The same lease" is `holder` and `granted` unchanged. "Is extended" is `expires` changing. "Before it runs out" is about the state before the step. The whole thing goes inside `[][...]_vars`.

### 14-05-ex2 hint 3

An implication inside `[][...]_vars`: on the left, three conjuncts about `holder'`, `granted'` and `expires'`; on the right, one comparison between `now` and `expires`. In the cfg, one `PROPERTY` line.

### 14-05-ex3 hint 1

Do the property first and check it alone, with `TokenBucketProps.cfg` and the leaky limiter. Then do the TraceSpec. The starter traces stop with "Init is false" until you write `Init`.

### 14-05-ex3 hint 2

How many requests can be admitted by tick `now`? The bucket starts with `Burst`, and each tick adds at most one. For the TraceSpec, follow `KVTrace`: `Init` is the spec's `Init` plus `l = 0`, and each matcher is the spec's action with the logged fields compared.

### 14-05-ex3 hint 3

`RateLimit` compares `admitted` with a sum of `Burst` and `now`. `MatchTick` adds an equation between `Entry.t` and `now + 1` to `TB!Tick`. `MatchAdmit` adds an equation between `tokens'` and `Entry.left` to `TB!Admit`. `MatchRefuse` needs an empty bucket and an unchanged state. The trace cfgs check `TypeOK`, `ContractRateLimit` and `TraceUnfinished`.

### 14-06-ex1 hint 1

A's seed 8 log stops at its first granted write. Look at how `MatchAcquire` and `MatchRenew` are written in the same module: what do they use for the step itself?

### 14-06-ex1 hint 2

The module's comment says every matcher uses `LeaseKV`'s own action. `LK` is the instance. A granted write record has `ok` true, a client `c` and a value `v`.

### 14-06-ex1 hint 3

`Request("write")`, `Entry.ok`, `Entry.v \in Vals`, the contract's `Write` through `LK` with the record's client and value, and the step on `l`. No hand-written guard.

### 14-06-ex2 hint 1

`LK` is an instance of `LeaseKVProps`, so `LK!LeaseNeverTooLong` already means the owner's property over this module's variables. You only need to give the three properties the names the cfgs use.

### 14-06-ex2 hint 2

Two of the owner's properties have the form `[][...]_vars`. A cfg checks those with `PROPERTY`, and state predicates with `INVARIANT`. Naming an action property as an invariant is an error, not a check.

### 14-06-ex2 hint 3

Three definitions in the module, each one name defined as the matching `LK!` property. In each cfg, one `INVARIANT` line for the state predicate and two `PROPERTY` lines.

### 14-mx hint 1

Every replay stops at record 1 because every matcher is `FALSE`. Now look at a commit line: which value does it make visible, and where in the log, or in `AtomicKV`'s state, could the matcher find it?

### 14-mx hint 2

Neither the commit line nor `AtomicKV`'s `store` holds the prepared value, so the TraceSpec has to remember it itself: a variable of its own, written by a prepare and read by a commit. Chapter 11 had a name for such a variable. A prepare is then a stuttering step of `AtomicKV`.

### 14-mx hint 3

Add a function from keys to values (0 for nothing prepared) to the variables, `vars`, `TypeOK` and `Init`. `MatchPrepare` updates it at the record's key and leaves `store` unchanged. `MatchCommit` needs something remembered for the key, `A!Write` of the record's key and that value, and forgets it again, which is what the duplicated commit tests. `MatchGet` compares `store` at the key with `Entry.v` and changes nothing.

### 14-review hint 1

Read the trace of QA's replay row by row next to `logs/qa-ticket.ndjson`. Count the rows that are steps. Is there a row for the checkout?

### 14-review hint 2

Lesson 14-02 derived that "the depth is the first unmatched record" and "the violation means every record matched" rely on two choices in the TraceSpec's shape. Which of the two did the teammate change, and what does `TraceUnfinished` mean under that change?

### 14-review hint 3

With `l` counting from 1, `l < Len(Trace)` becomes false one record early. Either count matched records from 0, reading `Trace[l + 1]` with the guard `l < Len(Trace)` and adjusting `TypeOK`, or keep counting from 1 and change the acceptance check. Then QA's replay fails at the checkout.

### 14-ai1 hint 1

Every row of the summary's table is true. Look for the sentence where the summary stops reporting and starts concluding, and ask what evidence that sentence would need. Then find the sentence that explains away the one thing `lease_d` does differently.

### 14-ai1 hint 2

A matcher that never fired is a clause of the contract that no record tested. A refusal changes no variable of the spec. Which of the owner's checks can say anything about a step that changes nothing?

### 14-ai1 hint 3

`lease_d` refuses a release that `Release`'s guard would grant. Work out the tick at which that happens for a lease that expires at tick `e`. Then read the release records in the committed `lease_d` logs, and for each one work out when the holder's lease expires. A refused release alone is not the evidence; it has to be one the formula would have granted.

### 14-gate hint 1

Start from `KVTrace`: `Init` is both bins at 0 and `l = 0`, and every matcher checks `l < Len(Trace)` and the `ev` field before it reads anything else, and ends with the step on `l`. Get the north log to pass with `Accepted` reached before you think about the south log.

### 14-gate hint 2

The contract is in the README's middle paragraph: a pick or a move may take only what the bin holds. That is a guard on the state before the step. The `left` field is an output; compare it with the spec's state after the step. To see where the other log stops, check a second cfg with `CONSTANT Trace <- TraceSouth` and read the depth.

### 14-gate hint 3

`Pick` and `Move` each need a guard comparing `Entry.qty` with the stock of the bin the units leave, an `EXCEPT` that updates `stock` (two bins for a move), and an equation between the new stock of that bin and `Entry.left`. `Safety` is a `\A` over `Bins`. `Divergence` is the log whose replay finds no violation and stops short, with its depth.

### 14-gate-twin hint 1

Start from `KVTrace`: `Init` is both levels at 0 and `l = 0`, and every matcher checks `l < Len(Trace)` and the `kind` field before it reads anything else, and ends with the step on `l`. Get the east log to pass with `Accepted` reached first.

### 14-gate-twin hint 2

The contract: a car may be parked only where a space is free, and may leave only where a car is parked. A shift does both, on two different levels. `free` is an output; compare it with `Cap` minus the cars on the level after the step. To see where the other log stops, check a second cfg with `CONSTANT Trace <- TraceWest`.

### 14-gate-twin hint 3

`Arrive` needs a guard that the level has fewer than `Cap` cars; `Leave`, that it has more than 0; `Shift`, both, on `src` and `dst` respectively, with `src # dst`. Each compares `Entry.free` with `Cap` minus the new count. `Safety` is a `\A` over `Levels`. `Divergence` is the log whose replay stops short, with its depth.

### 14-01 check your explanation

**Good:** "My `MatchFlush` matches a flush with a step that changes neither `store` nor `up` and moves `l` on, because `KVStore` cannot see a flush; the cfg reports a full match as accepted through `TraceUnfinished`. It breaks if a flush can change what reads see, for example if it applies the buffer out of order; then a stuttering matcher would reject an honest log. TLC did not check other seeds, or whether `kv.py` writes its records at the moment the effect becomes visible."

**Weak:** "I added `MatchFlush` and the trace was accepted, so flush works."

The weak answer reports the verdict and calls it a property of the code. It names no assumption, and "flush works" is a claim about every run that one replay cannot carry.

### 14-02 check your explanation

**Good:** "Coins are `T!Coin`, a push through is `T!Pass` with the logged count compared, and a blocked push changes nothing and requires the arm to be locked; acceptance is `TraceUnfinished`, with deadlock checking off because every path TLC explores ends at the end of the log or at a divergence, and both are verdicts. It breaks if the controller logs a push before the arm has turned, because then a crash between the two would put a pass in the log that never happened. TLC checked two logs, not the controller between log lines and not days nobody logged."

**Weak:** "The morning log passes and the evening log fails, so the TraceSpec is correct."

The weak answer takes the two grader verdicts as the whole story. A matcher that skips the count would get the same two verdicts; the explanation should say what each matcher compares and why.

### 14-03 check your explanation

**Good:** "`BufferedKV` keeps `mem` for reads and `disk` for what survives a crash; a put writes memory, a flush copies memory to disk, and a crash restores memory from disk. It assumes the buffer is flushed whole, in order: a store that flushes half a buffer would be rejected for a behavior its owner might accept. TLC did not check that clients were told about the weaker promise, and it did not check runs that crash during a flush, because `sim.py` never logged one."

**Weak:** "I weakened the contract until the seed 3 log passed."

The weak answer describes changing a check to make a run pass, which is the one thing a contract change must never be. It names neither the owner's decision nor what the weaker contract still forbids.

### 14-04 check your explanation

**Good:** "Reads are stuttering steps that compare the value with `x`; writes are `Counter`'s increment, with the logged value compared. Monday is accepted because each read and write happened back to back; Tuesday is rejected at the second write, because two reads of 0 produced two writes of 1. Monday's acceptance showed only that one interleaving fits the contract: the code has no lock, and a replay checks the interleaving the scheduler happened to produce, not the others."

**Weak:** "Monday passed, so the counter is correct on Mondays."

The weak answer treats a day as a cause. The code was the same both days; the explanation should name the scheduling, which is exactly what a replay of one run cannot cover.

### 14-05 check your explanation

**Good:** "`NoRenewAfterExpiry` says that any step keeping the holder and the grant while moving the expiry starts before the lease runs out. It is stated over variables, so it applies to every action that makes that change, including ones added later. It assumes `granted` changes on every acquire; if a future spec reused the old grant time on a re-acquire, the property would treat that acquire as a renewal. TLC checked it on two small models, not on any code, and not with more than two clients."

**Weak:** "It says that `Renew` only happens when the lease is valid."

The weak answer restates the action, which is the draft property from the lesson: true by `Renew`'s own guard and useless against a spec that changes the guard.

### 14-06 check your explanation

**Good:** "I defined the owner's three properties through `LK` and checked them during the agent's replay; B's seed 8 log then fails `NoRenewAfterExpiry` at the late renewal, while A's log still passes. The fix assumes the owner's properties are right; if the owner had written them over `Renew`, they would pass B too. The agent's refusal matcher still accepts a server that refuses requests the spec would grant, and none of `LeaseKVProps` notices: a refusal leaves the spec's variables unchanged, and every property in that file allows such steps."

**Weak:** "Adding the properties made the agent's TraceSpec catch B, so it is now as good as the owner's."

The weak answer misses the second half of the exercise. The matchers are unchanged and still restate the agent's reading; the properties are a net, and the refusal matcher has a hole that none of the owner's properties covers. Closing it takes a step-level rule that the spec could not have granted the request, which is what the owner's refusal matchers say.
