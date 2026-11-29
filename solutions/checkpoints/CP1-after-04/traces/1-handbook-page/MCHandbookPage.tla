\* SPDX-License-Identifier: MIT
\* Copyright (c) 2026 Indicogni LLC
---------------------------- MODULE MCHandbookPage ----------------------------
(* A check on the answer to trace task 1, not a lesson model. The answer
   says two things that must hold beyond the one trace TLC printed:
   only Edit can change the text of a page that is not a draft, and the
   last state of the trace, an approved page at revision 1, is also
   reached by behaviors that obey the editor's rule, so no state predicate
   could flag it. *)
EXTENDS HandbookPage

\* Every step that changes the text of a page that is not a draft is an Edit.
OnlyEditBreaksRule == [][(status # "draft" /\ rev' # rev) => Edit]_vars

\* The last state of the trace.
ApprovedRevOne == status = "approved" /\ rev = 1

\* Edit as the editor meant it: drafts only.
DraftEdit ==
    /\ status = "draft"
    /\ rev < MaxRev
    /\ rev' = rev + 1
    /\ UNCHANGED status

FixedNext ==
    \/ DraftEdit
    \/ Reformat
    \/ Submit
    \/ Approve
    \/ Reject
    \/ Withdraw

FixedSpec == Init /\ [][FixedNext]_vars
=============================================================================
