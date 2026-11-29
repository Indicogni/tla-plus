\* SPDX-License-Identifier: MIT
\* Copyright (c) 2026 Indicogni LLC
------------------------------ MODULE GateHidden ------------------------------
(* Hidden checks for gate 06 twin (warehouse pickers). The engine copies this file to
   GateHidden.tla and checks it against the learner's spec. *)
EXTENDS WarehousePickers

\* @lesson 06-02
HiddenTypes ==
    /\ stock \in 0..Units
    /\ picked \in 0..Units
    /\ locked \in BOOLEAN
    /\ pc \in [Pickers -> {"idle", "look", "pick", "unlock"}]

\* @lesson 06-01
NoOverpick == picked <= Units

\* @lesson 06-03
UnitsConserved == stock + picked = Units

\* @lesson 06-04
OneAtTheBin ==
    \A p, q \in Pickers : (pc[p] # "idle" /\ pc[q] # "idle") => p = q

\* @lesson 06-02
LockMatchesPc == locked = (\E p \in Pickers : pc[p] # "idle")

\* @lesson 06-01
ShelfEmptySeen == stock = 0 /\ picked = Units

\* @lesson 06-05
LookedAfterEmpty == stock = 0 /\ \E p \in Pickers : pc[p] = "look"

\* @lesson 06-04
OtherWaits == \E p, q \in Pickers : p # q /\ pc[p] = "pick" /\ pc[q] = "idle" /\ locked
=============================================================================
