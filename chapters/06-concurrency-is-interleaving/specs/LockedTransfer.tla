\* SPDX-License-Identifier: MIT
\* Copyright (c) 2026 Indicogni LLC
---------------------------- MODULE LockedTransfer ----------------------------
(* BankTransfer's two opposite transfers, made safe from lost updates with a
   lock per account. A transfer locks the account it pays from, then the
   account it pays to, moves the money while it holds both, and unlocks
   both. One lock per step, because a lock manager grants one lock per
   call. Abstracted away: lock timeouts, the funds check, and every other
   account. *)
EXTENDS Naturals

CONSTANTS
    Start,  \* each account's opening balance; the cfgs use 10
    Amt1,   \* transfer 1 sends this from "a" to "b"; the cfgs use 3
    Amt2    \* transfer 2 sends this from "b" to "a"; the cfgs use 4

Accounts == {"a", "b"}
Transfers == {1, 2}
From == << "a", "b" >>          \* From[t] is the account transfer t debits
To == << "b", "a" >>            \* To[t] is the account transfer t credits
Amount == << Amt1, Amt2 >>      \* Amount[t] is what transfer t moves

\* The order in which transfer t takes its two locks: payer first.
First(t) == From[t]
Second(t) == To[t]

VARIABLES
    acct,  \* acct[x] is the balance of account x
    lock,  \* lock[x] is the transfer holding account x's lock, or 0 if free
    pc     \* pc[t]: "lock1", "lock2", "move", "unlock" or "done"

vars == << acct, lock, pc >>

TypeOK ==
    /\ acct \in [Accounts -> 0..(2 * Start)]
    /\ lock \in [Accounts -> Transfers \cup {0}]
    /\ pc \in [Transfers -> {"lock1", "lock2", "move", "unlock", "done"}]

Init ==
    /\ acct = [x \in Accounts |-> Start]
    /\ lock = [x \in Accounts |-> 0]
    /\ pc = [t \in Transfers |-> "lock1"]

\* Take the first lock: wait until it is free.
LockFirst(t) ==
    /\ pc[t] = "lock1"
    /\ lock[First(t)] = 0
    /\ lock' = [lock EXCEPT ![First(t)] = t]
    /\ pc' = [pc EXCEPT ![t] = "lock2"]
    /\ UNCHANGED acct

\* Take the second lock: wait until it is free.
LockSecond(t) ==
    /\ pc[t] = "lock2"
    /\ lock[Second(t)] = 0
    /\ lock' = [lock EXCEPT ![Second(t)] = t]
    /\ pc' = [pc EXCEPT ![t] = "move"]
    /\ UNCHANGED acct

\* With both locks held, nobody else can touch either balance, so the debit
\* and the credit can be one step.
Move(t) ==
    /\ pc[t] = "move"
    /\ acct' = [acct EXCEPT ![From[t]] = @ - Amount[t],
                            ![To[t]] = @ + Amount[t]]
    /\ pc' = [pc EXCEPT ![t] = "unlock"]
    /\ UNCHANGED lock

\* Release both locks.
Unlock(t) ==
    /\ pc[t] = "unlock"
    /\ lock' = [x \in Accounts |-> IF lock[x] = t THEN 0 ELSE lock[x]]
    /\ pc' = [pc EXCEPT ![t] = "done"]
    /\ UNCHANGED acct

\* Both transfers have finished; from here on nothing changes.
Finished ==
    /\ \A t \in Transfers : pc[t] = "done"
    /\ UNCHANGED vars

Next ==
    \/ \E t \in Transfers :
        \/ LockFirst(t)
        \/ LockSecond(t)
        \/ Move(t)
        \/ Unlock(t)
    \/ Finished

Spec == Init /\ [][Next]_vars

\* The bank's rule: money is neither created nor destroyed.
Conserved == acct["a"] + acct["b"] = 2 * Start

\* The claim Move rests on: a transfer at "move" or "unlock" holds both locks.
\* Conserved cannot catch a broken lock, because Move is one step.
LocksHeld ==
    \A t \in Transfers :
        pc[t] \in {"move", "unlock"} => lock[From[t]] = t /\ lock[To[t]] = t

\* Witness: both transfers have finished.
AllDone == \A t \in Transfers : pc[t] = "done"
=============================================================================
