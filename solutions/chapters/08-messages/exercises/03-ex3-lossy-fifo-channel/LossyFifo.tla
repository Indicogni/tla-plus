\* SPDX-License-Identifier: MIT
\* Copyright (c) 2026 Indicogni LLC
------------------------------- MODULE LossyFifo -------------------------------
(* A channel that keeps order but may lose and duplicate what it carries: the
   channel the alternating bit protocol of 08-04 needs. A sender sends 1..N in
   order; a receiver records everything it takes off the front. It abstracts
   away the endpoints' logic: nobody resends, acknowledges or deduplicates. *)
EXTENDS Naturals, Sequences

CONSTANTS
    N,          \* messages sent, 1..N; the cfg uses 3, so a lost middle
                \* message leaves a visible gap between two others
    Cap,        \* most items in flight; the cfg uses 2, so a copy can sit
                \* next to its original
    MaxDups     \* duplications allowed in a behavior; the cfg uses 1, which
                \* keeps the receiver's record finite

VARIABLES
    sent,   \* messages sent so far: 1..sent are out
    chan,   \* messages in flight, oldest first
    got,    \* everything the receiver took off the front, in order
    dups    \* duplications so far

vars == << sent, chan, got, dups >>

\* The queue without its i-th item, and with its i-th item doubled in place.
Drop(q, i) == SubSeq(q, 1, i - 1) \o SubSeq(q, i + 1, Len(q))
Double(q, i) == SubSeq(q, 1, i) \o SubSeq(q, i, Len(q))

\* >>> GAP g1 (stretch): sent counts 0..N; chan and got are sequences of message numbers; dups counts 0..MaxDups.
TypeOK ==
    /\ sent \in 0..N
    /\ chan \in Seq(1..N)
    /\ got \in Seq(1..N)
    /\ dups \in 0..MaxDups
\* <<< GAP g1

\* >>> GAP g2 (stretch): nothing sent, nothing in flight, nothing received, no duplications yet.
Init ==
    /\ sent = 0
    /\ chan = << >>
    /\ got = << >>
    /\ dups = 0
\* <<< GAP g2

\* >>> GAP g3 (stretch): the sender puts the next message on the back of the channel, if there is room.
Send ==
    /\ sent < N
    /\ Len(chan) < Cap
    /\ sent' = sent + 1
    /\ chan' = Append(chan, sent + 1)
    /\ UNCHANGED << got, dups >>
\* <<< GAP g3

\* >>> GAP g4 (stretch): the receiver takes the message at the front and records it.
Receive ==
    /\ chan # << >>
    /\ got' = Append(got, Head(chan))
    /\ chan' = Tail(chan)
    /\ UNCHANGED << sent, dups >>
\* <<< GAP g4

\* >>> GAP g5 (stretch): the channel loses the message at position i.
Lose(i) ==
    /\ i \in 1..Len(chan)
    /\ chan' = Drop(chan, i)
    /\ UNCHANGED << sent, got, dups >>
\* <<< GAP g5

\* >>> GAP g6 (stretch): the channel doubles the message at position i in place, if there is room and duplications are left.
Duplicate(i) ==
    /\ i \in 1..Len(chan)
    /\ Len(chan) < Cap
    /\ dups < MaxDups
    /\ chan' = Double(chan, i)
    /\ dups' = dups + 1
    /\ UNCHANGED << sent, got >>
\* <<< GAP g6

\* Everything is sent and the channel is empty: the last state repeats.
Finished ==
    /\ sent = N
    /\ chan = << >>
    /\ UNCHANGED vars

Next ==
    \/ Send
    \/ Receive
    \/ \E i \in 1..Cap : Lose(i)
    \/ \E i \in 1..Cap : Duplicate(i)
    \/ Finished

Spec == Init /\ [][Next]_vars

\* >>> GAP g7 (stretch): the receiver never sees a message before one sent earlier: got never goes down.
OrderKept == \A i \in 1..(Len(got) - 1) : got[i] <= got[i + 1]
\* <<< GAP g7

\* >>> GAP g8 (stretch): the receiver only ever records messages that were sent.
OnlySent == \A i \in 1..Len(got) : got[i] <= sent
\* <<< GAP g8

\* Witnesses, supplied. SawDuplicate needs a duplication and two receives.
\* SawGap needs a loss in the middle: a later message arrives right after an
\* earlier one, with the one between them gone.
SawDuplicate == \E i \in 1..(Len(got) - 1) : got[i] = got[i + 1]
SawGap == \E i \in 1..(Len(got) - 1) : got[i + 1] > got[i] + 1
=============================================================================
