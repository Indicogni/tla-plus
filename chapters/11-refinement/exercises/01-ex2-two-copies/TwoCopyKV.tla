\* SPDX-License-Identifier: MIT
\* Copyright (c) 2026 Indicogni LLC
------------------------------- MODULE TwoCopyKV -------------------------------
(* The middle granularity of the replicated store: a primary and a backup,
   but no messages and no client. A write changes the primary; a copy step
   overwrites the backup with the primary's whole map; the backup may crash
   and come back empty. It abstracts away the network, the client, acks and
   time. *)

CONSTANTS
    Keys,   \* the keys; the cfgs use two model values
    Vals,   \* the values a client may write; the cfgs use two model values
    NoVal   \* a model value meaning "never written"

ASSUME NoVal \notin Vals

VARIABLES
    primary,    \* the primary's map from keys to values
    backup      \* the backup's map

vars == << primary, backup >>

Empty == [k \in Keys |-> NoVal]

TypeOK ==
    /\ primary \in [Keys -> Vals \cup {NoVal}]
    /\ backup \in [Keys -> Vals \cup {NoVal}]

Init ==
    /\ primary = Empty
    /\ backup = Empty

\* >>> GAP g1 (core): the primary sets key k to v; the backup does not change.
Write(k, v) ==
    /\ FALSE                                 \* GAP
    /\ UNCHANGED vars
\* <<< GAP g1

\* >>> GAP g2 (core): when the copies differ, the backup becomes a copy of the primary's whole map.
Copy ==
    /\ FALSE                                 \* GAP
    /\ UNCHANGED vars
\* <<< GAP g2

\* >>> GAP g3 (core): a backup that holds something restarts empty; the primary does not change.
BackupCrash ==
    /\ FALSE                                 \* GAP
    /\ UNCHANGED vars
\* <<< GAP g3

Next ==
    \/ \E k \in Keys, v \in Vals : Write(k, v)
    \/ Copy
    \/ BackupCrash

Spec == Init /\ [][Next]_vars

\* Witness: the backup holds a value for every key. It takes writes and a copy.
BackupFull == \A k \in Keys : backup[k] # NoVal
=============================================================================
