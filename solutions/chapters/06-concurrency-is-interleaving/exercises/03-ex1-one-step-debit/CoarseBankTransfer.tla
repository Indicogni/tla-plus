\* SPDX-License-Identifier: MIT
\* Copyright (c) 2026 Indicogni LLC
-------------------------- MODULE CoarseBankTransfer --------------------------
(* BankTransfer with coarser steps: each debit and each credit is a single
   step, as if the database changed a balance in one indivisible operation.
   Everything else is the same as in BankTransfer. Whether this is the right
   model depends on the code, not on the spec. *)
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

VARIABLES
    acct,  \* acct[x] is the balance of account x
    pc     \* pc[t]: "debit", "credit" or "done"

vars == << acct, pc >>

TypeOK ==
    /\ acct \in [Accounts -> 0..(2 * Start)]
    /\ pc \in [Transfers -> {"debit", "credit", "done"}]

Init ==
    /\ acct = [x \in Accounts |-> Start]
    /\ pc = [t \in Transfers |-> "debit"]

\* The whole debit in one step: read and write cannot be pulled apart.
\* >>> GAP g1 (warm-up): in one step, take Amount[t] out of the payer's account and move on to "credit".
Debit(t) ==
    /\ pc[t] = "debit"
    /\ acct' = [acct EXCEPT ![From[t]] = acct[From[t]] - Amount[t]]
    /\ pc' = [pc EXCEPT ![t] = "credit"]
\* <<< GAP g1

\* The whole credit in one step.
Credit(t) ==
    /\ pc[t] = "credit"
    /\ acct' = [acct EXCEPT ![To[t]] = acct[To[t]] + Amount[t]]
    /\ pc' = [pc EXCEPT ![t] = "done"]

\* Both transfers have finished; from here on nothing changes.
Finished ==
    /\ \A t \in Transfers : pc[t] = "done"
    /\ UNCHANGED vars

Next ==
    \/ \E t \in Transfers :
        \/ Debit(t)
        \/ Credit(t)
    \/ Finished

Spec == Init /\ [][Next]_vars

\* Money a transfer has taken from the payer and not yet given to the payee.
Held(t) == IF pc[t] = "credit" THEN Amount[t] ELSE 0

\* The bank's rule, as in BankTransfer.
Conserved == acct["a"] + acct["b"] + Held(1) + Held(2) = 2 * Start

\* When both transfers are done, each account has lost what it sent and
\* gained what it received. Conserved alone cannot see money that moved to
\* the wrong account.
RightBalances ==
    (\A t \in Transfers : pc[t] = "done") =>
        /\ acct["a"] = Start - Amt1 + Amt2
        /\ acct["b"] = Start - Amt2 + Amt1

\* Witness: both transfers have finished.
AllDone == \A t \in Transfers : pc[t] = "done"

\* Witness: both transfers are in flight at once, so the model really
\* interleaves them and does not run one after the other.
BothInFlight == \A t \in Transfers : pc[t] = "credit"
=============================================================================
