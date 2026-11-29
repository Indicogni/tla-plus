\* SPDX-License-Identifier: MIT
\* Copyright (c) 2026 Indicogni LLC
------------------------------- MODULE Failover -------------------------------
(* A client's write waits for a leader. Whichever replica leads may apply
   it; any other replica that thinks the leader is slow may take over the
   lead first. Every replica is weakly fair: if it can keep acting, it
   keeps acting. The design bug is that a takeover is always possible while
   the write waits, so the lead can bounce between replicas forever. It
   abstracts away terms, votes, timers and the data written. *)
EXTENDS TLC

CONSTANTS
    Replicas    \* model values; the cfgs use 3, so that the lead can move
                \* to either of two other replicas

VARIABLES
    leader,     \* the replica that currently leads
    written     \* TRUE once the client's write has been applied

vars == << leader, written >>

TypeOK ==
    /\ leader \in Replicas
    /\ written \in BOOLEAN

Init ==
    /\ leader \in Replicas
    /\ written = FALSE

\* The leader applies the write.
Apply(r) ==
    /\ leader = r
    /\ ~written
    /\ written' = TRUE
    /\ UNCHANGED leader

\* A replica that has not heard from the leader lately takes over.
TakeOver(r) ==
    /\ leader # r
    /\ ~written
    /\ leader' = r
    /\ UNCHANGED written

\* Once the write is applied nothing else happens; this keeps TLC from
\* reporting the finished run as a deadlock.
Done ==
    /\ written
    /\ UNCHANGED vars

Act(r) == Apply(r) \/ TakeOver(r)

Next ==
    \/ \E r \in Replicas : Apply(r)
    \/ \E r \in Replicas : TakeOver(r)
    \/ Done

Spec == Init /\ [][Next]_vars /\ \A r \in Replicas : WF_vars(Act(r))

\* The repaired design, for the course's grader: no takeovers while the
\* leader is alive, so the leader applies the write.
StableNext ==
    \/ \E r \in Replicas : Apply(r)
    \/ Done

StableSpec == Init /\ [][StableNext]_vars /\ \A r \in Replicas : WF_vars(Apply(r))

\* >>> GAP g1 (core): the client's requirement: the write is applied, sooner or later.
WriteLands == <>TRUE                         \* GAP
\* <<< GAP g1

\* Witness: the write is applied in some behavior.
Written == written
=============================================================================
