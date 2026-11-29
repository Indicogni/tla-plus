\* SPDX-License-Identifier: MIT
\* Copyright (c) 2026 Indicogni LLC
---------------------------- MODULE LeaseKVProps ----------------------------
(* Part of the contract's Props.tla for the lease service. *)
EXTENDS LeaseKV

\* >>> GAP g1 (warm-up): a lease never reaches further than Dur ticks into the future.
LeaseNeverTooLong == holder # Nobody => expires <= now + Dur
\* <<< GAP g1
=============================================================================
