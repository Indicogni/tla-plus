\* SPDX-License-Identifier: MIT
\* Copyright (c) 2026 Indicogni LLC
--------------------------- MODULE MCPayApproval ---------------------------
(* The course's checks of the PaidAsApproved you write. Leave this file as
   it is.

   PerRequestSpec is a correct design: a corrected payment goes back to the
   human, and its old approval is dropped. It pays different amounts in one
   run, each approved, so a PaidAsApproved that states the requirement must
   pass on it.

   StickySpec is the lesson's sticky design: after one approval, later
   payments in the session run under it. Every amount is the same here, so a
   PaidAsApproved that compares only amounts cannot see the stale approval;
   one that states the requirement must fail on it. *)
EXTENDS PayApproval

\* A correction sends a payment back to the approval screen.
ReapproveAmend ==
    /\ phase \in {"approval", "tool"}
    /\ pending.tool \in Risky
    /\ \E a \in Amounts :
          /\ a # pending.amount
          /\ pending' = [pending EXCEPT !.amount = a]
    /\ phase' = "approval"
    /\ grant' = NoGrant
    /\ UNCHANGED << calls, audit >>

PerRequestNext ==
    \/ CallModel
    \/ Approve
    \/ Deny
    \/ ReapproveAmend
    \/ RunTool
    \/ OutOfBudget
    \/ Halt

PerRequestSpec == Init /\ [][PerRequestNext]_vars

\* Witness: one run pays two different amounts.
PaidTwoAmounts ==
    \E i, j \in 1..Len(audit) :
        /\ audit[i].tool \in Risky
        /\ audit[j].tool \in Risky
        /\ audit[i].amount # audit[j].amount

\* The sticky design: with an approval on record, a payment skips the human,
\* and running a tool keeps the approval for the rest of the session.
StickyModel ==
    /\ phase = "model"
    /\ calls < Budget
    /\ calls' = calls + 1
    /\ \/ \E c \in Calls :
             /\ pending' = c
             /\ phase' = IF c.tool \in Risky /\ grant = NoGrant
                         THEN "approval" ELSE "tool"
       \/ /\ pending' = NoCall
          /\ phase' = "done"
    /\ UNCHANGED << grant, audit >>

StickyRunTool ==
    /\ phase = "tool"
    /\ audit' = Append(audit, [tool |-> pending.tool, amount |-> pending.amount,
                               call |-> calls, grant |-> grant])
    /\ pending' = NoCall
    /\ phase' = "model"
    /\ UNCHANGED << calls, grant >>

StickyNext ==
    \/ StickyModel
    \/ Approve
    \/ Deny
    \/ StickyRunTool
    \/ OutOfBudget
    \/ Halt

StickySpec == Init /\ [][StickyNext]_vars
=============================================================================
