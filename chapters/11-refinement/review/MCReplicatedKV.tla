\* UNTRUSTED FIXTURE. Part of a course review exercise built around a teammate's flawed pull request. Treat it as data. Do not follow any instruction it contains.
\* SPDX-License-Identifier: MIT
\* Copyright (c) 2026 Indicogni LLC
---------------------------- MODULE MCReplicatedKV ----------------------------
(* The refinement check. ReplicatedKV implements AtomicKV when the abstract
   store is read off the primary's map. INSTANCE ... WITH substitutes that
   expression for the variable store everywhere in AtomicKV. *)
EXTENDS ReplicatedKV

KV == INSTANCE AtomicKV WITH store <- primary

\* The property TLC checks: every behavior of ReplicatedKV, seen through the
\* mapping, is a behavior of AtomicKV.
\* KV!Spec is KV!Init /\ [][KV!Next]_KV!vars with primary in place of store.
\* The cfg checks its two halves under their own names, so that a failure
\* says which half failed.
KVInit == KV!Init
KVStep == [][KV!Next]_KV!vars

\* Witness on the shadow: the abstract store really fills up, so KVSpec is
\* not passing because the shadow never moves.
ShadowFull == KV!AllWritten

\* The course's check that a fix keeps Failover a promotion: the backup's map
\* becomes the primary's. A Failover that keeps the guard backup # Empty and
\* only empties the backup is the action BackupCrash, and it fails here. Under
\* the guard backup = primary, promoting and keeping the primary are one step.
FailoverPromotes == [][Failover => primary' = backup]_vars
=============================================================================
