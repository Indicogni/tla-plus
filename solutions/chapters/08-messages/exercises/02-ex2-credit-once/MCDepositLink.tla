\* SPDX-License-Identifier: MIT
\* Copyright (c) 2026 Indicogni LLC
----------------------------- MODULE MCDepositLink -----------------------------
(* Course-written evidence for EXPLAIN.md: "fixing" the double credit by taking
   the top-up out of the network. No top-up is credited twice, but only
   because the model no longer duplicates: IgnoreDuplicate can never fire,
   and once both top-ups are credited nothing can happen, which TLC reports
   as a deadlock. *)
EXTENDS DepositLink

RemovingCredit(d) ==
    /\ d \in msgs
    /\ credits' = [credits EXCEPT ![d] = @ + 1]
    /\ msgs' = msgs \ {d}
    /\ UNCHANGED sent

RemovingNext ==
    \/ Send
    \/ \E d \in 1..N : RemovingCredit(d)
    \/ \E d \in 1..N : IgnoreDuplicate(d)

RemovingSpec == Init /\ [][RemovingNext]_vars
=============================================================================
