\* SPDX-License-Identifier: MIT
\* Copyright (c) 2026 Indicogni LLC
----------------------------- MODULE SeatReserve -----------------------------
(* Check-then-act seat booking. Each client checks whether a seat is free,
   then books one, in two separate steps: the same two lines as reserve() in
   lesson 06-01. Abstracted away: which seat (only the count matters),
   payment, cancellations, and how long each step takes. *)
EXTENDS Naturals, FiniteSets

CONSTANTS
    Clients,  \* the clients booking at the same moment; the cfgs use {c1, c2},
              \* the fewest that can race, so every trace fits on one screen
    Seats     \* seats on sale; the cfgs use 1, so the two clients compete
              \* for the last seat

VARIABLES
    sold,  \* seats sold so far
    pc     \* pc[c] is client c's next step: "check", "book" or "done"

vars == << sold, pc >>

TypeOK ==
    /\ sold \in 0..Cardinality(Clients)
    /\ pc \in [Clients -> {"check", "book", "done"}]

Init ==
    /\ sold = 0
    /\ pc = [c \in Clients |-> "check"]

\* Line 1 of reserve(): is a seat free? A free seat sends the client on to
\* book; a full flight sends it home. Nothing shared changes.
Check(c) ==
    /\ pc[c] = "check"
    /\ pc' = [pc EXCEPT ![c] = IF sold < Seats THEN "book" ELSE "done"]
    /\ UNCHANGED sold

\* Line 2 of reserve(): book the seat. The client acts on what it saw in
\* line 1, however long ago that was.
Book(c) ==
    /\ pc[c] = "book"
    /\ sold' = sold + 1
    /\ pc' = [pc EXCEPT ![c] = "done"]

\* Every client has finished; from here on nothing changes. Without this
\* step TLC would call the finished state a deadlock. Lesson 06-05 is
\* about that report.
Finished ==
    /\ \A c \in Clients : pc[c] = "done"
    /\ UNCHANGED vars

Next ==
    \/ \E c \in Clients :
        \/ Check(c)
        \/ Book(c)
    \/ Finished

Spec == Init /\ [][Next]_vars

\* The airline's rule: never sell more seats than the plane has.
NoOverbooking == sold <= Seats

\* Witness: the flight really sells out.
SoldOut == sold = Seats
=============================================================================
