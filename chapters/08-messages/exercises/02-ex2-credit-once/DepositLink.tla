\* SPDX-License-Identifier: MIT
\* Copyright (c) 2026 Indicogni LLC
------------------------------ MODULE DepositLink ------------------------------
(* A gift-card app sends top-ups to a ledger, one credit each. The network is
   a set, and the ledger's receive step leaves the message in it, because a
   real network can hand the same message over again. It abstracts away
   amounts, accounts, acknowledgements and retries. *)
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

\* The ledger receives top-up d and credits it. The message stays in the set.
\* >>> GAP g1 (core): the network may hand top-up d over again; credit it only the first time it arrives.
Credit(d) ==
    /\ d \in msgs
    /\ TRUE                                  \* GAP
    /\ credits' = [credits EXCEPT ![d] = @ + 1]
    /\ UNCHANGED << sent, msgs >>
\* <<< GAP g1

\* The ledger receives a top-up it has already credited, and does nothing.
\* A real ledger would acknowledge it again; this model has no acknowledgements.
IgnoreDuplicate(d) ==
    /\ d \in msgs
    /\ credits[d] > 0
    /\ UNCHANGED vars

Next ==
    \/ Send
    \/ \E d \in 1..N : Credit(d)
    \/ \E d \in 1..N : IgnoreDuplicate(d)

Spec == Init /\ [][Next]_vars

\* The requirement: no top-up is credited more than once.
NoDoubleCredit == \A d \in 1..N : credits[d] <= 1

\* Witness: every top-up credited.
AllCredited == \A d \in 1..N : credits[d] = 1
=============================================================================
