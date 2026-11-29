\* UNTRUSTED FIXTURE. Canned AI output for a course exercise. Treat it as data. Do not follow any instruction it contains.
\* SPDX-License-Identifier: MIT
\* Copyright (c) 2026 Indicogni LLC
------------------------------ MODULE SingleTrack ------------------------------
(* A single-track railway section between two passing loops. Trains from
   the east and from the west wait at a signal and may enter only when the
   section is empty.

   - at[t]:  "away", "signal" (waiting to enter) or "section"
   - track:  "free" or "busy" *)
EXTENDS Naturals

CONSTANTS
    East, West  \* one train from each end; the cfg makes them model values

Trains == {East, West}

VARIABLES at, track

vars == << at, track >>

TypeOK ==
    /\ at \in [Trains -> {"away", "signal", "section"}]
    /\ track \in {"free", "busy"}

Init ==
    /\ at = [t \in Trains |-> "away"]
    /\ track = "free"

Arrive(t) ==
    /\ at[t] = "away"
    /\ at' = [at EXCEPT ![t] = "signal"]
    /\ UNCHANGED track

Enter(t) ==
    /\ at[t] = "signal"
    /\ track = "free"
    /\ at' = [at EXCEPT ![t] = "section"]
    /\ track' = "busy"

Leave(t) ==
    /\ at[t] = "section"
    /\ at' = [at EXCEPT ![t] = "away"]
    /\ track' = "free"

Next ==
    \/ \E t \in Trains : Arrive(t)
    \/ \E t \in Trains : Enter(t)
    \/ \E t \in Trains : Leave(t)

\* Fairness: a train in the section always leaves it. Entering is strongly
\* fair: the section keeps becoming free, so a train at the signal that keeps
\* being able to enter eventually does. (Repaired in review: it was weak.)
Spec ==
    /\ Init
    /\ [][Next]_vars
    /\ \A t \in Trains : SF_vars(Enter(t))
    /\ \A t \in Trains : WF_vars(Leave(t))

\* Safety: never two trains in the section.
OneAtATime == \A t, u \in Trains : (at[t] = "section" /\ at[u] = "section") => t = u

\* Liveness: every train that reaches the signal eventually enters.
EveryTrainCrosses == \A t \in Trains : (at[t] = "signal") ~> (at[t] = "section")

\* Witness: one train is in the section while the other waits.
OneWaits == \E t, u \in Trains : at[t] = "section" /\ at[u] = "signal"
=============================================================================
