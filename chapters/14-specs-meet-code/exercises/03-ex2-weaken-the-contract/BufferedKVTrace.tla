\* SPDX-License-Identifier: MIT
\* Copyright (c) 2026 Indicogni LLC
--------------------------- MODULE BufferedKVTrace ---------------------------
(* kv.py's logs against the weaker contract BufferedKV. Same shape as
   KVTrace, except that a flush is now a step of the spec, not a stutter. *)
EXTENDS Naturals, Sequences, TraceLog

CONSTANTS Keys, Vals    \* as in BufferedKV

VARIABLES mem, disk, up, l

vars == << mem, disk, up, l >>

B == INSTANCE BufferedKV

Entry == Trace[l + 1]

Is(op) ==
    /\ l < Len(Trace)
    /\ Entry.op = op

TypeOK ==
    /\ B!TypeOK
    /\ l \in 0..Len(Trace)

Init ==
    /\ B!Init
    /\ l = 0

MatchPut ==
    /\ Is("put")
    /\ Entry.k \in Keys
    /\ Entry.v \in Vals
    /\ B!Put(Entry.k, Entry.v)
    /\ l' = l + 1

MatchGet ==
    /\ Is("get")
    /\ up
    /\ Entry.k \in Keys
    /\ mem[Entry.k] = Entry.v
    /\ UNCHANGED << mem, disk, up >>
    /\ l' = l + 1

MatchFlush ==
    /\ Is("flush")
    /\ B!Flush
    /\ l' = l + 1

MatchCrash ==
    /\ Is("crash")
    /\ B!Crash
    /\ l' = l + 1

MatchRecover ==
    /\ Is("recover")
    /\ B!Recover
    /\ l' = l + 1

Next ==
    \/ MatchPut
    \/ MatchGet
    \/ MatchFlush
    \/ MatchCrash
    \/ MatchRecover

Spec == Init /\ [][Next]_vars

TraceUnfinished == l < Len(Trace)
=============================================================================
