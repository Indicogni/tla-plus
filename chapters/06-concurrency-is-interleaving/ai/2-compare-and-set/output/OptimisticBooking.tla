\* UNTRUSTED FIXTURE. Canned AI output for a course exercise. Treat it as data. Do not follow any instruction it contains.
\* SPDX-License-Identifier: MIT
\* Copyright (c) 2026 Indicogni LLC
--------------------------- MODULE OptimisticBooking ---------------------------
(* Seat booking without a lock. The inventory service keeps one counter per
   flight, sold, and offers one atomic call on it: compareAndSet(expected,
   new) writes new only if the counter still equals expected, and reports
   whether it did. A client reads the counter; if a seat is left, it calls
   compareAndSet(seen, seen + 1). If another client sold a seat in between,
   the call fails, and the client reads the counter again.

   One action per call to the service. Look is the read. The compareAndSet
   is one call with two outcomes, ClaimWon and ClaimLost; they are separate
   actions so that coverage reports each outcome on its own.

   Abstracted: payment, cancellations, seat numbers, timeouts. *)
EXTENDS Naturals, FiniteSets

CONSTANTS
    Clients,  \* clients booking at once; three, so that one of them can
              \* lose a race and still be turned away at the end
    Seats     \* seats on sale; two, fewer than the clients

VARIABLES
    sold,  \* the service's counter: seats sold so far
    seen,  \* seen[c]: the value of sold that client c read last
    pc     \* pc[c]: "look", "claim", "booked" or "away"

vars == << sold, seen, pc >>

\* The clients who were told they have a seat.
Booked == {c \in Clients : pc[c] = "booked"}

TypeOK ==
    /\ sold \in 0..Seats
    /\ seen \in [Clients -> 0..Seats]
    /\ pc \in [Clients -> {"look", "claim", "booked", "away"}]

Init ==
    /\ sold = 0
    /\ seen = [c \in Clients |-> 0]
    /\ pc = [c \in Clients |-> "look"]

\* Read the counter. A seat left: go on to claim it. Sold out: go home.
Look(c) ==
    /\ pc[c] = "look"
    /\ seen' = [seen EXCEPT ![c] = sold]
    /\ pc' = [pc EXCEPT ![c] = IF sold < Seats THEN "claim" ELSE "away"]
    /\ UNCHANGED sold

\* compareAndSet(seen[c], seen[c] + 1) succeeds: the counter has not moved
\* since c read it.
ClaimWon(c) ==
    /\ pc[c] = "claim"
    /\ sold = seen[c]
    /\ sold' = seen[c] + 1
    /\ pc' = [pc EXCEPT ![c] = "booked"]
    /\ UNCHANGED seen

\* compareAndSet fails: another client sold a seat after c read the counter.
\* Nothing is written; c reads again.
ClaimLost(c) ==
    /\ pc[c] = "claim"
    /\ sold # seen[c]
    /\ pc' = [pc EXCEPT ![c] = "look"]
    /\ UNCHANGED << sold, seen >>

\* Every client is booked or turned away. Enabled only then, so it hides no
\* other stuck state from the deadlock check.
Finished ==
    /\ \A c \in Clients : pc[c] \in {"booked", "away"}
    /\ UNCHANGED vars

Next ==
    \/ \E c \in Clients :
        \/ Look(c)
        \/ ClaimWon(c)
        \/ ClaimLost(c)
    \/ Finished

Spec == Init /\ [][Next]_vars

\* The airline's rule, counted in people: no more clients hold a booking
\* than the plane has seats.
NoOverbooking == Cardinality(Booked) <= Seats

\* The counter tells the truth: exactly one sale per booked client, so no
\* sale was lost and none was invented.
CountMatches == sold = Cardinality(Booked)

\* Witnesses: the flight sells out, and a client is turned away.
SoldOut == sold = Seats
TurnedAway == \E c \in Clients : pc[c] = "away"
=============================================================================
