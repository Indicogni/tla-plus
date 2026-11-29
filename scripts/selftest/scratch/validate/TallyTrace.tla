\* SPDX-License-Identifier: MIT
\* Copyright (c) 2026 Indicogni LLC
---------------------------- MODULE TallyTrace ----------------------------
(* The TraceSpec for impl/tally.py, in the course's shape: l counts the log
   entries matched, every step matches Trace[l + 1] and adds one to l, and
   TraceLog comes from the cfg's @log or from ./tla validate. *)
EXTENDS Naturals, Sequences, TraceLog

VARIABLES n, l

vars == << n, l >>

T == INSTANCE Tally

Entry == Trace[l + 1]

TypeOK ==
    /\ n \in Nat
    /\ l \in 0..Len(Trace)

Init ==
    /\ T!Init
    /\ l = 0

MatchAdd ==
    /\ l < Len(Trace)
    /\ Entry.op = "add"
    /\ T!Add
    /\ n' = Entry.n
    /\ l' = l + 1

Next == MatchAdd

Spec == Init /\ [][Next]_vars

TraceUnfinished == l < Len(Trace)
=============================================================================
