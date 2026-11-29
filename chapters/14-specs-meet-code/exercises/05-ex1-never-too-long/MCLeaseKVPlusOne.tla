\* SPDX-License-Identifier: MIT
\* Copyright (c) 2026 Indicogni LLC
---------------------------- MODULE MCLeaseKVPlusOne --------------------------
(* The course's check of your property on LeaseKVPlusOne, a spec with one
   wrong change. Your LeaseKVProps EXTENDS LeaseKV; INSTANCE evaluates its
   definitions over this module's variables instead, which here move the
   way LeaseKVPlusOne says. Leave this file as it is. *)
EXTENDS LeaseKVPlusOne

Learner == INSTANCE LeaseKVProps

PlusOneCheck == Learner!LeaseNeverTooLong
=============================================================================
