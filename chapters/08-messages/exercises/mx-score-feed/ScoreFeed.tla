\* SPDX-License-Identifier: MIT
\* Copyright (c) 2026 Indicogni LLC
------------------------------- MODULE ScoreFeed -------------------------------
(* A sports app's server sends score updates for one match to a phone. Each
   update carries a number; a higher number is a later score. The network is a
   set. The phone shows the update it took last. A teammate wrote the phone's
   receive step and says it "takes whichever update arrives". It abstracts
   away the scores themselves, other matches and other phones. *)
EXTENDS Naturals, FiniteSets

CONSTANT Updates    \* updates sent, numbered 1..Updates; the cfg uses 3, so
                    \* two or three of them can be in flight at once

VARIABLES
    sent,       \* updates sent so far: 1..sent are out
    inFlight,   \* updates in the network, a set
    showing     \* the update the phone shows; 0 before the first

vars == << sent, inFlight, showing >>

TypeOK ==
    /\ sent \in 0..Updates
    /\ inFlight \subseteq 1..Updates
    /\ showing \in 0..Updates

Init ==
    /\ sent = 0
    /\ inFlight = {}
    /\ showing = 0

\* The server sends the next update.
SendUpdate ==
    /\ sent < Updates
    /\ sent' = sent + 1
    /\ inFlight' = inFlight \cup {sent + 1}
    /\ UNCHANGED showing

\* The phone takes the update that arrives and shows it.
\* >>> GAP g1 (mixed): the phone takes an update out of the network and shows it. Any update in flight may be the one that arrives.
Show ==
    /\ inFlight # {}
    /\ LET u == CHOOSE x \in inFlight : TRUE IN  \* GAP
        /\ showing' = u
        /\ inFlight' = inFlight \ {u}
    /\ UNCHANGED sent
\* <<< GAP g1

\* Every update is out and shown: the last state repeats.
Finished ==
    /\ sent = Updates
    /\ inFlight = {}
    /\ UNCHANGED vars

Next ==
    \/ SendUpdate
    \/ Show
    \/ Finished

Spec == Init /\ [][Next]_vars

\* The requirement: once every update is sent and none is in flight, the phone
\* shows the final score.
ShowsFinalScore == (sent = Updates /\ inFlight = {}) => showing = Updates

\* Witnesses: three updates in flight at once, and the final score shown.
ThreeInFlight == Cardinality(inFlight) = 3
FinalShown == showing = Updates
=============================================================================
