\* SPDX-License-Identifier: MIT
\* Copyright (c) 2026 Indicogni LLC
---------------------------- MODULE ClassifyCrash ----------------------------
(* Evidence for classify item 6, not a lesson model. A server with a memory
   buffer and a disk, whose Crash action says nothing about the disk. *)

VARIABLES
    up,     \* TRUE while the server runs
    mem,    \* TRUE while a write sits in memory
    disk    \* TRUE once the write is on disk

vars == << up, mem, disk >>

Init ==
    /\ up = TRUE
    /\ mem = FALSE
    /\ disk = FALSE

Buffer ==
    /\ up
    /\ ~mem
    /\ ~disk
    /\ mem' = TRUE
    /\ UNCHANGED << up, disk >>

Flush ==
    /\ up
    /\ mem
    /\ mem' = FALSE
    /\ disk' = TRUE
    /\ UNCHANGED up

\* The gap: no word about disk.
Crash ==
    /\ up
    /\ up' = FALSE
    /\ mem' = FALSE

Restart ==
    /\ ~up
    /\ up' = TRUE
    /\ UNCHANGED << mem, disk >>

Next == Buffer \/ Flush \/ Crash \/ Restart

Spec == Init /\ [][Next]_vars
=============================================================================
