\* SPDX-License-Identifier: MIT
\* Copyright (c) 2026 Indicogni LLC
---------------------------- MODULE ReviewedBoard ----------------------------
(* The team's task board with a reviewer. Workers claim, finish and drop
   tasks as in TaskBoard; a reviewer may send a finished task back, at most
   MaxReopens times per task. Two counters ride along: reopens, which the
   reviewer's rule reads, and clock, a step count for the dashboard that
   nothing reads. It abstracts away deadlines, priorities and what the
   tasks are. *)
EXTENDS Naturals

CONSTANTS
    Workers,    \* model values; the cfg uses 2, enough for two tasks in
                \* progress at once
    Tasks,      \* model values; the cfg uses 2
    Nobody,     \* a model value that is not a worker: the owner of a free task
    MaxReopens  \* how often one task may be sent back; the cfg uses 2, so
                \* "sent back twice" is a state worth reaching

VARIABLES
    status,     \* status[t]: "todo", "doing" or "done"
    owner,      \* owner[t]: the worker holding t, or Nobody
    reopens,    \* reopens[t]: how often t has been sent back
    clock       \* how many steps have happened; it only ever grows

vars == << status, owner, reopens, clock >>

TypeOK ==
    /\ status \in [Tasks -> {"todo", "doing", "done"}]
    /\ owner \in [Tasks -> Workers \cup {Nobody}]
    /\ reopens \in [Tasks -> 0..MaxReopens]
    /\ clock \in Nat

Idle(w) == \A t \in Tasks : owner[t] # w

Init ==
    /\ status = [t \in Tasks |-> "todo"]
    /\ owner = [t \in Tasks |-> Nobody]
    /\ reopens = [t \in Tasks |-> 0]
    /\ clock = 0

Claim(w, t) ==
    /\ status[t] = "todo"
    /\ Idle(w)
    /\ status' = [status EXCEPT ![t] = "doing"]
    /\ owner' = [owner EXCEPT ![t] = w]
    /\ clock' = clock + 1
    /\ UNCHANGED reopens

Finish(w, t) ==
    /\ status[t] = "doing"
    /\ owner[t] = w
    /\ status' = [status EXCEPT ![t] = "done"]
    /\ owner' = [owner EXCEPT ![t] = Nobody]
    /\ clock' = clock + 1
    /\ UNCHANGED reopens

Drop(w, t) ==
    /\ status[t] = "doing"
    /\ owner[t] = w
    /\ status' = [status EXCEPT ![t] = "todo"]
    /\ owner' = [owner EXCEPT ![t] = Nobody]
    /\ clock' = clock + 1
    /\ UNCHANGED reopens

\* The reviewer sends a finished task back, if it has not been sent back
\* too often already.
Reopen(t) ==
    /\ status[t] = "done"
    /\ reopens[t] < MaxReopens
    /\ status' = [status EXCEPT ![t] = "todo"]
    /\ reopens' = [reopens EXCEPT ![t] = @ + 1]
    /\ clock' = clock + 1
    /\ UNCHANGED owner

\* Every task is done and the reviewer has nothing left to send back: the
\* board rests. Without this disjunct TLC would report the finished board
\* as a deadlock.
Rest ==
    /\ \A t \in Tasks : status[t] = "done" /\ reopens[t] = MaxReopens
    /\ UNCHANGED vars

Next ==
    \/ \E w \in Workers, t \in Tasks : Claim(w, t)
    \/ \E w \in Workers, t \in Tasks : Finish(w, t)
    \/ \E w \in Workers, t \in Tasks : Drop(w, t)
    \/ \E t \in Tasks : Reopen(t)
    \/ Rest

Spec == Init /\ [][Next]_vars

\* A task has an owner exactly when someone is doing it.
OwnedIffDoing ==
    \A t \in Tasks : (status[t] = "doing") = (owner[t] # Nobody)

\* A teammate's quick fix, used by the starter cfg: stop after one step.
ClockCap == clock <= 1

\* >>> GAP g1 (core): the variables TLC should compare when it decides whether it has seen a state before.
\* Everything an action reads. clock is read by nothing and can go. reopens
\* looks like bookkeeping, but Reopen's guard reads it: two states that
\* differ in reopens can have different futures, so it stays.
BoardView == << status, owner, reopens >>
\* <<< GAP g1

\* Witness: a task the reviewer has sent back as often as the rule allows.
SentBackToTheLimit == \E t \in Tasks : reopens[t] = MaxReopens
=============================================================================
