\* SPDX-License-Identifier: MIT
\* Copyright (c) 2026 Indicogni LLC
---------------------------- MODULE CountedCommit ----------------------------
(* TwoPhaseCommit with a step counter for the metrics dashboard: every step
   adds one to ticks. Nothing in the protocol reads ticks, so it changes
   nothing about what the participants and the coordinator can do. It
   abstracts away what TwoPhaseCommit abstracts away. *)
EXTENDS Naturals, FiniteSets

CONSTANTS
    Participants    \* a set of model values; the cfg uses 3, the middle
                    \* point of the growth curve in 12-02

VARIABLES
    part,   \* part[p]: "working", "ready", "committed" or "aborted"
    coord,  \* the coordinator: "collecting", "committed" or "aborted"
    sent,   \* every message sent so far; the network may deliver any of them
    ticks   \* how many steps have happened; it only ever grows

vars == << part, coord, sent, ticks >>

Messages ==
    [kind : {"yes"}, from : Participants] \cup [kind : {"commit", "abort"}]

TypeOK ==
    /\ part \in [Participants -> {"working", "ready", "committed", "aborted"}]
    /\ coord \in {"collecting", "committed", "aborted"}
    /\ sent \subseteq Messages
    /\ ticks \in Nat

Init ==
    /\ part = [p \in Participants |-> "working"]
    /\ coord = "collecting"
    /\ sent = {}
    /\ ticks = 0

VoteYes(p) ==
    /\ part[p] = "working"
    /\ part' = [part EXCEPT ![p] = "ready"]
    /\ sent' = sent \cup {[kind |-> "yes", from |-> p]}
    /\ ticks' = ticks + 1
    /\ UNCHANGED coord

GiveUp(p) ==
    /\ part[p] = "working"
    /\ part' = [part EXCEPT ![p] = "aborted"]
    /\ ticks' = ticks + 1
    /\ UNCHANGED << coord, sent >>

Commit ==
    /\ coord = "collecting"
    /\ \A p \in Participants : [kind |-> "yes", from |-> p] \in sent
    /\ coord' = "committed"
    /\ sent' = sent \cup {[kind |-> "commit"]}
    /\ ticks' = ticks + 1
    /\ UNCHANGED part

Abort ==
    /\ coord = "collecting"
    /\ coord' = "aborted"
    /\ sent' = sent \cup {[kind |-> "abort"]}
    /\ ticks' = ticks + 1
    /\ UNCHANGED part

LearnCommit(p) ==
    /\ [kind |-> "commit"] \in sent
    /\ part[p] = "ready"
    /\ part' = [part EXCEPT ![p] = "committed"]
    /\ ticks' = ticks + 1
    /\ UNCHANGED << coord, sent >>

LearnAbort(p) ==
    /\ [kind |-> "abort"] \in sent
    /\ part[p] \in {"working", "ready"}
    /\ part' = [part EXCEPT ![p] = "aborted"]
    /\ ticks' = ticks + 1
    /\ UNCHANGED << coord, sent >>

AllDecided == \A p \in Participants : part[p] \in {"committed", "aborted"}

\* The next transaction begins with the same participants. The counter keeps
\* counting, so no state ever repeats: the reachable states never run out.
Restart ==
    /\ AllDecided
    /\ part' = [p \in Participants |-> "working"]
    /\ coord' = "collecting"
    /\ sent' = {}
    /\ ticks' = ticks + 1

Next ==
    \/ \E p \in Participants : VoteYes(p)
    \/ \E p \in Participants : GiveUp(p)
    \/ Commit
    \/ Abort
    \/ \E p \in Participants : LearnCommit(p)
    \/ \E p \in Participants : LearnAbort(p)
    \/ Restart

Spec == Init /\ [][Next]_vars

Consistent ==
    \A p, q \in Participants : ~(part[p] = "committed" /\ part[q] = "aborted")

\* A teammate's quick fix, used by the starter cfg: stop after 3 steps.
TickCap == ticks <= 3

\* >>> GAP g1 (warm-up): the variables TLC should compare when it decides whether it has seen a state before. Leave out the ones nothing reads.
\* Everything an action reads. No action reads ticks, and the only property
\* that mentions it, TypeOK's ticks \in Nat, holds in every state, so two
\* states that differ only in ticks have the same future and the same
\* verdicts.
Protocol == << part, coord, sent >>
\* <<< GAP g1

\* Witness: a transaction committed everywhere. It needs every vote, the
\* decision and every participant learning it.
AllCommitted == \A p \in Participants : part[p] = "committed"

\* Witness: a participant voted yes and was then aborted. It needs the
\* yes vote on the network, the coordinator's abort, and the participant
\* learning it.
VotedThenAborted ==
    \E p \in Participants : /\ part[p] = "aborted"
                            /\ [kind |-> "yes", from |-> p] \in sent
=============================================================================
