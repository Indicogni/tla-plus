\* SPDX-License-Identifier: MIT
\* Copyright (c) 2026 Indicogni LLC
------------------------- MODULE MCDiningPhilosophers -------------------------
(* The course's check of your fairness. CeilingSpec is the most you may
   assume: strong fairness on everything a philosopher does once hungry, and
   nothing about getting hungry. MCDiningPhilosophers.cfg checks that every
   behavior of CeilingSpec satisfies your LiveSpec. Leave this file as it is. *)
EXTENDS DiningPhilosophers

CeilingSpec ==
    /\ Spec
    /\ \A p \in Phils : SF_vars(TakeFirst(p))
    /\ \A p \in Phils : SF_vars(TakeSecond(p))
    /\ \A p \in Phils : SF_vars(PutDown(p))
=============================================================================
