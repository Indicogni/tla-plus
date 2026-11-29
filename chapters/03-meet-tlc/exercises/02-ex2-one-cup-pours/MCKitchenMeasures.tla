\* SPDX-License-Identifier: MIT
\* Copyright (c) 2026 Indicogni LLC
-------------------------- MODULE MCKitchenMeasures --------------------------
(* The course's own check of your EmptyOrFull. It runs the same jugs with the
   lesson's real pours, which stop only at an empty source or a full target.
   A claim that fails here is not the requirement: it rules out states that
   unmarked jugs really reach. Leave this file as it is. *)
EXTENDS KitchenMeasures

\* The smaller of two numbers. Naturals has no Min, so we define one.
Min(a, b) == IF a < b THEN a ELSE b

\* The lesson's pours: as much as fits, whichever runs out first.
RealPourSmallIntoBig ==
    /\ small > 0
    /\ big < Big
    /\ small' = small - Min(small, Big - big)
    /\ big' = big + Min(small, Big - big)

RealPourBigIntoSmall ==
    /\ big > 0
    /\ small < Small
    /\ big' = big - Min(big, Small - small)
    /\ small' = small + Min(big, Small - small)

RealNext ==
    \/ FillSmall
    \/ FillBig
    \/ EmptySmall
    \/ EmptyBig
    \/ RealPourSmallIntoBig
    \/ RealPourBigIntoSmall

RealSpec == Init /\ [][RealNext]_vars
=============================================================================
