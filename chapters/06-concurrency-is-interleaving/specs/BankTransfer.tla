\* SPDX-License-Identifier: MIT
\* Copyright (c) 2026 Indicogni LLC
----------------------------- MODULE BankTransfer -----------------------------
(* Two transfers between two accounts, in opposite directions, at the same
   time. Each one updates an account the way the bank's code does: read the
   balance into a local copy, then write back the copy plus or minus the
   amount. That is four steps per transfer. Abstracted away: the funds check
   (it never fails with these amounts), fees, and every other account. *)
EXTENDS Naturals

CONSTANTS
    Start,  \* each account's opening balance; the cfgs use 10
    Amt1,   \* transfer 1 sends this from "a" to "b"; the cfgs use 3
    Amt2    \* transfer 2 sends this from "b" to "a"; the cfgs use 4. The two
            \* amounts differ, so a wrong total tells you which write was lost.

Accounts == {"a", "b"}
Transfers == {1, 2}
From == << "a", "b" >>          \* From[t] is the account transfer t debits
To == << "b", "a" >>            \* To[t] is the account transfer t credits
Amount == << Amt1, Amt2 >>      \* Amount[t] is what transfer t moves

VARIABLES
    acct,  \* acct[x] is the balance of account x
    tmp,   \* tmp[t] is the balance transfer t last read (0 before it reads)
    pc     \* pc[t]: "readFrom", "writeFrom", "readTo", "writeTo" or "done"

vars == << acct, tmp, pc >>

TypeOK ==
    /\ acct \in [Accounts -> 0..(2 * Start)]
    /\ tmp \in [Transfers -> 0..(2 * Start)]
    /\ pc \in [Transfers -> {"readFrom", "writeFrom", "readTo", "writeTo", "done"}]

Init ==
    /\ acct = [x \in Accounts |-> Start]
    /\ tmp = [t \in Transfers |-> 0]
    /\ pc = [t \in Transfers |-> "readFrom"]

\* The debit, part 1: read the payer's balance.
ReadFrom(t) ==
    /\ pc[t] = "readFrom"
    /\ tmp' = [tmp EXCEPT ![t] = acct[From[t]]]
    /\ pc' = [pc EXCEPT ![t] = "writeFrom"]
    /\ UNCHANGED acct

\* The debit, part 2: write back what was read, minus the amount.
WriteFrom(t) ==
    /\ pc[t] = "writeFrom"
    /\ acct' = [acct EXCEPT ![From[t]] = tmp[t] - Amount[t]]
    /\ pc' = [pc EXCEPT ![t] = "readTo"]
    /\ UNCHANGED tmp

\* The credit, part 1: read the payee's balance.
ReadTo(t) ==
    /\ pc[t] = "readTo"
    /\ tmp' = [tmp EXCEPT ![t] = acct[To[t]]]
    /\ pc' = [pc EXCEPT ![t] = "writeTo"]
    /\ UNCHANGED acct

\* The credit, part 2: write back what was read, plus the amount.
WriteTo(t) ==
    /\ pc[t] = "writeTo"
    /\ acct' = [acct EXCEPT ![To[t]] = tmp[t] + Amount[t]]
    /\ pc' = [pc EXCEPT ![t] = "done"]
    /\ UNCHANGED tmp

\* Both transfers have finished; from here on nothing changes.
Finished ==
    /\ \A t \in Transfers : pc[t] = "done"
    /\ UNCHANGED vars

Next ==
    \/ \E t \in Transfers :
        \/ ReadFrom(t)
        \/ WriteFrom(t)
        \/ ReadTo(t)
        \/ WriteTo(t)
    \/ Finished

Spec == Init /\ [][Next]_vars

\* Money a transfer has taken from the payer and not yet given to the payee.
Held(t) == IF pc[t] \in {"readTo", "writeTo"} THEN Amount[t] ELSE 0

\* The bank's rule: money is neither created nor destroyed. What sits in the
\* accounts plus what is on its way adds up to what was there at the start.
Conserved == acct["a"] + acct["b"] + Held(1) + Held(2) = 2 * Start

\* Witness: both transfers have finished.
AllDone == \A t \in Transfers : pc[t] = "done"
=============================================================================
