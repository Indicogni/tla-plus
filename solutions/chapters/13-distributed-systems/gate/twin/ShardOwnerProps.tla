\* SPDX-License-Identifier: MIT
\* Copyright (c) 2026 Indicogni LLC
-------------------------- MODULE ShardOwnerProps --------------------------
(* Your properties for the shard ownership twin. The grader checks Safety
   and Liveness on your spec, on the reference spec, and on every mutant. *)
EXTENDS ShardOwner

\* >>> GAP g1 (twin): never two servers serving the shard at once. State it in terms of the variables.
Safety ==
    \A s, r \in Servers : (serving[s] > 0 /\ serving[r] > 0) => s = r
\* <<< GAP g1

\* >>> GAP g2 (twin): the shard is never left unserved for good.
Liveness == []<>(\E s \in Servers : serving[s] > 0)
\* <<< GAP g2
=============================================================================
