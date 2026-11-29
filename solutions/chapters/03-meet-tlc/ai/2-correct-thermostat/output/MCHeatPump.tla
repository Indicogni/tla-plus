\* SPDX-License-Identifier: MIT
\* Copyright (c) 2026 Indicogni LLC
------------------------------ MODULE MCHeatPump ------------------------------
(* Course-written evidence for ANSWER.md, not AI output. Two claims the answer
   makes are checked here. First: removing any one action from Next makes the
   pump stop for good, which TLC reports as a deadlock, so the mutation
   report's dropped-disjunct survivors are caught by the item's own deadlock
   check. Second: without fairness, "the pump eventually heats" does not hold,
   as the AI's message says. *)
EXTENDS HeatPump

NoWarmsNext ==
    \/ RoomCools
    \/ StartHeating
    \/ StopHeating

NoCoolsNext ==
    \/ RoomWarms
    \/ StartHeating
    \/ StopHeating

NoStartNext ==
    \/ RoomWarms
    \/ RoomCools
    \/ StopHeating

NoStopNext ==
    \/ RoomWarms
    \/ RoomCools
    \/ StartHeating

NoWarmsSpec == Init /\ [][NoWarmsNext]_vars
NoCoolsSpec == Init /\ [][NoCoolsNext]_vars
NoStartSpec == Init /\ [][NoStartNext]_vars
NoStopSpec == Init /\ [][NoStopNext]_vars

\* The liveness claim the message declines to make: the pump heats at some point.
EventuallyHeats == <>Heating
=============================================================================
