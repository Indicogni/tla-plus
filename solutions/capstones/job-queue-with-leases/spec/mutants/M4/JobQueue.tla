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
Final == {"done", "dead"}

\* Worker w is working on a job, and its lease is still the queue's current
\* lease for that job: the job is leased, and to this very delivery.
LeaseCurrent(w) ==
    /\ doing[w] # "idle"
    /\ status[doing[w]] = "leased"
    /\ receives[doing[w]] = ticket[w]

\* Where job j goes when its delivery ends without an ack.
Returned(j) == IF receives[j] >= MaxReceives THEN "dead" ELSE "queued"

\* Worker w puts down its job and is ready for the next one.
PutDown(w) ==
    /\ doing' = [doing EXCEPT ![w] = "idle"]
    /\ ticket' = [ticket EXCEPT ![w] = 0]
\* <<< GAP g1

\* >>> GAP g2 (capstone): the type of every variable.
TypeOK ==
    /\ status \in [Jobs -> {"queued", "leased", "done", "dead"}]
    /\ receives \in [Jobs -> 0..MaxReceives]
    /\ runs \in [Jobs -> 0..MaxReceives]
    /\ doing \in [Workers -> Jobs \cup {"idle"}]
    /\ ticket \in [Workers -> 0..MaxReceives]
\* <<< GAP g2

\* >>> GAP g3 (capstone): every job is queued and has never been delivered; every worker is idle.
Init ==
    /\ status = [j \in Jobs |-> "queued"]
    /\ receives = [j \in Jobs |-> 0]
    /\ runs = [j \in Jobs |-> 0]
    /\ doing = [w \in Workers |-> "idle"]
    /\ ticket = [w \in Workers |-> 0]
\* <<< GAP g3

\* >>> GAP g4 (capstone): an idle worker receives a queued job and holds a lease on this delivery.
Receive(w, j) ==
    /\ doing[w] = "idle"
    /\ status[j] = "queued"
    /\ receives[j] <= MaxReceives   \* a bound for the model only: keeps this mutant finite
    /\ status' = [status EXCEPT ![j] = "leased"]
    /\ receives' = [receives EXCEPT ![j] = @ + 1]
    /\ doing' = [doing EXCEPT ![w] = j]
    /\ ticket' = [ticket EXCEPT ![w] = receives[j] + 1]
    /\ UNCHANGED runs
\* <<< GAP g4

\* >>> GAP g5 (capstone): the handler succeeds and the queue accepts the ack, because the lease is current.
Ack(w) ==
    /\ LeaseCurrent(w)
    /\ doing[w] \notin Poison
    /\ status' = [status EXCEPT ![doing[w]] = "done"]
    /\ runs' = [runs EXCEPT ![doing[w]] = @ + 1]
    /\ PutDown(w)
    /\ UNCHANGED receives
\* <<< GAP g5

\* >>> GAP g6 (capstone): the handler succeeds, but the lease has run out; the queue refuses the ack.
LateAck(w) ==
    /\ doing[w] # "idle"
    /\ ~LeaseCurrent(w)
    /\ doing[w] \notin Poison
    /\ runs' = [runs EXCEPT ![doing[w]] = @ + 1]
    /\ PutDown(w)
    /\ UNCHANGED << status, receives >>
\* <<< GAP g6

\* >>> GAP g7 (capstone): the handler fails and the worker nacks; the queue takes the job back.
Nack(w) ==
    /\ LeaseCurrent(w)
    /\ status' = [status EXCEPT ![doing[w]] = Returned(doing[w])]
    /\ PutDown(w)
    /\ UNCHANGED << receives, runs >>
\* <<< GAP g7

\* >>> GAP g8 (capstone): the handler fails, but the lease has run out; the queue ignores the nack.
LateNack(w) ==
    /\ doing[w] # "idle"
    /\ ~LeaseCurrent(w)
    /\ PutDown(w)
    /\ UNCHANGED << status, receives, runs >>
\* <<< GAP g8

\* >>> GAP g9 (capstone): the worker crashes mid-run and restarts empty-handed; the queue does not notice.
Crash(w) ==
    /\ doing[w] # "idle"
    /\ status' = IF LeaseCurrent(w) THEN [status EXCEPT ![doing[w]] = "queued"] ELSE status
    /\ PutDown(w)
    /\ UNCHANGED << receives, runs >>
\* <<< GAP g9

\* >>> GAP g10 (capstone): job j's lease runs out; the queue takes the job back.
Expire(j) ==
    /\ status[j] = "leased"
    /\ status' = [status EXCEPT ![j] = Returned(j)]
    /\ UNCHANGED << receives, runs, doing, ticket >>
\* <<< GAP g10

\* >>> GAP g11 (capstone): every job is done or dead and every worker is idle; nothing more happens.
Drained ==
    /\ \A j \in Jobs : status[j] \in Final
    /\ \A w \in Workers : doing[w] = "idle"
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
\* Three assumptions about the world, each a real mechanism. Each promises
\* only that something happens, never which outcome:
\*   - the visibility timer fires: a lease that is never settled runs out;
\*   - a handler does not hang: a worker holding a job eventually answers,
\*     with an ack or a nack, unless it crashes first (a crash is allowed,
\*     never assumed, and no fairness covers it);
\*   - an idle worker keeps polling: while some job is queued, it
\*     eventually gets one (not necessarily that one).
Spec ==
    /\ Init
    /\ [][Next]_vars
    /\ \A j \in Jobs : WF_vars(Expire(j))
    /\ \A w \in Workers : WF_vars(Ack(w) \/ LateAck(w) \/ Nack(w) \/ LateNack(w))
    /\ \A w \in Workers : WF_vars(\E j \in Jobs : Receive(w, j))
\* <<< GAP g12

\* >>> GAP g13 (capstone): your witnesses: states the queue reaches only by doing its job.
\* At least once, for real: a job ran twice and was marked done once.
RanTwice == \E j \in Jobs : runs[j] = 2 /\ status[j] = "done"
\* Poison handled: the poison job is parked after its last delivery, and the
\* healthy job still got done.
PoisonParked == \A j \in Jobs : IF j \in Poison THEN status[j] = "dead" ELSE status[j] = "done"
\* <<< GAP g13
=============================================================================
