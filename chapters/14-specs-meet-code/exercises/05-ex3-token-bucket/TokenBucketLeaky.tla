\* SPDX-License-Identifier: MIT
\* Copyright (c) 2026 Indicogni LLC
-------------------------- MODULE TokenBucketLeaky --------------------------
(* TokenBucket with one change, marked below: a tick adds two tokens.

   The rest of this comment is TokenBucket's.

   A token-bucket rate limiter for one API key. The bucket starts full with
   Burst tokens. Each admitted request spends one token. Each tick adds one
   token back, up to Burst. A request that finds the bucket empty is turned
   away, which changes nothing, so it is not a Next step: in this spec it is
   a stuttering step. It abstracts away clocks, request contents and several
   keys. *)
EXTENDS Naturals

CONSTANTS
    Burst,      \* the bucket's size; the cfgs use 2, so a burst can empty it
    MaxTime     \* the last tick in the model; 4 for the property check, 8 for logs

VARIABLES
    tokens,     \* tokens left in the bucket
    now,        \* the current tick
    admitted    \* requests admitted so far

vars == << tokens, now, admitted >>

TypeOK ==
    /\ tokens \in 0..Burst
    /\ now \in 0..MaxTime
    /\ admitted \in Nat

Init ==
    /\ tokens = Burst
    /\ now = 0
    /\ admitted = 0

Admit ==
    /\ tokens > 0
    /\ tokens' = tokens - 1
    /\ admitted' = admitted + 1
    /\ UNCHANGED now

Tick ==
    /\ now < MaxTime
    /\ now' = now + 1
    /\ tokens' = IF tokens + 2 <= Burst THEN tokens + 2 ELSE Burst   \* CHANGED
    /\ UNCHANGED admitted

Next ==
    \/ Admit
    \/ Tick

Spec == Init /\ [][Next]_vars

\* Witness: more requests admitted than the bucket holds, so at least one
\* token came from a refill.
Recovering == admitted > Burst
=============================================================================
