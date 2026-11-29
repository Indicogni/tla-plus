\* SPDX-License-Identifier: MIT
\* Copyright (c) 2026 Indicogni LLC
------------------------------ MODULE TaskBoard ------------------------------
(* The task board from lesson 06-02, about to move to a database. The claim
   becomes one conditional update, "write my name on task t if nobody's name
   is on it", which the database runs as a single indivisible operation, and
   which reports whether it worked. If not, the worker goes back to the
   board. Abstracted away: what a task is, how long work takes, and
   failures; a finished task simply keeps its owner's name. *)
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

\* Label "claim", the update that worked: write your name on the task you
\* picked, in the same step as the database's test.
Claim(w) ==
    /\ pc[w] = "claim"
\* >>> GAP g1 (core): the database writes the name only if nobody's name is on the task yet.
    /\ owner[mine[w]] = None
\* <<< GAP g1
    /\ owner' = [owner EXCEPT ![mine[w]] = w]
    /\ pc' = [pc EXCEPT ![w] = "work"]
    /\ UNCHANGED mine

\* Label "claim", the update that did not: someone's name is already on
\* the task. The worker forgets it and goes back to the board.
\* >>> GAP g2 (core): when the task already has an owner, write nothing, forget the task, and go back to "pick".
BackOff(w) ==
    /\ pc[w] = "claim"
    /\ owner[mine[w]] # None
    /\ mine' = [mine EXCEPT ![w] = None]
    /\ pc' = [pc EXCEPT ![w] = "pick"]
    /\ UNCHANGED owner
\* <<< GAP g2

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
        \/ BackOff(w)
        \/ Finish(w)
    \/ Finished

Spec == Init /\ [][Next]_vars

\* The team's rule: a worker busy with a task is the one whose name is on it.
\* If not, someone else believes the task is theirs too.
ClaimsHold ==
    \A w \in Workers : pc[w] = "work" => owner[mine[w]] = w

\* The database reports "no row changed" only when someone's name was already
\* there. A worker leaves "claim" either for "work" or, only if its task was
\* taken, for "pick", with the task forgotten.
BackOffOnlyWhenTaken ==
    [][\A w \in Workers :
          (pc[w] = "claim" /\ pc'[w] # "claim") =>
              \/ pc'[w] = "work"
              \/ /\ owner[mine[w]] # None
                 /\ pc'[w] = "pick"
                 /\ mine'[w] = None]_vars

\* Witness: the board is emptied, every task carrying a name.
BoardCleared == \A t \in Tasks : owner[t] # None

\* Witness: a worker is about to claim a task that already has an owner, so
\* the race really happens and the claim's test matters.
Bumped == \E w \in Workers : pc[w] = "claim" /\ owner[mine[w]] # None
=============================================================================
