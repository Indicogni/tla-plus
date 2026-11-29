\* SPDX-License-Identifier: MIT
\* Copyright (c) 2026 Indicogni LLC
---------------------------- MODULE TrafficLight ----------------------------
(* One crossing with two directions, north-south and east-west. Each has a
   light that goes red, green, yellow, red, and the two directions take
   turns. It abstracts away timers, sensors, pedestrians and the colour of
   the paint: each step changes one light by one colour. *)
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

\* Direction d stops and hands the turn to the other direction.
Stop(d) ==
    /\ light[d] = "yellow"
    /\ light' = [light EXCEPT ![d] = "red"]
    /\ turn' = Other(d)

Next ==
    \/ \E d \in Dirs : Go(d)
    \/ \E d \in Dirs : Slow(d)
    \/ \E d \in Dirs : Stop(d)

\* The last conjunct says the light does not freeze while it can still change.
\* It is an assumption; lesson 09-04 takes it apart and chapter 10 derives it.
Spec == Init /\ [][Next]_vars /\ WF_vars(Next)

\* Safety: at most one direction shows anything but red.
OneWayAtATime == \A d \in Dirs : light[d] # "red" => light[Other(d)] = "red"

\* Liveness: each direction gets a green light again and again.
NSKeepsGettingGreen == []<>(light["NS"] = "green")
EWKeepsGettingGreen == []<>(light["EW"] = "green")

\* Witness: east-west has had its turn, which needs a full north-south cycle first.
EWGreen == light["EW"] = "green"

\* The same state as a claim for TLC to refute: its trace is the start of the
\* one behavior this spec allows (apart from stuttering steps), up to
\* east-west's first green.
NeverEWGreen == ~EWGreen
=============================================================================
