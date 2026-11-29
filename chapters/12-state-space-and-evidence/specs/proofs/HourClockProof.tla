\* SPDX-License-Identifier: MIT
\* Copyright (c) 2026 Indicogni LLC
---------------------------- MODULE HourClockProof ----------------------------
(* A TLAPS proof that every behavior of HourClock satisfies TypeOK in every
   state. Optional tool: the course's checks do not run TLAPS, and the
   module TLAPS (which defines PTL) ships with TLAPS, not with TLC, so
   ./tla can only confirm that this file needs it. Output not shown: run it
   yourself, or see the optional-tools workflow. *)
EXTENDS HourClock, TLAPS

\* Step 1: every initial state has the right type.
LEMMA InitTyped == Init => TypeOK
  BY DEF Init, TypeOK

\* Step 2: a step of the spec, ticking or stuttering, keeps the type.
LEMMA StepTyped == TypeOK /\ [Next]_hour => TypeOK'
  BY DEF TypeOK, Next, Tick

\* Step 3: induction over the behavior, done by the temporal prover.
THEOREM AlwaysTyped == Spec => []TypeOK
  BY InitTyped, StepTyped, PTL DEF Spec
=============================================================================
