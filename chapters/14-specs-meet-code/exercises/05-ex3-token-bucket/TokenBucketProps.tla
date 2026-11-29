\* SPDX-License-Identifier: MIT
\* Copyright (c) 2026 Indicogni LLC
--------------------------- MODULE TokenBucketProps ---------------------------
(* The limiter's Props.tla: what the API's owner requires of it. *)
EXTENDS TokenBucket

\* >>> GAP g1 (stretch): over the whole run, no more requests are admitted than a full bucket plus one token per tick.
RateLimit == TRUE                            \* GAP
\* <<< GAP g1
=============================================================================
