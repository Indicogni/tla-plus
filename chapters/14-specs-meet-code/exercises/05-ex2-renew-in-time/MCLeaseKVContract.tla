\* SPDX-License-Identifier: MIT
\* Copyright (c) 2026 Indicogni LLC
----------------------------- MODULE MCLeaseKVContract -----------------------------
(* The course's check of your property on the contract's own spec, LeaseKV,
   whatever your LeaseKVProps.cfg names. A property that the contract itself
   breaks fails here. Leave this file as it is. *)
EXTENDS LeaseKV

Learner == INSTANCE LeaseKVProps

ContractCheck == Learner!NoRenewAfterExpiry
=============================================================================
