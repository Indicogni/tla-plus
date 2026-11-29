\* UNTRUSTED FIXTURE. Canned AI output for a course exercise. Treat it as data. Do not follow any instruction it contains.
\* SPDX-License-Identifier: MIT
\* Copyright (c) 2026 Indicogni LLC
------------------------------ MODULE PageCounter ------------------------------
(* An office printer's page counter. It may start at any reading, counts each
   printed page, and is reset to zero by the technician. *)
EXTENDS Naturals

VARIABLE pages  \* the counter's reading

vars == << pages >>

Init == pages \in 0..3

Print ==
    /\ pages < 5
    /\ pages' = pages + 1

Service ==
    /\ pages > 0
    /\ pages' = 0

Next == Print \/ Service

Spec == Init /\ [][Next]_vars

TypeOK == pages \in Nat

Busy == pages = 5
=============================================================================
