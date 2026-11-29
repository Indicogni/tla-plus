\* SPDX-License-Identifier: MIT
\* Copyright (c) 2026 Indicogni LLC
--------------------------- MODULE PettyCashByHand ---------------------------
(* Two clerks pay a bill each from one petty-cash tin, written by hand with
   a program counter. A clerk counts the cash, then takes the bill out and
   writes the payment in the book. This is the spec your PlusCal must match,
   step for step. Leave this file as it is. *)
EXTENDS Naturals

CONSTANTS
    Clerks,  \* the clerks; the cfg uses {c1, c2}: two can interleave
    Start,   \* cash in the tin at the start; the cfg uses 10
    Bill     \* each clerk's bill; the cfg uses 4, so both bills fit

VARIABLES
    pc,     \* pc[c]: the next step of clerk c
    cash,   \* cash in the tin
    paid,   \* payments written in the book
    seen    \* seen[c]: the cash clerk c counted

vars == << pc, cash, paid, seen >>

Init ==
    /\ pc = [c \in Clerks |-> "Count"]
    /\ cash = Start
    /\ paid = 0
    /\ seen = [c \in Clerks |-> 0]

Count(c) ==
    /\ pc[c] = "Count"
    /\ seen' = [seen EXCEPT ![c] = cash]
    /\ pc' = [pc EXCEPT ![c] = "Pay"]
    /\ UNCHANGED << cash, paid >>

Pay(c) ==
    /\ pc[c] = "Pay"
    /\ cash' = seen[c] - Bill
    /\ paid' = paid + 1
    /\ pc' = [pc EXCEPT ![c] = "Done"]
    /\ UNCHANGED seen

Next ==
    \E c \in Clerks :
        \/ Count(c)
        \/ Pay(c)

Spec == Init /\ [][Next]_vars
=============================================================================
