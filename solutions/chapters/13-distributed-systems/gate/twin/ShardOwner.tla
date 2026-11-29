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
TypeOK ==
    /\ owner \in Servers \cup {Nobody}
    /\ ticks \in 0..Span
    /\ serving \in [Servers -> 0..Span]
    /\ alive \in [Servers -> BOOLEAN]
    /\ failures \in 0..MaxFailures
\* <<< GAP g1

\* >>> GAP g2 (gate): Init. See "The requirement" in README.md.
Init ==
    /\ owner = Nobody
    /\ ticks = 0
    /\ serving = [s \in Servers |-> 0]
    /\ alive = [s \in Servers |-> TRUE]
    /\ failures = 0
\* <<< GAP g2

\* >>> GAP g3 (gate): Claim(s).
Claim(s) ==
    /\ alive[s]
    /\ ticks = 0
    /\ owner' = s
    /\ ticks' = Span
    /\ serving' = [serving EXCEPT ![s] = Span]
    /\ UNCHANGED << alive, failures >>
\* <<< GAP g3

\* >>> GAP g4 (gate): Extend(s).
Extend(s) ==
    /\ alive[s]
    /\ owner = s
    /\ serving[s] > 0
    /\ ticks' = Span
    /\ serving' = [serving EXCEPT ![s] = Span]
    /\ UNCHANGED << owner, alive, failures >>
\* <<< GAP g4

\* >>> GAP g5 (gate): HandBack(s).
HandBack(s) ==
    /\ alive[s]
    /\ owner = s
    /\ serving[s] > 0
    /\ owner' = Nobody
    /\ ticks' = 0
    /\ serving' = [serving EXCEPT ![s] = 0]
    /\ UNCHANGED << alive, failures >>
\* <<< GAP g5

\* >>> GAP g6 (gate): Tick.
Tick ==
    /\ ticks > 0 \/ \E s \in Servers : serving[s] > 0
    /\ ticks' = Dec(ticks)
    /\ serving' = [s \in Servers |-> Dec(serving[s])]
    /\ UNCHANGED << owner, alive, failures >>
\* <<< GAP g6

\* >>> GAP g7 (gate): Fail(s).
Fail(s) ==
    /\ alive[s]
    /\ failures < MaxFailures
    /\ alive' = [alive EXCEPT ![s] = FALSE]
    /\ serving' = [serving EXCEPT ![s] = 0]
    /\ failures' = failures + 1
    /\ UNCHANGED << owner, ticks >>
\* <<< GAP g7

\* >>> GAP g8 (gate): Recover(s).
Recover(s) ==
    /\ ~alive[s]
    /\ alive' = [alive EXCEPT ![s] = TRUE]
    /\ UNCHANGED << owner, ticks, serving, failures >>
\* <<< GAP g8

Next ==
    \/ \E s \in Servers : Claim(s)
    \/ \E s \in Servers : Extend(s)
    \/ \E s \in Servers : HandBack(s)
    \/ Tick
    \/ \E s \in Servers : Fail(s)
    \/ \E s \in Servers : Recover(s)

\* >>> GAP g9 (gate): Spec: Init, Next, and the fairness your Liveness needs. State only fairness you can defend.
\* Time passes, failed servers come back, and a free shard is claimed by
\* somebody. Nothing forces a failure, an extension or a hand-back.
Spec ==
    /\ Init
    /\ [][Next]_vars
    /\ WF_vars(Tick)
    /\ \A s \in Servers : WF_vars(Recover(s))
    /\ WF_vars(\E s \in Servers : Claim(s))
\* <<< GAP g9

\* Witness for your cfg: a server serves the shard after the failure. It is
\* a cheap one: the server that failed need not have owned anything. The
\* grader's hidden witnesses ask for the harder case, a lease that runs out
\* under a failed owner.
ServedAfterFailure == failures = MaxFailures /\ \E s \in Servers : alive[s] /\ serving[s] > 0
=============================================================================
