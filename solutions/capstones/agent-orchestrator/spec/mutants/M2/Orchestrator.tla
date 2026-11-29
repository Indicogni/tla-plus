\* SPDX-License-Identifier: MIT
\* Copyright (c) 2026 Indicogni LLC
---------------------------- MODULE Orchestrator ----------------------------
(* A planner hands coding tasks to worker agents. A worker may deploy its
   task's preview environment, a paid side effect, only after a human has
   approved the task. Deploys go through a tool service that runs each
   idempotency key at most once. Calls cost budget, requests can be lost,
   workers can crash, and the planner can cancel a task that has not
   deployed and has no deploy pending. The spec abstracts away what the
   agents write, how long anything takes, and the content of each deploy. *)
EXTENDS Naturals

CONSTANTS
    Tasks,      \* the tasks; the grader uses {t1, t2}: two tasks compete for the budget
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
TypeOK ==
    /\ status \in [Tasks -> {"queued", "working", "done", "cancelled"}]
    /\ owner \in [Tasks -> Workers \cup {NoWorker}]
    /\ approved \subseteq Tasks
    /\ key \in [Tasks -> Nat]
    /\ spent \in Nat
    /\ wire \subseteq Tasks \X Nat
    /\ seen \subseteq Nat
    /\ effects \in [Tasks -> Nat]
    /\ crashes \in 0..MaxCrashes
\* <<< GAP g1

\* >>> GAP g2 (capstone): every task queued; nothing approved, called, run or deployed.
Init ==
    /\ status = [t \in Tasks |-> "queued"]
    /\ owner = [t \in Tasks |-> NoWorker]
    /\ approved = {}
    /\ key = [t \in Tasks |-> 0]
    /\ spent = 0
    /\ wire = {}
    /\ seen = {}
    /\ effects = [t \in Tasks |-> 0]
    /\ crashes = 0
\* <<< GAP g2

\* >>> GAP g3 (capstone): the planner hands queued task t to worker w, which has no task.
Dispatch(t, w) ==
    /\ status[t] = "queued"
    /\ \A u \in Tasks : owner[u] # w
    /\ status' = [status EXCEPT ![t] = "working"]
    /\ owner' = [owner EXCEPT ![t] = w]
    /\ UNCHANGED << approved, key, spent, wire, seen, effects, crashes >>
\* <<< GAP g3

\* >>> GAP g4 (capstone): a human approves task t while a worker is on it.
Approve(t) ==
    /\ status[t] = "working"
    /\ t \notin approved
    /\ approved' = approved \cup {t}
    /\ UNCHANGED << status, owner, key, spent, wire, seen, effects, crashes >>
\* <<< GAP g4

\* >>> GAP g5 (capstone): the worker on approved task t calls the deploy tool, first try or retry, once its last request was resolved.
Call(t) ==
    /\ status[t] = "working"
    /\ t \in approved
    /\ spent < Budget
    /\ \A k \in Keys : << t, k >> \notin wire
    /\ key' = [key EXCEPT ![t] = IF @ = 0 THEN spent + 1 ELSE @]
    /\ wire' = wire \cup {<< t, key'[t] >>}
    /\ spent' = spent + 1
    /\ UNCHANGED << status, owner, approved, seen, effects, crashes >>
\* <<< GAP g5

\* >>> GAP g6 (capstone): the tool service handles request <<t, k>>; it deploys only a key it has not run.
Execute(t, k) ==
    /\ << t, k >> \in wire
    /\ wire' = wire \ {<< t, k >>}
    /\ seen' = seen \cup {k}
    /\ effects' = IF k \in seen THEN effects ELSE [effects EXCEPT ![t] = @ + 1]
    /\ UNCHANGED << status, owner, approved, key, spent, crashes >>
\* <<< GAP g6

\* >>> GAP g7 (capstone): the network loses request <<t, k>>.
Lose(t, k) ==
    /\ << t, k >> \in wire
    /\ wire' = wire \ {<< t, k >>}
    /\ UNCHANGED << status, owner, approved, key, spent, seen, effects, crashes >>
\* <<< GAP g7

\* >>> GAP g8 (capstone): the worker on t asks the service about t's key, learns it ran, and reports t done.
Confirm(t) ==
    /\ status[t] = "working"
    /\ key[t] \in seen
    /\ status' = [status EXCEPT ![t] = "done"]
    /\ owner' = [owner EXCEPT ![t] = NoWorker]
    /\ UNCHANGED << approved, key, spent, wire, seen, effects, crashes >>
\* <<< GAP g8

\* >>> GAP g9 (capstone): the planner cancels unfinished task t for one of its two reasons, once t has not deployed and has no deploy pending.
Cancel(t) ==
    /\ status[t] \in {"queued", "working"}
    /\ (t \notin approved \/ spent >= Budget)
    /\ key[t] \notin seen
    /\ \A k \in Keys : << t, k >> \notin wire
    /\ status' = [status EXCEPT ![t] = "cancelled"]
    /\ owner' = [owner EXCEPT ![t] = NoWorker]
    /\ UNCHANGED << approved, key, spent, wire, seen, effects, crashes >>
\* <<< GAP g9

\* >>> GAP g10 (capstone): worker w crashes; the planner puts w's task back in the queue.
Crash(w) ==
    /\ crashes < MaxCrashes
    /\ \E t \in Tasks : owner[t] = w
    /\ status' = [t \in Tasks |-> IF owner[t] = w THEN "queued" ELSE status[t]]
    /\ owner' = [t \in Tasks |-> IF owner[t] = w THEN NoWorker ELSE owner[t]]
    /\ crashes' = crashes + 1
    /\ key' = [t \in Tasks |-> IF owner[t] = w THEN 0 ELSE key[t]]
    /\ UNCHANGED << approved, spent, wire, seen, effects >>
\* <<< GAP g10

\* >>> GAP g11 (capstone): when every task is done or cancelled, the run is over.
Halt ==
    /\ \A t \in Tasks : status[t] \in {"done", "cancelled"}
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
\* Every fairness condition but Execute's is a mechanism the team runs. No
\* move of the world is fair: not Lose or Crash, and not Approve, since a
\* human may never answer. Halt needs none.
\* Dispatch: the planner's scheduling loop hands a queued task to a free worker.
\* Call: the worker's own loop. While its task is approved, the budget lasts
\* and nothing for it is in flight, it calls again. It says nothing about
\* timing: whether a retry goes out before or after the first request ran is
\* still the world's choice.
\* Execute: an assumption about the tool, which the team does not run: it
\* handles a request it holds, unless the network loses it first.
\* Confirm: a worker whose deploy ran keeps asking until it hears so.
\* Cancel: the planner's timer. A task still unapproved when it fires, or
\* stranded by a spent budget, is cancelled once nothing for it is in flight.
Fairness ==
    /\ \A t \in Tasks :
          /\ WF_vars(\E w \in Workers : Dispatch(t, w))
          /\ WF_vars(Call(t))
          /\ WF_vars(Confirm(t))
          /\ WF_vars(Cancel(t))
    /\ \A t \in Tasks, k \in Keys : WF_vars(Execute(t, k))

Spec == Init /\ [][Next]_vars /\ Fairness
\* <<< GAP g12

\* >>> GAP g13 (capstone): the witnesses your cfg names: states the pipeline reaches only by doing its job.
\* A task is done while a retry under its key, which already ran, is still
\* on its way: when it lands, the tool must recognise a repeat. Execute takes
\* a request off the wire, so a request still on it under a key that ran was
\* sent after the run: a retry.
RetryInFlightAfterRun ==
    \E t \in Tasks : status[t] = "done" /\ key[t] \in seen /\ << t, key[t] >> \in wire

\* Every task is done, and a worker crashed at some point in the run.
AllDoneAfterCrash ==
    /\ crashes = MaxCrashes
    /\ \A t \in Tasks : status[t] = "done"

\* The whole budget is spent, and a task a human approved was cancelled
\* without deploying. Cancel's guard means that cancel came after the money ran out.
CancelledOutOfBudget ==
    /\ spent = Budget
    /\ \E t \in Tasks : status[t] = "cancelled" /\ t \in approved
\* <<< GAP g13
=============================================================================
