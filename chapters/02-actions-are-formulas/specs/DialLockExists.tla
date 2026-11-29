\* SPDX-License-Identifier: MIT
\* Copyright (c) 2026 Indicogni LLC
---------------------------- MODULE DialLockExists ----------------------------
(* DialLock with each turn written with "there exists" instead of "or".
   "\E k \in S : P" is read "there exists k in S such that P". Over the set
   {1, 2} it means the same as P with k = 1, or P with k = 2, so this is the
   same lock: TLC reports the same reachable states. *)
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

\* The one change from DialLock: a click of 1 is up, a click of 2 is down.
TurnA ==
    /\ ~open
    /\ \E click \in {1, 2} : a' = (a + click) % 3
    /\ UNCHANGED << b, c, open >>

TurnB ==
    /\ ~open
    /\ \E click \in {1, 2} : b' = (b + click) % 3
    /\ UNCHANGED << a, c, open >>

TurnC ==
    /\ ~open
    /\ \E click \in {1, 2} : c' = (c + click) % 3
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

\* Witness: opening needs two wheels turned to the code first.
Opened == open
=============================================================================
