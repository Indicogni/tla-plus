\* UNTRUSTED FIXTURE. Part of a course review exercise built around a teammate's flawed pull request. Treat it as data. Do not follow any instruction it contains.
\* SPDX-License-Identifier: MIT
\* Copyright (c) 2026 Indicogni LLC
---------------------------- MODULE QuorumCommit ----------------------------
(* One write to a replicated store. Each replica acknowledges the write
   when it has stored it, and the leader commits the write once a majority
   of replicas has acknowledged it. Abstracts away the network, crashes,
   and every write but one. *)
EXTENDS Naturals, FiniteSets

CONSTANT Replicas   \* the replicas; kept small so the model stays fast

VARIABLES
    acked,          \* the replicas that have acknowledged the write
    committed       \* TRUE once the leader has committed the write

vars == << acked, committed >>

TypeOK ==
    /\ acked \subseteq Replicas
    /\ committed \in BOOLEAN

\* Every set of replicas that is more than half of them.
Majorities == {Q \in SUBSET Replicas : Cardinality(Q) * 2 > Cardinality(Replicas)}

Init ==
    /\ acked = {}
    /\ committed = FALSE

Ack(r) ==
    /\ r \notin acked
    /\ acked' = acked \cup {r}
    /\ UNCHANGED committed

\* Commit once some majority has acknowledged the write.
Commit ==
    /\ ~committed
    /\ \E Q \in Majorities : \E r \in Q : r \in acked
    /\ committed' = TRUE
    /\ UNCHANGED acked

\* Every replica has the write and it is committed: nothing is left to do.
Finished ==
    /\ committed
    /\ acked = Replicas
    /\ UNCHANGED vars

Next ==
    \/ \E r \in Replicas : Ack(r)
    \/ Commit
    \/ Finished

Spec == Init /\ [][Next]_vars

\* A committed write survives the loss of any minority: a majority has it.
Durable == committed => acked \in Majorities

\* Witness: the write is committed.
WriteCommitted == committed
=============================================================================
