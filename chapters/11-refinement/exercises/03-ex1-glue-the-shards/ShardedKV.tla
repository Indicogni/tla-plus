\* SPDX-License-Identifier: MIT
\* Copyright (c) 2026 Indicogni LLC
------------------------------- MODULE ShardedKV -------------------------------
(* A store split across two shard servers. Shard A owns the keys in KeysA and
   shard B owns the keys in KeysB; a write goes to the shard that owns its
   key. Each shard's map covers only its own keys. It abstracts away routing,
   messages, resharding and failures. *)

CONSTANTS
    KeysA,  \* keys owned by shard A; the cfg uses two model values, so a
            \* mapping must read each key of a shard, not one value per shard
    KeysB,  \* keys owned by shard B; the cfg uses one more model value
    Vals,   \* the values a client may write; the cfg uses two model values
    NoVal   \* a model value meaning "never written"

ASSUME KeysA \cap KeysB = {}

Keys == KeysA \cup KeysB

VARIABLES
    a,  \* shard A's map, over KeysA only
    b   \* shard B's map, over KeysB only

vars == << a, b >>

TypeOK ==
    /\ a \in [KeysA -> Vals \cup {NoVal}]
    /\ b \in [KeysB -> Vals \cup {NoVal}]

Init ==
    /\ a = [k \in KeysA |-> NoVal]
    /\ b = [k \in KeysB |-> NoVal]

WriteA(k, v) ==
    /\ a' = [a EXCEPT ![k] = v]
    /\ UNCHANGED b

WriteB(k, v) ==
    /\ b' = [b EXCEPT ![k] = v]
    /\ UNCHANGED a

Next ==
    \/ \E k \in KeysA, v \in Vals : WriteA(k, v)
    \/ \E k \in KeysB, v \in Vals : WriteB(k, v)

Spec == Init /\ [][Next]_vars
=============================================================================
