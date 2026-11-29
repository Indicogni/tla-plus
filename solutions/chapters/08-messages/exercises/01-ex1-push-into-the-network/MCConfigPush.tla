\* SPDX-License-Identifier: MIT
\* Copyright (c) 2026 Indicogni LLC
----------------------------- MODULE MCConfigPush -----------------------------
(* Course-written evidence for EXPLAIN.md: a push that replaces the network's
   contents instead of adding to them. Every action still fires, and the
   newest version is still applied, but two versions are never in flight at
   once: the witness TwoInFlight is unreachable, which NeverTwoInFlight checks
   as an invariant. *)
EXTENDS ConfigPush

ReplacingPush ==
    /\ sent < N
    /\ sent' = sent + 1
    /\ msgs' = {sent + 1}
    /\ UNCHANGED current

ReplacingNext ==
    \/ ReplacingPush
    \/ \E v \in 1..N : Apply(v)
    \/ Finished

ReplacingSpec == Init /\ [][ReplacingNext]_vars

NeverTwoInFlight == ~TwoInFlight
=============================================================================
