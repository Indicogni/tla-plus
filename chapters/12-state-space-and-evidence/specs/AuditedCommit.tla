\* SPDX-License-Identifier: MIT
\* Copyright (c) 2026 Indicogni LLC
---------------------------- MODULE AuditedCommit ----------------------------
(* TwoPhaseCommit run over and over: once every participant knows the
   outcome, the next transaction starts. An audit log records every event,
   in order, across all transactions, for the operations dashboard. Nothing
   in the protocol reads the log. It abstracts away what TwoPhaseCommit
   abstracts away, plus the content of each transaction. *)
EXTENDS Naturals, FiniteSets, Sequences

CONSTANTS
    Participants    \* a set of model values; the cfgs use 3, the middle
                    \* point of the growth curve in 12-02

VARIABLES
    part,   \* part[p]: "working", "ready", "committed" or "aborted"
    coord,  \* the coordinator: "collecting", "committed" or "aborted"
    sent,   \* every message sent in the current transaction
    audit   \* every event so far, oldest first; it only ever grows

vars == << part, coord, sent, audit >>

\* The variables the protocol actually uses. The view cfg tells TLC to treat
\* two states as the same when these agree, whatever the log says.
Protocol == << part, coord, sent >>

Messages ==
    [kind : {"yes"}, from : Participants] \cup [kind : {"commit", "abort"}]

Events ==
    ({"yes", "giveup", "committed", "aborted"} \X Participants)
        \cup {<< "commit" >>, << "abort" >>, << "restart" >>}

TypeOK ==
    /\ part \in [Participants -> {"working", "ready", "committed", "aborted"}]
    /\ coord \in {"collecting", "committed", "aborted"}
    /\ sent \subseteq Messages
    /\ audit \in Seq(Events)

Init ==
    /\ part = [p \in Participants |-> "working"]
    /\ coord = "collecting"
    /\ sent = {}
    /\ audit = << >>

VoteYes(p) ==
    /\ part[p] = "working"
    /\ part' = [part EXCEPT ![p] = "ready"]
    /\ sent' = sent \cup {[kind |-> "yes", from |-> p]}
    /\ audit' = Append(audit, << "yes", p >>)
    /\ UNCHANGED coord

GiveUp(p) ==
    /\ part[p] = "working"
    /\ part' = [part EXCEPT ![p] = "aborted"]
    /\ audit' = Append(audit, << "giveup", p >>)
    /\ UNCHANGED << coord, sent >>

Commit ==
    /\ coord = "collecting"
    /\ \A p \in Participants : [kind |-> "yes", from |-> p] \in sent
    /\ coord' = "committed"
    /\ sent' = sent \cup {[kind |-> "commit"]}
    /\ audit' = Append(audit, << "commit" >>)
    /\ UNCHANGED part

Abort ==
    /\ coord = "collecting"
    /\ coord' = "aborted"
    /\ sent' = sent \cup {[kind |-> "abort"]}
    /\ audit' = Append(audit, << "abort" >>)
    /\ UNCHANGED part

LearnCommit(p) ==
    /\ [kind |-> "commit"] \in sent
    /\ part[p] = "ready"
    /\ part' = [part EXCEPT ![p] = "committed"]
    /\ audit' = Append(audit, << "committed", p >>)
    /\ UNCHANGED << coord, sent >>

LearnAbort(p) ==
    /\ [kind |-> "abort"] \in sent
    /\ part[p] \in {"working", "ready"}
    /\ part' = [part EXCEPT ![p] = "aborted"]
    /\ audit' = Append(audit, << "aborted", p >>)
    /\ UNCHANGED << coord, sent >>

AllDecided == \A p \in Participants : part[p] \in {"committed", "aborted"}

\* The next transaction begins. Only the log remembers the last one.
Restart ==
    /\ AllDecided
    /\ part' = [p \in Participants |-> "working"]
    /\ coord' = "collecting"
    /\ sent' = {}
    /\ audit' = Append(audit, << "restart" >>)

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

\* A state constraint: stop exploring once the log has 3 entries.
LogCap == Len(audit) <= 3

\* A step constraint: explore only steps in which no participant gives up.
NobodyGivesUp == ~\E p \in Participants : GiveUp(p)

\* Used by AuditedCommit.offpath.cfg: a participant is aborted only after
\* the coordinator's abort. Only a GiveUp step can break it.
AbortedOnlyByCoordinator ==
    \A p \in Participants : part[p] = "aborted" => [kind |-> "abort"] \in sent

\* Witness: a transaction committed everywhere. It needs every vote, the
\* decision and every participant learning it.
AllCommitted == \A p \in Participants : part[p] = "committed"
=============================================================================
