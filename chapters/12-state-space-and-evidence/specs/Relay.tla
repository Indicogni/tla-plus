\* SPDX-License-Identifier: MIT
\* Copyright (c) 2026 Indicogni LLC
-------------------------------- MODULE Relay --------------------------------
(* Two runners share one baton and one job. The runner holding the baton
   may finish the job; the other may grab the baton instead. Each runner is
   weakly fair: if it can keep moving, it keeps moving. The design bug is
   that grabbing is always possible, so the runners can pass the baton back
   and forth forever. It abstracts away what the job is and how long
   anything takes. *)
EXTENDS TLC

CONSTANTS
    Runners     \* model values; the cfgs use 2, the smallest pair that can
                \* pass a baton back and forth

VARIABLES
    baton,      \* the runner holding the baton
    finished    \* TRUE once the job is done

vars == << baton, finished >>

TypeOK ==
    /\ baton \in Runners
    /\ finished \in BOOLEAN

Init ==
    /\ baton \in Runners
    /\ finished = FALSE

Grab(r) ==
    /\ baton # r
    /\ ~finished
    /\ baton' = r
    /\ UNCHANGED finished

Finish(r) ==
    /\ baton = r
    /\ ~finished
    /\ finished' = TRUE
    /\ UNCHANGED baton

\* After the job, nothing more happens; this keeps TLC from calling it a deadlock.
Rest ==
    /\ finished
    /\ UNCHANGED vars

Run(r) == Grab(r) \/ Finish(r)

Next ==
    \/ \E r \in Runners : Grab(r)
    \/ \E r \in Runners : Finish(r)
    \/ Rest

Spec == Init /\ [][Next]_vars /\ \A r \in Runners : WF_vars(Run(r))

\* The requirement: the job eventually gets done.
EventuallyFinished == <>finished

\* Witness: some behavior finishes the job.
Finished == finished
=============================================================================
