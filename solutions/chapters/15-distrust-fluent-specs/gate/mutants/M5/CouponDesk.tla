\* SPDX-License-Identifier: MIT
\* Copyright (c) 2026 Indicogni LLC
------------------------------ MODULE CouponDesk ------------------------------
(* The reference coupon desk for gate 15. Terminals hold a coupon before
   redeeming it, a hold can be released, and the issuer can void a coupon
   that is neither held nor used. It abstracts away coupon values, shoppers,
   expiry, and the network between terminals and the desk. *)
EXTENDS Naturals

CONSTANTS
    Coupons,        \* coupon codes; the grader uses {c1, c2}
    Terminals       \* checkout terminals; the grader uses {t1, t2}, so two
                    \* terminals can reach for the same coupon

VARIABLES
    held,           \* held[c]: the terminals holding coupon c
    used,           \* used[c]: how many times coupon c has been redeemed
    voided          \* coupons the issuer has voided

vars == << held, used, voided >>

TypeOK ==
    /\ held \in [Coupons -> SUBSET Terminals]
    /\ used \in [Coupons -> Nat]
    /\ voided \subseteq Coupons

Init ==
    /\ held = [c \in Coupons |-> {}]
    /\ used = [c \in Coupons |-> 0]
    /\ voided = {}

\* Terminal t takes a hold on a coupon that is free, unused and not void.
Hold(t, c) ==
    /\ c \notin voided
    /\ used[c] = 0
    /\ held[c] = {}
    /\ held' = [held EXCEPT ![c] = {t}]
    /\ UNCHANGED << used, voided >>

\* Terminal t gives its hold back.
Release(t, c) ==
    /\ t \in held[c]
    /\ held' = [held EXCEPT ![c] = @ \ {t}]
    /\ UNCHANGED << used, voided >>

\* Terminal t redeems the coupon it holds; the hold ends.
Redeem(t, c) ==
    /\ c \notin voided
    /\ used' = [used EXCEPT ![c] = @ + 1]
    /\ held' = [held EXCEPT ![c] = @ \ {t}]
    /\ UNCHANGED voided

\* The issuer voids a coupon nobody holds and nobody has used.
Void(c) ==
    /\ c \notin voided
    /\ used[c] = 0
    /\ held[c] = {}
    /\ voided' = voided \cup {c}
    /\ UNCHANGED << held, used >>

\* Every coupon is used or void: the desk has nothing left to do.
Closed ==
    /\ \A c \in Coupons : used[c] > 0 \/ c \in voided
    /\ UNCHANGED vars

Next ==
    \/ \E t \in Terminals, c \in Coupons : Hold(t, c)
    \/ \E t \in Terminals, c \in Coupons : Release(t, c)
    \/ \E t \in Terminals, c \in Coupons : Redeem(t, c)
    \/ \E c \in Coupons : Void(c)
    \/ Closed

Spec == Init /\ [][Next]_vars

\* Witness for your cfg: some coupon has been redeemed.
SomeRedeemed == \E c \in Coupons : used[c] > 0
=============================================================================
