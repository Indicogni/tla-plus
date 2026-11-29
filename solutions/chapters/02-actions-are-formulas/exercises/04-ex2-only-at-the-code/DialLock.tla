\* SPDX-License-Identifier: MIT
\* Copyright (c) 2026 Indicogni LLC
------------------------------- MODULE DialLock -------------------------------
(* A lock with three wheels, each showing a digit from 0 to 2, and the code
   2-0-1. While the lock is shut you may turn any wheel one click either way;
   it opens only at the code, and you may shut it again. It abstracts away
   the shackle, the springs and how fast hands move. Three digits per wheel
   keep the whole graph small enough to read. This is the lock from the
   lesson, with one requirement still to write. *)
EXTENDS Naturals

VARIABLES
    a, b, c,    \* the digit each wheel shows, 0 to 2
    open        \* TRUE when the shackle is open

vars == << a, b, c, open >>

\* "\A w \in S : P" is read "for all w in S, P".
TypeOK ==
    /\ \A w \in {a, b, c} : w \in 0..2
    /\ open \in BOOLEAN

Init ==
    /\ a = 0
    /\ b = 0
    /\ c = 0
    /\ open = FALSE

\* One click up or one click down; the wheel wraps around from 2 to 0.
\* "x % 3" is the remainder of x divided by 3, so (a + 2) % 3 is one click down.
TurnA ==
    /\ ~open
    /\ \/ a' = (a + 1) % 3
       \/ a' = (a + 2) % 3
    /\ UNCHANGED << b, c, open >>

TurnB ==
    /\ ~open
    /\ \/ b' = (b + 1) % 3
       \/ b' = (b + 2) % 3
    /\ UNCHANGED << a, c, open >>

TurnC ==
    /\ ~open
    /\ \/ c' = (c + 1) % 3
       \/ c' = (c + 2) % 3
    /\ UNCHANGED << a, b, open >>

Open ==
    /\ ~open
    /\ a = 2
    /\ b = 0
    /\ c = 1
    /\ open' = TRUE
    /\ UNCHANGED << a, b, c >>

Shut ==
    /\ open
    /\ open' = FALSE
    /\ UNCHANGED << a, b, c >>

Next ==
    \/ TurnA
    \/ TurnB
    \/ TurnC
    \/ Open
    \/ Shut

Spec == Init /\ [][Next]_vars

\* The requirement, as a filter on states: whenever the lock is open, every
\* wheel shows its digit of the code.
\* >>> GAP g1 (core): write OpenOnlyAtCode: whenever the lock is open, the wheels show 2, 0 and 1.
OpenOnlyAtCode == open => (a = 2 /\ b = 0 /\ c = 1)
\* <<< GAP g1

\* Witness: opening needs two wheels turned to the code first.
Opened == open
=============================================================================
