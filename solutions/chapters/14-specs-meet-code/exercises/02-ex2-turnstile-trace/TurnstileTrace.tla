\* SPDX-License-Identifier: MIT
\* Copyright (c) 2026 Indicogni LLC
---------------------------- MODULE TurnstileTrace ----------------------------
(* The TraceSpec for the turnstile's controller log. Each line is one event:
     {"ev": "coin"}                              a coin was accepted
     {"ev": "push", "through": true, "count": 3} the arm turned; 3 people so far
     {"ev": "push", "through": false}            someone pushed a locked arm
   Same shape as KVTrace: l counts the entries matched, every step matches
   Trace[l + 1] and adds one to l, and TraceLog comes from the cfg's @log. *)
EXTENDS Naturals, Sequences, TraceLog

VARIABLES locked, passed, l

vars == << locked, passed, l >>

T == INSTANCE Turnstile

Entry == Trace[l + 1]

Is(ev) ==
    /\ l < Len(Trace)
    /\ Entry.ev = ev

TypeOK ==
    /\ T!TypeOK
    /\ l \in 0..Len(Trace)

Init ==
    /\ T!Init
    /\ l = 0

\* >>> GAP g1 (core): a logged coin is a Coin step of the turnstile.
MatchCoin ==
    /\ Is("coin")
    /\ T!Coin
    /\ l' = l + 1
\* <<< GAP g1

\* >>> GAP g2 (core): a push that went through is a Pass step, and the count the controller logged must agree with the spec.
MatchThrough ==
    /\ Is("push")
    /\ Entry.through
    /\ T!Pass
    /\ passed' = Entry.count
    /\ l' = l + 1
\* <<< GAP g2

\* >>> GAP g3 (core): a push that did not go through changes nothing, and the spec must agree that the arm was locked.
MatchBlocked ==
    /\ Is("push")
    /\ ~Entry.through
    /\ locked
    /\ UNCHANGED << locked, passed >>
    /\ l' = l + 1
\* <<< GAP g3

Next ==
    \/ MatchCoin
    \/ MatchThrough
    \/ MatchBlocked

Spec == Init /\ [][Next]_vars

TraceUnfinished == l < Len(Trace)
=============================================================================
