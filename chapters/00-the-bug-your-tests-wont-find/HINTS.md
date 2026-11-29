<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# Hints: 00 · The bug your tests won't find

Chapter 00 has no TLA+ exercises. Its practice tasks sit in the lessons, with answers behind folds. This file has the hints for the AI item and a model answer to each lesson's EXPLAIN IT prompts. You grade your own notes against them.

### 00-ai1 hint 1

Put `output/transfer.py` next to `Transfer.tla` and look for the line that copies the balance into a local variable. Every later use of that variable is a use of an old value.

### 00-ai1 hint 2

For each piece of evidence in `MESSAGE.md`, imagine the bug is real and ask whether that piece of evidence would come out differently. Start with `test_concurrent_transfers`: read its body, not its name.

### 00-ai1 hint 3

The stale value is written on the line that sets the source balance from `available`. Each dictionary read and each dictionary write is atomic on its own, but the race sits between a read and a later write. A fix has to stop a write that is based on a stale read: either no other transfer runs between the read and the write (a lock), or the write fails and is retried when the balance has changed since the read (a conditional update).

### 00-01 check your explanation

**A good answer:** "The balance can end at 70 because both transfers read 100 before either wrote. T2 wrote 50, then T1 wrote 70, computed from its old copy, and T2's debit vanished. This depends on the two threads really overlapping; if every call ran to completion first, it could not happen. TLC explored a model of the code, not the Python itself: the lab's tree comes from `Transfer.tla`, and matching its three steps to the code is my claim."

**A weak answer:** "Because of a race condition." It names the category without saying which two steps race, what value is lost, or what has to be true for it to happen.

### 00-02 check your explanation

**A good answer:** "Most interleavings are bad because the only condition is that both reads come before either debit, and more than half of the orders meet it. The bug is still rare in real runs because the orders do not happen equally often: on one core or several, the other thread must read inside the short gap between this thread's read and write. TLC visited every reachable state of one model with two transfers and fixed amounts, which covers every interleaving of that model, because each interleaving passes only through reachable states. It did not say how likely any of them is."

**A weak answer:** "TLC tries every possibility, so it finds bugs that tests miss." It is true but gives no reason why tests miss this bug, and it leaves out the bounds of the model, which are what the claim depends on.

### 00-03 check your explanation

**A good answer:** "The trace shows both transfers reading 100 before either writes. Then one writes its result and the other writes over it, computed from its own old copy, and one payee is paid. At that point the account plus the payments come to more than 100, so `NoFreeMoney` fails, and TLC stops there; the other payee is never reached. In the model, a Debit that subtracted from the current `balance` would make the read and the write one indivisible step, and the bad state would not be reachable. The Python cannot get that by rewriting the line: `ledger.set_balance(src, ledger.balance(src) - amount)` is still a read and a later write, so the code needs a lock or a conditional update. TLC checked the model, not `transfer.py`, and only for two transfers with these amounts." <!-- lint-allow: number reason=100 is the opening balance the cfgs give Start (Transfer.tla), a constant, not a result -->

**A weak answer:** "TLC found a violation of NoFreeMoney in the trace." It repeats the verdict without walking through the steps, and it says nothing about what TLC did not check.

### 00-04 check your explanation

**A good answer:** "The agent's concurrency test calls `transfer()` two hundred times in a loop, one call after another, so two calls never overlap and the race cannot show. Its other evidence, that dictionary operations are atomic, is true of each operation but not of a read followed by a write. TLC, checking a model of the same three steps, found the violation. That model is the course's reading of the agent's code; the Python itself was never run under TLC, and same-target credits were abstracted away."

**A weak answer:** "AI code can be wrong, so you should always test it." The agent did test it. The answer misses why these particular tests could not fail on this bug.
