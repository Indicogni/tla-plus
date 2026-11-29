\* SPDX-License-Identifier: MIT
\* Copyright (c) 2026 Indicogni LLC
---------------------------- MODULE Turnstile ----------------------------
(* A coin turnstile: riders pay, then push through.
   A fixture gate for the engine's own tests. *)
EXTENDS Naturals

CONSTANT Limit   \* the grader uses 2: a second passed then needs a second paid

VARIABLES paid, passed

vars == << paid, passed >>

TypeOK ==
    /\ paid \in 0..Limit
    /\ passed \in 0..Limit

Init ==
    /\ paid = 0
    /\ passed = 0

\* >>> GAP g1 (gate): Coin adds one to paid, at most Limit in all.
Coin ==
    /\ paid < Limit
    /\ paid' = paid + 1
    /\ UNCHANGED << passed >>
\* <<< GAP g1

\* >>> GAP g2 (gate): Push adds one to passed, never beyond paid.
Push ==
    /\ passed < Limit
    /\ passed' = passed + 1
    /\ UNCHANGED << paid >>
\* <<< GAP g2

Next ==
    \/ Coin
    \/ Push

Spec == Init /\ [][Next]_vars

SomeonePassed == passed > 0
=============================================================================
