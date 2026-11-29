\* SPDX-License-Identifier: MIT
\* Copyright (c) 2026 Indicogni LLC
------------------------- MODULE MCTokenBucketExtra --------------------------
(* The course's check of your property on TokenBucketExtra, a limiter that
   starts with one token too many. Your TokenBucketProps EXTENDS
   TokenBucket; INSTANCE evaluates its definitions over this module's
   variables. Leave this file as it is. *)
EXTENDS TokenBucketExtra

Learner == INSTANCE TokenBucketProps

ExtraCheck == Learner!RateLimit
=============================================================================
