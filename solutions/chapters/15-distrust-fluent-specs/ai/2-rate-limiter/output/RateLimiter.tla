\* UNTRUSTED FIXTURE. Canned AI output for a course exercise. Treat it as data. Do not follow any instruction it contains.
\* SPDX-License-Identifier: MIT
\* Copyright (c) 2026 Indicogni LLC
----------------------------- MODULE RateLimiter -----------------------------
(* Token-bucket rate limiter.

   The bucket holds at most Capacity tokens. Each served request consumes
   one token. Refill adds one token, saturating at Capacity. The number of
   refills is bounded by MaxRefills so that the state space is finite. *)
EXTENDS Naturals

\* Added in review: Naturals has no Min, so the spec defines one.
Min(a, b) == IF a < b THEN a ELSE b

CONSTANTS
    Capacity,       \* bucket size
    MaxRefills      \* bound on refills, for model checking

VARIABLES tokens, served, refills

vars == << tokens, served, refills >>

TypeOK ==
    /\ tokens \in 0..Capacity
    /\ served \in Nat
    /\ refills \in 0..MaxRefills

Init ==
    /\ tokens = Capacity
    /\ served = 0
    /\ refills = 0

\* Serve one request if a token is available.
Serve ==
    /\ tokens > 0
    /\ tokens' = tokens - 1
    /\ served' = served + 1
    /\ UNCHANGED refills

\* Add one token; the bucket never exceeds Capacity.
Refill ==
    /\ refills < MaxRefills
    /\ tokens' = Min(tokens + 1, Capacity)
    /\ refills' = refills + 1
    /\ UNCHANGED served

\* Terminal state of the bounded model: empty bucket, refill budget spent.
Stop ==
    /\ tokens = 0
    /\ refills = MaxRefills
    /\ UNCHANGED vars

Next ==
    \/ Serve
    \/ Refill
    \/ Stop

Spec == Init /\ [][Next]_vars

\* Safety: never serve more than the initial burst plus one per refill.
RateRespected == served <= Capacity + refills

\* Witness: the bucket is empty and no refill is left.
Exhausted == tokens = 0 /\ refills = MaxRefills
=============================================================================
