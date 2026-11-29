\* SPDX-License-Identifier: MIT
\* Copyright (c) 2026 Indicogni LLC
------------------------------- MODULE TaskBoard -------------------------------
(* Chapter 11's copy of the TaskBoard: tasks are posted to a board, workers
   claim the oldest open task, and finish it. The board keeps a status per
   task and a log of the posting order; nothing on it is a queue. It
   abstracts away the network, leases and crashes (chapters 08, 10 and 16
   add those). *)
EXTENDS Naturals, Sequences

CONSTANTS
    Tasks,      \* the tasks; the cfgs use three model values, so the order of
                \* the open tasks matters
    Workers,    \* the workers; the cfgs use two model values, so two tasks can
                \* be held at once
    None        \* a model value: "no task"

VARIABLES
    log,    \* the tasks in the order they were posted
    status, \* each task's status: "new", "open", "claimed" or "done"
    holder  \* the task each worker holds, or None

vars == << log, status, holder >>

TypeOK ==
    /\ log \in Seq(Tasks)
    /\ status \in [Tasks -> {"new", "open", "claimed", "done"}]
    /\ holder \in [Workers -> Tasks \cup {None}]

Init ==
    /\ log = << >>
    /\ status = [t \in Tasks |-> "new"]
    /\ holder = [w \in Workers |-> None]

Post(t) ==
    /\ status[t] = "new"
    /\ status' = [status EXCEPT ![t] = "open"]
    /\ log' = Append(log, t)
    /\ UNCHANGED holder

\* A free worker claims the open task that was posted first.
Claim(w) ==
    /\ holder[w] = None
    /\ \E i \in 1..Len(log) :
          /\ status[log[i]] = "open"
          /\ \A j \in 1..(i - 1) : status[log[j]] # "open"
          /\ holder' = [holder EXCEPT ![w] = log[i]]
          /\ status' = [status EXCEPT ![log[i]] = "claimed"]
    /\ UNCHANGED log

Finish(w) ==
    /\ holder[w] # None
    /\ status' = [status EXCEPT ![holder[w]] = "done"]
    /\ holder' = [holder EXCEPT ![w] = None]
    /\ UNCHANGED log

\* Every task is done: the designed end, stated as an action.
AllFinished ==
    /\ \A t \in Tasks : status[t] = "done"
    /\ UNCHANGED vars

Next ==
    \/ \E t \in Tasks : Post(t)
    \/ \E w \in Workers : Claim(w)
    \/ \E w \in Workers : Finish(w)
    \/ AllFinished

Spec == Init /\ [][Next]_vars

\* No task is held by two workers, and a held task is marked claimed.
OneHolder ==
    \A w, x \in Workers :
        holder[w] # None => (status[holder[w]] = "claimed" /\ (w # x => holder[x] # holder[w]))

\* Witnesses: two tasks held at once, and every task done.
TwoHeld == \A w \in Workers : holder[w] # None
AllDone == \A t \in Tasks : status[t] = "done"
=============================================================================
