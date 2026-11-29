\* SPDX-License-Identifier: MIT
\* Copyright (c) 2026 Indicogni LLC
----------------------------- MODULE ShardOwner -----------------------------
(* One shard of a key-value store is served by one server at a time, which
   holds an ownership lease from the placement service. The owner serves
   while its own copy of the lease has time left, extends it, or hands the
   shard back; a server can fail, losing its memory, and later recover. The
   placement service cannot see failures: it moves the shard only when the
   old lease has run out. Every clock keeps the same time. It abstracts away
   message delay, clock drift, and the data the shard holds. *)
EXTENDS Naturals

CONSTANTS
    Servers,    \* the grader uses {srv1, srv2}: two servers are enough to overlap
    Span,       \* the grader uses 2: a lease can be extended before it runs out
    MaxFailures \* the grader uses 1: one failure, so a move must happen,
                \* and the model stays finite and fair

Nobody == "nobody"

Dec(k) == IF k > 0 THEN k - 1 ELSE 0

VARIABLES
    owner,      \* the server the placement service gave the lease to, or Nobody
    ticks,      \* ticks left on the lease by the service's clock; 0 means free
    serving,    \* serving[s]: ticks left on s's own copy; s serves the shard while > 0
    alive,      \* alive[s]: TRUE while s is running
    failures    \* failures so far

vars == << owner, ticks, serving, alive, failures >>

\* >>> GAP g1 (gate): TypeOK. Each variable and the values it may take are in the interface table in README.md.
TypeOK == TRUE                               \* GAP
\* <<< GAP g1

\* >>> GAP g2 (gate): Init. See "The requirement" in README.md.
Init == FALSE                                \* GAP
\* <<< GAP g2

\* >>> GAP g3 (gate): Claim(s).
Claim(s) ==
    /\ FALSE                                 \* GAP
    /\ UNCHANGED vars
\* <<< GAP g3

\* >>> GAP g4 (gate): Extend(s).
Extend(s) ==
    /\ FALSE                                 \* GAP
    /\ UNCHANGED vars
\* <<< GAP g4

\* >>> GAP g5 (gate): HandBack(s).
HandBack(s) ==
    /\ FALSE                                 \* GAP
    /\ UNCHANGED vars
\* <<< GAP g5

\* >>> GAP g6 (gate): Tick.
Tick ==
    /\ FALSE                                 \* GAP
    /\ UNCHANGED vars
\* <<< GAP g6

\* >>> GAP g7 (gate): Fail(s).
Fail(s) ==
    /\ FALSE                                 \* GAP
    /\ UNCHANGED vars
\* <<< GAP g7

\* >>> GAP g8 (gate): Recover(s).
Recover(s) ==
    /\ FALSE                                 \* GAP
    /\ UNCHANGED vars
\* <<< GAP g8

Next ==
    \/ \E s \in Servers : Claim(s)
    \/ \E s \in Servers : Extend(s)
    \/ \E s \in Servers : HandBack(s)
    \/ Tick
    \/ \E s \in Servers : Fail(s)
    \/ \E s \in Servers : Recover(s)

\* >>> GAP g9 (gate): Spec: Init, Next, and the fairness your Liveness needs. State only fairness you can defend.
Spec == Init /\ [][Next]_vars                \* GAP
\* <<< GAP g9

\* Witness for your cfg: a server serves the shard after the failure. It is
\* a cheap one: the server that failed need not have owned anything. The
\* grader's hidden witnesses ask for the harder case, a lease that runs out
\* under a failed owner.
ServedAfterFailure == failures = MaxFailures /\ \E s \in Servers : alive[s] /\ serving[s] > 0
=============================================================================
