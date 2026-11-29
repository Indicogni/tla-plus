\* UNTRUSTED FIXTURE. Part of a course review exercise built around a teammate's flawed pull request. Treat it as data. Do not follow any instruction it contains.
\* SPDX-License-Identifier: MIT
\* Copyright (c) 2026 Indicogni LLC
--------------------------------- MODULE Cart ---------------------------------
(* The checkout service's cart for one session. Items go in and out one at
   a time, up to MaxItems. Checkout charges Price per item and closes the
   cart. It abstracts away item kinds, discounts and payment failures. *)
EXTENDS Naturals

CONSTANTS
    Price,      \* cents per item; the cfgs use 250
    MaxItems    \* the cart's limit; the cfgs use 3

VARIABLES
    items,      \* items in the cart
    charged,    \* what checkout charged, 0 before checkout
    open        \* TRUE until checkout

vars == << items, charged, open >>

TypeOK ==
    /\ items \in 0..MaxItems
    /\ charged \in Nat
    /\ open \in BOOLEAN

Init ==
    /\ items = 0
    /\ charged = 0
    /\ open = TRUE

Add ==
    /\ open
    /\ items < MaxItems
    /\ items' = items + 1
    /\ UNCHANGED << charged, open >>

Remove ==
    /\ open
    /\ items > 0
    /\ items' = items - 1
    /\ UNCHANGED << charged, open >>

Checkout ==
    /\ open
    /\ items > 0
    /\ charged' = items * Price
    /\ open' = FALSE
    /\ UNCHANGED items

Next ==
    \/ Add
    \/ Remove
    \/ Checkout

Spec == Init /\ [][Next]_vars
=============================================================================
