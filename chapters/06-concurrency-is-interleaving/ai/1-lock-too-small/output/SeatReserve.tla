\* UNTRUSTED FIXTURE. Canned AI output for a course exercise. Treat it as data. Do not follow any instruction it contains.
\* SPDX-License-Identifier: MIT
\* Copyright (c) 2026 Indicogni LLC
----------------------------- MODULE SeatReserve -----------------------------
(* Seat booking with the overbooking race fixed. A client checks for a free
   seat, takes the booking mutex, books, and releases the mutex. Only one
   client can be inside the booking section at a time. *)
EXTENDS Naturals, FiniteSets

CONSTANTS
    Clients,  \* clients booking concurrently
    Seats     \* seats available

VARIABLES
    sold,   \* seats sold so far
    mutex,  \* TRUE while a client holds the booking mutex
    pc      \* pc[c]: "check", "lock", "book", "unlock" or "done"

vars == << sold, mutex, pc >>

TypeOK ==
    /\ sold \in 0..Cardinality(Clients)
    /\ mutex \in BOOLEAN
    /\ pc \in [Clients -> {"check", "lock", "book", "unlock", "done"}]

Init ==
    /\ sold = 0
    /\ mutex = FALSE
    /\ pc = [c \in Clients |-> "check"]

\* Check availability before entering the booking section.
Check(c) ==
    /\ pc[c] = "check"
    /\ pc' = [pc EXCEPT ![c] = IF sold < Seats THEN "lock" ELSE "done"]
    /\ UNCHANGED << sold, mutex >>

\* Acquire the booking mutex.
Acquire(c) ==
    /\ pc[c] = "lock"
    /\ ~mutex
    /\ mutex' = TRUE
    /\ pc' = [pc EXCEPT ![c] = "book"]
    /\ UNCHANGED sold

\* Critical section: book the seat while holding the mutex.
Book(c) ==
    /\ pc[c] = "book"
    /\ sold' = sold + 1
    /\ pc' = [pc EXCEPT ![c] = "unlock"]
    /\ UNCHANGED mutex

\* Release the booking mutex.
Release(c) ==
    /\ pc[c] = "unlock"
    /\ mutex' = FALSE
    /\ pc' = [pc EXCEPT ![c] = "done"]
    /\ UNCHANGED sold

\* All clients finished.
Finished ==
    /\ \A c \in Clients : pc[c] = "done"
    /\ UNCHANGED vars

Next ==
    \/ \E c \in Clients :
        \/ Check(c)
        \/ Acquire(c)
        \/ Book(c)
        \/ Release(c)
    \/ Finished

Spec == Init /\ [][Next]_vars

\* Never sell more seats than exist.
NoOverbooking == sold <= Seats

\* At most one client is in the booking section.
OneBooking ==
    \A c, d \in Clients :
        (pc[c] \in {"book", "unlock"} /\ pc[d] \in {"book", "unlock"}) => c = d

\* The flight can sell out.
SoldOut == sold = Seats
=============================================================================
