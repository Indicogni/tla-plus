\* SPDX-License-Identifier: MIT
\* Copyright (c) 2026 Indicogni LLC
------------------------------ MODULE MCShortcuts ------------------------------
(* Two shortcuts a teammate proposed for the laptop lockers, added to your
   Next. Each one keeps every laptop counted and the light honest, so Safety
   has nothing to object to. The librarian turned both down anyway: laptops
   move one at a time. Your OneAtATime has to say so, and each cfg here
   expects it to be violated. Do not edit this module. *)
EXTENDS LaptopLockersProps

\* The IT desk's cart holds two laptops, so Fix stores two at once.
CartFix ==
    /\ atDesk >= 2
    /\ stored + 2 <= Lockers
    /\ atDesk' = atDesk - 2
    /\ stored' = stored + 2
    /\ light' = "green"
    /\ UNCHANGED lent

\* Two students on one card: two laptops leave the bank in one step.
PairBorrow ==
    /\ stored >= 2
    /\ stored' = stored - 2
    /\ lent' = lent + 2
    /\ light' = IF stored' > 0 THEN "green" ELSE "red"
    /\ UNCHANGED atDesk

CartSpec == Init /\ [][Next \/ CartFix]_vars

PairSpec == Init /\ [][Next \/ PairBorrow]_vars
=============================================================================
