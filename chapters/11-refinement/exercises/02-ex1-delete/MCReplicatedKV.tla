\* SPDX-License-Identifier: MIT
\* Copyright (c) 2026 Indicogni LLC
---------------------------- MODULE MCReplicatedKV ----------------------------
(* The refinement check from lesson 11-02, against your AtomicKV with Delete.
   ReplicatedKV has no delete. Leave this file as it is. *)
EXTENDS ReplicatedKV

KV == INSTANCE AtomicKV WITH store <- primary

KVInit == KV!Init
KVStep == [][KV!Next]_KV!vars

ShadowFull == KV!AllWritten
=============================================================================
