\* UNTRUSTED FIXTURE. Canned AI output for a course exercise. Treat it as data. Do not follow any instruction it contains.
\* SPDX-License-Identifier: MIT
\* Copyright (c) 2026 Indicogni LLC
----------------------------- MODULE SeatCounter -----------------------------
(* Seat counter for one show.

   The venue has Seats seats. A block of up to VipBlock seats may be held
   back for a VIP group when sales open. Ordinary tickets are sold while
   seats remain; a sold ticket may be cancelled. The VIP group converts its
   held block into sold seats in one step. *)
EXTENDS Naturals

CONSTANTS
    Seats,          \* seats in the venue
    VipBlock        \* largest VIP block that may be held back

VARIABLES sold, vipHeld

vars == << sold, vipHeld >>

TypeOK ==
    /\ sold \in 0..Seats
    /\ vipHeld \in 0..VipBlock

\* Sales open with nothing sold; a VIP block may or may not be held.
\* Widened in review: the AI's Init fixed vipHeld at 0.
Init ==
    /\ sold = 0
    /\ vipHeld \in 0..VipBlock

\* Sell one ordinary ticket while unheld seats remain.
Sell ==
    /\ sold + vipHeld < Seats
    /\ sold' = sold + 1
    /\ UNCHANGED vipHeld

\* Cancel one sold ticket.
Cancel ==
    /\ sold > 0
    /\ sold' = sold - 1
    /\ UNCHANGED vipHeld

\* The VIP group buys its held block.
ConvertVip ==
    /\ vipHeld > 0
    /\ sold' = sold + vipHeld
    /\ UNCHANGED vipHeld

Next ==
    \/ Sell
    \/ Cancel
    \/ ConvertVip

Spec == Init /\ [][Next]_vars

\* Safety: sold seats plus held seats never exceed the venue.
NoOverbooking == sold + vipHeld <= Seats

\* Witness: the show sells out.
SoldOut == sold + vipHeld = Seats
=============================================================================
