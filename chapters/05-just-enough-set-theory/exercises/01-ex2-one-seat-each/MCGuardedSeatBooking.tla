\* SPDX-License-Identifier: MIT
\* Copyright (c) 2026 Indicogni LLC
------------------------ MODULE MCGuardedSeatBooking ------------------------
(* The course's own check of your OneSeatPerGuest. It runs the box office as
   it was before the venue's new rule: the seat must be free, and nothing
   else. In that model one guest can buy both seats, so an invariant that
   states the rule must fail here. A claim that passes here does not say
   "one seat per guest". Leave this file as it is. *)
EXTENDS GuardedSeatBooking

\* Book without the new rule: only the seat must be free.
LooseBook(s, g) ==
    /\ ~\E h \in Guests : <<s, h>> \in bookings
    /\ bookings' = bookings \cup {<<s, g>>}

LooseNext ==
    \/ \E s \in Seats, g \in Guests : LooseBook(s, g)
    \/ \E s \in Seats, g \in Guests : Cancel(s, g)

LooseSpec == Init /\ [][LooseNext]_vars
=============================================================================
