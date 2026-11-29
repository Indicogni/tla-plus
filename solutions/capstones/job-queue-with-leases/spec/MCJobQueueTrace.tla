\* SPDX-License-Identifier: MIT
\* Copyright (c) 2026 Indicogni LLC
-------------------------- MODULE MCJobQueueTrace --------------------------
(* The TraceSpec for the queue implementations in ../impl/: the behaviors of
   your JobQueue pinned to one log. It is part of your contract: you write
   it, an implementer never does.

   Each log record is one step of JobQueue. A matcher uses your spec's own
   action for that step and adds only what the record pins down: who, which
   job, which delivery, and where the job went. It never restates a guard.
   So a guard that is too strong rejects a good log here, and a calibration
   log can expose one that is too weak; a guard no log exercises stays
   unchecked.

   The log format is in BRIEF.md under "The log". *)
EXTENDS Naturals, Sequences, TraceLog

CONSTANTS Jobs, Workers, Poison, MaxReceives    \* as in JobQueue

VARIABLES status, receives, runs, doing, ticket, l

vars == << status, receives, runs, doing, ticket, l >>

\* JobQueueProps EXTENDS JobQueue, so this one instance holds your actions
\* and your properties.
JQ == INSTANCE JobQueueProps

\* The next record. A matcher reads it only after Is has checked l < Len(Trace).
Entry == Trace[l + 1]

Is(op) ==
    /\ l < Len(Trace)
    /\ Entry.op = op

\* A record about worker Entry.w working on job Entry.job, delivery Entry.n:
\* the spec agrees that this worker holds exactly that delivery.
Holds ==
    /\ Entry.w \in Workers
    /\ doing[Entry.w] = Entry.job
    /\ ticket[Entry.w] = Entry.n

Step == l' = l + 1

TypeOK ==
    /\ JQ!TypeOK
    /\ l \in 0..Len(Trace)

Init ==
    /\ JQ!Init
    /\ l = 0

\* >>> GAP g1 (capstone): {"op":"receive","w":"w1","job":"j1","n":1}
MatchReceive ==
    /\ Is("receive")
    /\ Entry.w \in Workers
    /\ Entry.job \in Jobs
    /\ JQ!Receive(Entry.w, Entry.job)
    /\ receives'[Entry.job] = Entry.n
    /\ Step
\* <<< GAP g1

\* >>> GAP g2 (capstone): {"op":"ack","w":"w1","job":"j1","n":1,"ok":true}
MatchAck ==
    /\ Is("ack")
    /\ Entry.ok
    /\ Holds
    /\ JQ!Ack(Entry.w)
    /\ Step
\* <<< GAP g2

\* >>> GAP g3 (capstone): {"op":"ack","w":"w1","job":"j1","n":1,"ok":false}
MatchLateAck ==
    /\ Is("ack")
    /\ ~Entry.ok
    /\ Holds
    /\ JQ!LateAck(Entry.w)
    /\ Step
\* <<< GAP g3

\* >>> GAP g4 (capstone): {"op":"nack","w":"w1","job":"j1","n":1,"ok":true,"to":"queued"}
MatchNack ==
    /\ Is("nack")
    /\ Entry.ok
    /\ Holds
    /\ JQ!Nack(Entry.w)
    /\ status'[Entry.job] = Entry.to
    /\ Step
\* <<< GAP g4

\* >>> GAP g5 (capstone): {"op":"nack","w":"w1","job":"j1","n":1,"ok":false}
MatchLateNack ==
    /\ Is("nack")
    /\ ~Entry.ok
    /\ Holds
    /\ JQ!LateNack(Entry.w)
    /\ Step
\* <<< GAP g5

\* >>> GAP g6 (capstone): {"op":"crash","w":"w1"}, written by the harness, not the queue
MatchCrash ==
    /\ Is("crash")
    /\ Entry.w \in Workers
    /\ JQ!Crash(Entry.w)
    /\ Step
\* <<< GAP g6

\* >>> GAP g7 (capstone): {"op":"expire","job":"j1","to":"queued"}
MatchExpire ==
    /\ Is("expire")
    /\ Entry.job \in Jobs
    /\ JQ!Expire(Entry.job)
    /\ status'[Entry.job] = Entry.to
    /\ Step
\* <<< GAP g7

Next ==
    \/ MatchReceive
    \/ MatchAck
    \/ MatchLateAck
    \/ MatchNack
    \/ MatchLateNack
    \/ MatchCrash
    \/ MatchExpire

Spec == Init /\ [][Next]_vars

\* Your Safety, checked in every state of the replay.
ContractSafety == JQ!Safety

\* Acceptance: fails exactly when every record has been matched.
TraceUnfinished == l < Len(Trace)
=============================================================================
