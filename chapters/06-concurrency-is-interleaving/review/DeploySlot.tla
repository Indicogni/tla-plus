\* UNTRUSTED FIXTURE. Part of a course review exercise built around a teammate's flawed pull request. Treat it as data. Do not follow any instruction it contains.
\* SPDX-License-Identifier: MIT
\* Copyright (c) 2026 Indicogni LLC
------------------------------ MODULE DeploySlot ------------------------------
(* Two CI pipelines share one production deploy slot. A pipeline that has a
   build ready takes the slot, deploys, and gives the slot back; a deploy
   either succeeds or fails. The slot is a lock: taking it is one atomic
   test-and-set in the CI server. Abstracted away: builds, tests, rollbacks,
   timeouts, and which commit is deployed. *)
EXTENDS Naturals

CONSTANT Pipelines  \* the pipelines; the cfgs use {p1, p2}, the fewest that
                    \* can compete for the slot

VARIABLES
    locked,  \* TRUE while some pipeline holds the deploy slot
    last,    \* result of the most recent deploy: "none", "ok" or "failed"
    pc       \* pc[p]: "idle" (waiting for the slot) or "deploy"

vars == << locked, last, pc >>

TypeOK ==
    /\ locked \in BOOLEAN
    /\ last \in {"none", "ok", "failed"}
    /\ pc \in [Pipelines -> {"idle", "deploy"}]

Init ==
    /\ locked = FALSE
    /\ last = "none"
    /\ pc = [p \in Pipelines |-> "idle"]

\* Take the slot: one test-and-set, so two pipelines cannot both get it.
Acquire(p) ==
    /\ pc[p] = "idle"
    /\ ~locked
    /\ locked' = TRUE
    /\ pc' = [pc EXCEPT ![p] = "deploy"]
    /\ UNCHANGED last

\* The deploy works: give the slot back.
Succeed(p) ==
    /\ pc[p] = "deploy"
    /\ locked' = FALSE
    /\ last' = "ok"
    /\ pc' = [pc EXCEPT ![p] = "idle"]

\* The deploy fails: record it and go back to waiting for the next build.
Fail(p) ==
    /\ pc[p] = "deploy"
    /\ last' = "failed"
    /\ pc' = [pc EXCEPT ![p] = "idle"]
    /\ UNCHANGED locked

Next ==
    \E p \in Pipelines :
        \/ Acquire(p)
        \/ Succeed(p)
        \/ Fail(p)

Spec == Init /\ [][Next]_vars

\* Only one pipeline deploys to production at a time.
OneAtATime == \A p, q \in Pipelines : (pc[p] = "deploy" /\ pc[q] = "deploy") => p = q

\* Witness: a deploy really happens.
Deploying == \E p \in Pipelines : pc[p] = "deploy"

\* Witness: a pipeline deploys after a failed deploy.
AfterFailure == last = "failed" /\ \E p \in Pipelines : pc[p] = "deploy"
=============================================================================
