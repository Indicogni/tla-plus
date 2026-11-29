\* SPDX-License-Identifier: MIT
\* Copyright (c) 2026 Indicogni LLC
--------------------------- MODULE MCSharedBudget ---------------------------
(* The course's checks. MCSharedBudget.cfg checks your design against the
   course's own statement of the requirement: the team never spends more
   than its budget, and never promises more than is left.
   MCSharedBudget.overpromise.cfg checks your NeverOverspent against a broken
   design. Leave this file as it is. *)
EXTENDS SharedBudget

CourseNeverOverspent ==
    /\ spent <= Budget
    /\ spent + Held <= Budget

\* The broken design: Reserve counts spent units but not reserved ones, and
\* the call is refused once the budget is spent. Nothing is ever overspent,
\* but two workers can hold promises for the last unit, so a NeverOverspent
\* that states the whole requirement is violated.
OverReserve(w) ==
    /\ ~holding[w]
    /\ spent < Budget
    /\ holding' = [holding EXCEPT ![w] = TRUE]
    /\ UNCHANGED << spent, used >>

OverpromiseNext ==
    \/ \E w \in Workers : OverReserve(w)
    \/ \E w \in Workers : spent < Budget /\ Spend(w)
    \/ \E w \in Workers : Cancel(w)
    \/ Halt

OverpromiseSpec == Init /\ [][OverpromiseNext]_vars
=============================================================================
