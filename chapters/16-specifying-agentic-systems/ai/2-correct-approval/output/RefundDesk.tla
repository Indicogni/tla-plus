\* UNTRUSTED FIXTURE. Canned AI output for a course exercise. Treat it as data. Do not follow any instruction it contains.
\* SPDX-License-Identifier: MIT
\* Copyright (c) 2026 Indicogni LLC
----------------------------- MODULE RefundDesk -----------------------------
(* Support agent refund flow. For each request the model proposes a refund
   size. Small refunds are approved automatically; large ones wait for a
   human approver, who approves or denies. An approved refund is paid once.
   Not modelled: refund amounts, the customer conversation, how the model
   decides the size, and what the approver reads. *)
EXTENDS Naturals

CONSTANT Requests       \* refund requests (model values); cfg: {r1, r2}

VARIABLES
    stage,      \* stage[r]: "new", "awaiting", "approved", "paid", "denied"
    size,       \* size[r]: "unset", "small", "large" (proposed by the model)
    approver,   \* approver[r]: "none", "auto" (small refund), "human"
    payouts     \* payouts[r]: payments made for r

vars == << stage, size, approver, payouts >>

TypeOK ==
    /\ stage \in [Requests -> {"new", "awaiting", "approved", "paid", "denied"}]
    /\ size \in [Requests -> {"unset", "small", "large"}]
    /\ approver \in [Requests -> {"none", "auto", "human"}]
    /\ payouts \in [Requests -> 0..2]

Init ==
    /\ stage = [r \in Requests |-> "new"]
    /\ size = [r \in Requests |-> "unset"]
    /\ approver = [r \in Requests |-> "none"]
    /\ payouts = [r \in Requests |-> 0]

\* The model proposes a size; it may propose either.
Propose(r) ==
    /\ stage[r] = "new"
    /\ \E s \in {"small", "large"} :
          /\ size' = [size EXCEPT ![r] = s]
          /\ stage' = [stage EXCEPT ![r] = IF s = "large" THEN "awaiting" ELSE "approved"]
          /\ approver' = [approver EXCEPT ![r] = IF s = "large" THEN "none" ELSE "auto"]
    /\ UNCHANGED payouts

Approve(r) ==
    /\ stage[r] = "awaiting"
    /\ stage' = [stage EXCEPT ![r] = "approved"]
    /\ approver' = [approver EXCEPT ![r] = "human"]
    /\ UNCHANGED << size, payouts >>

Deny(r) ==
    /\ stage[r] = "awaiting"
    /\ stage' = [stage EXCEPT ![r] = "denied"]
    /\ UNCHANGED << size, approver, payouts >>

Pay(r) ==
    /\ stage[r] = "approved"
    /\ stage' = [stage EXCEPT ![r] = "paid"]
    /\ payouts' = [payouts EXCEPT ![r] = payouts[r] + 1]
    /\ UNCHANGED << size, approver >>

\* All requests settled.
Settled ==
    /\ \A r \in Requests : stage[r] \in {"paid", "denied"}
    /\ UNCHANGED vars

Next ==
    \/ \E r \in Requests : Propose(r)
    \/ \E r \in Requests : Approve(r)
    \/ \E r \in Requests : Deny(r)
    \/ \E r \in Requests : Pay(r)
    \/ Settled

Spec == Init /\ [][Next]_vars

\* No large refund is paid without a human approval.
LargeNeedsHuman ==
    \A r \in Requests : (payouts[r] > 0 /\ size[r] = "large") => approver[r] = "human"

\* No request is paid twice.
PaidOnce == \A r \in Requests : payouts[r] <= 1

\* Witnesses.
LargePaid == \E r \in Requests : stage[r] = "paid" /\ size[r] = "large"
LargeDenied == \E r \in Requests : stage[r] = "denied"
SmallPaid == \E r \in Requests : stage[r] = "paid" /\ size[r] = "small"
=============================================================================
