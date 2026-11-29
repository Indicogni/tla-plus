\* SPDX-License-Identifier: MIT
\* Copyright (c) 2026 Indicogni LLC
---------------------------- MODULE TwoPhaseCommit ----------------------------
(* One transaction, one coordinator, and a set of participants. Each
   participant votes yes or gives up; the coordinator commits only once it
   has a yes vote from every participant, and may abort at any time before
   that. Messages are never lost or reordered in a way that matters here: a
   message, once sent, stays readable forever. It abstracts away timeouts,
   crashes, recovery logs and the data being committed. *)
EXTENDS FiniteSets

CONSTANTS
    Participants    \* a set of model values; the cfgs use 2, 3 and 4 of them,
                    \* enough to see the growth curve and every interleaving
                    \* of one vote against another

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

\* The coordinator may abort at any time before it decides (a timeout).
Abort ==
    /\ coord = "collecting"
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

\* >>> GAP g1 (warm-up): the spec the liveness check needs: Spec plus fairness, so that a step that stays possible eventually happens.
FairSpec == Spec                             \* GAP
\* <<< GAP g1

\* The requirement: no participant commits while another aborts.
Consistent ==
    \A p, q \in Participants : ~(part[p] = "committed" /\ part[q] = "aborted")

\* Every participant eventually learns the outcome.
Termination == <>AllDecided

\* Used by the course's grader cfg: the coordinator eventually decides.
CoordinatorDecides == <>(coord # "collecting")

\* Used by the course's abort cfg, which expects it to fail: some fair
\* behavior aborts, so a FairSpec under which it holds has lost behaviors.
EventuallyCommits == <>(coord = "committed")

\* Witness: the happy path, which needs every vote, the decision and every
\* participant learning it.
AllCommitted == \A p \in Participants : part[p] = "committed"
=============================================================================
