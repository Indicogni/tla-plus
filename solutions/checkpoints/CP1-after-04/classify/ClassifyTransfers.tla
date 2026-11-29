\* SPDX-License-Identifier: MIT
\* Copyright (c) 2026 Indicogni LLC
---------------------------- MODULE ClassifyTransfers ----------------------------
(* Evidence for classify item 2 of CP1: two bank transfers that each finish
   once, after which no action of Next is enabled. Abstracted away: accounts,
   amounts, and everything a transfer does on the way to finishing. *)

VARIABLES first, second  \* each transfer is "pending" or "done"

vars == << first, second >>

TypeOK ==
    /\ first \in {"pending", "done"}
    /\ second \in {"pending", "done"}

Init ==
    /\ first = "pending"
    /\ second = "pending"

FinishFirst ==
    /\ first = "pending"
    /\ first' = "done"
    /\ UNCHANGED second

FinishSecond ==
    /\ second = "pending"
    /\ second' = "done"
    /\ UNCHANGED first

Next == FinishFirst \/ FinishSecond

Spec == Init /\ [][Next]_vars

\* The witness: both transfers have finished.
BothDone == first = "done" /\ second = "done"
=============================================================================
