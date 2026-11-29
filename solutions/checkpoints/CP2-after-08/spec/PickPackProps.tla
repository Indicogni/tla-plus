\* SPDX-License-Identifier: MIT
\* Copyright (c) 2026 Indicogni LLC
---------------------------- MODULE PickPackProps ----------------------------
(* Your property for the pick-and-pack warehouse. The grader checks Safety
   on the reference spec and on every mutant. PickPackProps.cfg checks it on
   your own spec, with three orders. *)
EXTENDS PickPack

\* >>> GAP g1 (checkpoint): every picked order took exactly one item off the shelf and no item left for any other reason, a picked order is never dropped, and nothing ships before it is packed. State it in terms of the variables.
Safety ==
    /\ stock + Cardinality({o \in Orders : picker[o] # NoOne}) = Cardinality(Orders)
    /\ \A o \in Orders : picker[o] # NoOne =>
           \/ holding[picker[o]] = o
           \/ [type |-> "packed", order |-> o, by |-> picker[o]] \in net
    /\ \A o \in Orders : status[o] = "shipped" =>
           \E p \in Pickers : [type |-> "packed", order |-> o, by |-> p] \in net
\* <<< GAP g1
=============================================================================
