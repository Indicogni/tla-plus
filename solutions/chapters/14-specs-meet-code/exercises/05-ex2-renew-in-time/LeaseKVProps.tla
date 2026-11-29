\* SPDX-License-Identifier: MIT
\* Copyright (c) 2026 Indicogni LLC
---------------------------- MODULE LeaseKVProps ----------------------------
(* The contract's Props.tla for the lease service, one property short. *)
EXTENDS LeaseKV

\* A lease never reaches further than Dur ticks into the future.
LeaseNeverTooLong == holder # Nobody => expires <= now + Dur

\* The register changes only while someone holds a lease that has not run out.
NoWriteWithoutLease == [][val' # val => holder # Nobody /\ now < expires]_vars

\* >>> GAP g1 (core): the same lease (same holder, same grant) is extended only before it runs out. State it over the variables, not over Renew.
NoRenewAfterExpiry ==
    [][(holder' = holder /\ granted' = granted /\ expires' # expires) => now < expires]_vars
\* <<< GAP g1
=============================================================================
