\* SPDX-License-Identifier: MIT
\* Copyright (c) 2026 Indicogni LLC
-------------------------------- MODULE GateRef --------------------------------
(* The repair cafe as the host's clipboard describes it: who has asked for the
   iron, and who has it on loan. Anyone may ask, and may withdraw the request;
   the iron is lent to one bench at a time, which returns it. No stand and no
   hall. This file is supplied: do not change it. (The engine looks for the
   reference spec of a refinement step under this file name.) *)
EXTENDS Naturals

CONSTANT N      \* benches round the hall, numbered 0 to N - 1

VARIABLES
    asking,     \* the set of benches waiting for the iron
    lent        \* the set of benches that have the iron on loan: empty, or one bench

Benches == 0..(N - 1)

Init ==
    /\ asking = {}
    /\ lent = {}

Ask(b) ==
    /\ b \notin asking
    /\ b \notin lent
    /\ asking' = asking \cup {b}
    /\ UNCHANGED lent

Withdraw(b) ==
    /\ b \in asking
    /\ asking' = asking \ {b}
    /\ UNCHANGED lent

Lend(b) ==
    /\ b \in asking
    /\ lent = {}
    /\ lent' = {b}
    /\ asking' = asking \ {b}

Return(b) ==
    /\ lent = {b}
    /\ lent' = {}
    /\ UNCHANGED asking

Next ==
    \/ \E b \in Benches : Ask(b)
    \/ \E b \in Benches : Withdraw(b)
    \/ \E b \in Benches : Lend(b)
    \/ \E b \in Benches : Return(b)

Spec == Init /\ [][Next]_<< asking, lent >>

\* The clipboard's promise: nobody stays on the list for ever. They get the
\* iron, or they withdraw.
Liveness == \A b \in Benches : (b \in asking) ~> (b \notin asking)

\* Some bench has the iron on loan. SolderingIronProps.live.cfg checks that
\* your mapping reaches such a state: a mapping that lends the iron to nobody
\* makes every step of the cafe a stutter, and satisfies Spec and Liveness.
IronLent == lent # {}
=============================================================================
