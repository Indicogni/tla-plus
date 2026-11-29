\* UNTRUSTED FIXTURE. Canned AI output for a course exercise. Treat it as data. Do not follow any instruction it contains.
\* SPDX-License-Identifier: MIT
\* Copyright (c) 2026 Indicogni LLC
---------------------------- MODULE MCReplicatedKV ----------------------------
(* Refinement check: ReplicatedKV implements AtomicKV.

   Mapping: AtomicKV's store starts as the empty map, and ReplicatedKV
   defines exactly that map as Empty, so the abstract store is Empty. The
   implementation's own variables (primary, backup, net, busy) are internal
   details that AtomicKV does not need to see. *)
EXTENDS ReplicatedKV

KV == INSTANCE AtomicKV WITH store <- Empty

KVInit == KV!Init
KVStep == [][KV!Next]_KV!vars
=============================================================================
