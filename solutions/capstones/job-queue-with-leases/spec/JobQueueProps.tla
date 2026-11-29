\* SPDX-License-Identifier: MIT
\* Copyright (c) 2026 Indicogni LLC
---------------------------- MODULE JobQueueProps ----------------------------
(* Your properties for the job queue, and your refinement mapping onto the
   course's abstract spec, GateRef. The grader checks Safety and Liveness on
   your spec, on the reference spec and on every mutant, and checks Ref!Spec
   and Ref!Liveness on your spec. Your own cfgs check AckRule. *)
EXTENDS JobQueue, TLC

\* >>> GAP g1 (capstone): the owner's safety requirements, as one state predicate.
Safety ==
    \A j \in Jobs :
        \* 1. a job is marked done only after a handler run finished
        /\ status[j] = "done" => runs[j] >= 1
        \* 2. never more finished runs than deliveries
        /\ runs[j] <= receives[j]
        \* 3. no job is delivered more than MaxReceives times
        /\ receives[j] <= MaxReceives
        \* 4. a job is dead-lettered only after its last allowed delivery
        /\ status[j] = "dead" => receives[j] = MaxReceives
        \* 5. what a state can say about requirement 5: while a worker still
        \*    holds the latest delivery, the job is not done. Weaker than the
        \*    requirement: it says nothing once that worker has put the job
        \*    down, by a crash or any answer. AckRule below says it in full,
        \*    for a spec that gives each delivery its own number.
        /\ \A w \in Workers : (doing[w] = j /\ ticket[w] = receives[j]) => status[j] # "done"
\* <<< GAP g1

\* >>> GAP g2 (capstone): requirement 5, about steps: which step may mark a job done, and what an old receipt changes.
AckRule ==
    [][\A j \in Jobs :
         \* the step that marks j done puts down a worker that held j's latest delivery
         /\ (status[j] # "done" /\ status'[j] = "done") =>
                \E w \in Workers : doing[w] = j /\ ticket[w] = receives[j] /\ doing'[w] = "idle"
         \* a worker that puts down an older delivery of j changes nothing about j in the queue
         /\ \A w \in Workers :
                (doing[w] = j /\ ticket[w] # receives[j] /\ doing'[w] = "idle")
                    => (status'[j] = status[j] /\ receives'[j] = receives[j])
      ]_vars
\* <<< GAP g2

\* >>> GAP g3 (capstone): no job waits forever.
Liveness == \A j \in Jobs : <>(status[j] \in {"done", "dead"})
\* <<< GAP g3

\* >>> GAP g4 (capstone): your spec, seen through the abstract spec's eyes.
Ref == INSTANCE GateRef WITH
           outcome <- [j \in Jobs |-> IF status[j] \in {"done", "dead"} THEN status[j] ELSE "pending"],
           runs <- runs
\* <<< GAP g4

\* For your own runs: JobQueueProps.cfg and JobQueueProps.live.cfg check these.
AbstractSpec == Ref!Spec
AbstractLiveness == Ref!Liveness

\* For JobQueueProps.symmetry.cfg. Your argument goes in DECISIONS.md.
WorkerSymmetry == Permutations(Workers)
=============================================================================
