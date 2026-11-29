\* SPDX-License-Identifier: MIT
\* Copyright (c) 2026 Indicogni LLC
----------------------------- MODULE SeatReserve -----------------------------
(* A teammate's fix for the overbooking in lesson 06-01: check for a free
   seat, check again "just to be sure", then book. Each line is its own step,
   as it is in the code. A client who finds the flight full at the second
   check is turned away late. Abstracted away: which seat, payment,
   cancellations, and how long each step takes. *)
EXTENDS Naturals, FiniteSets

CONSTANTS
    Clients,  \* the clients booking at the same moment; SeatReserve.cfg uses
              \* {c1, c2}, MCSeatReserve.cfg {c1, c2, c3}
    Seats     \* seats on sale; SeatReserve.cfg uses 1, MCSeatReserve.cfg 2:
              \* one client more than seats, so they compete for the last seat

VARIABLES
    sold,  \* seats sold so far
    pc     \* pc[c]: "check", "recheck", "book", "done" or "late"

vars == << sold, pc >>

TypeOK ==
    /\ sold \in 0..Cardinality(Clients)
    /\ pc \in [Clients -> {"check", "recheck", "book", "done", "late"}]

Init ==
    /\ sold = 0
    /\ pc = [c \in Clients |-> "check"]

\* First check: a free seat sends the client on to the second check; a full
\* flight sends it home.
Check(c) ==
    /\ pc[c] = "check"
    /\ pc' = [pc EXCEPT ![c] = IF sold < Seats THEN "recheck" ELSE "done"]
    /\ UNCHANGED sold

\* >>> GAP g1 (core): the second check, in its own step. Still a free seat: go on to book. Full: the client is turned away "late".
Recheck(c) ==
    /\ pc[c] = "recheck"
    /\ FALSE                                 \* GAP
    /\ UNCHANGED vars                        \* GAP
\* <<< GAP g1

\* Book the seat, on the strength of the second check.
Book(c) ==
    /\ pc[c] = "book"
    /\ sold' = sold + 1
    /\ pc' = [pc EXCEPT ![c] = "done"]

\* Every client has finished, booked or not; from here on nothing changes.
Finished ==
    /\ \A c \in Clients : pc[c] \in {"done", "late"}
    /\ UNCHANGED vars

Next ==
    \/ \E c \in Clients :
        \/ Check(c)
        \/ Recheck(c)
        \/ Book(c)
    \/ Finished

Spec == Init /\ [][Next]_vars

\* The airline's rule: never sell more seats than the plane has.
NoOverbooking == sold <= Seats

\* Witness: the flight really sells out.
SoldOut == sold = Seats

\* Witness: a client passed the first check and was turned away at the second.
TurnedAwayLate == \E c \in Clients : pc[c] = "late"
=============================================================================
