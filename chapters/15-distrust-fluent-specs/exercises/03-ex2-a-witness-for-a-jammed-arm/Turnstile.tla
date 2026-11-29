\* SPDX-License-Identifier: MIT
\* Copyright (c) 2026 Indicogni LLC
------------------------------ MODULE Turnstile ------------------------------
(* A coin turnstile at a venue with a headcount. A coin adds one credit; a
   push spends one credit, turns the arm, and counts one person in. The
   venue uses the count for its fire-safety limit, so it must be right. It
   abstracts away coin values, people leaving, and jams. *)
EXTENDS Naturals

CONSTANT MaxCoins       \* coins the model accepts; the cfg uses 2, so credit
                        \* can build up before anyone pushes

VARIABLES
    credit,             \* coins paid and not yet used
    paid,               \* coins paid so far
    entries             \* people counted in so far

vars == << credit, paid, entries >>

TypeOK ==
    /\ credit \in 0..MaxCoins
    /\ paid \in 0..MaxCoins
    /\ entries \in 0..MaxCoins

Init ==
    /\ credit = 0
    /\ paid = 0
    /\ entries = 0

Coin ==
    /\ paid < MaxCoins
    /\ credit' = credit + 1
    /\ paid' = paid + 1
    /\ UNCHANGED entries

Push ==
    /\ credit > 0
    /\ credit' = credit - 1
    /\ entries' = entries + 1
    /\ UNCHANGED paid

\* Every coin is used: nothing else can happen.
Done ==
    /\ paid = MaxCoins
    /\ credit = 0
    /\ UNCHANGED vars

Next ==
    \/ Coin
    \/ Push
    \/ Done

Spec == Init /\ [][Next]_vars

\* Every coin is either unused credit or one person counted in.
Accounted == paid = credit + entries

\* >>> GAP g1 (core): a state the real turnstile reaches and the jammed one in MCTurnstile.tla never can.
W == FALSE                                   \* GAP
\* <<< GAP g1
=============================================================================
