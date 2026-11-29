\* SPDX-License-Identifier: MIT
\* Copyright (c) 2026 Indicogni LLC
----------------------------- MODULE MCWrongFixes -----------------------------
(* Course-written evidence for REVIEW-ANSWER.md: three fixes that pass the
   teammate's two cfgs and do not fix the storefront.
   - BestSpec: the observer follows the display, best' = Rank(s), so
     NeverBackwards cannot fail; DisplayNeverBackwards still does.
   - ReplaceSpec: Emit replaces the bus instead of adding to it.
   - WaitSpec: Emit waits until the bus is empty.
   The last two never have two events in flight: NeverTwoInFlight holds,
   so the course's witness TwoInFlight is not reached. *)
EXTENDS MCOrderTracking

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

BestSpec == Init /\ [][Emit \/ \E i \in 1..Len(Flow) : BestProcess(Flow[i]) \/ Finished]_vars
ReplaceSpec == Init /\ [][ReplaceEmit \/ \E i \in 1..Len(Flow) : Process(Flow[i]) \/ Finished]_vars
WaitSpec == Init /\ [][WaitEmit \/ \E i \in 1..Len(Flow) : Process(Flow[i]) \/ Finished]_vars

NeverTwoInFlight == ~TwoInFlight
=============================================================================
