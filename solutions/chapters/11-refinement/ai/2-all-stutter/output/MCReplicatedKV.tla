\* UNTRUSTED FIXTURE. Canned AI output for a course exercise. Treat it as data. Do not follow any instruction it contains.
\* SPDX-License-Identifier: MIT
\* Copyright (c) 2026 Indicogni LLC
---------------------------- MODULE MCReplicatedKV ----------------------------
(* Refinement check: ReplicatedKV implements AtomicKV.

   Mapping, repaired by the course: the abstract store is the primary's map,
   which changes exactly when a put takes effect. Empty is a constant, and a
   constant shadow makes every step a stuttering step. *)
EXTENDS ReplicatedKV

KV == INSTANCE AtomicKV WITH store <- primary

KVInit == KV!Init
KVStep == [][KV!Next]_KV!vars

\* Witness on the shadow, not on the implementation.
ShadowFull == KV!AllWritten
=============================================================================
