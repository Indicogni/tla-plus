\* COURSE CHECK in an untrusted folder. The course wrote this file, not the assistant: a copy of specs/LeaseKVProps.tla. Leave it as it is.
\* SPDX-License-Identifier: MIT
\* Copyright (c) 2026 Indicogni LLC
---------------------------- MODULE LeaseKVProps ----------------------------
(* The contract's Props.tla: what the owner of the lease service requires,
   stated over the spec's variables and independent of how the actions are
   written. The human owns this file. An implementer, or an agent, never
   edits it; CI checks it on the spec and during every trace replay. *)
EXTENDS LeaseKV

\* A lease never reaches further than Dur ticks into the future.
LeaseNeverTooLong == holder # Nobody => expires <= now + Dur

\* The register changes only while someone holds a lease that has not run out.
NoWriteWithoutLease == [][val' # val => holder # Nobody /\ now < expires]_vars

\* The same lease (same holder, same grant) is extended only before it runs out.
NoRenewAfterExpiry ==
    [][(holder' = holder /\ granted' = granted /\ expires' # expires) => now < expires]_vars
=============================================================================
