<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# Hints: 15 · Distrust fluent specs

Three hints per exercise, review, AI item and gate. Open one at a time, and try again after each. Hint 3 is nearly the answer but never the whole formula. A gate passed with hint 3 open counts as "passed with help".

Each lesson also has "check your explanation": a good answer and a weak answer to its EXPLAIN IT prompts, with a line on why the weak one is weak. You grade your own notes; nobody else does.

### 15-01-ex1 hint 1

TLC names one action and one variable. Look at the action's `UNCHANGED` tuple and list the variables it does not mention.

### 15-01-ex1 hint 2

A successful attempt moves the job from `inflight` to `done`. Does it hand the job out again? Then the attempt counter has no reason to change.

### 15-01-ex1 hint 3

The fix is one name in `Ack`'s frame. Which variable does TLC say is not defined, and does a successful attempt change it? Delete the `\* GAP` marker when you are done.

### 15-01-ex2 hint 1

Read the three lines as three answers: how big is the model, which claims are checked, and which outcome is switched off?

### 15-01-ex2 hint 2

With one job, at most one job can ever be printing, so `OnePrinting` cannot fail. The requirement is defined in the module but not named in the cfg. The deadlock comment describes an end the spec does not mark with a step.

### 15-01-ex2 hint 3

Give `Jobs` two model values, add an `INVARIANT` line for `OnePrinting` after `TypeOK`, and remove `CHECK_DEADLOCK FALSE`. If the stuck state is a proper end, mark it in the spec with a guarded `Finished` step, as in 06-05, instead of switching the check off. TLC then shows two jobs printing at once.

### 15-02-ex1 hint 1

TLC says what it expected `Len`'s argument to be. Check what kind of value `inside` is in `Init` and `TypeOK`.

### 15-02-ex1 hint 2

`Len` measures sequences. The operator that counts the elements of a finite set lives in `FiniteSets`, which the module already extends, and `NoStanding` uses it.

### 15-02-ex1 hint 3

Replace `Len(inside)` in the guard with the set-counting operator applied to `inside`, keep `< Capacity`, and delete the marker.

### 15-02-ex2 hint 1

Start with the cfg: TLC stops because `Keys` has no value. Then ask what `Safe` should say before you write it: when the door is open, what must be true of `turned`?

### 15-02-ex2 hint 2

"Open only if every key is turned" is an implication from the door's state to the set of turned keys. With a single key, "every key" and "some key" mean the same thing, so the broken vault in `MCVault.tla` could not be told apart. With two keys, "every key" and "at least two keys" are the same claim.

### 15-02-ex2 hint 3

`Safe` is an implication whose left side compares `door` with `"open"` and whose right side compares `turned` with `Keys`. In the cfg, give `Keys` at least three model values, so that "every key" differs from "two keys" too, and name both `TypeOK` and `Safe` as invariants after `SPECIFICATION Spec`.

### 15-03-ex1 hint 1

Write down how each step changes the three counters: `Coin` adds one to `credit` and to `paid`; `Push` takes one from `credit` and adds one to `entries`. What sum stays the same?

### 15-03-ex1 hint 2

Every coin paid is either still unused credit or has let one person in. The mutant takes a credit and lets nobody in.

### 15-03-ex1 hint 3

`Accounted` is one equation: `paid` on one side, the sum of the other two counters on the other.

### 15-03-ex2 hint 1

What can the real turnstile do that the jammed one never can? Name the variable only `Push` changes.

### 15-03-ex2 hint 2

A witness that `Coin` alone can reach is reached on the jammed turnstile too, and the jammed cfg will fail. In the main cfg, the constant needs a value before anything runs.

### 15-03-ex2 hint 3

`W` says that at least one person has been counted in. The cfg needs `SPECIFICATION Spec`, a value for `MaxCoins`, and one invariant: `NotW`.

### 15-03-ex3 hint 1

Read each mutant against the real action it replaces, and say the broken rule in a sentence: "a unit is never ...", "the bench never ...". Some of the five break rules that `NeverOversold` and `OnePacking` never state.

### 15-03-ex3 hint 2

Mutant b loses a unit and mutant e makes one: which sum of two quantities should equal `Stock` in every state? Check that sum on mutant a too, and be surprised. Mutant d leaves an order on the bench after its box is sealed: what should `bench` and `state` agree on? For the survivor of `./tla mutate` that is a real bug, ask what the warehouse's last unit needs in order to be sold.

### 15-03-ex3 hint 3

`Safety` is a conjunction of three: keep `NeverOversold`, add one equation between `shelf`, the orders in `Holding` and `Stock`, and a rule that ties `bench` to the orders whose state is `"packing"`. Check it against c and d separately: one direction alone misses one of them, unless `OnePacking` stays beside it. The cfg needs more orders than units; explain why in a comment. The real bug among the survivors is one only a witness can see.

### 15-04-ex1 hint 1

The claim starts from an empty buffer. How many `Put` steps fill a buffer with `Capacity = 2`?

### 15-04-ex1 hint 2

The script is the steps that fill the buffer, followed by the one extra step the review says is accepted.

### 15-04-ex1 hint 3

`Claim` is a sequence of action names. How many `Put` steps fill the buffer, and how many does the review say it accepts?

### 15-04-ex2 hint 1

Copy the review's four events in order. Each record has the action's name in `a` and the car in `c`.

### 15-04-ex2 hint 2

The cfg replays the claim, so it uses `ScriptSpec`, not `Spec`. `ClaimData` declares `c1` and `c2` as constants, so they need values too; model values work.

### 15-04-ex2 hint 3

The cfg has `SPECIFICATION ScriptSpec`, a `CONSTANTS` line giving `Cars` a set of two model values and setting `c1` and `c2` to model values of the same names, and two `INVARIANT` lines, for `CountMatches` and `ClaimRunsOut`.

### 15-05-ex1 hint 1

Read the agent's predicate and the owner's sentence side by side. Which balance does one allow and the other forbid?

### 15-05-ex1 hint 2

"Never overdrawn" means the balance never goes below zero. The agent's version allows one price of overdraft, which is exactly what two tills can do together.

### 15-05-ex1 hint 3

Ask which value of `balance` is the first overdrawn one, and write the predicate that rules out exactly that value and everything below it. Then read the trace: both tills check before either debits.

### 15-05-ex2 hint 1

Which actions does the constraint stop from ever firing? A witness that needs one of them cannot be reached under the constraint.

### 15-05-ex2 hint 2

The retry's real work is a second request sent and an answer received. `RetryServed` in `Wallet.tla` has the right shape, and a witness only the honest model can reach must need `Retry`.

### 15-05-ex2 hint 3

`RealWork` says the client has used every attempt and is done. The cfg names `SPECIFICATION Spec`, sets `MaxAttempts` to 2, and checks `NoRealWork` as its one invariant, with no `CONSTRAINT`.

### 15-mx hint 1

In the lasso, the channel takes the copy away every time it arrives. Is `Deliver` enabled continuously, or only now and then?

### 15-mx hint 2

Weak fairness only forces an action that stays enabled. `Lose` disables `Deliver` every time, so `Deliver` is enabled infinitely often but never continuously (chapter 10).

### 15-mx hint 3

Keep weak fairness on `Send`. Which kind of fairness forces an action that is enabled infinitely often but not continuously (10-03)? That is what `Deliver` needs.

### 15-review hint 1

Read the trace one step at a time and ask what the reader knows at each step. When it fills the cache, is the version it fetched still the newest one?

### 15-review hint 2

The writer's invalidation happens between the reader's fetch and its fill. The fill then writes back a value the writer has already replaced. The PR's claim about invalidation is true and is not enough.

### 15-review hint 3

`Fill` needs a guard that the fetched version is still the database's version. Then a reader holding a stale copy needs a way back to idle that leaves the cache alone, or it will be stuck.

### 15-ai1 hint 1

With `MaxAttempts = 1`, a job has been handed out once by the time it can fail. What does `Fail`'s `IF` condition evaluate to then?

### 15-ai1 hint 2

`Requeue` adds the job to `pending` and promises that `inflight` does not change. Where is the job after a requeue?

### 15-ai1 hint 3

Set `MaxAttempts` to 2 in the cfg. The trace delivers a job, fails it once, and stops in a state where the job is in both `pending` and `inflight`.

### 15-ai2 hint 1

The error comes from SANY, before TLC. Which name does it say is unknown, and which modules does the spec extend?

### 15-ai2 hint 2

`Naturals` has no `Min`. You may not import a community module; define the operator yourself.

### 15-ai2 hint 3

Add a two-argument operator `Min` above its first use, defined with `IF ... THEN ... ELSE` on which argument is smaller.

### 15-ai3 hint 1

Read the trace's last step: which client acquires, and whose lease is live at that moment?

### 15-ai3 hint 2

The guard needs to be about every client's lease, not only the caller's.

### 15-ai3 hint 3

Replace `~Live(c)` with a universally quantified condition: no client in `Clients` holds a live lease.

### 15-ai4 hint 1

In the mutation report, `NoLostMessage` kills nothing. Which variable does it quantify over, and which action ever adds to it?

### 15-ai4 hint 2

No action writes `delivered`, so it stays empty, and a claim about every member of an empty set is always true. The requirement is about messages that were appended.

### 15-ai4 hint 3

State that every appended message is still in the log or has been consumed: a subset relation between `appended` and a union of two sets.

### 15-ai5 hint 1

The line after the counts names an action that never fires. Read its guard and `Init`: can that guard ever be true?

### 15-ai5 hint 2

The opening comment says a block of up to `VipBlock` seats may be held when sales open. `Init` allows exactly one value.

### 15-ai5 hint 3

Let `vipHeld` start anywhere in the range from zero to `VipBlock`. Then read the trace: what does `ConvertVip` do to `vipHeld`?

### 15-ai6 hint 1

Match each sentence of the message with a line of `./tla`'s output: the verdict, the coverage line, each witness.

### 15-ai6 hint 2

For each survivor of the mutation report, ask: does it change the number of processes inside, or only who gets in when? A dropped action of `Next` can never be killed by an invariant.

### 15-ai6 hint 3

Every mutant that lets more processes in than permits is killed. The survivors are dropped actions, which deadlock checking or the witnesses notice, and a guard tightened so the last permit is never used, which the witness `FullHouse` notices when you run it on that version.

### 15-ai7 hint 1

The mutant that matters most lets a car drive onto the raised bridge. Find it in the report and see what kills it.

### 15-ai7 hint 2

`FullBridge` needs cars to drive on, and `BoatUnder` needs the bridge to rise and a boat to pass. Could a bridge that never raises reach both?

### 15-ai7 hint 3

`CarOn` with its guard `bridge = "down"` replaced by `TRUE` is killed by `NoCarOnRaisedBridge`; the other kills push `cars` out of range. The survivors drop an action, which no invariant can catch, or change the starting state or when the last car may leave, which the rule does not constrain.

### 15-ai8 hint 1

Start with the two candidates TLC complained about: one is false on the real queue's first step, and one mentions no variable.

### 15-ai8 hint 2

A candidate implied by `TypeOK` cannot kill a mutant `TypeOK` lets through. Read each remaining candidate against each mutant: which mutant breaks it?

### 15-ai8 hint 3

`Kept` is the conjunction of five candidates: the two about sets that must not overlap, the two about the attempt budget for all jobs and for dead jobs, and the one about settled jobs having been attempted.

### 15-ai9 hint 1

Copy the review's seven steps exactly, including the worker in each one. Records are written like `[a |-> "Read", w |-> w1]`.

### 15-ai9 hint 2

If `MCClaimAsClaimed.cfg` reports a deadlock, your script differs from the review: either a step is not possible even without the guard, or the run ends somewhere other than two writes and a count of 1. Check the order and the workers.

### 15-ai9 hint 3

The real replay stops at the third record. Compare `Release` in `Counter.tla` with the one in `CounterAsClaimed.tla`: the guard the review missed is on `pc`.

### 15-ai10 hint 1

The full report on the agent's version is green. A property cannot change which states exist; ask what else could have caught the change.

### 15-ai10 hint 2

The design notes say changes to `WalletProps.tla` need a maintainer's review. The owner's property allows at most one charge.

### 15-ai10 hint 3

Restore `NoDoubleSpend` to a comparison of `charges` with one. The trace then shows a retry being charged a second time.

### 15-ai11 hint 1

Read the definition the agent added and the cfg line that uses it. Which client state can no behavior get past?

### 15-ai11 hint 2

Every retry starts from a timed-out client. The constraint stops TLC there, so `Retry` and `GiveUp` never fire and `RetryServed` is out of reach.

### 15-ai11 hint 3

One line of the cfg is the agent's whole change to what TLC explores. "As strict as before" is false: the property is the same, the behaviors it is checked against are not.

### 15-ai12 hint 1

Session A's block has a coverage line and two witnesses reached. Session B's starter line names an action that never fires.

### 15-ai12 hint 2

Session B guarded `Timeout` on nothing being in flight and `LoseReply` on no charge having happened. Neither is the server; both describe the world as the agent wished it to be.

### 15-ai12 hint 3

Delete the `charges = 0` guard from `LoseReply` and the two in-flight guards from `Timeout` in `WalletFixB.tla`. The trace is the original double charge.

### 15-gate hint 1

Run the assistant's spec with a cfg that checks your `Safety` on two coupons and two terminals before you change any action. Then compare each action with each sentence of the requirement.

### 15-gate hint 2

Two sentences of the requirement are not in the assistant's spec: who may hold a coupon while someone else holds it, and when the issuer may void. `TypeOK` as `Safety` kills no mutant that keeps values in range.

### 15-gate hint 3

`Hold` needs the coupon to have no holder and should make the taker the only holder; `Void` needs the coupon to have no holder. `Safety` is two conjuncts over `used` and `voided`, one per owner's rule.

### 15-gate-twin hint 1

Check your `Safety` on the assistant's spec with two parcels and two couriers before changing anything, and read the trace.

### 15-gate-twin hint 2

One sentence of the requirement is about how many parcels a courier can carry; another is about what happens to a courier's claim when the sender cancels. Compare both with `Claim` and `Cancel`, and run your `Safety` before you fix anything.

### 15-gate-twin hint 3

`Claim` needs the courier to hold no claim on any parcel; `Cancel` must also end every claim on the parcel it cancels. `Safety` is three conjuncts: two over `delivered` and `cancelled`, and one over `claimed` for pairs of different parcels.

### 15-01 check your explanation

**Good:** "I configured the spooler with two jobs and named `OnePrinting`, so TLC could reach a state where two jobs print at once, and it did: `Start` has no guard on the printer being free. The assumption that breaks it is the model size: with one job the requirement cannot fail. TLC did not check that the spooler ever finishes, or any number of jobs other than two."

**Weak:** "I fixed the cfg and now TLC finds the bug, so the cfg is correct."

The weak answer names no tag and no reason. It does not say why the original cfg could not fail, which is the whole lesson.

### 15-02 check your explanation

**Good:** "`Safe` says the door is open only when every key is turned. It passes on the vault with full coverage and the door opened, and it fails on the broken vault that opens one key early, so it states the rule and is not `TRUE` or "some key". It depends on the model having enough keys; with one key, "every key" and "some key" are the same claim. TLC did not check that the door ever opens, or what happens with more keys."

**Weak:** "TLC found no violation, so the assistant was right."

The weak answer offers the absence of a violation as the evidence. The evidence is the witness, the coverage and the broken vault that fails.

### 15-03 check your explanation

**Good:** "`W` says someone was counted in. It is reachable on the real turnstile and not on the jammed one, so it kills a mutant no invariant can, because removing `Push` only removes behaviors. It assumes the jammed turnstile still accepts coins; a mutant that also froze `Coin` would need no witness to notice. TLC did not check any bigger `MaxCoins`, or that people eventually get through."

**Weak:** "I added a witness so the turnstile is fully tested."

The weak answer claims completeness. A witness shows one state is reachable in one model; it does not test anything else.

### 15-04 check your explanation

**Good:** "I wrote the review's trace as records and replayed it on the real garage: it runs to the end and `CountMatches` fails when the car leaves a second time, so the review is right. The same script gets stuck on the garage with the guard, which shows the guard stops exactly this behavior. It assumes my script matches the review. TLC did not check other drifts, or that the guard is enough for every behavior; that needs a full run of the fixed garage."

**Weak:** "The AI was right this time, so we should trust its reviews."

The weak answer generalises from one case. The point is that the replay decided, not the reviewer.

### 15-05 check your explanation

**Good:** "`RealWork` needs a retry that got its answer, so it is reachable on the honest wallet and unreachable under `CONSTRAINT NoTimeouts`, which cuts off every retry. That makes the constraint visible even though no property changed. It assumes the retry in `Wallet.tla` stays honest: an agent could keep `RealWork` reachable and forbid the second charge some other way, and the witness would not notice. TLC did not check that the server's memory of request ids lasts as long as clients retry."

**Weak:** "With the witness, the check cannot be gamed any more."

The weak answer ignores the limit the exercise asks for. A witness defeats one move; a weakened property or a redefined witness still passes.
