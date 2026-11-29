\* SPDX-License-Identifier: MIT
\* Copyright (c) 2026 Indicogni LLC
------------------------------ MODULE DepositLink ------------------------------
(* A gift-card app sends top-ups to a ledger, one credit each. The network is
   a set. As delivered, the ledger's receive step takes the message out of
   the set, so no top-up can arrive twice; gap g1 is where that changes. It
   abstracts away amounts,
   accounts, acknowledgements and retries. *)
EXTENDS Naturals

CONSTANT N  \* top-ups sent, numbered 1..N; the cfg uses 2, so the ledger
            \* can see a second top-up while the first one is still in flight

VARIABLES
    sent,     \* top-ups sent so far: 1..sent are out
    msgs,     \* top-ups in flight: the network, a set
    credits   \* credits[d]: how many times the ledger credited top-up d

vars == << sent, msgs, credits >>

TypeOK ==
    /\ sent \in 0..N
    /\ msgs \subseteq 1..N
    /\ credits \in [1..N -> Nat]

Init ==
    /\ sent = 0
    /\ msgs = {}
    /\ credits = [d \in 1..N |-> 0]

\* The app sends the next top-up.
Send ==
    /\ sent < N
    /\ sent' = sent + 1
    /\ msgs' = msgs \cup {sent + 1}
    /\ UNCHANGED credits

\* The ledger receives top-up d and credits it.
Credit(d) ==
    /\ d \in msgs
    /\ credits' = [credits EXCEPT ![d] = @ + 1]
\* >>> GAP g1 (warm-up): a real network may hand the same top-up over again: leave the message in the set.
    /\ msgs' = msgs \ {d}                    \* GAP
\* <<< GAP g1
    /\ UNCHANGED sent

\* Every top-up is out and nothing is in flight: the last state repeats.
Finished ==
    /\ sent = N
    /\ msgs = {}
    /\ UNCHANGED vars

Next ==
    \/ Send
    \/ \E d \in 1..N : Credit(d)
    \/ Finished

Spec == Init /\ [][Next]_vars

\* Only top-ups the app has sent are ever in flight.
OnlySent == msgs \subseteq 1..sent

\* The requirement: no top-up is credited more than once.
NoDoubleCredit == \A d \in 1..N : credits[d] <= 1

\* Witness: every top-up credited.
AllCredited == \A d \in 1..N : credits[d] = 1
=============================================================================
