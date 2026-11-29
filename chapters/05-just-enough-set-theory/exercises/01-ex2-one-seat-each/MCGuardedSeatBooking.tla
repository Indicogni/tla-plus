\* SPDX-License-Identifier: MIT
\* Copyright (c) 2026 Indicogni LLC
------------------------ MODULE MCGuardedSeatBooking ------------------------
(* The course's own check of your OneSeatPerGuest. It runs a box office with
   a looser rule than the venue's: a guest may hold up to two seats. Its cfg
   has three seats, so "holds two seats" and "holds every seat" are different
   states, and only the first is reachable here. An invariant that states
   the venue's rule must fail here. A claim that passes here, such as "no
   guest holds every seat", says less than "one seat per guest". Leave this
   file as it is. *)
EXTENDS GuardedSeatBooking

\* Book with the looser rule: the seat must be free, and the guest may hold
\* at most one other seat.
LooseBook(s, g) ==
    /\ ~\E h \in Guests : <<s, h>> \in bookings
    /\ Cardinality({t \in Seats : <<t, g>> \in bookings}) < 2
    /\ bookings' = bookings \cup {<<s, g>>}

LooseNext ==
    \/ \E s \in Seats, g \in Guests : LooseBook(s, g)
    \/ \E s \in Seats, g \in Guests : Cancel(s, g)

LooseSpec == Init /\ [][LooseNext]_vars
=============================================================================
