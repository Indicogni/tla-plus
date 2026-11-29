\* SPDX-License-Identifier: MIT
\* Copyright (c) 2026 Indicogni LLC
------------------------ MODULE TransferHalfRelease ------------------------
(* A broken version of the fix, kept to show which check catches it: Credit
   releases the lock only for transfer 1. Everything else is the same as
   Transfer.tla in this folder. If transfer 1 goes first, both finish, so
   the AllDone witness is reached, NoFreeMoney holds and every action fires.
   If transfer 2 goes first, transfer 1 waits forever. Only the checks for a
   stuck transfer see it: NotStuck, and TLC's deadlock check. *)
EXTENDS Naturals

CONSTANTS
    Start,  \* the cfg uses 100: the opening balance, enough to pay both
    Amt1,   \* the cfg uses 30: what transfer 1 sends
    Amt2    \* the cfg uses 50: what transfer 2 sends. It differs from Amt1,
            \* so a wrong final balance tells you whose write was lost.

Transfers == {1, 2}

Amount == << Amt1, Amt2 >>      \* Amount[t] is what transfer t sends

Free == 0                       \* the value of lock when nobody holds it

VARIABLES
    balance,  \* the account both transfers draw from
    paid,     \* the total credited to the payees so far
    pc,       \* pc[t] is transfer t's next step: "read", "debit", "credit" or "done"
    seen,     \* seen[t] is the balance transfer t read (0 until it reads)
    lock      \* the transfer holding the ledger's lock, or Free

vars == << balance, paid, pc, seen, lock >>

TypeOK ==
    /\ balance \in 0..Start
    /\ paid \in 0..(Amt1 + Amt2)
    /\ pc \in [Transfers -> {"read", "debit", "credit", "done"}]
    /\ seen \in [Transfers -> 0..Start]
    /\ lock \in Transfers \cup {Free}

Init ==
    /\ balance = Start
    /\ paid = 0
    /\ pc = [t \in Transfers |-> "read"]
    /\ seen = [t \in Transfers |-> 0]
    /\ lock = Free

\* Both transfers have finished.
AllDone == \A t \in Transfers : pc[t] = "done"

\* Step 1: take the lock, then copy the balance. Both happen in one step,
\* because nobody else can touch the balance while the lock is held.
Read(t) ==
    /\ pc[t] = "read"
    /\ lock = Free
    /\ lock' = t
    /\ seen' = [seen EXCEPT ![t] = balance]
    /\ pc' = [pc EXCEPT ![t] = "debit"]
    /\ UNCHANGED << balance, paid >>

\* Step 2: write back the copy minus the amount, still holding the lock.
Debit(t) ==
    /\ pc[t] = "debit"
    /\ balance' = seen[t] - Amount[t]
    /\ pc' = [pc EXCEPT ![t] = "credit"]
    /\ UNCHANGED << paid, seen, lock >>

\* Step 3: pay the payee and release the lock, for transfer 1 only (the bug).
Credit(t) ==
    /\ pc[t] = "credit"
    /\ paid' = paid + Amount[t]
    /\ pc' = [pc EXCEPT ![t] = "done"]
    /\ lock' = IF t = 1 THEN Free ELSE lock     \* the bug: only transfer 1 releases
    /\ UNCHANGED << balance, seen >>

\* Once both transfers are done, the system may keep stepping without
\* changing anything. This says the finished state is a proper end, so TLC
\* can keep its deadlock check on: any other state with no next step, such
\* as a transfer waiting for a lock nobody will release, is still reported.
Finished ==
    /\ AllDone
    /\ UNCHANGED vars

Next ==
    \/ \E t \in Transfers :
        \/ Read(t)
        \/ Debit(t)
        \/ Credit(t)
    \/ Finished

Spec == Init /\ [][Next]_vars

\* The bank's view: what is left plus what was paid out can never be more
\* than what was there to begin with.
NoFreeMoney == balance + paid <= Start

\* Once both transfers are done, each took effect exactly once: the balance
\* is down by both amounts and both payees were paid. NoFreeMoney alone
\* passes a fix that pays nobody, or one that drops a transfer.
BothApplied ==
    AllDone => /\ balance = Start - Amt1 - Amt2
               /\ paid = Amt1 + Amt2

\* No transfer is ever stuck: while some transfer is not done, a step that
\* changes something can still happen. ENABLED A means that A can take a step
\* from the current state, and <<Next>>_vars is a Next step that changes at
\* least one variable; chapters 06 and 10 explain both. TLC's deadlock check
\* asks nearly the same question, but it counts a step that changes nothing
\* as a step. A do-nothing step that is not limited to finished states would hide
\* a stuck transfer from the deadlock check. It cannot hide one from NotStuck.
NotStuck == ~AllDone => ENABLED <<Next>>_vars
=============================================================================
