<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# Hints: 16 · Specifying agentic systems

Three hints per exercise, review, AI item and gate. Open one at a time, and try again after each. Hint 3 is nearly the answer but never the whole formula. A gate passed with hint 3 open counts as "passed with help".

Each lesson also has "check your explanation": a good answer and a weak answer to its EXPLAIN IT prompts, with a line on why the weak one is weak. You grade your own notes; nobody else does.

### 16-01-ex1 hint 1

`RunSearch` never fires because nothing ever sets the phase to `"search"`. Read the two placeholder lines: which reply does the model always give?

### 16-01-ex1 hint 2

The lesson's `OracleLoop` has the shape you need: one `\E` over the replies, and inside it, the new reply and a new phase that depends on which reply it was.

### 16-01-ex1 hint 3

Replace the two placeholder lines with one conjunct: there exists an `r` in `Replies` such that `reply'` is `r` and `phase'` is `"done"` when `r` is `"answer"` and `"search"` otherwise. Keep the guard and the `calls'` line above the gap.

### 16-01-ex2 hint 1

Read the lasso: the model writes a failing patch, the tests run, and the loop goes back to the model. Which choice, made by whom, would end it? Is there an action in `Next` that is exactly that choice?

### 16-01-ex2 hint 2

`RunTests` merges, but in the lasso it never sees a passing patch, so fairness on it asks for nothing. The choice is made in `WritePatch`. Define the part of it in which the patch passes; it is enabled whenever the phase is `"write"`, and disabled while the tests run.

### 16-01-ex2 hint 3

Inside the gap, define an action that is `WritePatch` with `patch'` equal to `"passing"`. `FixSpec` is `FairSpec` conjoined with strong fairness, subscripted by `vars`, on that action. In the cfg, `SPECIFICATION` names `FixSpec`, and the property line names the requirement.

### 16-02-ex1 hint 1

In the last state of the trace, the phase is `"model"` and `calls` equals `Budget`. Which action could run there? Read the guard of `CallModel`.

### 16-02-ex1 hint 2

`OutOfBudget` is taken by the harness, not the model. It needs the phase to be `"model"` and the budget to be spent, and then it ends the loop.

### 16-02-ex1 hint 3

Guard on the phase being `"model"` and `calls` being equal to `Budget`; set `phase'` to `"done"`; leave the other four variables unchanged. `MCAgentToolLoop.cfg` fails if any of those three parts is missing.

### 16-02-ex2 hint 1

`Amend` cannot fire with one amount: its guard needs a different one. Then read an entry of `audit`: it has the tool, the amount it ran with, the call that asked for it, and `grant`, a record of the call and the amount the human approved. Write in words what must be true of an entry whose tool is risky.

### 16-02-ex2 hint 2

Two things must match, not one: the approval's call and the entry's call, and the approval's amount and the entry's amount. The course checks catch either half alone. For the cfg, the bug needs one call and two amounts.

### 16-02-ex2 hint 3

For every index `i` of `audit`: if `audit[i].tool` is in `Risky`, then `audit[i].grant` equals the record whose `call` is the entry's call and whose `amount` is the entry's amount. In the cfg, give `Amounts` two values; `Budget = 1` is enough.

### 16-03-ex1 hint 1

The trace shows two different keys reaching the service. Where does each come from? Read `KeyForSend` and the guard of `Crash`.

### 16-03-ex1 hint 2

The agent keeps the key in two places. One of them is wiped by `Crash`; the other is not.

### 16-03-ex1 hint 3

If `logKey` is not 0, the next send reuses it; otherwise the send mints `KeyBase + attempts + 1`, a key the service has never seen, and `Send` writes it to the log. One `IF`, no `memKey`.

### 16-03-ex2 hint 1

TLC stops on the first constant that has no value. Each cfg is one world: what must it say about the service?

### 16-03-ex2 hint 2

The service charges when it has not seen the key, or when it does not deduplicate at all. Only the line for `charges'` needs to change.

### 16-03-ex2 hint 3

`charges'` stays the same exactly when `ServiceDedupes` holds and `k` is already in `seen`; otherwise it goes up by one. Each cfg names `Spec`, both constants with `MaxAttempts = 2`, and the two invariants; only `ServiceDedupes` differs.

### 16-04-ex1 hint 1

Read the trace from the end. The command that ran has origin `"web"`. Which message did it come from, and what label did that message have?

### 16-04-ex1 hint 2

A note's content comes from the message it summarises. Its label should say what the harness knows about that content, and the harness knows only the source message's label.

### 16-04-ex1 hint 3

`NoteLabel(m)` is the label of `m`, unchanged. Do not use `m.origin`: the real harness has no such field to read.

### 16-04-ex2 hint 1

The owner's sentence is about who wrote the content. Which field of an action records that, and which records what the assistant believes about it?

### 16-04-ex2 hint 2

`author` plays the part of the lesson's `origin`, and `tag` the part of its label. A requirement over tags restates the guard of `CarryOut` and passes on the laundering list; a requirement that only ties authors to tags never mentions the owner and passes on the assistant that skips confirmation.

### 16-04-ex2 hint 3

For every action in `carriedOut`: if its author is an outsider, then it was confirmed. In the cfg, name `Spec`, `TypeOK` and `OwnerInControl`.

### 16-05-ex1 hint 1

In the trace, the task has had two leases when the store keeps a write. Compare the token on the kept write with `token` for that task at the moment it lands.

### 16-05-ex1 hint 2

The store knows the task's latest token. A write whose token is older came from a lease the board has already replaced.

### 16-05-ex1 hint 3

`Accepts(t, k)` holds exactly when `k` equals the latest token for `t`. Not when `k` is 1, and not when `k` is merely positive.

### 16-05-ex2 hint 1

The queue has tasks to do, pairs `<< task, worker >>`, and withdrawn tasks. Which board statuses belong in each? Try the lesson's "not done" for `QTodo` and follow a `Cancel` step through it.

### 16-05-ex2 hint 2

A task is still to do in the queue's eyes whether it is open or leased. A cancelled task is neither to do nor finished. The store's `output` already has the shape of the finished pairs.

### 16-05-ex2 hint 3

`QTodo` is the set of tasks whose `status` is `"open"` or `"leased"`; `QFinished` is a board variable, unchanged; `QWithdrawn` is the set of tasks whose status is `"cancelled"`. The cfg names `Spec`, the three constants, `TypeOK`, `OneWriter` and `PROPERTY Refines`.

### 16-05-ex3 hint 1

Write `TypeOK` and `Init` first, then `Halt`, and run: the starter error tells you whether `Init` is right before any action matters.

### 16-05-ex3 hint 2

`Held` counts reserved units. `Reserve` must look at spent and reserved units together, in the same step that takes a unit. `Spend` moves one unit from reserved to spent, and records it for the worker.

### 16-05-ex3 hint 3

`Reserve(w)`: `w` holds nothing and spent plus `Held` is below `Budget`; `w` now holds a unit. `NeverOverspent` has two conjuncts: one about `spent`, one about `spent + Held`. The cfg needs `INVARIANT` lines for `TypeOK` and `NeverOverspent`.

### 16-mx hint 1

After a loss, nothing is on the wire and the agent has no answer. In the starter no action is enabled, so TLC reports a deadlock.

### 16-mx hint 2

With `Resend` in place, the lasso loses the request every time it is sent. Which actions are enabled infinitely often in it, but never continuously?

### 16-mx hint 3

Weak fairness on `Resend`, strong fairness on `Deliver` and on `Receive`. Each says something about the world; write down what.

### 16-review hint 1

Run both cfgs. The teammate's passes; the reviewed one adds `PROPERTY EventuallyDone` and fails. Read the lasso: what repeats?

### 16-review hint 2

In the loop, `calls` never changes. Find the line that decides when a model call counts against the budget.

### 16-review hint 3

`CallModel` counts every reply except a malformed one, so a model that returns garbage forever never reaches `OutOfBudget`. Make every call count. Do not change the cfgs or remove `"malformed"` from `Replies`.

### 16-ai1 hint 1

The message says the model covers timeouts. List the failures a real agent process has, and find one the model does not have.

### 16-ai1 hint 2

A crash restarts the process: its memory is gone, while the task record, the network and the payments API are untouched. Which variables of `ChargeAgent` live in the agent's memory?

### 16-ai1 hint 3

`Crash` sets `status` back to `"idle"` and `dedupKey` to 0, while the status is idle or in flight, and leaves the other five variables unchanged. Add it to `Next`.

### 16-ai2 hint 1

The message says what was checked. Confirm each claim against your own run: verdict, coverage, witnesses.

### 16-ai2 hint 2

`./tla ai-check` prints a mutation report. For each survivor, decide whether it is a gap in the invariants or a change that cannot hurt anyone.

### 16-ai2 hint 3

Survivors that drop an action or make an action impossible remove behaviors; safety invariants cannot notice that, and coverage and the witnesses do. A survivor that lets `Deny` fire at any time is worth one sentence in your notes.

### 16-gate hint 1

Write `TypeOK`, `Init` and the cfg first, with every action still a placeholder. Then add actions one at a time, running after each, starting with `Approve` and `Send`.

### 16-gate hint 2

The message id is in the log, so it survives a crash. Reuse it on every send once it exists. `Confirm` asks the service about the id the agent holds; `Crash` loses only what is in memory; `Abandon` needs the approval still missing.

### 16-gate hint 3

`Safety` is about two variables: `delivered` and `approved`. `Liveness` is about `agent` reaching one of its two final values. For `Spec`, list the actions the agent's own process takes, and put weak fairness on each of those; ask which action you must leave out, and why `Abandon` makes that safe.

### 16-gate-twin hint 1

Write `TypeOK`, `Init` and the cfg first, with every action still a placeholder. Then add actions one at a time, running after each, starting with `SignOff` and `File`.

### 16-gate-twin hint 2

The external id is in the log, so it survives a restart. Reuse it on every attempt once it exists. `Lookup` asks the tracker about the id the bot holds; `Restart` loses only what is in memory; `StandDown` needs the sign-off still missing.

### 16-gate-twin hint 3

`Safety` is about two variables: `tickets` and `signedOff`. `Liveness` is about `bot` reaching one of its two final values. For `Spec`, list the actions the bot's own process takes, and put weak fairness on each of those; ask which action you must leave out, and why `StandDown` makes that safe.

### 16-01 check your explanation

**A good answer:** "I defined `WritesPassingPatch`, the model writing a passing patch, and assumed strong fairness on it: a model asked infinitely often eventually writes one. Fairness on `RunTests` would ask for nothing, because the lasso never tests a passing patch; weak fairness fails because the action is disabled while the tests run. The assumption breaks for a model that sees the same prompt every time; it is plausible only because test output changes the context, and a limit on attempts would remove the need for it. TLC checked one model with two outcomes; the `nofix` world shows my fairness assumes something about the model and not the merge itself, but nothing shows a real model satisfies it."

**A weak answer:** "I added SF and now it terminates." It does not say which action the assumption is about, what it claims about the model, when it would be false, or why WF was not enough.

### 16-02 check your explanation

**A good answer:** "`PaidAsApproved` requires each risky run in `audit` to carry the approval for its own call and for the amount it ran with. The teammate's `Amend` violates it with one call and two amounts: the human approves one amount and another runs. With one amount `Amend` cannot fire, so the model was too small in the amounts, not the budget. Comparing calls alone passes the teammate's design, and comparing amounts alone misses the sticky approval. The invariant assumes `audit` records what really ran and that the screen showed `pending.amount`. TLC did not check what the human read, other arguments, or larger models."

**A weak answer:** "TLC found the bug once I added an amount." It does not explain why one amount hid it, or why both halves of the comparison are needed.

### 16-03 check your explanation

**A good answer:** "My `Serve` charges unless the service deduplicates and has seen the key, so each cfg fixes one world. With deduplication the agent's retries are harmless; without it, a retry after a timeout charges twice. At-most-once is therefore a property of agent and service together, and the agent alone cannot provide it while retrying. TLC did not check how long a real provider keeps keys, crashes on either side, or the gap between writing the log and sending."

**A weak answer:** "The no-dedupe cfg fails and the other passes." It reports the verdicts without saying what they mean for whoever owns the service.

### 16-03 your own agent

**A good answer**, for one tool: "`send_invoice_email`: the key is the invoice id plus the revision, written in the job table before the first send; the job table survives a crash, process memory does not. The mail provider drops a repeated `Idempotency-Key` for 24 hours, by their documentation, and our retries stop after 10 minutes, so the window is covered. A worker whose job lease expired can still send; the provider's key catches that, since both workers use the same key."

**A weak answer:** "We use idempotency keys everywhere." It does not say where any key lives, whether it survives a crash, what the other side promises or for how long, or who could act on a stale lease.

### 16-04 check your explanation

**A good answer:** "`OwnerInControl` says every action carried out whose author is an outsider was confirmed. `author` is the ghost field, like the lesson's `origin`: the assistant cannot read it, so the invariant checks that the tags it does read are sound for the requirement. A version over tags passes on the laundering list, and a version that ties authors to tags without confirmation passes on the assistant that skips the owner. It assumes actions inherit their item's author and that taint starts when mail arrives. TLC did not check how mail is tagged, steps that copy content without tags, or whether the owner reads what they confirm."

**A weak answer:** "Tainted actions need confirmation, and TLC agrees." It describes the guard, not the requirement, and cannot explain why the course checks fail for a tag-based answer.

### 16-05 check your explanation

**A good answer:** "`QTodo` is the open and leased tasks, `QFinished` the store's output, and `QWithdrawn` the cancelled tasks. Claims, expiries and refused writes change none of them, so they are stuttering steps for the queue; an accepted write is `Finish` and a cancel is `Withdraw`. The lesson's \"not done\" mapping fails here, because a cancel would withdraw a task that stays to do. The refinement depends on fencing and on cancelling only tasks nobody has leased. TLC checked two workers and two tasks; `WorkQueue!Spec` has no fairness, so this says nothing about tasks getting finished."

**A weak answer:** "I mapped the variables and Refines passed." A mapping that never moves passes too; the answer does not say why this mapping is the right one.