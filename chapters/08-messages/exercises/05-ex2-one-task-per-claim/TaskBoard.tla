\* SPDX-License-Identifier: MIT
\* Copyright (c) 2026 Indicogni LLC
------------------------------ MODULE TaskBoard ------------------------------
(* The TaskBoard again, now over a network. A worker asks the board for a
   task by sending a claim; the board assigns a free task and sends back a
   grant. Claims and grants travel over a set network, so either can arrive
   twice or never, and a worker that has heard nothing claims again, which
   sends the same message. Each worker takes one task in this model. It
   abstracts away finishing tasks, releasing them, and worker crashes. *)
EXTENDS Naturals

CONSTANTS
    Workers,    \* the cfg uses two model values: enough for two claims at once
    Tasks,      \* the cfg uses three model values: a free task is always left
                \* over when the board could wrongly hand out a second one
    None        \* a model value: no worker, or no task

VARIABLES
    claims,     \* workers whose claim is in flight; never removed, and a
                \* repeated claim is the same element
    grants,     \* [worker, task] grants in flight, never removed
    owner,      \* owner[t]: the worker the board assigned task t to, or None
    holding     \* holding[w]: the task worker w is working on, or None

vars == << claims, grants, owner, holding >>

TypeOK ==
    /\ claims \subseteq Workers
    /\ grants \subseteq [worker : Workers, task : Tasks]
    /\ owner \in [Tasks -> Workers \cup {None}]
    /\ holding \in [Workers -> Tasks \cup {None}]

Init ==
    /\ claims = {}
    /\ grants = {}
    /\ owner = [t \in Tasks |-> None]
    /\ holding = [w \in Workers |-> None]

\* A worker with no task claims one, or claims again because no grant came.
Claim(w) ==
    /\ holding[w] = None
    /\ claims' = claims \cup {w}
    /\ UNCHANGED << grants, owner, holding >>

\* The board gets a claim from worker w and assigns it free task t.
\* >>> GAP g1 (core): a claim that arrives twice must not leave a task orphaned. Change only when the board may assign a task to w.
Assign(w, t) ==
    /\ w \in claims
    /\ owner[t] = None
    /\ TRUE                                  \* GAP
    /\ owner' = [owner EXCEPT ![t] = w]
    /\ grants' = grants \cup {[worker |-> w, task |-> t]}
    /\ UNCHANGED << claims, holding >>
\* <<< GAP g1

\* A worker with no task gets a grant and starts on that task.
Start(w, t) ==
    /\ [worker |-> w, task |-> t] \in grants
    /\ holding[w] = None
    /\ holding' = [holding EXCEPT ![w] = t]
    /\ UNCHANGED << claims, grants, owner >>

\* Every worker is busy and nothing else will happen: the last state repeats.
Finished ==
    /\ \A w \in Workers : holding[w] # None
    /\ UNCHANGED vars

Next ==
    \/ \E w \in Workers : Claim(w)
    \/ \E w \in Workers, t \in Tasks : Assign(w, t)
    \/ \E w \in Workers, t \in Tasks : Start(w, t)
    \/ Finished

Spec == Init /\ [][Next]_vars

\* Chapter 06's requirement: no two workers work on the same task.
OneHolder ==
    \A v, w \in Workers : (v # w /\ holding[v] # None) => holding[v] # holding[w]

\* The requirement this chapter adds: a task the board assigned to w is the
\* one w works on, or w has not heard yet. No task is assigned to nobody's work.
NoOrphan ==
    \A t \in Tasks : owner[t] # None => holding[owner[t]] \in {t, None}

\* Witness: every worker is busy.
AllBusy == \A w \in Workers : holding[w] # None
=============================================================================
