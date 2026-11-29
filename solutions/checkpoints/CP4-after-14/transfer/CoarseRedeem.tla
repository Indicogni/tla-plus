\* SPDX-License-Identifier: MIT
\* Copyright (c) 2026 Indicogni LLC
----------------------------- MODULE CoarseRedeem -----------------------------
(* Evidence for transfer probe 2, not a lesson model. Two tills redeem a
   reward against one loyalty account. Each redemption checks the balance
   and deducts the cost in one indivisible step. *)
EXTENDS Naturals, FiniteSets

CONSTANTS
    Tills,  \* the cfg uses {t1, t2}: two is the smallest number that can interleave
    Start,  \* the account's opening points; the cfg uses 5
    Cost    \* what a reward costs; the cfg uses 3, so only one reward fits

VARIABLES
    points, \* the account's balance
    till    \* each till: "ready", "redeemed" or "declined"

vars == << points, till >>

TypeOK ==
    /\ points \in Nat
    /\ till \in [Tills -> {"ready", "redeemed", "declined"}]

Init ==
    /\ points = Start
    /\ till = [t \in Tills |-> "ready"]

\* Check and deduct, as one step.
Redeem(t) ==
    /\ till[t] = "ready"
    /\ points >= Cost
    /\ points' = points - Cost
    /\ till' = [till EXCEPT ![t] = "redeemed"]

\* Not enough points: the till declines.
Decline(t) ==
    /\ till[t] = "ready"
    /\ points < Cost
    /\ till' = [till EXCEPT ![t] = "declined"]
    /\ UNCHANGED points

Next ==
    \/ \E t \in Tills : Redeem(t)
    \/ \E t \in Tills : Decline(t)

Spec == Init /\ [][Next]_vars

\* Every reward handed out was paid for, exactly.
PointsAddUp ==
    points + Cost * Cardinality({t \in Tills : till[t] = "redeemed"}) = Start

\* Witness: one till redeemed and the other declined.
OneEach ==
    /\ \E t \in Tills : till[t] = "redeemed"
    /\ \E t \in Tills : till[t] = "declined"
=============================================================================
