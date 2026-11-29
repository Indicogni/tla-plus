\* SPDX-License-Identifier: MIT
\* Copyright (c) 2026 Indicogni LLC
------------------------------- MODULE JobPool -------------------------------
(* A bounded job pool. A submitter hands jobs in while the pool has room,
   then closes the pool. Two workers take jobs out, run them, and report
   them done, and stop once the pool is closed and empty. It abstracts away
   what a job does, how long it takes, and failures. *)
EXTENDS Naturals, FiniteSets

CONSTANTS
    Jobs,      \* the jobs to run; the grader uses {j1, j2, j3}, one more
               \* than Capacity, so some runs fill the pool with a job to go
    Workers,   \* the workers; the grader uses {w1, w2}, so two workers can
               \* reach for the same job
    Capacity,  \* how many jobs the pool holds at once; the grader uses 2
    NoJob      \* a model value: the worker holds no job

(* --algorithm JobPool
variables
    pool = {},         \* jobs handed in and not yet taken
    submitted = {},    \* every job the submitter has handed in
    done = {},         \* every job a worker has reported done
    closed = FALSE;    \* TRUE once the submitter has handed in every job

process submitter = "submitter"
begin
\* >>> GAP g1 (gate): hand in every job, one per step, only while the pool holds fewer than Capacity jobs; then close the pool. Use the labels Submit and Close.
  Submit: await FALSE;                       \* GAP
  Close:  await FALSE;                       \* GAP
\* <<< GAP g1
end process;

process worker \in Workers
variables job = NoJob;
begin
\* >>> GAP g2 (gate): take any job from the pool, then report it done; stop once the pool is closed and empty. Use the labels Take and Report.
  Take:   await FALSE;                       \* GAP
  Report: await FALSE;                       \* GAP
\* <<< GAP g2
end process;
end algorithm; *)
\* BEGIN TRANSLATION
VARIABLES pc, pool, submitted, done, closed, job

vars == << pc, pool, submitted, done, closed, job >>

ProcSet == {"submitter"} \cup (Workers)

Init == (* Global variables *)
        /\ pool = {}
        /\ submitted = {}
        /\ done = {}
        /\ closed = FALSE
        (* Process worker *)
        /\ job = [self \in Workers |-> NoJob]
        /\ pc = [self \in ProcSet |-> CASE self = "submitter" -> "Submit"
                                        [] self \in Workers -> "Take"]

Submit == /\ pc["submitter"] = "Submit"
          /\ FALSE
          /\ pc' = [pc EXCEPT !["submitter"] = "Close"]
          /\ UNCHANGED << pool, submitted, done, closed, job >>

Close == /\ pc["submitter"] = "Close"
         /\ FALSE
         /\ pc' = [pc EXCEPT !["submitter"] = "Done"]
         /\ UNCHANGED << pool, submitted, done, closed, job >>

submitter == Submit \/ Close

Take(self) == /\ pc[self] = "Take"
              /\ FALSE
              /\ pc' = [pc EXCEPT ![self] = "Report"]
              /\ UNCHANGED << pool, submitted, done, closed, job >>

Report(self) == /\ pc[self] = "Report"
                /\ FALSE
                /\ pc' = [pc EXCEPT ![self] = "Done"]
                /\ UNCHANGED << pool, submitted, done, closed, job >>

worker(self) == Take(self) \/ Report(self)

(* Allow infinite stuttering to prevent deadlock on termination. *)
Terminating == /\ \A self \in ProcSet: pc[self] = "Done"
               /\ UNCHANGED vars

Next == submitter
           \/ (\E self \in Workers: worker(self))
           \/ Terminating

Spec == Init /\ [][Next]_vars

Termination == <>(\A self \in ProcSet: pc[self] = "Done")

\* END TRANSLATION

\* >>> GAP g3 (gate): the kinds of values every variable of the translation may hold, pc included.
TypeOK == TRUE                               \* GAP
\* <<< GAP g3

\* The witness your cfg must reach: every job was reported done.
AllDone == done = Jobs
=============================================================================
