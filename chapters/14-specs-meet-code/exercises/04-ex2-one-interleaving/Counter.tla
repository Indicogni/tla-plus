\* SPDX-License-Identifier: MIT
\* Copyright (c) 2026 Indicogni LLC
------------------------------- MODULE Counter -------------------------------
(* A shared page-view counter. Each increment adds one, in one indivisible
   step: the contract. The service under test implements it as a read of
   the counter followed by a write of the value read plus one, with no lock.
   It abstracts away storage and who asked. *)
EXTENDS Naturals

CONSTANT Workers    \* the cfg uses {"w1", "w2"}: two are enough to interleave

VARIABLE x          \* the counter

vars == << x >>

TypeOK == x \in Nat

Init == x = 0

Inc(w) == x' = x + 1

Next == \E w \in Workers : Inc(w)

Spec == Init /\ [][Next]_vars
=============================================================================
