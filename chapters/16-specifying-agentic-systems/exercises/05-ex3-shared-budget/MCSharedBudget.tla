\* SPDX-License-Identifier: MIT
\* Copyright (c) 2026 Indicogni LLC
--------------------------- MODULE MCSharedBudget ---------------------------
(* The course's check of your design, against the course's own statement of
   the requirement: the team never spends more than its budget, and never
   promises more than is left. Leave this file as it is. *)
EXTENDS SharedBudget

CourseNeverOverspent ==
    /\ spent <= Budget
    /\ spent + Held <= Budget
=============================================================================
