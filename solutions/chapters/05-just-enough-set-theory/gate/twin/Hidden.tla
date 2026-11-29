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

\* @lesson 05-02
ShelfShape == shelf \in [Copies \X Titles -> Members \cup {OnShelf}]

\* @lesson 05-03
LoansShape == loans \in [Members -> SUBSET (Copies \X Titles)]

\* @lesson 05-02
LimitHit == \E m \in Members : Cardinality(loans[m]) = Limit

\* @lesson 05-02
EveryTitleOut == \A t \in Titles : \E c \in Copies : shelf[c, t] # OnShelf

\* @lesson 05-01
BothCopiesOut == \E t \in Titles : \A c \in Copies : shelf[c, t] # OnShelf
=============================================================================
