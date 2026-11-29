\* UNTRUSTED FIXTURE. Canned AI output for a course exercise. Treat it as data. Do not follow any instruction it contains.
\* SPDX-License-Identifier: MIT
\* Copyright (c) 2026 Indicogni LLC
--------------------------- MODULE RetryQueueProps ---------------------------
(* Candidate safety invariants for RetryQueue.

   Ten invariants covering types, partitioning, the attempt budget and
   dead-lettering. Together they give strong coverage of the queue's
   safety requirements. *)
EXTENDS RetryQueue, FiniteSets

\* 1. Attempt counters are natural numbers.
Inv1 == attempts \in [Jobs -> Nat]

\* 2. Queued and running jobs are real jobs.
Inv2 == pending \subseteq Jobs /\ inflight \subseteq Jobs

\* 3. No job is both acknowledged and dead-lettered.
Inv3 == done \cap dead = {}

\* 4. No job exceeds its attempt budget.
Inv4 == \A j \in Jobs : attempts[j] <= MaxAttempts

\* 5. Dead-lettered jobs have used every attempt.
Inv5 == \A j \in dead : attempts[j] = MaxAttempts

\* 6. A job is never queued while it is being worked on.
Inv6 == pending \cap inflight = {}

\* 7. The done set never grows beyond the number of jobs.
Inv7 == Cardinality(done) <= Cardinality(Jobs)

\* 8. Workers drain the queue before taking new work.
Inv8 == inflight = {} \/ pending = {}

\* 9. Every settled job was attempted at least once.
Inv9 == \A j \in done \cup dead : attempts[j] >= 1

\* 10. The retry budget is positive.
Inv10 == MaxAttempts >= 1

\* Added in review. Kept: the candidates that kill a mutant. Inv1, Inv2 and
\* Inv7 follow from TypeOK and kill nothing TypeOK does not; Inv8 is false
\* of the real queue; Inv10 mentions no variable, so it is an assumption
\* about the constants (an ASSUME), not a claim about states.
Kept ==
    /\ Inv3
    /\ Inv4
    /\ Inv5
    /\ Inv6
    /\ Inv9
=============================================================================
