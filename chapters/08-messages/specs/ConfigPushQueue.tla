\* SPDX-License-Identifier: MIT
\* Copyright (c) 2026 Indicogni LLC
---------------------------- MODULE ConfigPushQueue ----------------------------
(* ConfigPush with the network as a queue: a sequence, appended at the back and
   read from the front. This network delivers in the order it was given. It
   abstracts away the setting's contents, timing, and every other replica. *)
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

\* The replica takes the version at the front of the queue and applies it.
Apply ==
    /\ chan # << >>
    /\ current' = Head(chan)
    /\ chan' = Tail(chan)
    /\ UNCHANGED sent

\* Every version is out and applied: the last state repeats.
Finished ==
    /\ sent = N
    /\ chan = << >>
    /\ UNCHANGED vars

Next ==
    \/ Push
    \/ Apply
    \/ Finished

Spec == Init /\ [][Next]_vars

\* The requirement: once every version is pushed and nothing is in flight,
\* the replica holds the newest version.
FinalIsLatest == (sent = N /\ chan = << >>) => current = N

\* Witnesses: every push applied, and two versions in flight at once.
LatestApplied == current = N
TwoInFlight == Len(chan) = 2
=============================================================================
