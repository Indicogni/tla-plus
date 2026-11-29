\* SPDX-License-Identifier: MIT
\* Copyright (c) 2026 Indicogni LLC
----------------------------- MODULE GateHidden -----------------------------
(* Hidden checks for gate 05, twin (library loans). The engine copies this
   file to GateHidden.tla and checks it against the learner's spec. *)
EXTENDS LibraryLoans

\* @lesson 05-02
RecordsAgree ==
    \A c \in Copies, t \in Titles, m \in Members : shelf[c, t] = m <=> <<c, t>> \in loans[m]

\* @lesson 05-01
OneCopyPerTitle == \A m \in Members, t \in Titles : Cardinality({c \in Copies : shelf[c, t] = m}) <= 1

\* @lesson 05-01
WithinLimit == \A m \in Members : Cardinality(loans[m]) <= Limit

\* Only the member who has a copy can return it: any step that is a
\* Return(m, c, t) starts from a shelf record that gives copy c of title t to m.
\* @lesson 05-02
OwnerReturns ==
    [][\A m \in Members, c \in Copies, t \in Titles : Return(m, c, t) => shelf[c, t] = m]_vars

\* @lesson 05-02
ShelfShape == shelf \in [Copies \X Titles -> Members \cup {OnShelf}]

\* @lesson 05-03
LoansShape == loans \in [Members -> SUBSET (Copies \X Titles)]

\* Your TypeOK, read on two charts that break it. StrayShelf has a title in
\* every shelf entry, where a member or OnShelf belongs. Swapped lists
\* <<title, copy>> on a card instead of <<copy, title>>. A TypeOK that accepts
\* a broken chart fails one of them. TLC reports a violation, or, for a
\* TypeOK left as TRUE, "The invariant of ... is equal to FALSE".
StrayShelf == INSTANCE LibraryLoans
    WITH shelf <- [x \in Copies \X Titles |-> CHOOSE t \in Titles : TRUE],
         loans <- [m \in Members |-> {}]
Swapped == INSTANCE LibraryLoans
    WITH shelf <- [x \in Copies \X Titles |-> OnShelf],
         loans <- [m \in Members |-> {<<CHOOSE t \in Titles : TRUE, CHOOSE c \in Copies : TRUE>>}]

\* @lesson 05-02
TypeOKRejectsStrayShelf == ~ StrayShelf!TypeOK

\* @lesson 05-03
TypeOKRejectsSwapped == ~ Swapped!TypeOK

\* @lesson 05-02
LimitHit == \E m \in Members : Cardinality(loans[m]) = Limit

\* @lesson 05-02
EveryTitleOut == \A t \in Titles : \E c \in Copies : shelf[c, t] # OnShelf

\* @lesson 05-01
BothCopiesOut == \E t \in Titles : \A c \in Copies : shelf[c, t] # OnShelf
=============================================================================
