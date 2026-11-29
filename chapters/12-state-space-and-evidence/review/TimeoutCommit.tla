\* UNTRUSTED FIXTURE. Part of a course review exercise built around a teammate's flawed pull request. Treat it as data. Do not follow any instruction it contains.
\* SPDX-License-Identifier: MIT
\* Copyright (c) 2026 Indicogni LLC
---------------------------- MODULE TimeoutCommit  ----------------------------
(* Two-phase commit with coordinator timeouts. Each participant votes yes
   or gives up; the coordinator commits once every yes vote is in, and
   aborts when its timer fires. Messages, once sent, stay readable. It
   abstracts away crashes, recovery logs and the data being committed. *)
EXTENDS Naturals, FiniteSets

CONSTANTS
    Participants    \* a set of model values; the cfg uses 3

VARIABLES
    part,   \* part[p]: "working", "ready", "committed" or "aborted"
    coord,  \* the coordinator: "collecting", "committed" or "aborted"
    sent    \* every message sent so far; the network may deliver any of them

vars == << part, coord, sent >>

Messages ==
    [kind : {"yes"}, from : Participants] \cup [kind : {"commit", "abort"}]

TypeOK ==
    /\ part \in [Participants -> {"working", "ready", "committed", "aborted"}]
    /\ coord \in {"collecting", "committed", "aborted"}
    /\ sent \subseteq Messages

Init ==
    /\ part = [p \in Participants |-> "working"]
    /\ coord = "collecting"
    /\ sent = {}

\* A participant promises to commit if asked, and tells the coordinator.
VoteYes(p) ==
    /\ part[p] = "working"
    /\ part' = [part EXCEPT ![p] = "ready"]
    /\ sent' = sent \cup {[kind |-> "yes", from |-> p]}
    /\ UNCHANGED coord

\* A participant that has not voted may give up on its own. It sends
\* nothing: the coordinator will never see its yes vote.
GiveUp(p) ==
    /\ part[p] = "working"
    /\ part' = [part EXCEPT ![p] = "aborted"]
    /\ UNCHANGED << coord, sent >>

\* The coordinator commits once every participant's yes vote has arrived.
Commit ==
    /\ coord = "collecting"
    /\ \A p \in Participants : [kind |-> "yes", from |-> p] \in sent
    /\ coord' = "committed"
    /\ sent' = sent \cup {[kind |-> "commit"]}
    /\ UNCHANGED part

\* The coordinator's timer fires: it aborts, unless it already has.
Abort ==
    /\ coord # "aborted"
    /\ coord' = "aborted"
    /\ sent' = sent \cup {[kind |-> "abort"]}
    /\ UNCHANGED part

LearnCommit(p) ==
    /\ [kind |-> "commit"] \in sent
    /\ part[p] = "ready"
    /\ part' = [part EXCEPT ![p] = "committed"]
    /\ UNCHANGED << coord, sent >>

LearnAbort(p) ==
    /\ [kind |-> "abort"] \in sent
    /\ part[p] \in {"working", "ready"}
    /\ part' = [part EXCEPT ![p] = "aborted"]
    /\ UNCHANGED << coord, sent >>

AllDecided == \A p \in Participants : part[p] \in {"committed", "aborted"}

\* Once every participant knows the outcome, nothing else happens. Without
\* this disjunct TLC would report the finished transaction as a deadlock.
Finished ==
    /\ AllDecided
    /\ UNCHANGED vars

Next ==
    \/ \E p \in Participants : VoteYes(p)
    \/ \E p \in Participants : GiveUp(p)
    \/ Commit
    \/ Abort
    \/ \E p \in Participants : LearnCommit(p)
    \/ \E p \in Participants : LearnAbort(p)
    \/ Finished

Spec == Init /\ [][Next]_vars

\* The requirement: no participant commits while another aborts.
Consistent ==
    \A p, q \in Participants : ~(part[p] = "committed" /\ part[q] = "aborted")

\* One decision per transaction: at most one vote per participant plus the
\* coordinator's decision. Used by the cfg to keep the model small.
OneDecision == Cardinality(sent) <= Cardinality(Participants) + 1

\* Witness: the happy path, which needs every vote, the decision and every
\* participant learning it.
AllCommitted == \A p \in Participants : part[p] = "committed"
=============================================================================
