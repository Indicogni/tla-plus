\* SPDX-License-Identifier: MIT
\* Copyright (c) 2026 Indicogni LLC
--------------------------- MODULE SentinelChart ----------------------------
(* SeatChart.tla with a teammate's change to Cancel: a cancelled seat gets
   the number 0, "because 0 means empty". Nothing in TLA+ forbids it: the
   language has no types, and a function may hold any value. Only TypeOK,
   an ordinary invariant, says what values the chart should hold. *)
EXTENDS Naturals, FiniteSets

CONSTANTS
    Seats,   \* the seats on sale; the cfg uses aisle, middle and window
    Guests,  \* the people who can book; the cfg uses g1, g2 and g3, as many
             \* guests as seats, so that every seat can be sold
    Free     \* a model value that marks an unsold seat; it must not be one of
             \* the Guests (lesson 05-05 shows what happens when it is)

VARIABLES
    seat     \* the seating chart: a function from Seats to Guests \cup {Free}

vars == << seat >>

\* [Seats -> T] is the set of every function from Seats to T: every possible chart.
TypeOK == seat \in [Seats -> Guests \cup {Free}]

Init == seat = [s \in Seats |-> Free]

\* A guest books a free seat, and may hold only one seat at a time.
Book(s, g) ==
    /\ seat[s] = Free
    /\ \A t \in Seats : seat[t] # g
    /\ seat' = [seat EXCEPT ![s] = g]

\* Whoever holds seat s gives it back. The teammate's version writes 0.
Cancel(s) ==
    /\ seat[s] # Free
    /\ seat' = [seat EXCEPT ![s] = 0]

Next ==
    \/ \E s \in Seats, g \in Guests : Book(s, g)
    \/ \E s \in Seats : Cancel(s)

Spec == Init /\ [][Next]_vars

\* The seats a guest holds, as a set: a query over the chart.
SeatsOf(g) == {s \in Seats : seat[s] = g}

\* No guest holds two seats.
AtMostOneSeat == \A g \in Guests : Cardinality(SeatsOf(g)) <= 1

\* Witness: every seat is sold.
HouseFull == \A s \in Seats : seat[s] # Free

=============================================================================
