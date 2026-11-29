\* SPDX-License-Identifier: MIT
\* Copyright (c) 2026 Indicogni LLC
------------------------------ MODULE Transfer ------------------------------
(* Two transfers out of one account, running at the same time. Each transfer
   reads the balance, writes back what it read minus its amount, then credits
   its payee: three separate steps, the same three as impl/py/transfer.py.
   Abstracted away: the funds check (it never fails with these amounts), the
   payees' own balances (only the total paid out matters here), and time. *)
EXTENDS Naturals

CONSTANTS
    Start,  \* the cfgs use 100: the opening balance, enough to pay both
    Amt1,   \* the cfgs use 30: what transfer 1 sends
    Amt2    \* the cfgs use 50: what transfer 2 sends. It differs from Amt1,
            \* so a wrong final balance tells you whose write was lost.
            \* Transfer.equal.cfg uses 30 to show what happens when it doesn't.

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
