\* SPDX-License-Identifier: MIT
\* Copyright (c) 2026 Indicogni LLC
---------------------------- MODULE EmptyTrace ----------------------------
(* A TraceSpec whose Init allows no state, as an unfinished one might: no
   behavior exists, so no entry can be matched, and ./tla validate must say
   so instead of reporting a divergence at entry 1. *)
EXTENDS Naturals, Sequences, TraceLog

VARIABLES n, l

vars == << n, l >>

Entry == Trace[l + 1]

Init ==
    /\ n \in {}
    /\ l = 0

MatchAdd ==
    /\ l < Len(Trace)
    /\ Entry.op = "add"
    /\ n' = Entry.n
    /\ l' = l + 1

Next == MatchAdd

Spec == Init /\ [][Next]_vars

TraceUnfinished == l < Len(Trace)
=============================================================================
