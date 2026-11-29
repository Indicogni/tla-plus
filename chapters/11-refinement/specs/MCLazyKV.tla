\* SPDX-License-Identifier: MIT
\* Copyright (c) 2026 Indicogni LLC
------------------------------- MODULE MCLazyKV -------------------------------
(* A first try at checking that LazyKV implements LooseKV. LooseKV's seen has
   no counterpart in LazyKV, so this mapping builds it from what the two
   copies hold now. Lesson 11-05 asks why that cannot work. *)
EXTENDS LazyKV

Held(k) == {NoVal, primary[k], replica[k]}

Loose == INSTANCE LooseKV WITH store <- primary, seen <- [k \in Keys |-> Held(k)]

LooseInit == Loose!Init
LooseStep == [][Loose!Next]_Loose!vars
=============================================================================
