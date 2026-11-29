\* SPDX-License-Identifier: MIT
\* Copyright (c) 2026 Indicogni LLC
---------------------------- MODULE BackupShadowKV ----------------------------
(* The same refinement check with the tempting wrong mapping: the abstract
   store is read off the backup, "because the backup is the copy that
   survives". It differs from MCReplicatedKV in one marked line. *)
EXTENDS ReplicatedKV

KV == INSTANCE AtomicKV WITH store <- backup     \* <- the only change

\* KV!Spec is KV!Init /\ [][KV!Next]_KV!vars with backup in place of store.
\* The cfg checks its two halves under their own names, so that a failure
\* says which half failed.
KVInit == KV!Init
KVStep == [][KV!Next]_KV!vars

ShadowFull == KV!AllWritten

\* For the filmstrip lab only (BackupShadowKV.film.cfg): every state of the
\* protocol, plus the abstract store the mapping reads off it, its shadow.
LabView ==
    [primary |-> primary, backup |-> backup, net |-> net, busy |-> busy,
     shadow_store |-> backup]
=============================================================================
