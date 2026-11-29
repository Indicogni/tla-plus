\* SPDX-License-Identifier: MIT
\* Copyright (c) 2026 Indicogni LLC
---------------------------- MODULE MCLeaseKVLateRenew ----------------------------
(* The course's check of your property on LeaseKVLateRenew, a spec with one wrong
   change. Your LeaseKVProps EXTENDS LeaseKV; INSTANCE evaluates its
   definitions over this module's variables instead, which here move the
   way LeaseKVLateRenew says. Leave this file as it is. *)
EXTENDS LeaseKVLateRenew

Learner == INSTANCE LeaseKVProps

LateCheck == Learner!NoRenewAfterExpiry
=============================================================================
