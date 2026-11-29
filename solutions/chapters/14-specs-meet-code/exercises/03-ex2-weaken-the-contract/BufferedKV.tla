\* SPDX-License-Identifier: MIT
\* Copyright (c) 2026 Indicogni LLC
------------------------------ MODULE BufferedKV ------------------------------
(* A weaker contract for the key-value store: what kv.py actually promises.
   A put is acknowledged as soon as it is in memory. A flush makes every
   acknowledged put durable. A crash loses whatever was not flushed. Reads
   see memory. It abstracts away the order of the buffer, the disk format
   and timing. *)
EXTENDS Naturals

CONSTANTS
    Keys,   \* the cfgs use {"a", "b"}, the keys sim.py writes
    Vals    \* the cfgs use {1, 2}. Every key starts at 0.

VARIABLES
    mem,    \* what a read returns
    disk,   \* what survives a crash
    up      \* TRUE while the server answers requests

vars == << mem, disk, up >>

TypeOK ==
    /\ mem \in [Keys -> Vals \cup {0}]
    /\ disk \in [Keys -> Vals \cup {0}]
    /\ up \in BOOLEAN

Init ==
    /\ mem = [k \in Keys |-> 0]
    /\ disk = [k \in Keys |-> 0]
    /\ up = TRUE

\* >>> GAP g1 (core): a put is acknowledged once it is in memory; the disk does not change.
Put(k, v) ==
    /\ up
    /\ mem' = [mem EXCEPT ![k] = v]
    /\ UNCHANGED << disk, up >>
\* <<< GAP g1

\* >>> GAP g2 (core): a flush makes every acknowledged put durable.
Flush ==
    /\ up
    /\ disk' = mem
    /\ UNCHANGED << mem, up >>
\* <<< GAP g2

\* >>> GAP g3 (core): a crash takes the server down and loses whatever was not flushed.
Crash ==
    /\ up
    /\ up' = FALSE
    /\ mem' = disk
    /\ UNCHANGED disk
\* <<< GAP g3

\* >>> GAP g4 (core): recovery brings the server back; nothing else changes.
Recover ==
    /\ ~up
    /\ up' = TRUE
    /\ UNCHANGED << mem, disk >>
\* <<< GAP g4

Next ==
    \/ \E k \in Keys, v \in Vals : Put(k, v)
    \/ Flush
    \/ Crash
    \/ Recover

Spec == Init /\ [][Next]_vars
=============================================================================
