\* SPDX-License-Identifier: MIT
\* Copyright (c) 2026 Indicogni LLC
------------------------------ MODULE TaskBoardRoles------------------------------
(* TaskBoard with roles. One task, Release, must only ever be done by a
   senior worker; the juniors may take any other task. This copy has a
   bug, marked below: Claim forgets the rule. The roles make some workers
   and one task special, so not every permutation is a symmetry any more.
   It abstracts away what TaskBoard abstracts away. *)
EXTENDS Naturals, FiniteSets

CONSTANTS
    Workers,    \* model values; the cfgs use 3 and 4, enough for every
                \* worker to be busy at once and for one to wait
    Tasks,      \* model values; the cfgs use 3
    Nobody,     \* a model value that is not a worker: the owner of a free task
    Release,    \* the one task that needs a senior; the cfgs use t1
    Juniors     \* the workers who must not take Release; the cfgs use {w3}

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

\* THE BUG: nothing here stops a junior from claiming Release.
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

\* No worker holds two tasks at once.
OneTaskEach ==
    \A w \in Workers : Cardinality({t \in Tasks : owner[t] = w}) <= 1

\* A task has an owner exactly when someone is doing it.
OwnedIffDoing ==
    \A t \in Tasks : (status[t] = "doing") = (owner[t] # Nobody)

\* The rule the roles exist for.
ReleaseBySenior == owner[Release] \notin Juniors

\* Witness: every task in progress at once, so three workers are busy.
AllBusy == \A t \in Tasks : status[t] = "doing"
=============================================================================
