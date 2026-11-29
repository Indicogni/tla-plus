\* SPDX-License-Identifier: MIT
\* Copyright (c) 2026 Indicogni LLC
-------------------------------- MODULE LazyKV --------------------------------
(* A store with a primary and a lazily synced replica. Writes go to the
   primary; a sync copies one key to the replica when they differ; a read may
   go to either copy, so it may be stale. It keeps only current values: once
   both copies are overwritten, an old value is gone. It abstracts away
   messages, clients and failures. *)

CONSTANTS
    Keys,   \* the keys; the cfgs use two model values
    Vals,   \* the values a client may write; the cfgs use two model values
    NoVal   \* a model value meaning "never written"

ASSUME NoVal \notin Vals

VARIABLES
    primary,    \* the primary's map
    replica,    \* the replica's map; it lags behind
    got         \* what the last read returned

vars == << primary, replica, got >>

TypeOK ==
    /\ primary \in [Keys -> Vals \cup {NoVal}]
    /\ replica \in [Keys -> Vals \cup {NoVal}]
    /\ got \in Vals \cup {NoVal}

Init ==
    /\ primary = [k \in Keys |-> NoVal]
    /\ replica = [k \in Keys |-> NoVal]
    /\ got = NoVal

Write(k, v) ==
    /\ primary' = [primary EXCEPT ![k] = v]
    /\ UNCHANGED << replica, got >>

Sync(k) ==
    /\ replica[k] # primary[k]
    /\ replica' = [replica EXCEPT ![k] = primary[k]]
    /\ UNCHANGED << primary, got >>

ReadPrimary(k) ==
    /\ got' = primary[k]
    /\ UNCHANGED << primary, replica >>

ReadReplica(k) ==
    /\ got' = replica[k]
    /\ UNCHANGED << primary, replica >>

Next ==
    \/ \E k \in Keys, v \in Vals : Write(k, v)
    \/ \E k \in Keys : Sync(k)
    \/ \E k \in Keys : ReadPrimary(k)
    \/ \E k \in Keys : ReadReplica(k)

Spec == Init /\ [][Next]_vars

\* Witness: a read returned a value the primary no longer holds.
StaleRead == \E k \in Keys : got # NoVal /\ got = replica[k] /\ got # primary[k]
=============================================================================
