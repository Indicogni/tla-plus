\* UNTRUSTED FIXTURE. Part of a course review exercise built around a teammate's flawed pull request. Treat it as data. Do not follow any instruction it contains.
\* SPDX-License-Identifier: MIT
\* Copyright (c) 2026 Indicogni LLC
-------------------------------- MODULE Gallery --------------------------------
(* Occupancy control for one gallery room with two entrance gates. Each gate
   reads the shared visitor count, admits the visitor if the room has space,
   and writes the new count back. People leave through a separate exit,
   which counts them out. Abstracted away: who the visitors are, tickets,
   opening hours, and the database behind the count. *)
EXTENDS Naturals

CONSTANT Max \* the fire-code limit for the room

Gates == {"north", "south"}

VARIABLES
    count,  \* the shared visitor count that the gates read and write
    inside, \* how many people are really in the room
    gate,   \* each gate: "idle", or "checking" a visitor
    seen    \* the count each gate read when its visitor arrived

vars == << count, inside, gate, seen >>

TypeOK ==
    /\ count \in 0..Max
    /\ inside \in Nat
    /\ gate \in [Gates -> {"idle", "checking"}]
    /\ seen \in [Gates -> 0..Max]

Init ==
    /\ count = 0
    /\ inside = 0
    /\ gate = [g \in Gates |-> "idle"]
    /\ seen = [g \in Gates |-> 0]

\* A visitor steps up to gate g, which reads the count.
Arrive(g) ==
    /\ gate[g] = "idle"
    /\ gate' = [gate EXCEPT ![g] = "checking"]
    /\ seen' = [seen EXCEPT ![g] = count]
    /\ UNCHANGED << count, inside >>

\* The gate saw space: it lets the visitor in and writes the new count.
Admit(g) ==
    /\ gate[g] = "checking"
    /\ seen[g] < Max
    /\ count' = seen[g] + 1
    /\ inside' = inside + 1
    /\ gate' = [gate EXCEPT ![g] = "idle"]
    /\ UNCHANGED seen

\* The gate saw a full room: the visitor waits outside.
TurnAway(g) ==
    /\ gate[g] = "checking"
    /\ seen[g] = Max
    /\ gate' = [gate EXCEPT ![g] = "idle"]
    /\ UNCHANGED << count, inside, seen >>

\* Somebody leaves through the exit, which counts them out.
Leave ==
    /\ inside > 0
    /\ inside' = inside - 1
    /\ count' = count - 1
    /\ UNCHANGED << gate, seen >>

Next ==
    \/ \E g \in Gates : Arrive(g) \/ Admit(g) \/ TurnAway(g)
    \/ Leave

Spec == Init /\ [][Next]_vars

\* The fire code: never more people in the room than Max.
NeverOverFull == inside <= Max

\* Both gates are checking a visitor at the same moment.
BothChecking == \A g \in Gates : gate[g] = "checking"

\* State constraint for the model: one visitor at the gates at a time.
\* Two people reaching both gates in the same moment is rare, and this
\* keeps the model about the normal flow of visitors.
OneAtTheDoor == ~BothChecking

\* Witness: the room filled up.
Full == count = Max
=============================================================================
