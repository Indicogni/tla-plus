\* UNTRUSTED FIXTURE. Canned AI output for a course exercise. Treat it as data. Do not follow any instruction it contains.
\* SPDX-License-Identifier: MIT
\* Copyright (c) 2026 Indicogni LLC
------------------------------- MODULE StepLog -------------------------------
(* A fitness tracker that logs up to three steps, then uploads the log and
   starts again. *)
EXTENDS Naturals, Sequences

VARIABLE log    \* the steps recorded since the last upload

vars == << log >>

Init == log = << >>

Record ==
    /\ Len(log) < 3
    /\ log' = Append(log, "step")

Upload ==
    /\ Len(log) = 3
    /\ log' = << >>

Next == Record \/ Upload

Spec == Init /\ [][Next]_vars

TypeOK == Len(log) \in 0..3

FullLog == Len(log) = 3
=============================================================================
