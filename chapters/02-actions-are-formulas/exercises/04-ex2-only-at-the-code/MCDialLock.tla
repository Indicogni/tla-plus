\* SPDX-License-Identifier: MIT
\* Copyright (c) 2026 Indicogni LLC
------------------------------ MODULE MCDialLock ------------------------------
(* The course's test of your OpenOnlyAtCode, in four broken locks. In each
   of the first three, one wheel is worn: the lock also opens when the other
   two wheels are right and the worn one shows a wrong digit. A requirement
   that says what the lesson's lock does must fail in every one of them. The
   fourth lock is forced open at every wrong combination, and your
   requirement must reject each of those states. Leave this file as it is. *)
EXTENDS DialLock

\* Opens with wheel a wrong, b and c right.
WornA ==
    /\ ~open
    /\ a # 2
    /\ b = 0
    /\ c = 1
    /\ open' = TRUE
    /\ UNCHANGED << a, b, c >>

\* Opens with wheel b wrong, a and c right.
WornB ==
    /\ ~open
    /\ a = 2
    /\ b # 0
    /\ c = 1
    /\ open' = TRUE
    /\ UNCHANGED << a, b, c >>

\* Opens with wheel c wrong, a and b right.
WornC ==
    /\ ~open
    /\ a = 2
    /\ b = 0
    /\ c # 1
    /\ open' = TRUE
    /\ UNCHANGED << a, b, c >>

SpecWornA == Init /\ [][Next \/ WornA]_vars
SpecWornB == Init /\ [][Next \/ WornB]_vars
SpecWornC == Init /\ [][Next \/ WornC]_vars

\* A lock forced open by a burglar: it opens at every combination where the
\* real lock's Open is not possible, and never at the code. Every open state
\* it reaches is one your requirement must reject.
Force ==
    /\ ~open
    /\ ~ENABLED Open
    /\ open' = TRUE
    /\ UNCHANGED << a, b, c >>

SpecForced == Init /\ [][TurnA \/ TurnB \/ TurnC \/ Force \/ Shut]_vars

\* The course's check for the forced lock: no open state passes your filter.
RejectsForced == ~open \/ ~OpenOnlyAtCode
=============================================================================
