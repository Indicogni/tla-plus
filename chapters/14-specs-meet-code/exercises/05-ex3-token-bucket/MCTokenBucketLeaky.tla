\* SPDX-License-Identifier: MIT
\* Copyright (c) 2026 Indicogni LLC
------------------------- MODULE MCTokenBucketLeaky -------------------------
(* The course's check of your property on TokenBucketLeaky, a limiter that
   refills too fast. Your TokenBucketProps EXTENDS TokenBucket; INSTANCE
   evaluates its definitions over this module's variables. Leave this file
   as it is. *)
EXTENDS TokenBucketLeaky

Learner == INSTANCE TokenBucketProps

LeakCheck == Learner!RateLimit
=============================================================================
