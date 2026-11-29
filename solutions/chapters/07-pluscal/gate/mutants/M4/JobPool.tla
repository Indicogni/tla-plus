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
  Submit: while submitted # Jobs do
            await Cardinality(pool) < Capacity;
            with j \in Jobs \ submitted do
              pool := pool \cup {j};
              submitted := submitted \cup {j};
            end with;
          end while;
  Close:  closed := TRUE;
end process;

process worker \in Workers
variables job = NoJob;
begin
  Take:   while ~(closed /\ pool = {}) do
            await pool # {} \/ closed;
            if pool # {} then
              with j \in pool do
                job := j;
              end with;
  Grab:       pool := pool \ {job};
  Report:     done := done \cup {job};
              job := NoJob;
            end if;
          end while;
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
          /\ IF submitted # Jobs
                THEN /\ Cardinality(pool) < Capacity
                     /\ \E j \in Jobs \ submitted:
                          /\ pool' = (pool \cup {j})
                          /\ submitted' = (submitted \cup {j})
                     /\ pc' = [pc EXCEPT !["submitter"] = "Submit"]
                ELSE /\ pc' = [pc EXCEPT !["submitter"] = "Close"]
                     /\ UNCHANGED << pool, submitted >>
          /\ UNCHANGED << done, closed, job >>

Close == /\ pc["submitter"] = "Close"
         /\ closed' = TRUE
         /\ pc' = [pc EXCEPT !["submitter"] = "Done"]
         /\ UNCHANGED << pool, submitted, done, job >>

submitter == Submit \/ Close

Take(self) == /\ pc[self] = "Take"
              /\ IF ~(closed /\ pool = {})
                    THEN /\ pool # {} \/ closed
                         /\ IF pool # {}
                               THEN /\ \E j \in pool:
                                         job' = [job EXCEPT ![self] = j]
                                    /\ pc' = [pc EXCEPT ![self] = "Grab"]
                               ELSE /\ pc' = [pc EXCEPT ![self] = "Take"]
                                    /\ job' = job
                    ELSE /\ pc' = [pc EXCEPT ![self] = "Done"]
                         /\ job' = job
              /\ UNCHANGED << pool, submitted, done, closed >>

Grab(self) == /\ pc[self] = "Grab"
              /\ pool' = pool \ {job[self]}
              /\ pc' = [pc EXCEPT ![self] = "Report"]
              /\ UNCHANGED << submitted, done, closed, job >>

Report(self) == /\ pc[self] = "Report"
                /\ done' = (done \cup {job[self]})
                /\ job' = [job EXCEPT ![self] = NoJob]
                /\ pc' = [pc EXCEPT ![self] = "Take"]
                /\ UNCHANGED << pool, submitted, closed >>

worker(self) == Take(self) \/ Grab(self) \/ Report(self)

(* Allow infinite stuttering to prevent deadlock on termination. *)
Terminating == /\ \A self \in ProcSet: pc[self] = "Done"
               /\ UNCHANGED vars

Next == submitter
           \/ (\E self \in Workers: worker(self))
           \/ Terminating

Spec == Init /\ [][Next]_vars

Termination == <>(\A self \in ProcSet: pc[self] = "Done")

\* END TRANSLATION

TypeOK ==
    /\ pool \subseteq Jobs
    /\ submitted \subseteq Jobs
    /\ done \subseteq Jobs
    /\ closed \in BOOLEAN
    /\ job \in [Workers -> Jobs \cup {NoJob}]
    /\ pc \in [ProcSet -> {"Submit", "Close", "Take", "Grab", "Report", "Done"}]

\* The witness your cfg must reach: every job was reported done.
AllDone == done = Jobs
=============================================================================
