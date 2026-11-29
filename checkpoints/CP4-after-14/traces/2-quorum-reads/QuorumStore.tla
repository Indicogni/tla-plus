\* SPDX-License-Identifier: MIT
\* Copyright (c) 2026 Indicogni LLC
------------------------------ MODULE QuorumStore ------------------------------
(* One setting stored on several replicas. A writer replaces the old
   version with a new one: the new version reaches the replicas one at a
   time, and the writer reports success once WriteQuorum replicas hold it.
   After that a reader asks ReadQuorum replicas and returns the newest
   version among their answers. Abstracted away: the setting's value (only
   whether a replica holds the old or the new version matters), the
   network, retries, and any second write. *)
EXTENDS Naturals, FiniteSets

CONSTANTS
    Replicas,       \* the replicas; the cfg uses four model values
    WriteQuorum,    \* how many replicas must hold a write before it succeeds
    ReadQuorum      \* how many replicas a read asks

VARIABLES
    version,    \* the version each replica holds: "old" or "new"
    writer,     \* "writing", then "done" once the write has succeeded
    result      \* what the read returned: "none" before it runs, then "old" or "new"

vars == << version, writer, result >>

TypeOK ==
    /\ version \in [Replicas -> {"old", "new"}]
    /\ writer \in {"writing", "done"}
    /\ result \in {"none", "old", "new"}

Init ==
    /\ version = [r \in Replicas |-> "old"]
    /\ writer = "writing"
    /\ result = "none"

\* The new version reaches replica r.
Replicate(r) ==
    /\ version[r] = "old"
    /\ version' = [version EXCEPT ![r] = "new"]
    /\ UNCHANGED << writer, result >>

\* Enough replicas hold the new version: the writer reports success.
Succeed ==
    /\ writer = "writing"
    /\ Cardinality({r \in Replicas : version[r] = "new"}) >= WriteQuorum
    /\ writer' = "done"
    /\ UNCHANGED << version, result >>

\* After the write has succeeded, a reader asks the replicas in Q and
\* returns the newest version any of them holds.
Read(Q) ==
    /\ writer = "done"
    /\ result = "none"
    /\ Cardinality(Q) = ReadQuorum
    /\ result' = IF \E r \in Q : version[r] = "new" THEN "new" ELSE "old"
    /\ UNCHANGED << version, writer >>

Next ==
    \/ \E r \in Replicas : Replicate(r)
    \/ Succeed
    \/ \E Q \in SUBSET Replicas : Read(Q)

Spec == Init /\ [][Next]_vars

\* A read that starts after the write succeeded sees the write.
ReadsLatest == result # "none" => result = "new"
=============================================================================
