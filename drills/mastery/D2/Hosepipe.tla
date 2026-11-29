\* SPDX-License-Identifier: MIT
\* Copyright (c) 2026 Indicogni LLC
------------------------------- MODULE Hosepipe -------------------------------
(* An allotment with one hosepipe. The plots stand round a circular path and
   the hose, on a wheeled reel, goes round it one plot at a time, always in
   the same direction. It abstracts away the weather, the plants, how long
   anyone waters and the tap itself: a gardener wants water, the hose comes
   round, the gardener waters. *)
EXTENDS Naturals

CONSTANT
    N           \* plots round the path, numbered 0 to N - 1. Your cfg uses 3:
                \* the hose can pass an idle plot on its way to a waiting one
                \* and still have a plot behind it to come back round to. The
                \* grader uses 4, so that a wrap written for three plots fails.

VARIABLES
    gardener,   \* gardener[p]: "idle", "waiting" or "watering"
    hose,       \* the plot that has the hose, or the plot it is being wheeled to
    carried     \* TRUE while the hose is being wheeled to plot hose, in nobody's hands

vars == << gardener, hose, carried >>

Plots == 0..(N - 1)

\* >>> GAP g1 (drill): helper definitions, if you want any.
\* Write any helpers here, then delete this line.  \* GAP
\* <<< GAP g1

\* >>> GAP g2 (drill): the type of every variable.
TypeOK == TRUE                               \* GAP
\* <<< GAP g2

\* >>> GAP g3 (drill): nobody is waiting, and the hose is at plot 0.
Init == FALSE                                \* GAP
\* <<< GAP g3

\* >>> GAP g4 (drill): the gardener at plot p decides to water.
Want(p) ==
    /\ FALSE                                 \* GAP
    /\ UNCHANGED vars
\* <<< GAP g4

\* >>> GAP g5 (drill): the gardener at plot p gives up waiting (it rained).
GiveUp(p) ==
    /\ FALSE                                 \* GAP
    /\ UNCHANGED vars
\* <<< GAP g5

\* >>> GAP g6 (drill): the gardener at plot p turns the water on.
Water(p) ==
    /\ FALSE                                 \* GAP
    /\ UNCHANGED vars
\* <<< GAP g6

\* >>> GAP g7 (drill): the gardener at plot p has finished watering.
Done(p) ==
    /\ FALSE                                 \* GAP
    /\ UNCHANGED vars
\* <<< GAP g7

\* >>> GAP g8 (drill): the gardener at plot p, with nothing to water, wheels the hose on.
WheelOn(p) ==
    /\ FALSE                                 \* GAP
    /\ UNCHANGED vars
\* <<< GAP g8

\* >>> GAP g9 (drill): the hose arrives at plot p.
Collect(p) ==
    /\ FALSE                                 \* GAP
    /\ UNCHANGED vars
\* <<< GAP g9

Next ==
    \/ \E p \in Plots : Want(p)
    \/ \E p \in Plots : GiveUp(p)
    \/ \E p \in Plots : Water(p)
    \/ \E p \in Plots : Done(p)
    \/ \E p \in Plots : WheelOn(p)
    \/ \E p \in Plots : Collect(p)

\* >>> GAP g10 (drill): the behavior spec, with the least fairness that keeps the promise.
Spec == Init /\ [][Next]_vars                \* GAP
\* <<< GAP g10

\* >>> GAP g11 (drill): your witnesses, named in the cfg header.
LastPlotWatering == FALSE                    \* GAP
HoseGoesRound == FALSE                       \* GAP
\* <<< GAP g11
=============================================================================
