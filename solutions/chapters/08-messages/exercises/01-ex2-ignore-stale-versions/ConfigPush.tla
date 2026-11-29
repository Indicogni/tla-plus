\* SPDX-License-Identifier: MIT
\* Copyright (c) 2026 Indicogni LLC
------------------------------ MODULE ConfigPush ------------------------------
(* A config service pushes numbered versions of one setting to a replica over
   a network. The network is a set of messages in flight: nothing in it says
   which message leaves first. As delivered, the replica applies whatever
   version arrives; gap g1 is where that changes. It abstracts away the setting's contents, timing, and every other replica. *)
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
Push ==
    /\ sent < N
    /\ sent' = sent + 1
    /\ msgs' = msgs \cup {sent + 1}
    /\ UNCHANGED current

\* The replica takes version v out of the network and applies it, unless it
\* is older than what it already has.
\* >>> GAP g1 (core): FinalIsLatest must hold over a network that reorders. Change only what Apply does to current; the message still leaves the network.
Apply(v) ==
    /\ v \in msgs
    /\ msgs' = msgs \ {v}
    /\ current' = IF v > current THEN v ELSE current
    /\ UNCHANGED sent
\* <<< GAP g1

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

\* Witnesses. LatestApplied needs every push and an apply. AllDelivered needs
\* every version pushed and taken out of the network again.
LatestApplied == current = N
AllDelivered == sent = N /\ msgs = {}
=============================================================================
