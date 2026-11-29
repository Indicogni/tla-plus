\* SPDX-License-Identifier: MIT
\* Copyright (c) 2026 Indicogni LLC
----------------------------- MODULE HandbookPage -----------------------------
(* One page of a staff handbook on its way to publication: an author edits
   a draft, a reviewer approves it or sends it back, and a house-style bot
   tidies the formatting. Abstracted away: the words themselves (a revision
   number stands for the text), who the people are, and time. *)
EXTENDS Naturals

CONSTANT MaxRev \* revisions the model allows; the cfg uses 2, enough for
                \* an edit before and after a review

VARIABLES
    status, \* "draft", "review" or "approved"
    rev     \* the revision number of the text: it changes whenever the text does

vars == << status, rev >>

TypeOK ==
    /\ status \in {"draft", "review", "approved"}
    /\ rev \in 0..MaxRev

Init ==
    /\ status = "draft"
    /\ rev = 0

\* The author changes the text. Nobody may edit a page under review.
Edit ==
    /\ status # "review"
    /\ rev < MaxRev
    /\ rev' = rev + 1
    /\ UNCHANGED status

\* The house-style bot reformats a draft, which changes the text too.
Reformat ==
    /\ status = "draft"
    /\ rev < MaxRev
    /\ rev' = rev + 1
    /\ UNCHANGED status

Submit ==
    /\ status = "draft"
    /\ status' = "review"
    /\ UNCHANGED rev

Approve ==
    /\ status = "review"
    /\ status' = "approved"
    /\ UNCHANGED rev

Reject ==
    /\ status = "review"
    /\ status' = "draft"
    /\ UNCHANGED rev

\* To change an approved page, the author withdraws it to a draft first.
Withdraw ==
    /\ status = "approved"
    /\ status' = "draft"
    /\ UNCHANGED rev

Next ==
    \/ Edit
    \/ Reformat
    \/ Submit
    \/ Approve
    \/ Reject
    \/ Withdraw

Spec == Init /\ [][Next]_vars

\* The editor's rule: the text changes only while the page is a draft.
TextChangesOnlyInDraft == [][status = "draft"]_rev
=============================================================================
