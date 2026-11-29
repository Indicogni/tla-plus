\* SPDX-License-Identifier: MIT
\* Copyright (c) 2026 Indicogni LLC
----------------------------- MODULE LeaderLease -----------------------------
(* A cluster picks its leader with a lease from a lock service. The leader
   acts while its own copy of the lease has time left, renews it, or steps
   down; a node can crash, losing its memory, and later restart. The lock
   service cannot see crashes: it hands out a new lease only when the old one
   has run out. Every clock keeps the same time. It abstracts away message
   delay, clock drift, and what the leader does with its term of office. *)
EXTENDS Naturals

CONSTANTS
    Nodes,      \* the grader uses {n1, n2}: two nodes are enough to overlap
    Duration,   \* the grader uses 2: a lease can be renewed before it runs out
    MaxCrashes  \* the grader uses 1: one crash, so a takeover must happen,
                \* and the model stays finite and fair

None == "none"

Dec(k) == IF k > 0 THEN k - 1 ELSE 0

VARIABLES
    holder,     \* the node the lock service granted the lease to, or None
    left,       \* ticks left on the lease by the service's clock; 0 means free
    belief,     \* belief[n]: ticks left on n's own copy; n acts as leader while > 0
    up,         \* up[n]: TRUE while n is running
    crashes     \* crashes so far

vars == << holder, left, belief, up, crashes >>

\* >>> GAP g1 (gate): TypeOK. Each variable and the values it may take are in the interface table in README.md.
TypeOK ==
    /\ holder \in Nodes \cup {None}
    /\ left \in 0..Duration
    /\ belief \in [Nodes -> 0..Duration]
    /\ up \in [Nodes -> BOOLEAN]
    /\ crashes \in 0..MaxCrashes
\* <<< GAP g1

\* >>> GAP g2 (gate): Init. See "The requirement" in README.md.
Init ==
    /\ holder = None
    /\ left = 0
    /\ belief = [n \in Nodes |-> 0]
    /\ up = [n \in Nodes |-> TRUE]
    /\ crashes = 0
\* <<< GAP g2

\* >>> GAP g3 (gate): Acquire(n).
Acquire(n) ==
    /\ up[n]
    /\ left = 0
    /\ holder' = n
    /\ left' = Duration
    /\ belief' = [belief EXCEPT ![n] = Duration]
    /\ UNCHANGED << up, crashes >>
\* <<< GAP g3

\* >>> GAP g4 (gate): Renew(n).
Renew(n) ==
    /\ up[n]
    /\ holder = n
    /\ belief[n] > 0
    /\ left' = Duration
    /\ belief' = [belief EXCEPT ![n] = Duration]
    /\ UNCHANGED << holder, up, crashes >>
\* <<< GAP g4

\* >>> GAP g5 (gate): Release(n).
Release(n) ==
    /\ up[n]
    /\ holder = n
    /\ belief[n] > 0
    /\ holder' = None
    /\ left' = 0
    /\ belief' = [belief EXCEPT ![n] = 0]
    /\ UNCHANGED << up, crashes >>
\* <<< GAP g5

\* >>> GAP g6 (gate): Tick.
Tick ==
    /\ left > 0 \/ \E n \in Nodes : belief[n] > 0
    /\ left' = Dec(left)
    /\ belief' = [n \in Nodes |-> Dec(belief[n])]
    /\ UNCHANGED << holder, up, crashes >>
\* <<< GAP g6

\* >>> GAP g7 (gate): Crash(n).
Crash(n) ==
    /\ up[n]
    /\ crashes < MaxCrashes
    /\ up' = [up EXCEPT ![n] = FALSE]
    /\ belief' = [belief EXCEPT ![n] = 0]
    /\ crashes' = crashes + 1
    /\ UNCHANGED << holder, left >>
\* <<< GAP g7

\* >>> GAP g8 (gate): Restart(n).
Restart(n) ==
    /\ ~up[n]
    /\ up' = [up EXCEPT ![n] = TRUE]
    /\ UNCHANGED << holder, left, belief, crashes >>
\* <<< GAP g8

Next ==
    \/ \E n \in Nodes : Acquire(n)
    \/ \E n \in Nodes : Renew(n)
    \/ \E n \in Nodes : Release(n)
    \/ Tick
    \/ \E n \in Nodes : Crash(n)
    \/ \E n \in Nodes : Restart(n)

\* >>> GAP g9 (gate): Spec: Init, Next, and the fairness your Liveness needs. State only fairness you can defend.
\* Time passes, crashed nodes come back, and a free lease is taken by
\* somebody. Nothing forces a crash, a renewal or a release.
Spec ==
    /\ Init
    /\ [][Next]_vars
    /\ WF_vars(Tick)
    /\ \A n \in Nodes : WF_vars(Restart(n))
    /\ WF_vars(\E n \in Nodes : Acquire(n))
\* <<< GAP g9

\* Witness for your cfg: a node leads after the crash. It is a cheap one:
\* the node that crashed need not have held anything. The grader's hidden
\* witnesses ask for the harder case, a lease that runs out under a crashed
\* leader.
LeaderAfterCrash == crashes = MaxCrashes /\ \E n \in Nodes : up[n] /\ belief[n] > 0
=============================================================================
