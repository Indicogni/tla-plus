\* SPDX-License-Identifier: MIT
\* Copyright (c) 2026 Indicogni LLC
------------------------------ MODULE TaskBoard ------------------------------
(* A shared task board and the workers that take tasks from it, with the
   program counter written by hand. A worker looks for a task nobody owns,
   writes its name on it, works on it, and comes back for more until the
   board is empty. Looking and writing are separate steps, as in worker()
   in lesson 06-02. Abstracted away: what a task is, how long work takes,
   and failures; a finished task simply keeps its owner's name. *)
EXTENDS Naturals

CONSTANTS
    Workers,  \* the workers; the cfgs use {w1, w2}, the fewest that can race
    Tasks,    \* the tasks on the board; the cfgs use {t1, t2}, so a worker
              \* has a choice, and can come back for a second task
    None      \* a model value: "nobody" on the board, "no task" in mine

VARIABLES
    owner,  \* owner[t] is the worker whose name is on task t, or None
    mine,   \* mine[w] is the task worker w is busy with, or None
    pc      \* pc[w] is worker w's next step: "pick", "claim", "work" or "done"

vars == << owner, mine, pc >>

TypeOK ==
    /\ owner \in [Tasks -> Workers \cup {None}]
    /\ mine \in [Workers -> Tasks \cup {None}]
    /\ pc \in [Workers -> {"pick", "claim", "work", "done"}]

Init ==
    /\ owner = [t \in Tasks |-> None]
    /\ mine = [w \in Workers |-> None]
    /\ pc = [w \in Workers |-> "pick"]

\* Label "pick": read the board and remember one task nobody owns. Only the
\* worker's own variables change; the board is read, not written.
Pick(w) ==
    /\ pc[w] = "pick"
    /\ \E t \in Tasks :
        /\ owner[t] = None
        /\ mine' = [mine EXCEPT ![w] = t]
    /\ pc' = [pc EXCEPT ![w] = "claim"]
    /\ UNCHANGED owner

\* Label "pick", the other branch: every task has an owner, so go home.
GiveUp(w) ==
    /\ pc[w] = "pick"
    /\ \A t \in Tasks : owner[t] # None
    /\ pc' = [pc EXCEPT ![w] = "done"]
    /\ UNCHANGED << owner, mine >>

\* Label "claim": write your name on the task you picked. The worker writes
\* whatever its pick told it, however long ago that was.
Claim(w) ==
    /\ pc[w] = "claim"
    /\ owner' = [owner EXCEPT ![mine[w]] = w]
    /\ pc' = [pc EXCEPT ![w] = "work"]
    /\ UNCHANGED mine

\* Label "work": finish the task and go back to the board for another.
Finish(w) ==
    /\ pc[w] = "work"
    /\ mine' = [mine EXCEPT ![w] = None]
    /\ pc' = [pc EXCEPT ![w] = "pick"]
    /\ UNCHANGED owner

\* Every worker has gone home; from here on nothing changes (lesson 06-05).
Finished ==
    /\ \A w \in Workers : pc[w] = "done"
    /\ UNCHANGED vars

Next ==
    \/ \E w \in Workers :
        \/ Pick(w)
        \/ GiveUp(w)
        \/ Claim(w)
        \/ Finish(w)
    \/ Finished

Spec == Init /\ [][Next]_vars

\* The team's rule: a worker busy with a task is the one whose name is on it.
\* If not, someone else believes the task is theirs too.
ClaimsHold ==
    \A w \in Workers : pc[w] = "work" => owner[mine[w]] = w

\* Witness: the board is emptied, every task carrying a name.
BoardCleared == \A t \in Tasks : owner[t] # None

\* >>> GAP g1 (mixed): a step never changes a name already on the board: once a task has an owner, it keeps that owner.
OwnerSticks == [][\A t \in Tasks : owner[t] # None => owner'[t] = owner[t]]_owner
\* <<< GAP g1
=============================================================================
