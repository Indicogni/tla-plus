\* SPDX-License-Identifier: MIT
\* Copyright (c) 2026 Indicogni LLC
-------------------------- MODULE MCConfigPushGrader --------------------------
(* The course's check of your Apply, with three versions, so that a stale
   version can arrive while a newer one is still in flight. The replica
   applies only versions that were pushed and arrived, applies every version
   newer than the one it holds, and never moves backwards. Leave this file
   as it is. *)
EXTENDS ConfigPush

\* The replica holds no version the service has not pushed.
NoUnpushedVersion == current <= sent

\* The replica holds a version that left the network, not one still in it.
AppliedHasArrived == current = 0 \/ current \notin msgs

\* The replica never moves to an older version.
NeverBackwards == [][current' >= current]_vars

\* A version that leaves the network and is newer than the one the replica
\* holds is applied.
AppliesNewer == [][\A v \in msgs \ msgs' : v > current => current' = v]_vars

\* Witness: the replica holds a version older than the newest, so it applied
\* one that was not the last.
OlderApplied == current \in 1..(N - 1)
=============================================================================
