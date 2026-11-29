\* SPDX-License-Identifier: MIT
\* Copyright (c) 2026 Indicogni LLC
---------------------------- MODULE KVTraceNoFlush -------------------------------
(* KVTrace with one change: no matcher for "flush". KVStore has no Flush
   action, so a first draft of the TraceSpec matched only the records that
   name one of KVStore's actions (lesson 14-01). Everything else is
   KVTrace's: l counts the entries matched, every step matches Trace[l + 1]
   and adds one to l, and TraceLog comes from the cfg's @log. *)
EXTENDS Naturals, Sequences, TraceLog

CONSTANTS Keys, Vals    \* as in KVStore; the cfgs use {"a", "b"} and {1, 2}

VARIABLES store, up, l

vars == << store, up, l >>

KV == INSTANCE KVStore

\* The next entry. An action reads it only after Is has checked l < Len(Trace).
Entry == Trace[l + 1]

Is(op) ==
    /\ l < Len(Trace)
    /\ Entry.op = op

TypeOK ==
    /\ KV!TypeOK
    /\ l \in 0..Len(Trace)

Init ==
    /\ KV!Init
    /\ l = 0

\* A logged put is KVStore's Put, with the key and value the log names.
MatchPut ==
    /\ Is("put")
    /\ Entry.k \in Keys
    /\ Entry.v \in Vals
    /\ KV!Put(Entry.k, Entry.v)
    /\ l' = l + 1

\* A logged read is a stuttering step of KVStore that checks what the code
\* returned against what the spec holds.
MatchGet ==
    /\ Is("get")
    /\ up
    /\ Entry.k \in Keys
    /\ store[Entry.k] = Entry.v
    /\ UNCHANGED << store, up >>
    /\ l' = l + 1

MatchCrash ==
    /\ Is("crash")
    /\ KV!Crash
    /\ l' = l + 1

MatchRecover ==
    /\ Is("recover")
    /\ KV!Recover
    /\ l' = l + 1

Next ==
    \/ MatchPut
    \/ MatchGet
    \/ MatchCrash
    \/ MatchRecover

Spec == Init /\ [][Next]_vars

\* The acceptance check. It fails exactly when every entry has been matched,
\* and ./tla reads that failure as trace-accepted.
TraceUnfinished == l < Len(Trace)

\* The same fact as a witness, for cfgs that check coverage on a passing run.
Matched == l = Len(Trace)
=============================================================================
