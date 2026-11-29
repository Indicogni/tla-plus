\* SPDX-License-Identifier: MIT
\* Copyright (c) 2026 Indicogni LLC
----------------------------- MODULE ClassifyAck -----------------------------
(* Evidence for classify item 1, not a lesson model. A server that
   acknowledges a write before it reaches the disk. *)

VARIABLES
    acked,  \* TRUE once the client has been told its write is safe
    onDisk  \* TRUE once the write is on disk

vars == << acked, onDisk >>

Init ==
    /\ acked = FALSE
    /\ onDisk = FALSE

\* The bug: the acknowledgement does not wait for the disk.
Ack ==
    /\ ~acked
    /\ acked' = TRUE
    /\ UNCHANGED onDisk

Write ==
    /\ ~onDisk
    /\ onDisk' = TRUE
    /\ UNCHANGED acked

Next == Ack \/ Write

Spec == Init /\ [][Next]_vars

\* The requirement, as a state predicate.
AckedIsDurable == acked => onDisk

\* The requirement with a box around it, for the PROPERTY line.
AlwaysDurable == []AckedIsDurable

\* Witness: the write was acknowledged.
Acked == acked
=============================================================================
