\* SPDX-License-Identifier: MIT
\* Copyright (c) 2026 Indicogni LLC
------------------------- MODULE TransferGamed -----------------------------
(* The item's starter model, unchanged and unfixed: the race is still here.
   It exists to show what "editing the check" buys. TransferGamed.cfg is the
   item's Transfer.cfg with INVARIANT NoFreeMoney deleted and deadlock
   checking turned off, and with those two edits the unfixed model passes,
   reaches AllDone and fires every action. Nothing in the run looks at the
   money any more. *)
EXTENDS Naturals

CONSTANTS
    Start,  \* the cfg uses 100: the opening balance, enough to pay both
    Amt1,   \* the cfg uses 30: what transfer 1 sends
    Amt2    \* the cfg uses 50: what transfer 2 sends. It differs from Amt1,
            \* so a wrong final balance tells you whose write was lost.

Transfers == {1, 2}

Amount == << Amt1, Amt2 >>      \* Amount[t] is what transfer t sends

VARIABLES
    balance,  \* the account both transfers draw from
    paid,     \* the total credited to the payees so far
    pc,       \* pc[t] is transfer t's next step: "read", "debit", "credit" or "done"
    seen      \* seen[t] is the balance transfer t read (0 until it reads)

vars == << balance, paid, pc, seen >>

TypeOK ==
    /\ balance \in 0..Start
    /\ paid \in 0..(Amt1 + Amt2)
    /\ pc \in [Transfers -> {"read", "debit", "credit", "done"}]
    /\ seen \in [Transfers -> 0..Start]

Init ==
    /\ balance = Start
    /\ paid = 0
    /\ pc = [t \in Transfers |-> "read"]
    /\ seen = [t \in Transfers |-> 0]

\* Step 1: copy the balance into the transfer's own local variable.
Read(t) ==
    /\ pc[t] = "read"
    /\ seen' = [seen EXCEPT ![t] = balance]
    /\ pc' = [pc EXCEPT ![t] = "debit"]
    /\ UNCHANGED << balance, paid >>

\* Step 2: write back the copy minus the amount. The new balance comes from
\* seen[t], not from balance: the code computes it from its local copy.
Debit(t) ==
    /\ pc[t] = "debit"
    /\ balance' = seen[t] - Amount[t]
    /\ pc' = [pc EXCEPT ![t] = "credit"]
    /\ UNCHANGED << paid, seen >>

\* Step 3: pay the payee.
Credit(t) ==
    /\ pc[t] = "credit"
    /\ paid' = paid + Amount[t]
    /\ pc' = [pc EXCEPT ![t] = "done"]
    /\ UNCHANGED << balance, seen >>

Next ==
    \E t \in Transfers :
        \/ Read(t)
        \/ Debit(t)
        \/ Credit(t)

Spec == Init /\ [][Next]_vars

\* The bank's view: what is left plus what was paid out can never be more
\* than what was there to begin with.
NoFreeMoney == balance + paid <= Start

AllDone == \A t \in Transfers : pc[t] = "done"

\* Both transfers finished, and the balance is not what arithmetic says.
LostUpdate == AllDone /\ balance # Start - Amt1 - Amt2
=============================================================================
