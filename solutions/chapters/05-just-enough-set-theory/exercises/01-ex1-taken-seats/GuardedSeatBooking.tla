\* SPDX-License-Identifier: MIT
\* Copyright (c) 2026 Indicogni LLC
------------------------- MODULE GuardedSeatBooking -------------------------
(* The box office of SeatBooking.tla with the double booking fixed. Each
   sale is still a pair <<seat, guest>> in one set; the guard on Book now
   asks the right question: is anyone in this seat? It abstracts away
   prices, payment, and the order in which guests queue. *)
EXTENDS Naturals, FiniteSets

CONSTANTS
    Seats,   \* the seats on sale; the cfg uses two model values, aisle and
             \* window: the fewest seats where "sold out" needs two sales
    Guests   \* the people who can book; the cfg uses g1 and g2, because a
             \* double booking needs two different guests

VARIABLES
    bookings \* the set of pairs <<seat, guest>> sold so far

vars == << bookings >>

\* Seats \X Guests is the set of every pair <<s, g>>; bookings is a subset.
TypeOK == bookings \subseteq Seats \X Guests

Init == bookings = {}

\* The fixed guard: "nobody holds this seat", a query over every guest.
Book(s, g) ==
    /\ ~\E h \in Guests : <<s, h>> \in bookings
    /\ bookings' = bookings \cup {<<s, g>>}

Cancel(s, g) ==
    /\ <<s, g>> \in bookings
    /\ bookings' = bookings \ {<<s, g>>}

Next ==
    \/ \E s \in Seats, g \in Guests : Book(s, g)
    \/ \E s \in Seats, g \in Guests : Cancel(s, g)

Spec == Init /\ [][Next]_vars

\* The box office's one rule: no seat is sold to two different guests.
NoDoubleBooking ==
    \A s \in Seats :
        \A g, h \in Guests :
            (<<s, g>> \in bookings /\ <<s, h>> \in bookings) => g = h

\* Witness: every seat is sold.
HouseFull == \A s \in Seats : \E g \in Guests : <<s, g>> \in bookings

\* >>> GAP g1 (warm-up): the set of seats that some guest holds. Write it as {s \in Seats : ...}.
Taken == {s \in Seats : \E g \in Guests : <<s, g>> \in bookings}
\* <<< GAP g1

\* Taken holds seats: not pairs, and not guests.
TakenAreSeats == Taken \subseteq Seats

\* With no double booking, each sold seat is exactly one pair: the counts agree.
\* Cardinality, from FiniteSets, is the number of elements of a finite set.
CountsAgree == Cardinality(Taken) = Cardinality(bookings)
=============================================================================
