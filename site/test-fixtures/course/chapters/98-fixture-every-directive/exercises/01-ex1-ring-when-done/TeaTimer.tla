\* SPDX-License-Identifier: MIT
\* Copyright (c) 2026 Indicogni LLC
---------------------------- MODULE TeaTimer ----------------------------
(* A throwaway fixture for the site build: a kitchen timer with two buttons.
   It abstracts away real time: one Tick step stands for one minute. *)
EXTENDS Naturals

CONSTANT Max   \* largest setting; the cfg uses Max = 3, enough to reach every dial position

VARIABLES left, running
vars == << left, running >>

TypeOK == /\ left \in 0..Max
          /\ running \in BOOLEAN

Init == /\ left = 0
        /\ running = FALSE

AddMinute == /\ ~running
             /\ left < Max
             /\ left' = left + 1
             /\ UNCHANGED running

Start == /\ ~running
         /\ left > 0
         /\ running' = TRUE
         /\ UNCHANGED left

Tick == /\ running
        /\ left > 0
        /\ left' = left - 1
        /\ UNCHANGED running

\* >>> GAP g1 (warm-up): Ring may only fire when the time has run out.
Ring == /\ running
        /\ TRUE                              \* GAP
        /\ running' = FALSE
        /\ UNCHANGED left
\* <<< GAP g1

Next == \/ AddMinute
        \/ Start
        \/ Tick
        \/ Ring

Spec == Init /\ [][Next]_vars

\* Wrong on purpose, so the fixture has a counterexample to show.
NeverRunsLong == ~(running /\ left = Max)

\* Witness for the passing cfg: the timer can be running.
CanRun == running
=============================================================================
