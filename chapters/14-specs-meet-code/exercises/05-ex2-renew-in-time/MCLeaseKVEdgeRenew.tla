\* SPDX-License-Identifier: MIT
\* Copyright (c) 2026 Indicogni LLC
---------------------------- MODULE MCLeaseKVEdgeRenew ----------------------------
(* The course's check of your property on LeaseKVEdgeRenew, a spec with one wrong
   change. Your LeaseKVProps EXTENDS LeaseKV; INSTANCE evaluates its
   definitions over this module's variables instead, which here move the
   way LeaseKVEdgeRenew says. Leave this file as it is. *)
EXTENDS LeaseKVEdgeRenew

Learner == INSTANCE LeaseKVProps

EdgeCheck == Learner!NoRenewAfterExpiry
=============================================================================
