\* SPDX-License-Identifier: MIT
\* Copyright (c) 2026 Indicogni LLC
----------------------------- MODULE AirlockProps -----------------------------
(* Your properties for drill D1-twin. The grader checks them on your spec, on
   the reference spec, and on every mutant. *)
EXTENDS Airlock

\* >>> GAP g1 (drill): the flight controller's safety rules, as one state predicate.
Safety ==
    /\ ~(innerOpen /\ outerOpen)
    /\ innerOpen => pressure = "air"
    /\ outerOpen => pressure = "vacuum"
    /\ Cardinality({c \in Crew : where[c] = "airlock"}) <= Capacity
\* <<< GAP g1

\* >>> GAP g2 (drill): everyone gets outside.
Liveness == <>(\A c \in Crew : where[c] = "outside")
\* <<< GAP g2

\* For your own runs of AirlockProps.live.cfg: a witness written over the
\* variables, so that the check needs your spec to get everyone outside.
ShiftDone == \A c \in Crew : where[c] = "outside"
=============================================================================
