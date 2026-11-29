\* SPDX-License-Identifier: MIT
\* Copyright (c) 2026 Indicogni LLC
------------------------------ MODULE GateHidden ------------------------------
(* Hidden checks for the job-queue-with-leases capstone. The engine copies
   this file to GateHidden.tla and checks it against the learner's spec. *)
EXTENDS JobQueue

\* @lesson 16-03
DoneMeansRan == \A j \in Jobs : status[j] = "done" => runs[j] >= 1

\* Never more finished runs than deliveries.
\* @lesson 16-03
RunsWithinDeliveries == \A j \in Jobs : runs[j] <= receives[j]

\* @lesson 13-04
ReceivesWithinLimit == \A j \in Jobs : receives[j] <= MaxReceives

\* @lesson 13-04
DeadOnlyAtLimit == \A j \in Jobs : status[j] = "dead" => receives[j] = MaxReceives

\* What a state can say about the latest-receipt rule.
\* @lesson 14-06
DoneOnlyByLatest ==
    \A j \in Jobs, w \in Workers :
        (doing[w] = j /\ ticket[w] = receives[j]) => status[j] # "done"

\* The latest-receipt rule in full: the step that marks a job done puts
\* down a worker that held the job's latest delivery.
\* @lesson 14-06
DoneOnlyByLatestAck ==
    [][\A j \in Jobs :
         (status[j] # "done" /\ status'[j] = "done") =>
             \E w \in Workers : doing[w] = j /\ ticket[w] = receives[j] /\ doing'[w] = "idle"]_vars

\* A worker that puts down an older delivery changes nothing about the job.
\* @lesson 14-06
OldReceiptChangesNothing ==
    [][\A j \in Jobs, w \in Workers :
         (doing[w] = j /\ ticket[w] # receives[j] /\ doing'[w] = "idle")
             => (status'[j] = status[j] /\ receives'[j] = receives[j])]_vars

\* @lesson 13-04
PoisonNeverDone == \A j \in Poison : status[j] # "done"

\* At most one worker holds the latest delivery of a job.
\* @lesson 06-04
OneLatestHolder ==
    \A j \in Jobs, v, w \in Workers :
        (/\ doing[v] = j /\ ticket[v] = receives[j]
         /\ doing[w] = j /\ ticket[w] = receives[j]) => v = w

\* @lesson 11-03
EndedStaysEnded ==
    [][\A j \in Jobs : status[j] \in {"done", "dead"} => status'[j] = status[j]]_vars

\* @lesson 10-05
EverySettled == \A j \in Jobs : <>(status[j] \in {"done", "dead"})

\* ---------------------------------------------------------------------------
\* Does the learner's Safety say each of the owner's state requirements 1 to 4?
\* In every reachable state, build a probe state that breaks exactly one of
\* them (and none of the others, nor the latest-receipt clause), and require
\* the learner's Safety to reject it. A Safety that leaves a requirement out
\* accepts its probe. Workers holding the probed job are put down, so that a
\* latest-receipt clause cannot reject the probe in the requirement's place.
Probe(st, rc, rn, dg, tk) ==
    INSTANCE JobQueueProps WITH status <- st, receives <- rc, runs <- rn, doing <- dg, ticket <- tk

Released(j) == [w \in Workers |-> IF doing[w] = j THEN "idle" ELSE doing[w]]
Unticketed(j) == [w \in Workers |-> IF doing[w] = j THEN 0 ELSE ticket[w]]

\* Requirement 1 broken: done, with no finished run.
\* @lesson 16-03
SafetyRefusesDoneWithoutRun ==
    \A j \in Jobs :
        ~Probe([status EXCEPT ![j] = "done"], receives, [runs EXCEPT ![j] = 0],
               Released(j), Unticketed(j))!Safety

\* Requirement 2 broken: one more finished run than deliveries.
\* @lesson 16-03
SafetyRefusesRunWithoutDelivery ==
    \A j \in Jobs :
        ~Probe(status, receives, [runs EXCEPT ![j] = receives[j] + 1],
               Released(j), Unticketed(j))!Safety

\* Requirement 3 broken: one delivery too many, and not dead-lettered.
\* @lesson 13-04
SafetyRefusesExtraDelivery ==
    \A j \in Jobs :
        ~Probe([status EXCEPT ![j] = IF @ = "dead" THEN "queued" ELSE @],
               [receives EXCEPT ![j] = MaxReceives + 1], runs,
               Released(j), Unticketed(j))!Safety

\* Requirement 4 broken: dead-lettered with a delivery still unused.
\* @lesson 13-04
SafetyRefusesEarlyDeadLetter ==
    \A j \in Jobs :
        ~Probe([status EXCEPT ![j] = "dead"], [receives EXCEPT ![j] = MaxReceives - 1],
               [runs EXCEPT ![j] = 0], Released(j), Unticketed(j))!Safety

\* Witnesses.
\* @lesson 08-02
DuplicateRun == \E j \in Jobs : runs[j] = 2 /\ status[j] = "done"

\* The poison job's last lease ran out while the worker on that delivery was
\* still running it. Only Expire gets here: no other worker can hold the
\* last delivery, so no other worker can nack it.
\* @lesson 13-04
PoisonExpiredToDead ==
    \E j \in Poison, w \in Workers :
        status[j] = "dead" /\ doing[w] = j /\ ticket[w] = MaxReceives

\* A worker is still running a job that another worker already finished.
\* @lesson 14-04
ZombieStillWorking ==
    \E w \in Workers : doing[w] # "idle" /\ status[doing[w]] = "done"
=============================================================================
