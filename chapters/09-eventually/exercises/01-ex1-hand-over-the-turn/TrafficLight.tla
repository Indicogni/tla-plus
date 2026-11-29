\* SPDX-License-Identifier: MIT
\* Copyright (c) 2026 Indicogni LLC
---------------------------- MODULE TrafficLight ----------------------------
(* The teammate's traffic light from lesson 09-01. Each direction's light
   goes red, green, yellow, red, and the two directions should take turns.
   It abstracts away timers, sensors, pedestrians and the colour of the
   paint: each step changes one light by one colour. *)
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

\* >>> GAP g1 (warm-up): direction d stops, and the other direction gets the next turn.
Stop(d) ==
    /\ light[d] = "yellow"
    /\ light' = [light EXCEPT ![d] = "red"]
    /\ UNCHANGED turn                       \* GAP
\* <<< GAP g1

Next ==
    \/ \E d \in Dirs : Go(d)
    \/ \E d \in Dirs : Slow(d)
    \/ \E d \in Dirs : Stop(d)

\* The last conjunct says the light does not freeze while it can still change.
\* Lesson 09-04 shows what goes wrong without it; chapter 10 derives it.
Spec == Init /\ [][Next]_vars /\ WF_vars(Next)

\* Safety: at most one direction shows anything but red.
OneWayAtATime == \A d \in Dirs : light[d] # "red" => light[Other(d)] = "red"

\* Safety, about steps: a light goes green only from an all-red crossing.
GreenOnlyFromAllRed ==
    [][\A d \in Dirs : (light'[d] = "green" /\ light[d] # "green")
                       => \A e \in Dirs : light[e] = "red"]_vars

\* Liveness: each direction gets a green light again and again.
NSKeepsGettingGreen == []<>(light["NS"] = "green")
EWKeepsGettingGreen == []<>(light["EW"] = "green")

\* Witnesses. North-south goes green: the light starts working. East-west goes
\* green: north-south has finished a full cycle and handed over the turn.
NSGreen == light["NS"] = "green"
EWGreen == light["EW"] = "green"
=============================================================================
