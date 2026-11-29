\* SPDX-License-Identifier: MIT
\* Copyright (c) 2026 Indicogni LLC
------------------------------- MODULE Elevator -------------------------------
(* One lift car serving floors 1..Top. People press call buttons; the car
   sweeps in one direction while there are calls ahead of it, stops at every
   called floor it reaches, and turns round only when nothing is left ahead.
   It abstracts away speed, door timers, weight and the buttons inside the
   car. Nobody holds the door: a button pressed on the floor where the car
   stands is left out of the model (see the comment on Call). *)
EXTENDS Naturals

CONSTANT Top    \* the highest floor; the cfg uses 3, the smallest building
                \* with a floor that the car passes on its way between two others

Floors == 1..Top

VARIABLES
    floor,  \* where the car is
    dir,    \* "up" or "down": the direction of the current sweep
    door,   \* "open" or "closed"
    calls   \* the set of floors with a call waiting

vars == << floor, dir, door, calls >>

TypeOK ==
    /\ floor \in Floors
    /\ dir \in {"up", "down"}
    /\ door \in {"open", "closed"}
    /\ calls \subseteq Floors

Init ==
    /\ floor = 1
    /\ dir = "up"
    /\ door = "closed"
    /\ calls = {}

Ahead == IF dir = "up" THEN {f \in calls : f > floor} ELSE {f \in calls : f < floor}

\* Someone presses the call button on floor f. Nothing forces anyone to press
\* anything. A press on the car's own floor is left out: a person who keeps
\* pressing there can hold the car forever, and this model is not about that.
Call(f) ==
    /\ f \notin calls
    /\ f # floor
    /\ calls' = calls \cup {f}
    /\ UNCHANGED << floor, dir, door >>

\* The car moves one floor along its sweep, but never past a called floor.
Move ==
    /\ door = "closed"
    /\ floor \notin calls
    /\ Ahead # {}
    /\ floor' = IF dir = "up" THEN floor + 1 ELSE floor - 1
    /\ UNCHANGED << dir, door, calls >>

\* Nothing ahead, something behind: the sweep turns round.
Turn ==
    /\ door = "closed"
    /\ floor \notin calls
    /\ Ahead = {}
    /\ calls # {}
    /\ dir' = IF dir = "up" THEN "down" ELSE "up"
    /\ UNCHANGED << floor, door, calls >>

\* At a called floor the car opens its door, which answers the call.
Open ==
    /\ door = "closed"
    /\ floor \in calls
    /\ door' = "open"
    /\ calls' = calls \ {floor}
    /\ UNCHANGED << floor, dir >>

Close ==
    /\ door = "open"
    /\ door' = "closed"
    /\ UNCHANGED << floor, dir, calls >>

Next ==
    \/ \E f \in Floors : Call(f)
    \/ Move
    \/ Turn
    \/ Open
    \/ Close

\* No fairness: the car may stop for good, calls or not.
Spec == Init /\ [][Next]_vars

\* >>> GAP g1 (warm-up): weak fairness on each of the car's own actions, and none on the people pressing buttons.
LiveSpec ==
    /\ Spec
    /\ WF_vars(Move)
    /\ WF_vars(Turn)
    /\ WF_vars(Open)
    /\ WF_vars(Close)
\* <<< GAP g1

\* Safety: while the door is open, no call is waiting on that floor. Opening
\* answers the call, and nobody can call the floor the car stands on.
OpenMeansAnswered == door = "open" => floor \notin calls

\* Liveness: every call is eventually answered by an open door on that floor.
CallsAnswered == \A f \in Floors : (f \in calls) ~> (floor = f /\ door = "open")

\* Witness: the car answers the middle floor while both ends are calling. It
\* needs two calls placed behind and ahead of a moving car.
BusyMiddle == floor = 2 /\ door = "open" /\ calls = {1, Top}
=============================================================================
