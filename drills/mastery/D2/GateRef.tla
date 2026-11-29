\* SPDX-License-Identifier: MIT
\* Copyright (c) 2026 Indicogni LLC
-------------------------------- MODULE GateRef --------------------------------
(* The allotment as the society's rota describes it: who is waiting for a turn
   with the hose, and whose turn it is. Anyone may put their name down, and
   may cross it off again; the turn goes to one plot at a time, which ends it.
   No reel and no path. This file is supplied: do not change it. (The engine
   looks for the reference spec of a refinement step under this file name.) *)
EXTENDS Naturals

CONSTANT N      \* plots round the path, numbered 0 to N - 1

VARIABLES
    wants,      \* the set of plots waiting for a turn
    turn        \* the set of plots having their turn: empty, or one plot

Plots == 0..(N - 1)

Init ==
    /\ wants = {}
    /\ turn = {}

Request(p) ==
    /\ p \notin wants
    /\ p \notin turn
    /\ wants' = wants \cup {p}
    /\ UNCHANGED turn

Cancel(p) ==
    /\ p \in wants
    /\ wants' = wants \ {p}
    /\ UNCHANGED turn

Allot(p) ==
    /\ p \in wants
    /\ turn = {}
    /\ turn' = {p}
    /\ wants' = wants \ {p}

Release(p) ==
    /\ turn = {p}
    /\ turn' = {}
    /\ UNCHANGED wants

Next ==
    \/ \E p \in Plots : Request(p)
    \/ \E p \in Plots : Cancel(p)
    \/ \E p \in Plots : Allot(p)
    \/ \E p \in Plots : Release(p)

Spec == Init /\ [][Next]_<< wants, turn >>

\* The rota's promise: nobody stays on the list for ever. They get their
\* turn, or they cross their name off.
Liveness == \A p \in Plots : (p \in wants) ~> (p \notin wants)

\* Some plot is having its turn. HosepipeProps.live.cfg checks that your
\* mapping reaches such a state: a mapping that gives nobody a turn makes
\* every step of the allotment a stutter, and satisfies Spec and Liveness.
TurnTaken == turn # {}
=============================================================================
