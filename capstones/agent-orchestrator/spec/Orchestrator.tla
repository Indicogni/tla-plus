\* SPDX-License-Identifier: MIT
\* Copyright (c) 2026 Indicogni LLC
---------------------------- MODULE Orchestrator ----------------------------
(* A planner hands coding tasks to worker agents. A worker may deploy its
   task's preview environment, a paid side effect, only after a human has
   approved the task. Deploys go through a tool service that runs each
   idempotency key at most once. Calls cost budget, requests can be lost,
   workers can crash, and the planner can cancel a task that has not
   deployed and has no deploy pending. It abstracts away what the agents write, how long anything takes,
   and the content of each deploy. *)
EXTENDS Naturals

CONSTANTS
    Tasks,      \* the tasks; the grader uses {t1, t2}: two tasks can race for workers and budget
    Workers,    \* the worker agents; the grader uses {w1, w2}: enough to run both tasks at once
    Budget,     \* tool calls the whole run may make; the grader uses 3: one retry beyond one call per task
    MaxCrashes  \* worker crashes allowed; the grader uses 1: one crash already loses a worker's memory

\* Idempotency keys. A key is the number of the call that first used it, so
\* there are never more keys than calls.
Keys == 1..Budget

\* The owner of a task nobody is working on.
NoWorker == "none"

VARIABLES
    status,     \* status[t]: "queued", "working", "done" or "cancelled"; in the planner's log
    owner,      \* owner[t]: the worker on t, or NoWorker; in the planner's log
    approved,   \* tasks a human has approved; in the planner's log
    key,        \* key[t]: t's idempotency key, 0 until t's first call; in the planner's log
    spent,      \* tool calls made so far, retries included
    wire,       \* requests <<t, k>> on their way to the tool service
    seen,       \* keys the tool service has run: its dedupe table
    effects,    \* effects[t]: preview environments actually deployed for t
    crashes     \* worker crashes so far

vars == << status, owner, approved, key, spent, wire, seen, effects, crashes >>

\* >>> GAP g1 (capstone): the type of every variable.
TypeOK == TRUE                              \* GAP
\* <<< GAP g1

\* >>> GAP g2 (capstone): every task queued; nothing approved, called, run or deployed.
Init == FALSE                               \* GAP
\* <<< GAP g2

\* >>> GAP g3 (capstone): the planner hands queued task t to worker w, which has no task.
Dispatch(t, w) ==
    /\ FALSE                                 \* GAP
    /\ UNCHANGED vars
\* <<< GAP g3

\* >>> GAP g4 (capstone): a human approves task t while a worker is on it.
Approve(t) ==
    /\ FALSE                                 \* GAP
    /\ UNCHANGED vars
\* <<< GAP g4

\* >>> GAP g5 (capstone): the worker on approved task t calls the deploy tool, first try or retry, once its last request was resolved.
Call(t) ==
    /\ FALSE                                 \* GAP
    /\ UNCHANGED vars
\* <<< GAP g5

\* >>> GAP g6 (capstone): the tool service handles request <<t, k>>; it deploys only a key it has not run.
Execute(t, k) ==
    /\ FALSE                                 \* GAP
    /\ UNCHANGED vars
\* <<< GAP g6

\* >>> GAP g7 (capstone): the network loses request <<t, k>>.
Lose(t, k) ==
    /\ FALSE                                 \* GAP
    /\ UNCHANGED vars
\* <<< GAP g7

\* >>> GAP g8 (capstone): the worker on t asks the service about t's key, learns it ran, and reports t done.
Confirm(t) ==
    /\ FALSE                                 \* GAP
    /\ UNCHANGED vars
\* <<< GAP g8

\* >>> GAP g9 (capstone): the planner cancels unfinished task t for one of its two reasons, once t has not deployed and has no deploy pending.
Cancel(t) ==
    /\ FALSE                                 \* GAP
    /\ UNCHANGED vars
\* <<< GAP g9

\* >>> GAP g10 (capstone): worker w crashes; the planner puts w's task back in the queue.
Crash(w) ==
    /\ FALSE                                 \* GAP
    /\ UNCHANGED vars
\* <<< GAP g10

\* >>> GAP g11 (capstone): when every task is done or cancelled, the run is over.
Halt ==
    /\ FALSE                                 \* GAP
    /\ UNCHANGED vars
\* <<< GAP g11

Next ==
    \/ \E t \in Tasks, w \in Workers : Dispatch(t, w)
    \/ \E t \in Tasks : Approve(t)
    \/ \E t \in Tasks : Call(t)
    \/ \E t \in Tasks, k \in Keys : Execute(t, k)
    \/ \E t \in Tasks, k \in Keys : Lose(t, k)
    \/ \E t \in Tasks : Confirm(t)
    \/ \E t \in Tasks : Cancel(t)
    \/ \E w \in Workers : Crash(w)
    \/ Halt

\* >>> GAP g12 (capstone): the behavior spec, with the fairness your Liveness needs and why each part is fair.
Spec == Init /\ [][Next]_vars              \* GAP
\* <<< GAP g12

\* >>> GAP g13 (capstone): the witnesses your cfg names: states the pipeline reaches only by doing its job.
RetryInFlightAfterRun == FALSE              \* GAP
AllDoneAfterCrash == FALSE                  \* GAP
CancelledOutOfBudget == FALSE               \* GAP
\* <<< GAP g13
=============================================================================
