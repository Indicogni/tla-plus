\* SPDX-License-Identifier: MIT
\* Copyright (c) 2026 Indicogni LLC
---------------------------- MODULE StagedKVTrace ----------------------------
(* Logs from a store that writes in two phases, checked against AtomicKV:
     {"op": "prepare", "k": "a", "v": 2}   the value is staged, not visible
     {"op": "commit",  "k": "a"}           the staged value becomes visible
     {"op": "get",     "k": "a", "v": 1}   a read
   A commit does not repeat the value. AtomicKV has a variable store and
   nothing else. *)
EXTENDS Naturals, Sequences, TraceLog

CONSTANTS Keys, Vals

\* >>> GAP g1 (mixed): the TraceSpec's variables. Does every line carry what its matcher must check? If not, add what the TraceSpec must remember.
VARIABLES
    store,      \* AtomicKV's variable
    staged,     \* the value prepared for each key and not yet committed (0: none)
    l           \* log entries matched so far

vars == << store, staged, l >>
\* <<< GAP g1

A == INSTANCE AtomicKV

Entry == Trace[l + 1]

Is(op) ==
    /\ l < Len(Trace)
    /\ Entry.op = op
    /\ Entry.k \in Keys

\* >>> GAP g2 (mixed): TypeOK and Init, for every variable in g1.
TypeOK ==
    /\ A!TypeOK
    /\ staged \in [Keys -> Vals \cup {0}]
    /\ l \in 0..Len(Trace)

Init ==
    /\ A!Init
    /\ staged = [k \in Keys |-> 0]
    /\ l = 0
\* <<< GAP g2

\* >>> GAP g3 (mixed): a prepare is a stuttering step of AtomicKV.
MatchPrepare ==
    /\ Is("prepare")
    /\ Entry.v \in Vals
    /\ staged' = [staged EXCEPT ![Entry.k] = Entry.v]
    /\ UNCHANGED store
    /\ l' = l + 1
\* <<< GAP g3

\* >>> GAP g4 (mixed): a commit is AtomicKV's Write, of a value the log line does not name.
MatchCommit ==
    /\ Is("commit")
    /\ staged[Entry.k] # 0
    /\ A!Write(Entry.k, staged[Entry.k])
    /\ staged' = [staged EXCEPT ![Entry.k] = 0]
    /\ l' = l + 1
\* <<< GAP g4

\* >>> GAP g5 (mixed): a read changes nothing and sees the committed value.
MatchGet ==
    /\ Is("get")
    /\ store[Entry.k] = Entry.v
    /\ UNCHANGED << store, staged >>
    /\ l' = l + 1
\* <<< GAP g5

Next ==
    \/ MatchPrepare
    \/ MatchCommit
    \/ MatchGet

Spec == Init /\ [][Next]_vars

TraceUnfinished == l < Len(Trace)
=============================================================================
