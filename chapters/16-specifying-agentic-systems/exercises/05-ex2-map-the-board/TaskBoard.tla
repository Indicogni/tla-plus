\* SPDX-License-Identifier: MIT
\* Copyright (c) 2026 Indicogni LLC
----------------------------- MODULE TaskBoard -----------------------------
(* Worker agents take tasks from a shared board under leases, as in the
   lesson, with fencing tokens. One addition: a requester may cancel a task
   that nobody has started. It abstracts away clocks, what the work is, and
   how the store is replicated. *)
EXTENDS Naturals

CONSTANTS
    Workers,    \* worker agents; the cfg uses {w1, w2}, model values: two is
                \* the fewest that can race for one task
    Tasks,      \* tasks on the board; the cfg uses {t1, t2}, model values,
                \* so one worker can hold one task while the other moves on
    MaxLeases   \* leases per task; the cfg uses 2: one to expire, one to
                \* take over

NoLease == << >>

VARIABLES
    status,     \* status[t]: "open", "leased", "done" or "cancelled"
    token,      \* token[t]: the fencing token of t's latest lease; 0 for none
    lease,      \* lease[w]: << t, k >> if w believes it holds t with token k
    output,     \* the store: pairs << t, w >>, whose output it keeps for t
    writes      \* writes[t]: writes the store accepted for t; history

vars == << status, token, lease, output, writes >>

TypeOK ==
    /\ status \in [Tasks -> {"open", "leased", "done", "cancelled"}]
    /\ token \in [Tasks -> 0..MaxLeases]
    /\ lease \in [Workers -> (Tasks \X (1..MaxLeases)) \cup {NoLease}]
    /\ output \subseteq Tasks \X Workers
    /\ writes \in [Tasks -> 0..MaxLeases]

Init ==
    /\ status = [t \in Tasks |-> "open"]
    /\ token = [t \in Tasks |-> 0]
    /\ lease = [w \in Workers |-> NoLease]
    /\ output = {}
    /\ writes = [t \in Tasks |-> 0]

\* An idle worker takes an open task. The board issues the next token.
Claim(w, t) ==
    /\ lease[w] = NoLease
    /\ status[t] = "open"
    /\ token[t] < MaxLeases
    /\ status' = [status EXCEPT ![t] = "leased"]
    /\ token' = [token EXCEPT ![t] = token[t] + 1]
    /\ lease' = [lease EXCEPT ![w] = << t, token[t] + 1 >>]
    /\ UNCHANGED << output, writes >>

\* A lease runs out. The board reopens the task; the holder is not told.
Expire(t) ==
    /\ status[t] = "leased"
    /\ status' = [status EXCEPT ![t] = "open"]
    /\ UNCHANGED << token, lease, output, writes >>

\* The store keeps a write for task t only if its token is t's latest.
Accepts(t, k) == k = token[t]

\* A worker finishes and writes its output. The store may refuse the write;
\* either way the worker is done with this lease.
Complete(w) ==
    /\ lease[w] # NoLease
    /\ LET t == lease[w][1]
           k == lease[w][2]
       IN  IF Accepts(t, k)
           THEN /\ output' = {p \in output : p[1] # t} \cup {<< t, w >>}
                /\ writes' = [writes EXCEPT ![t] = writes[t] + 1]
                /\ status' = [status EXCEPT ![t] = "done"]
           ELSE UNCHANGED << output, writes, status >>
    /\ lease' = [lease EXCEPT ![w] = NoLease]
    /\ UNCHANGED token

\* The requester cancels a task nobody has ever leased, so no worker can
\* still be working on it.
Cancel(t) ==
    /\ status[t] = "open"
    /\ token[t] = 0
    /\ status' = [status EXCEPT ![t] = "cancelled"]
    /\ UNCHANGED << token, lease, output, writes >>

\* Every task is done or cancelled and every worker idle: nothing else happens.
Halt ==
    /\ \A t \in Tasks : status[t] \in {"done", "cancelled"}
    /\ \A w \in Workers : lease[w] = NoLease
    /\ UNCHANGED vars

Next ==
    \/ \E w \in Workers, t \in Tasks : Claim(w, t)
    \/ \E t \in Tasks : Expire(t)
    \/ \E w \in Workers : Complete(w)
    \/ \E t \in Tasks : Cancel(t)
    \/ Halt

Spec == Init /\ [][Next]_vars

\* The requirement: the store accepts one write per task, so no worker's
\* output replaces another's.
OneWriter == \A t \in Tasks : writes[t] <= 1

\* The board, seen from far away, is a WorkQueue (WorkQueue.tla). The mapping
\* says what the queue's three variables are, in terms of the board's.
\* >>> GAP g1 (core): QTodo is the set of tasks the queue still holds; QFinished is the queue's pairs << task, worker >>; QWithdrawn is the set of tasks it withdrew.
\* QTodo == ...                              \* GAP
\* QFinished == ...                          \* GAP
\* QWithdrawn == ...                         \* GAP
\* <<< GAP g1

WQ == INSTANCE WorkQueue WITH todo <- QTodo, finished <- QFinished,
                              withdrawn <- QWithdrawn
Refines == WQ!Spec

\* Witness for the mapping: the queue settles with one task withdrawn and one
\* finished, with a worker's output kept for it. A mapping that never moves,
\* never withdraws or never finishes cannot reach it.
MappedQueueSettled ==
    /\ QTodo = {}
    /\ \E t \in Tasks : t \in QWithdrawn
    /\ \E t \in Tasks, w \in Workers : << t, w >> \in QFinished

\* Witnesses: a task finished while the holder of its first, expired lease
\* still believes it holds it, so the kept write came from the newer lease;
\* and a board that settled with one task cancelled.
FinishedPastZombie ==
    \E t \in Tasks, w \in Workers : status[t] = "done" /\ lease[w] = << t, 1 >>
SettledWithCancel ==
    /\ \A t \in Tasks : status[t] \in {"done", "cancelled"}
    /\ \E t \in Tasks : status[t] = "cancelled"
=============================================================================
