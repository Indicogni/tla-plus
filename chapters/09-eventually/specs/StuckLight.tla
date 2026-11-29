\* SPDX-License-Identifier: MIT
\* Copyright (c) 2026 Indicogni LLC
------------------------------ MODULE StuckLight ----------------------------
(* A teammate's TrafficLight. It differs from specs/TrafficLight.tla in one
   marked line: Stop forgets to hand the turn to the other direction. *)
EXTENDS Naturals

Dirs == {"NS", "EW"}

\* The direction that is not d.
Other(d) == IF d = "NS" THEN "EW" ELSE "NS"

VARIABLES
    light,  \* light[d] is "red", "green" or "yellow"
    turn    \* the direction allowed to go green next

vars == << light, turn >>

TypeOK ==
    /\ light \in [Dirs -> {"red", "green", "yellow"}]
    /\ turn \in Dirs

Init ==
    /\ light = [d \in Dirs |-> "red"]
    /\ turn = "NS"

\* Direction d goes green: it is d's turn and the crossing is all red.
Go(d) ==
    /\ turn = d
    /\ \A e \in Dirs : light[e] = "red"
    /\ light' = [light EXCEPT ![d] = "green"]
    /\ UNCHANGED turn

Slow(d) ==
    /\ light[d] = "green"
    /\ light' = [light EXCEPT ![d] = "yellow"]
    /\ UNCHANGED turn

\* Direction d stops. The teammate meant to hand over the turn here.
Stop(d) ==
    /\ light[d] = "yellow"
    /\ light' = [light EXCEPT ![d] = "red"]
    /\ UNCHANGED turn                       \* the one changed line

Next ==
    \/ \E d \in Dirs : Go(d)
    \/ \E d \in Dirs : Slow(d)
    \/ \E d \in Dirs : Stop(d)

\* The last conjunct says the light does not freeze while it can still change.
\* Lesson 09-04 shows what goes wrong without it; chapter 10 derives it.
Spec == Init /\ [][Next]_vars /\ WF_vars(Next)

\* Safety: at most one direction shows anything but red.
OneWayAtATime == \A d \in Dirs : light[d] # "red" => light[Other(d)] = "red"

\* Liveness: each direction gets a green light again and again.
NSKeepsGettingGreen == []<>(light["NS"] = "green")
EWKeepsGettingGreen == []<>(light["EW"] = "green")

\* Witness: north-south goes green at least once.
NSGreen == light["NS"] = "green"
=============================================================================
