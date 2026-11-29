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
                \* grader uses 4, so that the wrap is not a special case.

VARIABLES
    gardener,   \* gardener[p]: "idle", "waiting" or "watering"
    hose,       \* the plot that has the hose, or the plot it is being wheeled to
    carried     \* TRUE while the hose is being wheeled to plot hose, in nobody's hands

vars == << gardener, hose, carried >>

Plots == 0..(N - 1)

\* >>> GAP g1 (drill): helper definitions, if you want any.
\* The next plot round the path from plot p: the hose always goes this way.
NextPlot(p) == (p + 1) % N
\* <<< GAP g1

\* >>> GAP g2 (drill): the type of every variable.
TypeOK ==
    /\ gardener \in [Plots -> {"idle", "waiting", "watering"}]
    /\ hose \in Plots
    /\ carried \in BOOLEAN
\* <<< GAP g2

\* >>> GAP g3 (drill): nobody is waiting, and the hose is at plot 0.
Init ==
    /\ gardener = [p \in Plots |-> "idle"]
    /\ hose = 0
    /\ carried = FALSE
\* <<< GAP g3

\* >>> GAP g4 (drill): the gardener at plot p decides to water.
Want(p) ==
    /\ gardener[p] = "idle"
    /\ gardener' = [gardener EXCEPT ![p] = "waiting"]
    /\ UNCHANGED << hose, carried >>
\* <<< GAP g4

\* >>> GAP g5 (drill): the gardener at plot p gives up waiting (it rained).
\* Only while the hose is not at p: with the hose there, a waiting gardener waters.
GiveUp(p) ==
    /\ gardener[p] = "waiting"
    /\ ~(hose = p /\ ~carried)
    /\ gardener' = [gardener EXCEPT ![p] = "idle"]
    /\ UNCHANGED << hose, carried >>
\* <<< GAP g5

\* >>> GAP g6 (drill): the gardener at plot p turns the water on.
Water(p) ==
    /\ gardener[p] = "waiting"
    /\ hose = p
    /\ ~carried
    /\ gardener' = [gardener EXCEPT ![p] = "watering"]
    /\ UNCHANGED << hose, carried >>
\* <<< GAP g6

\* >>> GAP g7 (drill): the gardener at plot p has finished watering.
\* Finishing and wheeling on are one step, so nobody keeps the hose.
Done(p) ==
    /\ gardener[p] = "watering"
    /\ gardener' = [gardener EXCEPT ![p] = "idle"]
    /\ hose' = NextPlot(p)
    /\ carried' = TRUE
\* <<< GAP g7

\* >>> GAP g8 (drill): the gardener at plot p, with nothing to water, wheels the hose on.
WheelOn(p) ==
    /\ hose = p
    /\ ~carried
    /\ (gardener[p] = "idle" \/ (p = N - 1 /\ gardener[p] = "waiting"))
    /\ hose' = NextPlot(p)
    /\ carried' = TRUE
    /\ UNCHANGED gardener
\* <<< GAP g8

\* >>> GAP g9 (drill): the hose arrives at plot p.
Collect(p) ==
    /\ hose = p
    /\ carried
    /\ carried' = FALSE
    /\ UNCHANGED << gardener, hose >>
\* <<< GAP g9

Next ==
    \/ \E p \in Plots : Want(p)
    \/ \E p \in Plots : GiveUp(p)
    \/ \E p \in Plots : Water(p)
    \/ \E p \in Plots : Done(p)
    \/ \E p \in Plots : WheelOn(p)
    \/ \E p \in Plots : Collect(p)

\* >>> GAP g10 (drill): the behavior spec, with the least fairness that keeps the promise.
\* Nobody owes the allotment a wish to water or a change of plan, so Want
\* and GiveUp get no fairness. The rest is routine: a gardener with nothing
\* to water wheels the hose on, the next one collects it, a waiting gardener
\* with the hose waters, and watering ends (the society's time limit).
\* WF_vars(Next) would not do: a gardener far from the hose can want and
\* give up for ever, and those steps alone keep Next busy while the hose
\* stands still.
Spec ==
    /\ Init
    /\ [][Next]_vars
    /\ \A p \in Plots : WF_vars(WheelOn(p))
    /\ \A p \in Plots : WF_vars(Collect(p))
    /\ \A p \in Plots : WF_vars(Water(p))
    /\ \A p \in Plots : WF_vars(Done(p))
\* <<< GAP g10

\* >>> GAP g11 (drill): your witnesses, named in the cfg header.
LastPlotWatering == gardener[N - 1] = "watering"
HoseGoesRound == carried /\ hose = 0
\* <<< GAP g11
=============================================================================
