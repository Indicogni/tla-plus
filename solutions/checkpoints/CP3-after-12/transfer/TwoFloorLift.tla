\* SPDX-License-Identifier: MIT
\* Copyright (c) 2026 Indicogni LLC
----------------------------- MODULE TwoFloorLift -----------------------------
(* Evidence for transfer probe 2 of CP3: fairness does not change the states
   TLC explores. A lift serves two floors. People press call buttons; the
   lift closes its door, moves, and opens at a called floor. Abstracted
   away: passengers, weight, and timing. *)

Floors == {1, 2}

VARIABLES
    at,     \* the floor the lift is at
    door,   \* "open" or "closed"
    calls   \* the floors whose call button is lit

vars == << at, door, calls >>

TypeOK ==
    /\ at \in Floors
    /\ door \in {"open", "closed"}
    /\ calls \subseteq Floors

Init ==
    /\ at = 1
    /\ door = "open"
    /\ calls = {}

Press(f) ==
    /\ f \notin calls
    /\ calls' = calls \cup {f}
    /\ UNCHANGED << at, door >>

Close ==
    /\ door = "open"
    /\ door' = "closed"
    /\ UNCHANGED << at, calls >>

Move ==
    /\ door = "closed"
    /\ at' = IF at = 1 THEN 2 ELSE 1
    /\ UNCHANGED << door, calls >>

Open ==
    /\ door = "closed"
    /\ at \in calls
    /\ door' = "open"
    /\ calls' = calls \ {at}
    /\ UNCHANGED at

Next == (\E f \in Floors : Press(f)) \/ Close \/ Move \/ Open

Spec == Init /\ [][Next]_vars

\* The probe's change: strong fairness on every action of the lift, and on
\* opening at each floor separately, so that serving one floor again and
\* again does not count as serving the other.
FairSpec ==
    /\ Spec
    /\ SF_vars(Close)
    /\ SF_vars(Move)
    /\ \A f \in Floors : SF_vars(at = f /\ Open)

\* A lit call button goes dark sooner or later.
CallsAnswered == \A f \in Floors : (f \in calls) ~> (f \notin calls)

\* Witness: both buttons lit, with the lift travelling.
BothCalled == calls = Floors /\ door = "closed"
=============================================================================
