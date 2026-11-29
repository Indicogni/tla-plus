\* SPDX-License-Identifier: MIT
\* Copyright (c) 2026 Indicogni LLC
---------------------------- MODULE MCStoreroom -----------------------------
(* The course's own checks of your TypeOK. SentinelSpec runs the teammate's
   Ship, which writes the string "empty" into qty. A TypeOK that says what
   kind of value a bin holds must notice, in the state where the string
   appears. TLC will not compare a string with numbers, so it stops with an
   error inside TypeOK rather than a violation; either way it names TypeOK
   and the value. OverfullSpec and UnderflowSpec each have one off-by-one
   guard, so a bin reaches Cap + 1 or -1: a TypeOK that states the range
   from 0 to Cap must be violated by both. The fourth cfg runs your own
   Spec and checks OneUnitAtATime. Leave this file as it is. *)
EXTENDS Storeroom

\* The teammate's Ship, kept here so your TypeOK can be tested against it.
SentinelShip(b) ==
    /\ qty[b] > 0
    /\ qty' = [qty EXCEPT ![b] = IF @ = 1 THEN "empty" ELSE @ - 1]

SentinelNext ==
    \/ \E b \in Bins : Receive(b)
    \/ \E b \in Bins : SentinelShip(b)

SentinelSpec == Init /\ [][SentinelNext]_vars

\* A Ship that always subtracts one, for OverfullSpec.
GoodShip(b) ==
    /\ qty[b] > 0
    /\ qty' = [qty EXCEPT ![b] = @ - 1]

\* Receive whose guard lets a full bin take one more unit.
OverfullReceive(b) ==
    /\ qty[b] <= Cap
    /\ qty' = [qty EXCEPT ![b] = @ + 1]

\* Ship whose guard lets an empty bin ship one more unit.
UnderflowShip(b) ==
    /\ qty[b] >= 0
    /\ qty' = [qty EXCEPT ![b] = @ - 1]

OverfullNext ==
    \/ \E b \in Bins : OverfullReceive(b)
    \/ \E b \in Bins : GoodShip(b)

UnderflowNext ==
    \/ \E b \in Bins : Receive(b)
    \/ \E b \in Bins : UnderflowShip(b)

OverfullSpec == Init /\ [][OverfullNext]_vars
UnderflowSpec == Init /\ [][UnderflowNext]_vars

\* For your own Spec: bins receive and ship one unit at a time, so every step
\* moves exactly one bin up or down by one unit and leaves the rest alone. A
\* Ship that empties a bin in one step breaks it.
OneUnitAtATime ==
    [][\E b \in Bins :
          /\ qty'[b] \in {qty[b] - 1, qty[b] + 1}
          /\ \A c \in Bins \ {b} : qty'[c] = qty[c]]_vars
=============================================================================
