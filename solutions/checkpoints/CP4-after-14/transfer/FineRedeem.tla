\* SPDX-License-Identifier: MIT
\* Copyright (c) 2026 Indicogni LLC
------------------------------ MODULE FineRedeem ------------------------------
(* Evidence for transfer probe 2, not a lesson model. The same two tills,
   written the way the till software works: one call reads the balance, a
   second call writes back the balance it read minus the cost. *)
EXTENDS Naturals, FiniteSets

CONSTANTS
    Tills,  \* the cfg uses {t1, t2}: two is the smallest number that can interleave
    Start,  \* the account's opening points; the cfg uses 5
    Cost    \* what a reward costs; the cfg uses 3, so only one reward fits

VARIABLES
    points, \* the account's balance
    till,   \* each till: "ready", "read", "redeemed" or "declined"
    seen    \* the balance each till read

vars == << points, till, seen >>

TypeOK ==
    /\ points \in Nat
    /\ till \in [Tills -> {"ready", "read", "redeemed", "declined"}]
    /\ seen \in [Tills -> Nat]

Init ==
    /\ points = Start
    /\ till = [t \in Tills |-> "ready"]
    /\ seen = [t \in Tills |-> 0]

\* First call: read the balance.
Read(t) ==
    /\ till[t] = "ready"
    /\ seen' = [seen EXCEPT ![t] = points]
    /\ till' = [till EXCEPT ![t] = "read"]
    /\ UNCHANGED points

\* Second call: if the balance read was enough, write it back minus the cost.
Deduct(t) ==
    /\ till[t] = "read"
    /\ seen[t] >= Cost
    /\ points' = seen[t] - Cost
    /\ till' = [till EXCEPT ![t] = "redeemed"]
    /\ UNCHANGED seen

Decline(t) ==
    /\ till[t] = "read"
    /\ seen[t] < Cost
    /\ till' = [till EXCEPT ![t] = "declined"]
    /\ UNCHANGED << points, seen >>

Next ==
    \/ \E t \in Tills : Read(t)
    \/ \E t \in Tills : Deduct(t)
    \/ \E t \in Tills : Decline(t)

Spec == Init /\ [][Next]_vars

\* Every reward handed out was paid for, exactly.
PointsAddUp ==
    points + Cost * Cardinality({t \in Tills : till[t] = "redeemed"}) = Start
=============================================================================
