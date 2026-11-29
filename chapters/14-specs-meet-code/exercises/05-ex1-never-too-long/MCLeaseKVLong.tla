\* SPDX-License-Identifier: MIT
\* Copyright (c) 2026 Indicogni LLC
---------------------------- MODULE MCLeaseKVLong ----------------------------
(* The course's check of your property on LeaseKVLong, a spec with one wrong
   change. Your LeaseKVProps EXTENDS LeaseKV; INSTANCE evaluates its
   definitions over this module's variables instead, which here move the
   way LeaseKVLong says. Leave this file as it is. *)
EXTENDS LeaseKVLong

Learner == INSTANCE LeaseKVProps

LongCheck == Learner!LeaseNeverTooLong
\* LeaseKVLong can stack renewals without end, so the model needs a bound.
\* Like every constraint, it can hide behavior: here it cuts off only states
\* whose lease already reaches further than any LeaseKV lease can.
StayInModel == expires <= MaxTime + Dur
=============================================================================
