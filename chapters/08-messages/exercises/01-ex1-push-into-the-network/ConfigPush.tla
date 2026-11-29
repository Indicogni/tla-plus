\* SPDX-License-Identifier: MIT
\* Copyright (c) 2026 Indicogni LLC
------------------------------ MODULE ConfigPush ------------------------------
(* A config service pushes numbered versions of one setting to a replica over
   a network. The network is a set of messages in flight: nothing in it says
   which message leaves first. The replica applies whatever version arrives.
   It abstracts away the setting's contents, timing, and every other replica. *)
EXTENDS Naturals, FiniteSets

CONSTANT N  \* versions pushed, 1..N; the cfg uses 2, the fewest that can
            \* be in flight together, and so the fewest that can reorder

VARIABLES
    sent,     \* versions pushed so far: 1..sent are out
    msgs,     \* versions in flight: the network, a set
    current   \* the version the replica has applied; 0 before the first

vars == << sent, msgs, current >>

TypeOK ==
    /\ sent \in 0..N
    /\ msgs \subseteq 1..N
    /\ current \in 0..N

Init ==
    /\ sent = 0
    /\ msgs = {}
    /\ current = 0

\* The service pushes the next version: it goes into the network.
\* >>> GAP g1 (warm-up): the pushed version goes into the network, next to whatever is already in flight.
Push ==
    /\ sent < N
    /\ sent' = sent + 1
    /\ msgs' = msgs                          \* GAP
    /\ UNCHANGED current
\* <<< GAP g1

\* The replica takes version v out of the network and applies it.
Apply(v) ==
    /\ v \in msgs
    /\ msgs' = msgs \ {v}
    /\ current' = v
    /\ UNCHANGED sent

\* Every version is out and applied: the system is done, and the last state
\* repeats. Like PlusCal's Terminating (07-01), this keeps TLC from calling
\* the designed end a deadlock, while a stuck state anywhere else still is one.
Finished ==
    /\ sent = N
    /\ msgs = {}
    /\ UNCHANGED vars

Next ==
    \/ Push
    \/ \E v \in 1..N : Apply(v)
    \/ Finished

Spec == Init /\ [][Next]_vars

\* Only versions the service has pushed are ever in flight.
OnlySentVersions == msgs \subseteq 1..sent

\* The requirement: once every version is pushed and nothing is in flight,
\* the replica holds the newest version.
FinalIsLatest == (sent = N /\ msgs = {}) => current = N

\* Witnesses. LatestApplied needs every push and an apply. TwoInFlight needs
\* the network to hold two versions at once, which reordering requires.
LatestApplied == current = N
TwoInFlight == Cardinality(msgs) = 2
=============================================================================
