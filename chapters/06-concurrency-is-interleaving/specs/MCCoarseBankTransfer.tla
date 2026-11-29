\* SPDX-License-Identifier: MIT
\* Copyright (c) 2026 Indicogni LLC
------------------------- MODULE MCCoarseBankTransfer -------------------------
(* CoarseBankTransfer from lesson 06-03, which passes, with one thing taken
   away: the Finished step. Nothing else changes. Lesson 06-05 asks what TLC
   says about the result. *)
EXTENDS CoarseBankTransfer

\* Next without Finished: the transfers' own steps and nothing else.
EndlessNext ==
    \E t \in Transfers :
        \/ Debit(t)
        \/ Credit(t)

EndlessSpec == Init /\ [][EndlessNext]_vars
=============================================================================
