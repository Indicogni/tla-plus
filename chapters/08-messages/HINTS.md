<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# Hints: 08 · Messages in a world that loses them

Three hints per exercise, review, AI item and gate. Open one at a time, and try again after each. Hint 3 is nearly the answer but never the whole formula. A gate passed with hint 3 open counts as "passed with help".

Each lesson also has "check your explanation": a good answer and a weak answer to its EXPLAIN IT prompts, with a line on why the weak one is weak. You grade your own notes; nobody else does.

### 08-01-ex1 hint 1

`Apply` needs a version in `msgs`. Look at what `Push` does to `msgs` in the starter, and you have the reason `Apply` never fires.

### 08-01-ex1 hint 2

Sending is set union: the new set is the old set plus one element. `\cup` is read "union".

### 08-01-ex1 hint 3

Replace the right-hand side with the union of `msgs` and a one-element set holding the version being pushed. That version is one more than `sent` before the push.

### 08-01-ex2 hint 1

Read the trace's last step. The replica takes version 1 while it already holds version 2. What should it do with a version older than its own?

### 08-01-ex2 hint 2

The message leaves the network either way, so keep `msgs' = msgs \ {v}`. Only the new value of `current` depends on how `v` compares with `current`. A guard that forbids taking a stale version leaves it in the set forever, and the system can never finish: TLC reports that as a deadlock.

### 08-01-ex2 hint 3

Write `current'` with `IF ... THEN ... ELSE ...`: the new version if it is greater than `current`, otherwise `current` as it was.

### 08-02-ex1 hint 1

The gap's line takes the top-up out of the network. A network that may hand it over again does not do that.

### 08-02-ex1 hint 2

Leaving a variable as it is can be written `msgs' = msgs`, or by adding it to the `UNCHANGED` tuple. Either is fine here, but the `UNCHANGED sent` line is outside the gap, so the first is simpler.

### 08-02-ex1 hint 3

Replace the line with one that says `msgs` keeps its value. Then `Finished` waits for `msgs = {}`, which can no longer happen once a top-up is sent.

### 08-02-ex2 hint 1

`credits[d]` already records whether top-up `d` has been credited. What should be true of it before `Credit(d)` is allowed?

### 08-02-ex2 hint 2

The gap is a guard: one conjunct with no prime in it. `IgnoreDuplicate` already handles the copies your guard turns away.

### 08-02-ex2 hint 3

Replace `TRUE` with a condition saying that `credits[d]` is still zero. Do not touch `msgs`.

### 08-03-ex1 hint 1

The trace shows `received` going up while the bag keeps its copy. The receive step must change `msgs`.

### 08-03-ex1 hint 2

`SetToBag({"ping"})` is a bag with one copy of `"ping"`. `Send` adds it with `(+)`. Receiving does the opposite.

### 08-03-ex1 hint 3

Set `msgs'` to `msgs` with the one-copy bag subtracted, using `(-)`. Subtracting `msgs` from itself, or using `EmptyBag`, removes every copy and breaks `NoVanishing`.

### 08-03-ex2 hint 1

In the trace, the first `Apply` takes the version at position 2 of `chan`. Which position does a queue hand over?

### 08-03-ex2 hint 2

The parameter `i` is the position taken. Restrict it to the front. The sequence must also be non-empty, or `chan[1]` has no value.

### 08-03-ex2 hint 3

Replace the placeholder with two conjuncts: `i` equals the first position, and `chan` is not the empty sequence. Nothing else in `Apply` needs to change.

### 08-03-ex3 hint 1

Write `TypeOK` and `Init` first, then one action at a time, running the check after each. A starter error tells you which name TLC tripped over.

### 08-03-ex3 hint 2

`Drop` and `Double` are written for you. `Lose(i)` and `Duplicate(i)` need `i` to be a real position in `chan`; `Duplicate` also needs room and an unused duplication. Every action must say what happens to all four variables.

### 08-03-ex3 hint 3

`OrderKept` compares each element of `got` with the next one, for every position except the last. `OnlySent` compares each element with `sent`. The cfg needs `SPECIFICATION`, the three constants, and an `INVARIANT` line for `TypeOK` and for each requirement.

### 08-04-ex1 hint 1

Read the starter's trace: after the first message is acked, which bit does the second one carry, and which bit does the receiver expect? The duplicated acknowledgement is one way to hand the sender a second ack with the old bit. Ask what the receiver sends back when the second message arrives with that bit.

### 08-04-ex1 hint 2

The sender's bit must change exactly when it moves on to the next message. The receiver flips `rbit` the same way when it delivers.

### 08-04-ex1 hint 3

Write `sbit'` as the other bit. The receiver's `Receive` has the same expression for `rbit'`.

### 08-04-ex2 hint 1

Every message carries its number as its data, `m[1]`. What number does the receiver need next, given what it has delivered so far?

### 08-04-ex2 hint 2

In g1, test `m[1]` instead of `m[2]`, and put `m[1]` into `ackNet`. In g2, the sender compares an acknowledgement with the number of the message it is sending. If only the receiver changes, the sender compares numbers with its bit and never moves past message 1.

### 08-04-ex2 hint 3

g1: deliver when `m[1]` is one more than the length of `delivered`; acknowledge `m[1]`. g2: move on when `b` equals `next`. Keep the `next <= N` part of the test.

### 08-05-ex1 hint 1

The server charges once per key. Read the trace: what key does each request for the order carry?

### 08-05-ex1 hint 2

The key must not depend on the try `t`. It must depend on the order `o`, or two orders could share one key.

### 08-05-ex1 hint 3

Make `Key(o, t)` equal to the order itself. `Keys`, `TypeOK` and the actions follow from it.

### 08-05-ex2 hint 1

Read the trace: which worker does the board assign two tasks to, and which one does that worker start?

### 08-05-ex2 hint 2

The board knows who has a task: `owner`. The guard must say that no task is already owned by `w`.

### 08-05-ex2 hint 3

Replace `TRUE` with a universally quantified condition over `Tasks`: for every task `u`, the owner of `u` is not `w`. Taking the claim out of `claims` fails because the worker claims again before its grant arrives.

### 08-mx hint 1

When updates 1, 2 and 3 are all in flight, which one does `Show` take? Does it take a different one in another behavior? Chapter 05 has what you need about `CHOOSE`.

### 08-mx hint 2

To let any update be taken, the receive step needs "there exists an update in flight such that ...". That is `\E`, not `CHOOSE`.

### 08-mx hint 3

Replace the `LET ... CHOOSE` line with an existential quantifier over `inFlight`, and keep the two indented conjuncts under it. A different `CHOOSE` condition, or a choice between two `CHOOSE`s, still leaves some update in flight that can never be taken next, and `MCScoreFeed.any.cfg` says so.

### 08-review hint 1

Compare the teammate's two cfgs. They differ by one line. Which states does that line stop TLC from visiting?

### 08-review hint 2

In the failing trace, count the events on the bus right before the first `Process`. Could the teammate's cfg ever reach that state? Then ask what the storefront should do with a status older than the one it shows.

### 08-review hint 3

The constraint removed every state with two events in flight, and only those states can reorder. The storefront must show `s` only if `s` is further along than what it shows now. Then delete the `CONSTRAINT` line and its comment.

### 08-ai1 hint 1

Sort the message's sentences into "TLC checked this" and "the agent chose this". The choice of a queue is in "What it models", described as a way to wait, not as a promise.

### 08-ai1 hint 2

Three instances behind a load balancer: two requests sent a moment apart can be handled in either order. Which kind of network allows that: one read from the front, or one read at any position?

### 08-ai1 hint 3

Give `Handle` a parameter `i` for the position it takes, require `i` to be a position in `link`, and use `link[i]` and the link without its `i`-th item instead of `Head` and `Tail`. In `Next`, quantify over `1..MaxClicks`.

### 08-ai2 hint 1

Make three columns: what the message claims, what `./tla check` printed, and what is left over. Then add a fourth: what the message says it did not check. Is each item there true?

### 08-ai2 hint 2

For gap g1, think about where the consumer's test draws its line. What if it drew it one place lower, or not at all? Which property should fail, and after how short a run?

### 08-ai2 hint 3

In g1, compare `e` with `last` so that an event at the mark is applied too. In g2, let `i` be any position of `chan`, and take that event out with `Drop` instead of `Tail`. A high-water mark then drops an event that arrives after a later one: that is `AppliedPrefix` failing, not `AppliedOnce`, and it is what "When this breaks" says.

### 08-gate hint 1

Write `TypeOK` and `Init` first, then `Send` and `HandleAck`, which each change one variable. Run your cfg after each action, and expect `Deliver` to need the most thought.

### 08-gate hint 2

Nothing is ever taken out of `net` or `acks`. `Deliver` and `Redeliver` differ only in whether the phone has seen `n`. `Deliver` changes three variables. `Redeliver` writes only `acks`, and in every reachable state that leaves `acks` as it was, because the first acknowledgement is still there. Write every new value from unprimed values.

### 08-gate hint 3

`Safety` has two halves, one per clause of the owner's sentence. The first is about `shown`. The second relates `unacked` and `shown`: when may a notification leave `unacked`?

### 08-gate-twin hint 1

Write `TypeOK` and `Init` first, then `Transmit` and `Confirm`, which each change one variable. Run your cfg after each action, and expect `Store` to need the most thought.

### 08-gate-twin hint 2

Nothing is ever taken out of `uplink` or `confirms`. `Store` and `Reconfirm` differ only in whether the collector has stored `r`. `Store` changes three variables. `Reconfirm` writes only `confirms`, and in every reachable state that leaves `confirms` as it was, because the first confirmation is still there. Write every new value from unprimed values.

### 08-gate-twin hint 3

`Safety` has two halves, one per clause of the operator's sentence. The first is about `counted`. The second relates `outbox` and `counted`: when may a reading leave the outbox?

### 08-01 check your explanation

**A good answer:** "My replica applies a version only if it is newer than the one it holds, and takes every version out of the network either way, so a late older version cannot overwrite a newer one, and the system still finishes. It assumes version numbers are assigned in push order by one service; with two services numbering independently, 'newer' would mean nothing. TLC checked `FinalIsLatest` with two versions, and the course's grader with three, over a network that reorders, with both witnesses reached; it did not check duplicates, more than three versions, or several replicas."

**A weak answer:** "I added an if statement so the version doesn't go backwards, and TLC passed." It says what was typed, not why it is right, and says nothing about the numbering assumption or what the pass covers.

### 08-02 check your explanation

**A good answer:** "`Credit` now requires that the top-up has not been credited, and `IgnoreDuplicate` takes every later copy without effect, so crediting is idempotent while the network keeps handing copies over. It relies on top-up IDs being unique and on the ledger remembering every ID it credited; if it forgot after a restart, a copy would be credited again. TLC checked two top-ups with duplication, reordering and free loss; it did not check that every top-up is eventually credited, which is a liveness question."

**A weak answer:** "I made the ledger skip duplicates, so there is no double credit." It does not say how duplicates are recognised, what that depends on, or what the check left out.

### 08-03 check your explanation

**A good answer:** "My `Apply` takes only position 1 of `chan`, so the replica sees versions in the order they were pushed, and `FinalIsLatest` holds without any change to the replica. That is only as true as the assumption that the real network keeps order: one connection would; a load balancer or retries over new connections would not. TLC checked two versions over a queue with no loss or duplication; it did not check whether our transport keeps order, which no run can."

**A weak answer:** "The queue now works like a queue, so the bug is fixed." It hides the assumption: the fix moved the burden of keeping order from the replica to the network and did not justify it.

### 08-04 check your explanation

**A good answer:** "The receiver delivers a message only if its number is the next one it needs and acks the number; the sender moves on only for an ack with its current number. Stale copies carry old numbers, so they are acked and dropped, which works over a network that reorders. It assumes numbers never wrap while an old copy can still arrive. TLC checked `N = 3` over set networks for safety only; it did not check that every message is eventually delivered."

**A weak answer:** "Numbers are better than bits, so it works now." It does not say why the bit failed, where order was assumed, or what the numbers themselves assume.

### 08-05 check your explanation

**A good answer:** "The board assigns a task to a worker only if the worker owns none, so a claim that arrives twice cannot give one worker two tasks; the grant already in the network answers the repeat. It assumes the board's `owner` record and its assignment happen in one step, and that each worker takes one task in this model. TLC checked two workers and three tasks with every claim and grant duplicable; it did not check workers that finish and claim again, which would need request IDs."

**A weak answer:** "I added a check so workers can't get two tasks." It does not explain why the duplicate claim arrived, what idempotence means here, or which behaviors the model left out.
