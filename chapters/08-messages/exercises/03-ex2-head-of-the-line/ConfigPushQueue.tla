\* SPDX-License-Identifier: MIT
\* Copyright (c) 2026 Indicogni LLC
---------------------------- MODULE ConfigPushQueue ----------------------------
(* A teammate's ConfigPush with the network as a sequence: "a queue, so the
   replica sees versions in order." As delivered, the replica may take any
   version in the sequence; gap g1 is where that changes. It abstracts away the setting's contents, timing, and every
   other replica. *)
EXTENDS Naturals, Sequences

CONSTANT N  \* versions pushed, 1..N; the cfg uses 2, the fewest that can
            \* be in flight together

VARIABLES
    sent,     \* versions pushed so far: 1..sent are out
    chan,     \* versions in flight, oldest first: the network, a queue
    current   \* the version the replica has applied; 0 before the first

vars == << sent, chan, current >>

TypeOK ==
    /\ sent \in 0..N
    /\ chan \in Seq(1..N)
    /\ current \in 0..N

Init ==
    /\ sent = 0
    /\ chan = << >>
    /\ current = 0

\* The service pushes the next version onto the back of the queue.
Push ==
    /\ sent < N
    /\ sent' = sent + 1
    /\ chan' = Append(chan, sent + 1)
    /\ UNCHANGED current

\* The sequence without its i-th item.
Drop(q, i) == SubSeq(q, 1, i - 1) \o SubSeq(q, i + 1, Len(q))

\* The replica takes the version at position i and applies it.
\* >>> GAP g1 (core): a queue hands over the version at its front, position 1, and no other.
Apply(i) ==
    /\ i \in 1..Len(chan)                    \* GAP
    /\ current' = chan[i]
    /\ chan' = Drop(chan, i)
    /\ UNCHANGED sent
\* <<< GAP g1

\* Every version is out and applied: the last state repeats.
Finished ==
    /\ sent = N
    /\ chan = << >>
    /\ UNCHANGED vars

Next ==
    \/ Push
    \/ \E i \in 1..N : Apply(i)
    \/ Finished

Spec == Init /\ [][Next]_vars

\* The requirement: once every version is pushed and nothing is in flight,
\* the replica holds the newest version.
FinalIsLatest == (sent = N /\ chan = << >>) => current = N

\* Witnesses: the newest version applied, and every version pushed and taken
\* out of the network again.
LatestApplied == current = N
AllDelivered == sent = N /\ chan = << >>
=============================================================================
