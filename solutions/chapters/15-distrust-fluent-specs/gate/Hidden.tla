\* SPDX-License-Identifier: MIT
\* Copyright (c) 2026 Indicogni LLC
------------------------------ MODULE GateHidden ------------------------------
(* Hidden checks for gate 15 (coupon desk). The engine copies this file to
   GateHidden.tla and checks it against the learner's spec. *)
EXTENDS CouponDesk, FiniteSets

\* @lesson 15-02
RedeemedAtMostOnce == \A c \in Coupons : used[c] <= 1

\* @lesson 15-02
OneHolder == \A c \in Coupons : Cardinality(held[c]) <= 1

\* @lesson 15-04
VoidMeansUntouched == \A c \in voided : used[c] = 0 /\ held[c] = {}

\* @lesson 15-03
UsedMeansReleased == \A c \in Coupons : used[c] > 0 => held[c] = {}

\* @lesson 15-03
RedeemedSeen == \E c \in Coupons : used[c] = 1

\* @lesson 15-01
VoidedSeen == voided # {}

\* @lesson 15-01
TwoHeldAtOnce == \E c, d \in Coupons : c # d /\ held[c] # {} /\ held[d] # {}
=============================================================================
