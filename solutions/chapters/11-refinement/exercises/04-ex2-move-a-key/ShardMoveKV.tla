\* SPDX-License-Identifier: MIT
\* Copyright (c) 2026 Indicogni LLC
------------------------------ MODULE ShardMoveKV ------------------------------
(* A store split across two shards, A and B, where a key can move from A to
   B. Each shard keeps a map over all keys, but only the owner's entry for a
   key counts. Every key starts on shard A. It abstracts away routing,
   messages, moves back to A and failures. *)

CONSTANTS
    Keys,   \* the keys; the cfg uses two model values, so one key can move
            \* while the other stays
    Vals,   \* the values a client may write; the cfg uses two model values
    NoVal   \* a model value meaning "never written"

ASSUME NoVal \notin Vals

VARIABLES
    owner,  \* which shard owns each key: "A" or "B"
    a,      \* shard A's map
    b       \* shard B's map

vars == << owner, a, b >>

TypeOK ==
    /\ owner \in [Keys -> {"A", "B"}]
    /\ a \in [Keys -> Vals \cup {NoVal}]
    /\ b \in [Keys -> Vals \cup {NoVal}]

Init ==
    /\ owner = [k \in Keys |-> "A"]
    /\ a = [k \in Keys |-> NoVal]
    /\ b = [k \in Keys |-> NoVal]

\* A write goes to the shard that owns the key.
Write(k, v) ==
    /\ IF owner[k] = "A"
          THEN /\ a' = [a EXCEPT ![k] = v]
               /\ UNCHANGED b
          ELSE /\ b' = [b EXCEPT ![k] = v]
               /\ UNCHANGED a
    /\ UNCHANGED owner

\* >>> GAP g1 (core): shard B takes over key k from shard A, value and all. A client reading the store must see no change.
Migrate(k) ==
    /\ owner[k] = "A"
    /\ b' = [b EXCEPT ![k] = a[k]]
    /\ owner' = [owner EXCEPT ![k] = "B"]
    /\ UNCHANGED a
\* <<< GAP g1

Next ==
    \/ \E k \in Keys, v \in Vals : Write(k, v)
    \/ \E k \in Keys : Migrate(k)

Spec == Init /\ [][Next]_vars

\* >>> GAP g2 (core): the mapping. The store a client reads: each key's value, from the shard that owns it.
Store == [k \in Keys |-> IF owner[k] = "A" THEN a[k] ELSE b[k]]
\* <<< GAP g2

KV == INSTANCE AtomicKV WITH store <- Store

KVInit == KV!Init
KVStep == [][KV!Next]_KV!vars

\* The course's check of your mapping: a write shows in the store a client
\* reads, whichever shard owns the key. Leave it as it is.
WriteVisible == [][\A k \in Keys, v \in Vals : Write(k, v) => Store'[k] = v]_vars

\* >>> GAP g3 (core): the witness. A key that has moved to shard B holds a written value there.
MovedWithValue == \E k \in Keys : owner[k] = "B" /\ b[k] # NoVal
\* <<< GAP g3
=============================================================================
