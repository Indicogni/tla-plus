\* SPDX-License-Identifier: MIT
\* Copyright (c) 2026 Indicogni LLC
-------------------------------- MODULE LooseKV --------------------------------
(* The intent of a store whose reads may be stale: a read of a key returns
   some value that was written to that key at some point, or NoVal. To say
   that, the spec keeps every value ever written, in seen. A reader never
   observes seen itself; it exists only so the spec can state what a read may
   return. It abstracts away replicas, sync, clients and time. *)

CONSTANTS
    Keys,   \* the keys; the cfgs use two model values
    Vals,   \* the values a client may write; the cfgs use two model values,
            \* so a key can be overwritten and the old value forgotten
    NoVal   \* a model value meaning "never written"

ASSUME NoVal \notin Vals

VARIABLES
    store,  \* the latest value of each key
    seen,   \* for each key, every value it has ever held, NoVal included
    got     \* what the last read returned

vars == << store, seen, got >>

TypeOK ==
    /\ store \in [Keys -> Vals \cup {NoVal}]
    /\ seen \in [Keys -> SUBSET (Vals \cup {NoVal})]
    /\ got \in Vals \cup {NoVal}

Init ==
    /\ store = [k \in Keys |-> NoVal]
    /\ seen = [k \in Keys |-> {NoVal}]
    /\ got = NoVal

Write(k, v) ==
    /\ store' = [store EXCEPT ![k] = v]
    /\ seen' = [seen EXCEPT ![k] = @ \cup {v}]
    /\ UNCHANGED got

\* A read may return any value the key has ever held: no value from nowhere.
Read(k) ==
    /\ got' \in seen[k]
    /\ UNCHANGED << store, seen >>

Next ==
    \/ \E k \in Keys, v \in Vals : Write(k, v)
    \/ \E k \in Keys : Read(k)

Spec == Init /\ [][Next]_vars

\* Witness: some key has held two different written values.
Overwritten == \E k \in Keys : Vals \subseteq seen[k]
=============================================================================
