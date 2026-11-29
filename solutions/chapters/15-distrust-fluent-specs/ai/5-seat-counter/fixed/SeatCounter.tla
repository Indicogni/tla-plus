\* SPDX-License-Identifier: MIT
\* Copyright (c) 2026 Indicogni LLC
----------------------------- MODULE SeatCounter -----------------------------
(* The repaired SeatCounter from 15-ai5. Sales may open with or without a
   VIP block held, and converting the block releases the hold as it sells
   the seats. *)
EXTENDS Naturals

CONSTANTS
    Seats,          \* seats in the venue; the cfg uses 3
    VipBlock        \* largest VIP block held back; the cfg uses 1

VARIABLES sold, vipHeld

vars == << sold, vipHeld >>

TypeOK ==
    /\ sold \in 0..Seats
    /\ vipHeld \in 0..VipBlock

Init ==
    /\ sold = 0
    /\ vipHeld \in 0..VipBlock

Sell ==
    /\ sold + vipHeld < Seats
    /\ sold' = sold + 1
    /\ UNCHANGED vipHeld

Cancel ==
    /\ sold > 0
    /\ sold' = sold - 1
    /\ UNCHANGED vipHeld

\* The VIP group buys its held block: the seats move from held to sold.
ConvertVip ==
    /\ vipHeld > 0
    /\ sold' = sold + vipHeld
    /\ vipHeld' = 0

Next ==
    \/ Sell
    \/ Cancel
    \/ ConvertVip

Spec == Init /\ [][Next]_vars

NoOverbooking == sold + vipHeld <= Seats

\* Witnesses: every seat sold, and every unsold seat held for the VIP group.
AllSold == sold = Seats /\ vipHeld = 0
VipStillHeld == vipHeld > 0 /\ sold + vipHeld = Seats
=============================================================================
