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
Init == FALSE                                \* GAP
\* <<< GAP g1

\* >>> GAP g2 (checkpoint): a student takes a laptop from a locker.
Borrow ==
    /\ FALSE                                 \* GAP
    /\ UNCHANGED vars
\* <<< GAP g2

\* >>> GAP g3 (checkpoint): a student puts a laptop back into a free locker.
GiveBack ==
    /\ FALSE                                 \* GAP
    /\ UNCHANGED vars
\* <<< GAP g3

\* >>> GAP g4 (checkpoint): a student with a faulty laptop hands it in at the IT desk instead of a locker.
ReportFault ==
    /\ FALSE                                 \* GAP
    /\ UNCHANGED vars
\* <<< GAP g4

\* >>> GAP g5 (checkpoint): the IT desk puts a mended laptop into a free locker.
Fix ==
    /\ FALSE                                 \* GAP
    /\ UNCHANGED vars
\* <<< GAP g5

\* >>> GAP g6 (checkpoint): the next-state relation, and the spec in the shape of every spec.
Next == FALSE                                \* GAP

Spec == Init                                 \* GAP
\* <<< GAP g6

\* The witness your cfg must reach: the spare has left the IT desk and a student has a laptop.
SpareLent == atDesk = 0 /\ lent > 0
=============================================================================
