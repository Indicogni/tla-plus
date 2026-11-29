\* SPDX-License-Identifier: MIT
\* Copyright (c) 2026 Indicogni LLC
------------------------------ MODULE JobQueue ------------------------------
(* A job queue with leases. A worker receives a job and holds a lease on it
   (the job is invisible to other workers) until it acks the job, nacks it,
   or the lease runs out and the queue makes the job visible again. Every
   delivery counts; after MaxReceives deliveries a job that has not been
   acked goes to the dead-letter queue. Delivery is at least once: a worker
   whose lease ran out may still finish its run, so a handler can run more
   than once for one job.

   It abstracts away time (a lease may run out at any moment, which covers
   every timeout setting at once), the job payloads, the producers (every
   job is in the queue at the start), and the dead-letter queue's own
   consumers. *)
EXTENDS Naturals

CONSTANTS
    Jobs,           \* the jobs; the grader uses {j1, j2}, one healthy and one poison
    Workers,        \* the workers; the grader uses {w1, w2}, the fewest that can race
    Poison,         \* jobs whose handler never succeeds; the grader uses {j2}
    MaxReceives     \* deliveries per job before dead-lettering; the grader uses 2,
                    \* the fewest that lets a job be redelivered at all

VARIABLES
    status,     \* the queue's view of each job: "queued", "leased", "done" or "dead"
    receives,   \* deliveries of each job so far: its receive count
    runs,       \* handler runs that succeeded, per job: the job's side effects
    doing,      \* the job each worker is working on, or "idle"
    ticket      \* which delivery of that job the worker's lease is for; 0 when idle

vars == << status, receives, runs, doing, ticket >>

\* >>> GAP g1 (capstone): any helper definitions your actions need.
\* (your helper definitions, if any)            \* GAP
\* <<< GAP g1

\* >>> GAP g2 (capstone): the type of every variable.
TypeOK == TRUE                               \* GAP
\* <<< GAP g2

\* >>> GAP g3 (capstone): every job is queued and has never been delivered; every worker is idle.
Init == FALSE                                \* GAP
\* <<< GAP g3

\* >>> GAP g4 (capstone): an idle worker receives a queued job and holds a lease on this delivery.
Receive(w, j) ==
    /\ FALSE                                  \* GAP
    /\ UNCHANGED vars
\* <<< GAP g4

\* >>> GAP g5 (capstone): the handler succeeds and the queue accepts the ack, because the lease is current.
Ack(w) ==
    /\ FALSE                                  \* GAP
    /\ UNCHANGED vars
\* <<< GAP g5

\* >>> GAP g6 (capstone): the handler succeeds, but the lease has run out; the queue refuses the ack.
LateAck(w) ==
    /\ FALSE                                  \* GAP
    /\ UNCHANGED vars
\* <<< GAP g6

\* >>> GAP g7 (capstone): the handler fails and the worker nacks; the queue takes the job back.
Nack(w) ==
    /\ FALSE                                  \* GAP
    /\ UNCHANGED vars
\* <<< GAP g7

\* >>> GAP g8 (capstone): the handler fails, but the lease has run out; the queue ignores the nack.
LateNack(w) ==
    /\ FALSE                                  \* GAP
    /\ UNCHANGED vars
\* <<< GAP g8

\* >>> GAP g9 (capstone): the worker crashes mid-run and restarts empty-handed; the queue does not notice.
Crash(w) ==
    /\ FALSE                                  \* GAP
    /\ UNCHANGED vars
\* <<< GAP g9

\* >>> GAP g10 (capstone): job j's lease runs out; the queue takes the job back.
Expire(j) ==
    /\ FALSE                                  \* GAP
    /\ UNCHANGED vars
\* <<< GAP g10

\* >>> GAP g11 (capstone): every job is done or dead and every worker is idle; nothing more happens.
Drained ==
    /\ FALSE                                  \* GAP
    /\ UNCHANGED vars
\* <<< GAP g11

Next ==
    \/ \E w \in Workers, j \in Jobs : Receive(w, j)
    \/ \E w \in Workers : Ack(w)
    \/ \E w \in Workers : LateAck(w)
    \/ \E w \in Workers : Nack(w)
    \/ \E w \in Workers : LateNack(w)
    \/ \E w \in Workers : Crash(w)
    \/ \E j \in Jobs : Expire(j)
    \/ Drained

\* >>> GAP g12 (capstone): the behavior spec, with the fairness your Liveness needs, and why each part is fair.
Spec == Init /\ [][Next]_vars                \* GAP
\* <<< GAP g12

\* >>> GAP g13 (capstone): your witnesses: states the queue reaches only by doing its job.
RanTwice == FALSE                            \* GAP
PoisonParked == FALSE                        \* GAP
\* <<< GAP g13
=============================================================================
