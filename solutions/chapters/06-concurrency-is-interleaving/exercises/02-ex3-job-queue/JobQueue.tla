\* SPDX-License-Identifier: MIT
\* Copyright (c) 2026 Indicogni LLC
------------------------------- MODULE JobQueue -------------------------------
(* Workers take jobs from a shared queue and run them. Taking a job is one
   call to a thread-safe pop, which removes the head of the queue or reports
   that the queue is empty, in one indivisible operation. Abstracted away:
   what a job does, how long it runs, failures, and new jobs arriving. *)
EXTENDS Naturals, Sequences

CONSTANTS
    Workers,  \* the workers; the cfg uses {w1, w2}, the fewest that can race
    NumJobs   \* the jobs are numbered 1..NumJobs; the cfg uses 3, so each
              \* worker can take more than one and they must share

VARIABLES
    queue,  \* the jobs still waiting, head first, as a sequence
    job,    \* job[w] is the job worker w took, or 0 when it holds none
    runs,   \* runs[j] is how many times job j has run
    pc      \* pc[w]: "take", "run" or "done"

vars == << queue, job, runs, pc >>

\* >>> GAP g1 (stretch): the queue is a sequence of job numbers, job[w] is a job number or 0, runs[j] is a count, pc[w] is one of the three labels.
TypeOK ==
    /\ queue \in Seq(1..NumJobs)
    /\ job \in [Workers -> 0..NumJobs]
    /\ runs \in [1..NumJobs -> Nat]
    /\ pc \in [Workers -> {"take", "run", "done"}]
\* <<< GAP g1

\* >>> GAP g2 (stretch): the queue holds jobs 1 to NumJobs in order, nobody holds a job, nothing has run, every worker is at "take".
Init ==
    /\ queue = [i \in 1..NumJobs |-> i]
    /\ job = [w \in Workers |-> 0]
    /\ runs = [j \in 1..NumJobs |-> 0]
    /\ pc = [w \in Workers |-> "take"]
\* <<< GAP g2

\* >>> GAP g3 (stretch): label "take" when the queue is not empty: pop the head into job[w] and go to "run".
Take(w) ==
    /\ pc[w] = "take"
    /\ queue # << >>
    /\ job' = [job EXCEPT ![w] = Head(queue)]
    /\ queue' = Tail(queue)
    /\ pc' = [pc EXCEPT ![w] = "run"]
    /\ UNCHANGED runs
\* <<< GAP g3

\* >>> GAP g4 (stretch): label "take" when the queue is empty: go home ("done").
Quit(w) ==
    /\ pc[w] = "take"
    /\ queue = << >>
    /\ pc' = [pc EXCEPT ![w] = "done"]
    /\ UNCHANGED << queue, job, runs >>
\* <<< GAP g4

\* >>> GAP g5 (stretch): label "run": the job held runs once more; the worker lets go of it and goes back to "take".
Run(w) ==
    /\ pc[w] = "run"
    /\ runs' = [runs EXCEPT ![job[w]] = @ + 1]
    /\ job' = [job EXCEPT ![w] = 0]
    /\ pc' = [pc EXCEPT ![w] = "take"]
    /\ UNCHANGED queue
\* <<< GAP g5

\* >>> GAP g6 (stretch): every worker has gone home; from here on nothing changes.
Finished ==
    /\ \A w \in Workers : pc[w] = "done"
    /\ UNCHANGED vars
\* <<< GAP g6

Next ==
    \/ \E w \in Workers :
        \/ Take(w)
        \/ Quit(w)
        \/ Run(w)
    \/ Finished

Spec == Init /\ [][Next]_vars

\* >>> GAP g7 (stretch): no job ever runs twice.
NoJobTwice == \A j \in 1..NumJobs : runs[j] <= 1
\* <<< GAP g7

\* >>> GAP g8 (stretch): once every worker has gone home, every job has run.
NoJobLost == (\A w \in Workers : pc[w] = "done") => \A j \in 1..NumJobs : runs[j] = 1
\* <<< GAP g8

\* Witness, supplied: every job has run exactly once. Getting here needs the
\* real work: every pop and every run.
AllRun == \A j \in 1..NumJobs : runs[j] = 1

\* Witness, supplied: both workers are at "run" at the same moment, so the
\* two really run side by side and not one after the other.
BothBusy == \A w \in Workers : pc[w] = "run"
=============================================================================
