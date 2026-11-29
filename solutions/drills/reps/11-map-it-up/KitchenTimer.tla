\* SPDX-License-Identifier: MIT
\* Copyright (c) 2026 Indicogni LLC
----------------------------- MODULE KitchenTimer -----------------------------
(* A kitchen timer with a two-digit display and a blinking colon. Each tick
   takes one off the ones digit, borrowing from the tens digit at zero. It
   abstracts away the buzzer and the buttons. *)
EXTENDS Naturals

CONSTANTS
    Start   \* seconds at the start; the cfg uses 12, so a tick must borrow

VARIABLES
    tens,   \* the left digit
    ones,   \* the right digit
    colon   \* TRUE while the colon is lit

vars == << tens, ones, colon >>

TypeOK ==
    /\ tens \in 0..9
    /\ ones \in 0..9
    /\ colon \in BOOLEAN

Init ==
    /\ tens = Start \div 10
    /\ ones = Start % 10
    /\ colon = TRUE

Tick ==
    /\ tens + ones > 0
    /\ IF ones > 0
          THEN /\ ones' = ones - 1
               /\ tens' = tens
          ELSE /\ ones' = 9
               /\ tens' = tens - 1
    /\ UNCHANGED colon

Blink ==
    /\ colon' = ~colon
    /\ UNCHANGED << tens, ones >>

Next ==
    \/ Tick
    \/ Blink

Spec == Init /\ [][Next]_vars /\ WF_vars(Tick)

\* >>> GAP g1 (core): the refinement mapping. Which number of seconds does the display show?
Abstract == INSTANCE Countdown WITH left <- 10 * tens + ones
\* <<< GAP g1

\* The claim the cfg checks: every behavior of the kitchen timer, read
\* through the mapping, is a behavior of the abstract countdown.
AbstractSpec == Abstract!Spec

\* Witness: the display reads 00.
AtZero == tens = 0 /\ ones = 0
=============================================================================
