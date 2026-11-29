\* SPDX-License-Identifier: MIT
\* Copyright (c) 2026 Indicogni LLC
------------------------------ MODULE TaskBoard ------------------------------
(* The team's task board, chapter 12's copy. Workers claim open tasks, one
   at a time each, then finish them or drop them back on the board; a
   reviewer may reopen a finished task. No worker is special and no task is
   special, which is what makes symmetry sound here. It abstracts away
   deadlines, priorities and what the tasks are. *)
EXTENDS Naturals, FiniteSets

CONSTANTS
    Workers,    \* model values; the cfgs use 3 and 4, enough for every
                \* worker to be busy at once and for one to wait
    Tasks,      \* model values; the cfgs use 3
    Nobody      \* a model value that is not a worker: the owner of a free task

VARIABLES
    status, \* status[t]: "todo", "doing" or "done"
    owner   \* owner[t]: the worker holding t, or Nobody

vars == << status, owner >>

TypeOK ==
    /\ status \in [Tasks -> {"todo", "doing", "done"}]
    /\ owner \in [Tasks -> Workers \cup {Nobody}]

Idle(w) == \A t \in Tasks : owner[t] # w

Init ==
    /\ status = [t \in Tasks |-> "todo"]
    /\ owner = [t \in Tasks |-> Nobody]

Claim(w, t) ==
    /\ status[t] = "todo"
    /\ Idle(w)
    /\ status' = [status EXCEPT ![t] = "doing"]
    /\ owner' = [owner EXCEPT ![t] = w]

Finish(w, t) ==
    /\ status[t] = "doing"
    /\ owner[t] = w
    /\ status' = [status EXCEPT ![t] = "done"]
    /\ owner' = [owner EXCEPT ![t] = Nobody]

Drop(w, t) ==
    /\ status[t] = "doing"
    /\ owner[t] = w
    /\ status' = [status EXCEPT ![t] = "todo"]
    /\ owner' = [owner EXCEPT ![t] = Nobody]

Reopen(t) ==
    /\ status[t] = "done"
    /\ status' = [status EXCEPT ![t] = "todo"]
    /\ UNCHANGED owner

Next ==
    \/ \E w \in Workers, t \in Tasks : Claim(w, t)
    \/ \E w \in Workers, t \in Tasks : Finish(w, t)
    \/ \E w \in Workers, t \in Tasks : Drop(w, t)
    \/ \E t \in Tasks : Reopen(t)

Spec == Init /\ [][Next]_vars

\* A worker holding a task keeps working on it: if it can finish, it
\* eventually finishes (unless it drops the task first).
FairSpec == Spec /\ \A w \in Workers, t \in Tasks : WF_vars(Finish(w, t))

\* No worker holds two tasks at once.
OneTaskEach ==
    \A w \in Workers : Cardinality({t \in Tasks : owner[t] = w}) <= 1

\* A task has an owner exactly when someone is doing it.
OwnedIffDoing ==
    \A t \in Tasks : (status[t] = "doing") = (owner[t] # Nobody)

\* >>> GAP g1 (core): every task that is in progress eventually stops being in progress. Use ~> (read "leads to").
NoTaskStuck == \A t \in Tasks : status[t] = "doing" ~> status[t] # "doing"
\* <<< GAP g1

\* Witness: every task in progress at once, so three workers are busy.
AllBusy == \A t \in Tasks : status[t] = "doing"
=============================================================================
