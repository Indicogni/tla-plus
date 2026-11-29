\* SPDX-License-Identifier: MIT
\* Copyright (c) 2026 Indicogni LLC
--------------------------- MODULE MCLastCroissant ---------------------------
(* A check on the answer to trace task 1, not a lesson model. The answer
   says that whatever order TLC prints, the step that oversells is a Sell
   by a barista whose glance at the case is out of date: the other barista
   sold after it was taken. This module checks that over every behavior. *)
EXTENDS LastCroissant

\* Every step that breaks the rule is a Sell on a stale glance.
BreakIsStaleSell ==
    [][(NeverOversold /\ ~NeverOversold') =>
          \E b \in Baristas : Sell(b) /\ saw[b] # stock]_vars

\* Witness: the rule really is broken in this model.
Oversold == ~NeverOversold
=============================================================================
