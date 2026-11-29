\* SPDX-License-Identifier: MIT
\* Copyright (c) 2026 Indicogni LLC
----------------------------- MODULE TaskBoard -----------------------------
(* Worker agents take tasks from a shared board under leases. A lease can
   expire while its holder is still working: the holder paused, or lost the
   network, and did not notice. Every lease carries a fencing token, a number
   that grows with each new lease on the task, and the store keeps a write
   only if its token is the task's latest. It abstracts away clocks, what the
   work is, and how the store is replicated. *)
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
    status,     \* status[t]: "open", "leased" or "done", as the board sees it
    token,      \* token[t]: the fencing token of t's latest lease; 0 for none
    lease,      \* lease[w]: << t, k >> if w believes it holds t with token k
    output,     \* the store: pairs << t, w >>, whose output it keeps for t
    writes,     \* writes[t]: writes the store accepted for t; history
    keptToken   \* keptToken[t]: the token of the write the store kept for t;
                \* 0 for none; history, for the requirement

vars == << status, token, lease, output, writes, keptToken >>

TypeOK ==
    /\ status \in [Tasks -> {"open", "leased", "done"}]
    /\ token \in [Tasks -> 0..MaxLeases]
    /\ lease \in [Workers -> (Tasks \X (1..MaxLeases)) \cup {NoLease}]
    /\ output \subseteq Tasks \X Workers
    /\ writes \in [Tasks -> 0..MaxLeases]
    /\ keptToken \in [Tasks -> 0..MaxLeases]

Init ==
    /\ status = [t \in Tasks |-> "open"]
    /\ token = [t \in Tasks |-> 0]
    /\ lease = [w \in Workers |-> NoLease]
    /\ output = {}
    /\ writes = [t \in Tasks |-> 0]
    /\ keptToken = [t \in Tasks |-> 0]

\* An idle worker takes an open task. The board issues the next token.
Claim(w, t) ==
    /\ lease[w] = NoLease
    /\ status[t] = "open"
    /\ token[t] < MaxLeases
    /\ status' = [status EXCEPT ![t] = "leased"]
    /\ token' = [token EXCEPT ![t] = token[t] + 1]
    /\ lease' = [lease EXCEPT ![w] = << t, token[t] + 1 >>]
    /\ UNCHANGED << output, writes, keptToken >>

\* A lease runs out. The board reopens the task; the holder is not told.
Expire(t) ==
    /\ status[t] = "leased"
    /\ status' = [status EXCEPT ![t] = "open"]
    /\ UNCHANGED << token, lease, output, writes, keptToken >>

\* >>> GAP g1 (warm-up): when the store keeps a write for task t that carries token k.
Accepts(t, k) == TRUE                       \* GAP
\* <<< GAP g1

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
                /\ keptToken' = [keptToken EXCEPT ![t] = k]
           ELSE UNCHANGED << output, writes, status, keptToken >>
    /\ lease' = [lease EXCEPT ![w] = NoLease]
    /\ UNCHANGED token

\* Every task is done and every worker idle: nothing else happens.
Halt ==
    /\ \A t \in Tasks : status[t] = "done"
    /\ \A w \in Workers : lease[w] = NoLease
    /\ UNCHANGED vars

Next ==
    \/ \E w \in Workers, t \in Tasks : Claim(w, t)
    \/ \E t \in Tasks : Expire(t)
    \/ \E w \in Workers : Complete(w)
    \/ Halt

Spec == Init /\ [][Next]_vars

\* The requirement: the store accepts one write per task, so no worker's
\* output replaces another's.
OneWriter == \A t \in Tasks : writes[t] <= 1

\* And the write it kept came from the task's latest lease.
KeptIsLatest == \A t \in Tasks : writes[t] > 0 => keptToken[t] = token[t]

\* Witnesses: a task finished while the holder of its first, expired lease
\* still believes it holds it, so the kept write came from the newer lease;
\* a task finished on its first lease, never replaced; and every task
\* finished.
FinishedPastZombie ==
    \E t \in Tasks, w \in Workers : status[t] = "done" /\ lease[w] = << t, 1 >>
FinishedOnFirstLease == \E t \in Tasks : status[t] = "done" /\ keptToken[t] = 1
AllDone == \A t \in Tasks : status[t] = "done"
=============================================================================
