\* SPDX-License-Identifier: MIT
\* Copyright (c) 2026 Indicogni LLC
------------------------------- MODULE Spooler -------------------------------
(* A print spooler for one printer, written in the fluent style of 15-01.
   Jobs are submitted, wait in the queue, print one at a time, and finish.
   It abstracts away pages, paper and job order: the queue is a set. *)
EXTENDS Naturals, FiniteSets

CONSTANT Jobs           \* job ids; how many is the cfg's business

VARIABLES
    queued,             \* submitted jobs waiting for the printer
    printing,           \* jobs the printer is working on
    printed             \* finished jobs

vars == << queued, printing, printed >>

TypeOK ==
    /\ queued \subseteq Jobs
    /\ printing \subseteq Jobs
    /\ printed \subseteq Jobs

Init ==
    /\ queued = {}
    /\ printing = {}
    /\ printed = {}

\* A user submits job j.
Submit(j) ==
    /\ j \notin queued \cup printing \cup printed
    /\ queued' = queued \cup {j}
    /\ UNCHANGED << printing, printed >>

\* The printer starts job j.
Start(j) ==
    /\ j \in queued
    /\ queued' = queued \ {j}
    /\ printing' = printing \cup {j}
    /\ UNCHANGED printed

\* The printer finishes job j.
Finish(j) ==
    /\ j \in printing
    /\ printing' = printing \ {j}
    /\ printed' = printed \cup {j}
    /\ UNCHANGED queued

Next ==
    \/ \E j \in Jobs : Submit(j)
    \/ \E j \in Jobs : Start(j)
    \/ \E j \in Jobs : Finish(j)

Spec == Init /\ [][Next]_vars

\* The requirement: one printer prints one job at a time.
OnePrinting == Cardinality(printing) <= 1

\* Witness: something has been printed.
SomethingPrinted == printed # {}
=============================================================================
