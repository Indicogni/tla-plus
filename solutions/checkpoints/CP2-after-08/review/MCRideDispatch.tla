\* SPDX-License-Identifier: MIT
\* Copyright (c) 2026 Indicogni LLC
---------------------------- MODULE MCRideDispatch ----------------------------
(* A check on the review answer, not a lesson model. It rebuilds the agent's
   spec, with Accept as committed in the pull request, and checks over every
   behavior with two drivers that each step breaking OneDriverPerRider is an
   Accept. Only Accept puts a driver on the road, so the stale check it acts
   on is the bug, wherever in a behavior the break happens. *)
EXTENDS RideDispatch

\* Accept as the pull request has it: no check that the rider is still free.
AgentAccept(d) ==
    /\ stage[d] = "offered"
    /\ assigned' = [assigned EXCEPT ![shown[d]] = d]
    /\ stage' = [stage EXCEPT ![d] = "driving"]
    /\ UNCHANGED shown

AgentNext ==
    \/ \E d \in Drivers, r \in Riders : See(d, r)
    \/ \E d \in Drivers : AgentAccept(d)
    \/ \E d \in Drivers : DropOff(d)

AgentSpec == Init /\ [][AgentNext]_vars

\* Every step that breaks the promise is an Accept.
BreakIsAccept ==
    [][(OneDriverPerRider /\ ~OneDriverPerRider') => \E d \in Drivers : AgentAccept(d)]_vars

\* Witness: the promise really is broken in this model.
Broken == ~OneDriverPerRider
=============================================================================
