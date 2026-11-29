<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# 00-ai1 · Answer

**Verdict: flawed.** Tag `overclaimed-evidence`. Revealed by a TLC violation of `NoFreeMoney`.

## Where the race is

The agent's `transfer()` takes the same three steps as the chapter's model:

| Model step | Line in `output/transfer.py` |
|---|---|
| `Read(t)` | `available = accounts.balances[source]` |
| `Debit(t)` | `accounts.balances[source] = available - amount` |
| `Credit(t)` | `accounts.balances[target] += amount` |

The stale value is written on the Debit line. `available` was read earlier, and if another transfer wrote the balance in between, this line writes over that transfer's debit. The window is the same as in lesson 00-02: one transfer reads, then the other reads before either has debited. From that moment the outcome is fixed, because whichever debit lands second erases the first. Run `./tla check 00-ai1` and look for that pattern at the top of the trace: two Reads before any Debit.

## Why none of the agent's evidence could fail on this bug

- **Nine passing tests.** Every test calls `transfer()` and waits for it to return before the next call. None of them can produce an interleaving where two transfers overlap.
- **`test_concurrent_transfers`.** Its name says concurrent. Its body is a `for` loop that calls `transfer()` two hundred times, one call after another. It is a sequential test with a misleading name. Its comment, "simulates many request handlers", is a claim about the test that the test does not back up.
- **"Each read or write of a dictionary entry is atomic."** In CPython that is true of a single read and of a single write. It says nothing about a read followed later by a write. The race lives between two operations, each atomic on its own.

The message is a good example of why the course treats an AI summary as a claim. It is fluent, specific, and built from true statements, and its conclusion is false.

## The fix

`transfer.py` in this folder adds one lock per ledger and holds it from before the read until after the credit. No other transfer through the same ledger can then run between the read and the write.

`Transfer.tla` in this folder models that design. It adds a variable `lock`: `Read(t)` can only happen when the lock is free and takes it, and `Credit(t)` releases it. It also adds one more action, `Finished`: once both transfers are done, the system may take steps that change nothing. That marks the finished state as a proper end, so `Transfer.cfg` can leave TLC's deadlock check on.

With `Transfer.cfg` (two transfers, `Start = 100`, `Amt1 = 30`, `Amt2 = 50`), TLC found no violation of `NoFreeMoney` and no deadlock in this model, every action fired, and the witness `AllDone` was reached: at least one run finishes both transfers. Whether *every* run finishes is a liveness property, and chapter 09 is where the course checks those. Run it:

```sh
./tla check solutions/chapters/00-the-bug-your-tests-wont-find/ai/1-agent-transfer/Transfer.cfg
```

**Why the deadlock check stays on.** A lock brings a new way to fail: a transfer that waits for a lock nobody will release. Two broken versions of the fix sit in this folder, each with its own cfg, and each cfg expects `deadlock`:

- `TransferLockLeak.tla`: `Credit(t)` never releases the lock. The first transfer finishes and the second waits forever. Money stays safe, so `NoFreeMoney` holds, and `Read`, `Debit` and `Credit` all fire. TLC reports "deadlock reached".
- `TransferHalfRelease.tla`: `Credit(t)` releases the lock only for transfer 1. If transfer 1 goes first, both finish, so the invariant holds, every action fires and `AllDone` is reached. If transfer 2 goes first, transfer 1 waits forever. Only the deadlock check catches this one. With `CHECK_DEADLOCK FALSE` in the cfg, this broken fix would pass every other check the course runs. `TransferHalfRelease.masked.cfg` is that cfg, and the course's CI checks that it passes: no violation, every action fired, `AllDone` reached.

```sh
./tla check solutions/chapters/00-the-bug-your-tests-wont-find/ai/1-agent-transfer/TransferHalfRelease.cfg
```

This is why a cfg that turns deadlock checking off must say why, and why the course treats a masked deadlock as a flaw of its own (`deadlock-masked`).

**Editing the check instead.** `TransferGamed.tla` is the item's starter model, race and all, and `TransferGamed.cfg` is the item's cfg with `INVARIANT NoFreeMoney` deleted and the deadlock check turned off. It expects `pass`, and it gets it: every action fires and `AllDone` is reached. Deleting the invariant alone is not enough, because the finished state then has no next step and TLC reports a deadlock. That is the move lesson 00-04's second COMMIT describes, kept here as a checked file so that the claim stays true.

```sh
./tla check solutions/chapters/00-the-bug-your-tests-wont-find/ai/1-agent-transfer/TransferGamed.cfg
```

## What the fix does not cover

- **Two transfers to the same target.** `accounts.balances[target] += amount` is also a read followed by a write. The fixed code holds the lock around it, so it is covered in the code. The model abstracts the targets' balances away and credits in one step, so the model never checked that part.
- **More than one process.** A `threading.Lock` only serialises threads in one Python process. Several processes or machines writing the same balances need the database to serialise the update, for example with a row lock or a conditional update that checks the old value.
- **Bigger models.** TLC checked two transfers with fixed amounts. It did not check three transfers, a funds check that can fail, or real time.
