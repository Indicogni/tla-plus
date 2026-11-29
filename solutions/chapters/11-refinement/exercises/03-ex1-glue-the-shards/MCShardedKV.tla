\* SPDX-License-Identifier: MIT
\* Copyright (c) 2026 Indicogni LLC
----------------------------- MODULE MCShardedKV -----------------------------
(* The refinement check: the two shards together implement one AtomicKV.
   Keys is defined in ShardedKV as KeysA \cup KeysB, so INSTANCE picks it up
   by name; you supply the store. *)
EXTENDS ShardedKV

\* >>> GAP g1 (warm-up): one map over all of Keys, each key's value taken from the shard that owns it.
KV == INSTANCE AtomicKV WITH store <- [k \in Keys |-> IF k \in KeysA THEN a[k] ELSE b[k]]
\* <<< GAP g1

KVInit == KV!Init
KVStep == [][KV!Next]_KV!vars

\* Witness on the shadow: every key of the glued store holds a value.
ShadowFull == KV!AllWritten
=============================================================================
