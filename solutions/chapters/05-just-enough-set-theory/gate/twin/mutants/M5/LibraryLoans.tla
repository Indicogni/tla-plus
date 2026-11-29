\* SPDX-License-Identifier: MIT
\* Copyright (c) 2026 Indicogni LLC
---------------------------- MODULE LibraryLoans ----------------------------
(* Lending books at a small library. The shelf records where every copy of
   every title is, and each member's card lists what they have borrowed;
   the two must always agree. It abstracts away due dates, fines,
   reservations and renewals. *)
EXTENDS Naturals, FiniteSets

CONSTANTS
    Copies,  \* the copy labels each title has; the grader uses copyA and
             \* copyB, so two members can hold the same title at once
    Titles,  \* the titles; the grader uses atlas, novel and poems, one more
             \* than Limit, so the limit can bind
    Members, \* who can borrow; the grader uses m1 and m2
    OnShelf, \* a model value: that copy is on the shelf
    Limit    \* the most loans one member may hold; the grader uses 2

VARIABLES
    shelf,   \* shelf[c, t] is the member holding copy c of title t, or OnShelf
    loans    \* loans[m] is the set of <<copy, title>> pairs member m has borrowed

vars == << shelf, loans >>

\* >>> GAP g1 (gate): what kind of value shelf and loans hold. shelf is a function of two arguments, a copy and a title.
TypeOK ==
    /\ shelf \in [Copies \X Titles -> Members \cup {OnShelf}]
    /\ loans \in [Members -> SUBSET (Copies \X Titles)]
\* <<< GAP g1

\* >>> GAP g2 (gate): every copy is on the shelf, and nobody has borrowed anything.
Init ==
    /\ shelf = [x \in Copies \X Titles |-> OnShelf]
    /\ loans = [m \in Members |-> {}]
\* <<< GAP g2

\* >>> GAP g3 (gate): member m borrows copy c of title t, following every rule in the README.
Borrow(m, c, t) ==
    /\ shelf[c, t] = OnShelf
    /\ \A x \in loans[m] : x[2] # t
    /\ Cardinality(loans[m]) < Limit
    /\ shelf' = [shelf EXCEPT ![c, t] = m]
    /\ loans' = [loans EXCEPT ![m] = @ \cup {<<c, t>>}]
\* <<< GAP g3

\* >>> GAP g4 (gate): member m returns copy c of title t, which m has borrowed.
Return(m, c, t) ==
    /\ shelf[c, t] # OnShelf
    /\ shelf' = [shelf EXCEPT ![c, t] = OnShelf]
    /\ loans' = [loans EXCEPT ![m] = @ \ {<<c, t>>}]
\* <<< GAP g4

Next ==
    \/ \E m \in Members, c \in Copies, t \in Titles : Borrow(m, c, t)
    \/ \E m \in Members, c \in Copies, t \in Titles : Return(m, c, t)

Spec == Init /\ [][Next]_vars

\* The witness your cfg must reach: some member is at the loan limit.
LimitReached == \E m \in Members : Cardinality(loans[m]) = Limit
=============================================================================
