\* SPDX-License-Identifier: MIT
\* Copyright (c) 2026 Indicogni LLC
---------------------------- MODULE Ferry ----------------------------
(* A ferry gangway: passengers buy a ticket, then board.
   A fixture gate for the engine's own tests. *)
EXTENDS Naturals

CONSTANT Seats   \* the grader uses 2: a second boarded then needs a second tickets

VARIABLES tickets, boarded

vars == << tickets, boarded >>

TypeOK ==
    /\ tickets \in 0..Seats
    /\ boarded \in 0..Seats

Init ==
    /\ tickets = 0
    /\ boarded = 0

\* >>> GAP g1 (gate): Buy adds one to tickets, at most Seats in all.
Buy ==
    /\ FALSE                                 \* GAP
    /\ UNCHANGED vars
\* <<< GAP g1

\* >>> GAP g2 (gate): Board adds one to boarded, never beyond tickets.
Board ==
    /\ FALSE                                 \* GAP
    /\ UNCHANGED vars
\* <<< GAP g2

Next ==
    \/ Buy
    \/ Board

Spec == Init /\ [][Next]_vars

SomeoneBoarded == boarded > 0
=============================================================================
