\* SPDX-License-Identifier: MIT
\* Copyright (c) 2026 Indicogni LLC
----------------------------- MODULE SeatChart ------------------------------
(* The box office as a function, now selling two shows: the same seats and
   the same guests at each. The chart becomes one function of two arguments,
   a show and a seat, and the rule changes with it: a guest may hold one
   seat per show. A teammate started the change: Cancel, Next and everything
   below Spec already use the new shape. It abstracts away prices, payment,
   and the order in which guests queue. *)
EXTENDS Naturals, FiniteSets

CONSTANTS
    Shows,   \* the performances; the cfg uses matinee and evening
    Seats,   \* the seats on sale for each show; the cfg uses aisle and window
    Guests,  \* the people who can book; the cfg uses g1 and g2, as many
             \* guests as seats, so that every show can sell out
    Free     \* a model value that marks an unsold seat

VARIABLES
    seat     \* the chart: seat[sh, s] is the guest in seat s at show sh, or Free

vars == << seat >>

\* >>> GAP g1 (core): seat is a function of a show and a seat: its domain is Shows \X Seats.
TypeOK == seat \in [Seats -> Guests \cup {Free}]                  \* GAP
\* <<< GAP g1

\* >>> GAP g2 (core): every seat of every show starts free.
Init == seat = [s \in Seats |-> Free]                              \* GAP
\* <<< GAP g2

\* >>> GAP g3 (core): guest g books seat s at show sh. A guest may hold one seat per show.
Book(sh, s, g) ==
    /\ seat[s] = Free                                              \* GAP
    /\ \A t \in Seats : seat[t] # g                                \* GAP
    /\ seat' = [seat EXCEPT ![s] = g]                              \* GAP
\* <<< GAP g3

\* Whoever holds seat s at show sh gives it back. Already in the new shape:
\* seat[sh, s] is the chart's value at the pair <<sh, s>>.
Cancel(sh, s) ==
    /\ seat[sh, s] # Free
    /\ seat' = [seat EXCEPT ![sh, s] = Free]

Next ==
    \/ \E sh \in Shows, s \in Seats, g \in Guests : Book(sh, s, g)
    \/ \E sh \in Shows, s \in Seats : Cancel(sh, s)

Spec == Init /\ [][Next]_vars

\* The seats a guest holds at one show, as a set: a query over that show's chart.
SeatsOf(sh, g) == {s \in Seats : seat[sh, s] = g}

\* No guest holds two seats at the same show.
OneSeatPerShow == \A sh \in Shows, g \in Guests : Cardinality(SeatsOf(sh, g)) <= 1

\* Witnesses: both shows sell out, and some guest has a seat at both shows.
BothShowsFull == \A sh \in Shows, s \in Seats : seat[sh, s] # Free
GuestAtBoth == \E g \in Guests : \A sh \in Shows : SeatsOf(sh, g) # {}

\* An action property, checked on every step: a sold seat is never handed to
\* another guest. It stays with its guest or becomes free.
NoResale == [][\A x \in Shows \X Seats : seat[x] # Free => seat'[x] \in {seat[x], Free}]_vars
=============================================================================
