\* SPDX-License-Identifier: MIT
\* Copyright (c) 2026 Indicogni LLC
---------------------------- MODULE SharedBudget ----------------------------
(* Worker agents share one budget of model calls. Before a call, a worker
   reserves a unit; the call spends the reservation; a cancelled task hands
   its reservation back. It abstracts away what the calls do, their cost in
   tokens, and time. *)
EXTENDS Naturals, FiniteSets

CONSTANTS
    Workers,    \* worker agents; the cfg uses {w1, w2}, model values
    Budget      \* model calls the team may make in total; the cfg uses 3, so
                \* both workers can spend and one of them twice

VARIABLES
    spent,      \* calls made so far, by anyone
    holding,    \* holding[w]: TRUE while w holds a reserved unit
    used        \* used[w]: calls w has made

vars == << spent, holding, used >>

\* Units reserved and not yet spent.
Held == Cardinality({w \in Workers : holding[w]})

\* >>> GAP g1 (stretch): the type of every variable.
TypeOK == TRUE                              \* GAP
\* <<< GAP g1

\* >>> GAP g2 (stretch): nothing spent, reserved or used.
Init == FALSE                               \* GAP
\* <<< GAP g2

\* >>> GAP g3 (stretch): an idle worker reserves one unit, only if a unit is neither spent nor reserved.
Reserve(w) ==
    /\ FALSE                                 \* GAP
    /\ UNCHANGED vars
\* <<< GAP g3

\* >>> GAP g4 (stretch): a worker makes its model call, spending its reservation.
Spend(w) ==
    /\ FALSE                                 \* GAP
    /\ UNCHANGED vars
\* <<< GAP g4

\* >>> GAP g5 (stretch): a worker's task is cancelled; it hands its reservation back unspent.
Cancel(w) ==
    /\ FALSE                                 \* GAP
    /\ UNCHANGED vars
\* <<< GAP g5

\* >>> GAP g6 (stretch): the budget is spent and nobody holds a unit; nothing else happens.
Halt ==
    /\ FALSE                                 \* GAP
    /\ UNCHANGED vars
\* <<< GAP g6

Next ==
    \/ \E w \in Workers : Reserve(w)
    \/ \E w \in Workers : Spend(w)
    \/ \E w \in Workers : Cancel(w)
    \/ Halt

Spec == Init /\ [][Next]_vars

\* >>> GAP g7 (stretch): the team never spends more than its budget, and never promises more than is left.
NeverOverspent == TRUE                      \* GAP
\* <<< GAP g7

\* Witnesses, supplied: the whole budget is spent, and by both workers.
BudgetUsedUp == spent = Budget
EachWorkerSpent == \A w \in Workers : used[w] > 0
=============================================================================
