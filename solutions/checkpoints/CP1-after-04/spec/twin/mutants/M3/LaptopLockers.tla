\* SPDX-License-Identifier: MIT
\* Copyright (c) 2026 Indicogni LLC
---------------------------- MODULE LaptopLockers ----------------------------
(* A bank of laptop lockers in a library: the lockers, the students who have
   borrowed a laptop, the IT desk that mends faulty ones, and a light over
   the bank that shows whether a laptop is waiting. It abstracts away which
   laptop is which, student cards, charging, and time: only how many laptops
   are where matters here. *)
EXTENDS Naturals

CONSTANTS
    Lockers,  \* lockers in the bank; the grader uses 3, so the bank can be
              \* full while a student waits to give a laptop back
    Laptops   \* laptops the library owns; the grader uses 4, one more than
              \* the lockers, so a spare starts at the IT desk

ASSUME Lockers > 0 /\ Laptops >= Lockers

VARIABLES
    stored,   \* laptops in lockers
    lent,     \* laptops out with students
    atDesk,   \* laptops at the IT desk
    light     \* the light over the bank: "green" or "red"

vars == << stored, lent, atDesk, light >>

TypeOK ==
    /\ stored \in 0..Lockers
    /\ lent \in 0..Laptops
    /\ atDesk \in 0..Laptops
    /\ light \in {"green", "red"}

\* >>> GAP g1 (checkpoint): the library opens with every locker filled; the laptops left over wait at the IT desk.
Init ==
    /\ stored = Lockers
    /\ lent = 0
    /\ atDesk = Laptops - Lockers
    /\ light = "green"
\* <<< GAP g1

\* >>> GAP g2 (checkpoint): a student takes a laptop from a locker.
Borrow ==
    /\ stored > 0
    /\ stored' = stored - 1
    /\ lent' = lent + 1
    /\ light' = IF stored' > 0 THEN "green" ELSE "red"
    /\ UNCHANGED atDesk
\* <<< GAP g2

\* >>> GAP g3 (checkpoint): a student puts a laptop back into a free locker.
GiveBack ==
    /\ lent > 0
    /\ stored < Lockers
    /\ stored' = stored + 1
    /\ lent' = lent - 1
    /\ light' = "green"
    /\ UNCHANGED atDesk
\* <<< GAP g3

\* >>> GAP g4 (checkpoint): a student with a faulty laptop hands it in at the IT desk instead of a locker.
ReportFault ==
    /\ lent > 0
    /\ lent' = lent - 1
    /\ atDesk' = atDesk + 1
    /\ UNCHANGED << stored, light >>
\* <<< GAP g4

\* >>> GAP g5 (checkpoint): the IT desk puts a mended laptop into a free locker.
Fix ==
    /\ atDesk > 0
    /\ stored < Lockers
    /\ stored' = stored + 1
    /\ light' = "green"
    /\ UNCHANGED << lent, atDesk >>
\* <<< GAP g5

\* >>> GAP g6 (checkpoint): the next-state relation, and the spec in the shape of every spec.
Next ==
    /\ \/ Borrow
       \/ GiveBack
       \/ ReportFault
       \/ Fix
    \* Bound for the grader, not part of the bug: the bug lets the count
    \* grow without end, and TypeOK' keeps the model finite. Mutant runs
    \* check only Safety, with deadlock checking off, so a state the bound
    \* strands is never counted as a kill.
    /\ TypeOK'

Spec == Init /\ [][Next]_vars
\* <<< GAP g6

\* The witness your cfg must reach: the spare has left the IT desk and a student has a laptop.
SpareLent == atDesk = 0 /\ lent > 0
=============================================================================
