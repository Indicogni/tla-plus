\* SPDX-License-Identifier: MIT
\* Copyright (c) 2026 Indicogni LLC
----------------------------- MODULE MCWrongFixes -----------------------------
(* Course-written evidence for REVIEW-ANSWER.md: four fixes that pass the
   teammate's two cfgs and do not fix the storefront. Each keeps the
   teammate's display, TeammateProcess, except where it says otherwise.
   - BestSpec: the observer follows the display, best' = Rank(s), so
     NeverBackwards cannot fail; DisplayNeverBackwards still does.
   - ReplaceSpec: Emit replaces the bus instead of adding to it.
   - WaitSpec: Emit waits until the bus is empty.
   - OldestFirstSpec: the storefront processes only the oldest status on the
     bus, which reads the network instead of handling what arrives.
   ReplaceSpec and WaitSpec never have two events in flight: NeverTwoInFlight
   holds, so the course's witness TwoInFlight is not reached. OldestFirstSpec
   never shows a status while an older one is in flight: NeverStaleInFlight
   holds, so the course's witness StaleInFlight is not reached. *)
EXTENDS MCOrderTracking

\* The teammate's Process: it shows whatever it processed last. (This
\* folder's OrderTracking holds the fixed Process.)
TeammateProcess(s) ==
    /\ s \in bus
    /\ bus' = bus \ {s}
    /\ shown' = s
    /\ best' = IF Rank(s) > best THEN Rank(s) ELSE best
    /\ UNCHANGED emitted

\* The teammate's Process, with the observer made to follow the display.
BestProcess(s) ==
    /\ s \in bus
    /\ bus' = bus \ {s}
    /\ shown' = s
    /\ best' = Rank(s)
    /\ UNCHANGED emitted

ReplaceEmit ==
    /\ emitted < Len(Flow)
    /\ emitted' = emitted + 1
    /\ bus' = {Flow[emitted + 1]}
    /\ UNCHANGED << shown, best >>

WaitEmit ==
    /\ bus = {}
    /\ Emit

\* The teammate's Process, allowed only for the oldest status on the bus.
OldestFirstProcess(s) ==
    /\ \A t \in bus : Rank(s) <= Rank(t)
    /\ TeammateProcess(s)

BestSpec == Init /\ [][Emit \/ \E i \in 1..Len(Flow) : BestProcess(Flow[i]) \/ Finished]_vars
ReplaceSpec == Init /\ [][ReplaceEmit \/ \E i \in 1..Len(Flow) : TeammateProcess(Flow[i]) \/ Finished]_vars
WaitSpec == Init /\ [][WaitEmit \/ \E i \in 1..Len(Flow) : TeammateProcess(Flow[i]) \/ Finished]_vars
OldestFirstSpec == Init /\ [][Emit \/ \E i \in 1..Len(Flow) : OldestFirstProcess(Flow[i]) \/ Finished]_vars

NeverTwoInFlight == ~TwoInFlight
NeverStaleInFlight == ~StaleInFlight
=============================================================================
