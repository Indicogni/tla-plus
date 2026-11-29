\* SPDX-License-Identifier: MIT
\* Copyright (c) 2026 Indicogni LLC
--------------------------- MODULE CouponDeskProps ---------------------------
(* Your property for the coupon desk gate. The grader checks Safety on your
   spec, on the reference spec, and on every mutant. *)
EXTENDS CouponDesk

\* >>> GAP g1 (gate): the owner's two rules as one state predicate. The assistant's version is below.
Safety ==
    /\ \A c \in Coupons : used[c] <= 1
    /\ \A c \in voided : used[c] = 0
\* <<< GAP g1
=============================================================================
