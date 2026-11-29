\* SPDX-License-Identifier: MIT
\* Copyright (c) 2026 Indicogni LLC
----------------------------- MODULE SeatReserve -----------------------------
(* The reference repair of the assistant's SeatReserve: the mutex is taken
   before the check and released after the booking, so the check and the act
   happen inside one critical section. Abstracted away: which seat, payment,
   cancellations, and how long each step takes. *)
EXTENDS Naturals, FiniteSets

CONSTANTS
    Clients,  \* the clients booking at the same moment; the cfg uses {c1, c2}
    Seats     \* seats on sale; the cfg uses 1, fewer than the clients, so
              \* the model can overbook if the repair is wrong

VARIABLES
    sold,   \* seats sold so far
    mutex,  \* TRUE while a client holds the booking mutex
    pc      \* pc[c]: "lock", "check", "book", "unlock" or "done"

vars == << sold, mutex, pc >>

TypeOK ==
    /\ sold \in 0..Cardinality(Clients)
    /\ mutex \in BOOLEAN
    /\ pc \in [Clients -> {"lock", "check", "book", "unlock", "done"}]

Init ==
    /\ sold = 0
    /\ mutex = FALSE
    /\ pc = [c \in Clients |-> "lock"]

\* Take the mutex before looking at anything shared.
Acquire(c) ==
    /\ pc[c] = "lock"
    /\ ~mutex
    /\ mutex' = TRUE
    /\ pc' = [pc EXCEPT ![c] = "check"]
    /\ UNCHANGED sold

\* Check while holding the mutex: book, or let go and leave.
Check(c) ==
    /\ pc[c] = "check"
    /\ pc' = [pc EXCEPT ![c] = IF sold < Seats THEN "book" ELSE "unlock"]
    /\ UNCHANGED << sold, mutex >>

\* Book, still holding the mutex.
Book(c) ==
    /\ pc[c] = "book"
    /\ sold' = sold + 1
    /\ pc' = [pc EXCEPT ![c] = "unlock"]
    /\ UNCHANGED mutex

\* Release the mutex.
Release(c) ==
    /\ pc[c] = "unlock"
    /\ mutex' = FALSE
    /\ pc' = [pc EXCEPT ![c] = "done"]
    /\ UNCHANGED sold

\* Every client has finished; from here on nothing changes.
Finished ==
    /\ \A c \in Clients : pc[c] = "done"
    /\ UNCHANGED vars

Next ==
    \/ \E c \in Clients :
        \/ Acquire(c)
        \/ Check(c)
        \/ Book(c)
        \/ Release(c)
    \/ Finished

Spec == Init /\ [][Next]_vars

\* Never sell more seats than exist.
NoOverbooking == sold <= Seats

\* Witness: the flight sells out.
SoldOut == sold = Seats

\* Witness: one client has booked and left, and the other is on its way out
\* of the critical section with the flight full. With two clients and one
\* seat, that second client can only have been turned away by the check.
TurnedAway ==
    /\ sold = Seats
    /\ \E c, d \in Clients : c # d /\ pc[c] = "unlock" /\ pc[d] = "done"
=============================================================================
