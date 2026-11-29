\* SPDX-License-Identifier: MIT
\* Copyright (c) 2026 Indicogni LLC
------------------------------ MODULE GateHidden ------------------------------
(* Hidden checks for gate 07 (job pool). The engine copies this file to
   GateHidden.tla and checks it against the learner's spec. *)
EXTENDS JobPool

\* The reference's type invariant, checked whatever the learner's TypeOK says.
\* @lesson 07-01
ReferenceTypeOK ==
    /\ pool \subseteq Jobs
    /\ submitted \subseteq Jobs
    /\ done \subseteq Jobs
    /\ closed \in BOOLEAN
    /\ job \in [Workers -> Jobs \cup {NoJob}]

\* @lesson 07-05
PoolBounded == Cardinality(pool) <= Capacity

\* @lesson 07-04
NoDoubleClaim ==
    \A v, w \in Workers : (v # w /\ job[v] # NoJob) => job[v] # job[w]

\* @lesson 07-03
HeldNotWaiting == \A w \in Workers : job[w] \notin pool

\* @lesson 07-02
DoneNotHeldOrWaiting ==
    /\ done \cap pool = {}
    /\ \A w \in Workers : job[w] \notin done

\* @lesson 07-01
OnlySubmittedJobsMove ==
    /\ pool \subseteq submitted
    /\ done \subseteq submitted
    /\ \A w \in Workers : job[w] \in submitted \cup {NoJob}

\* @lesson 07-02
ClosedAfterEveryJob == closed => submitted = Jobs

\* Nobody stops with jobs still waiting: once every process is done, every
\* job is done.
\* @lesson 07-05
FinishedMeansAllDone == (\A p \in ProcSet : pc[p] = "Done") => done = Jobs

\* @lesson 07-05
PoolFullSeen == Cardinality(pool) = Capacity

\* @lesson 07-03
BothBusySeen == \A w \in Workers : job[w] # NoJob

\* @lesson 07-01
EveryoneFinishedSeen ==
    /\ done = Jobs
    /\ pc["submitter"] = "Done"
    /\ \A w \in Workers : pc[w] = "Done"

\* The learner's TypeOK, tried on a state where one variable holds a value of
\* the wrong kind: it must reject each one.
BadPool == INSTANCE JobPool WITH pool <- {NoJob}
BadSubmitted == INSTANCE JobPool WITH submitted <- {NoJob}
BadDone == INSTANCE JobPool WITH done <- {NoJob}
BadClosed == INSTANCE JobPool WITH closed <- NoJob
BadJob == INSTANCE JobPool WITH job <- [w \in Workers |-> Workers]
BadPc == INSTANCE JobPool WITH pc <- [p \in ProcSet |-> "Nowhere"]

\* @lesson 07-05
TypeOKCoversEveryVariable ==
    /\ ~BadPool!TypeOK
    /\ ~BadSubmitted!TypeOK
    /\ ~BadDone!TypeOK
    /\ ~BadClosed!TypeOK
    /\ ~BadJob!TypeOK
    /\ ~BadPc!TypeOK
=============================================================================
