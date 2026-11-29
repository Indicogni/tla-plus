\* SPDX-License-Identifier: MIT
\* Copyright (c) 2026 Indicogni LLC
----------------------------- MODULE MCConfigPush -----------------------------
(* Course-written evidence for EXPLAIN.md and the hints: a replica that refuses
   to take a stale version at all, instead of taking it and dropping it. The
   stale version stays in the network, Finished is never enabled, and the
   system gets stuck: TLC reports a deadlock. *)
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
=============================================================================
