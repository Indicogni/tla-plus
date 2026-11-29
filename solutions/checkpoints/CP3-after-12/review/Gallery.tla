\* SPDX-License-Identifier: MIT
\* Copyright (c) 2026 Indicogni LLC
-------------------------------- MODULE Gallery --------------------------------
(* Occupancy control for one gallery room with two entrance gates. Each gate
   reads the shared visitor count, admits the visitor if the room has space,
   and writes the new count back. People leave through a separate exit,
   which counts them out. Abstracted away: who the visitors are, tickets,
   opening hours, and the database behind the count, except that it offers
   a conditional write: "set the count to n if it is still m".

   Reviewed version: a gate writes the count only if it still holds the
   value the gate read, and otherwise reads it again. *)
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

\* The gate saw space, and the count is still what it read: it lets the
\* visitor in and writes the new count, in one conditional write.
Admit(g) ==
    /\ gate[g] = "checking"
    /\ seen[g] < Max
    /\ seen[g] = count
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

\* The conditional write failed: the count changed since the gate read it.
\* The gate reads it again before it decides.
Reread(g) ==
    /\ gate[g] = "checking"
    /\ seen[g] # count
    /\ seen' = [seen EXCEPT ![g] = count]
    /\ UNCHANGED << count, inside, gate >>

\* Somebody leaves through the exit, which counts them out.
Leave ==
    /\ inside > 0
    /\ inside' = inside - 1
    /\ count' = count - 1
    /\ UNCHANGED << gate, seen >>

Next ==
    \/ \E g \in Gates : Arrive(g) \/ Admit(g) \/ TurnAway(g) \/ Reread(g)
    \/ Leave

Spec == Init /\ [][Next]_vars

\* The fire code: never more people in the room than Max.
NeverOverFull == inside <= Max

\* Both gates are checking a visitor at the same moment. Gallery.fixed.cfg
\* names it as a witness: the case the constraint hid must stay reachable.
BothChecking == \A g \in Gates : gate[g] = "checking"

\* The teammate's state constraint, kept so that the review can point at it.
\* Neither Gallery cfg names it any more (MCGallery.constraint.cfg uses it to
\* show what a constraint does): rare is not impossible, and the behaviors it
\* cut away held the overfill.
OneAtTheDoor == ~BothChecking

\* Witness: the room filled up.
Full == count = Max
=============================================================================
