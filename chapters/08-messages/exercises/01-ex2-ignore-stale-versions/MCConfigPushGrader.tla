\* SPDX-License-Identifier: MIT
\* Copyright (c) 2026 Indicogni LLC
-------------------------- MODULE MCConfigPushGrader --------------------------
(* The course's check of your Apply, with three versions, so that a stale
   version can arrive while a newer one is still in flight. The replica
   applies only versions that were pushed and arrived, and never moves
   backwards. Leave this file as it is. *)
EXTENDS ConfigPush

\* The replica holds no version the service has not pushed.
NoUnpushedVersion == current <= sent

\* The replica holds a version that left the network, not one still in it.
AppliedHasArrived == current = 0 \/ current \notin msgs

\* The replica never moves to an older version.
NeverBackwards == [][current' >= current]_vars
=============================================================================
