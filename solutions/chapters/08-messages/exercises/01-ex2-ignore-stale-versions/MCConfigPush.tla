\* SPDX-License-Identifier: MIT
\* Copyright (c) 2026 Indicogni LLC
----------------------------- MODULE MCConfigPush -----------------------------
(* Course-written evidence.
   - GuardedSpec, for EXPLAIN.md and the hints: a replica that refuses to
     take a stale version at all, instead of taking it and dropping it. The
     stale version stays in the network, Finished is never enabled, and the
     system gets stuck: TLC reports a deadlock.
   - LossySpec, for lesson 08-02: the fixed replica over a network with an
     explicit Lose. The replica can apply version 1, lose version 2, and end
     on version 1 with the network empty, so FinalIsLatest fails. *)
EXTENDS ConfigPush

GuardedApply(v) ==
    /\ v \in msgs
    /\ v > current
    /\ msgs' = msgs \ {v}
    /\ current' = v
    /\ UNCHANGED sent

GuardedNext ==
    \/ Push
    \/ \E v \in 1..N : GuardedApply(v)
    \/ Finished

GuardedSpec == Init /\ [][GuardedNext]_vars

\* The network loses version v.
Lose(v) ==
    /\ v \in msgs
    /\ msgs' = msgs \ {v}
    /\ UNCHANGED << sent, current >>

LossyNext ==
    \/ Next
    \/ \E v \in 1..N : Lose(v)

LossySpec == Init /\ [][LossyNext]_vars
=============================================================================
