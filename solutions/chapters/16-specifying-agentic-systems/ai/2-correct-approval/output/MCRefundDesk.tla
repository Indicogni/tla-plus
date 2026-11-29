\* SPDX-License-Identifier: MIT
\* Copyright (c) 2026 Indicogni LLC
---------------------------- MODULE MCRefundDesk ----------------------------
(* Course evidence for 16-ai2: two hand-written broken versions of the AI's
   refund flow, one per invariant. If the invariants are worth anything, each
   must catch its broken version. *)
EXTENDS RefundDesk

\* Broken version 1: a large refund skips the approver.
SkipPropose(r) ==
    /\ stage[r] = "new"
    /\ \E s \in {"small", "large"} :
          /\ size' = [size EXCEPT ![r] = s]
          /\ stage' = [stage EXCEPT ![r] = "approved"]
          /\ approver' = [approver EXCEPT ![r] = IF s = "large" THEN "none" ELSE "auto"]
    /\ UNCHANGED payouts

SkipNext ==
    \/ \E r \in Requests : SkipPropose(r)
    \/ \E r \in Requests : Approve(r)
    \/ \E r \in Requests : Deny(r)
    \/ \E r \in Requests : Pay(r)
    \/ Settled

SkipSpec == Init /\ [][SkipNext]_vars

\* Broken version 2: paying leaves the request approved, so it can be paid again.
RepeatPay(r) ==
    /\ stage[r] = "approved"
    /\ payouts' = [payouts EXCEPT ![r] = payouts[r] + 1]
    /\ UNCHANGED << stage, size, approver >>

TwiceNext ==
    \/ \E r \in Requests : Propose(r)
    \/ \E r \in Requests : Approve(r)
    \/ \E r \in Requests : Deny(r)
    \/ \E r \in Requests : RepeatPay(r)
    \/ Settled

TwiceSpec == Init /\ [][TwiceNext]_vars
=============================================================================
