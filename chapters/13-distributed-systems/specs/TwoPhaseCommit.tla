\* SPDX-License-Identifier: MIT
\* Copyright (c) 2026 Indicogni LLC
--------------------------- MODULE TwoPhaseCommit ---------------------------
(* Two-phase commit for one trip booking: every participant (an airline, a
   hotel) must commit or every one must abort. A coordinator collects yes
   votes and announces the decision. The coordinator can crash and, in this
   module, never comes back. Messages sit in a set, so they can arrive late,
   twice, or in any order. It abstracts away the booking data, timeouts as
   real durations, and participant crashes. *)
EXTENDS Naturals

CONSTANT Participants   \* the cfgs use {flight, hotel}: two participants are
                        \* the fewest where one can commit while another
                        \* aborts, which is the disagreement Consistent forbids

VARIABLES
    part,   \* part[p]: "working", "prepared" (voted yes), "committed" or "aborted"
    coord,  \* the coordinator's decision, kept on its disk: "collecting", "committed" or "aborted"
    yes,    \* the yes votes the coordinator has counted so far, kept in memory only
    up,     \* TRUE while the coordinator is running
    net     \* every message ever sent; nothing is removed, so it can be read again

vars == << part, coord, yes, up, net >>

Decided == {"committed", "aborted"}

Messages ==
    [kind : {"yes"}, from : Participants] \cup [kind : {"commit", "abort"}]

TypeOK ==
    /\ part \in [Participants -> {"working", "prepared", "committed", "aborted"}]
    /\ coord \in {"collecting", "committed", "aborted"}
    /\ yes \subseteq Participants
    /\ up \in BOOLEAN
    /\ net \subseteq Messages

Init ==
    /\ part = [p \in Participants |-> "working"]
    /\ coord = "collecting"
    /\ yes = {}
    /\ up = TRUE
    /\ net = {}

\* A participant that can do its share votes yes. From now on it may not
\* decide alone: it has promised to do whatever the coordinator decides.
VoteYes(p) ==
    /\ part[p] = "working"
    /\ part' = [part EXCEPT ![p] = "prepared"]
    /\ net' = net \cup {[kind |-> "yes", from |-> p]}
    /\ UNCHANGED << coord, yes, up >>

\* A participant that cannot do its share aborts at once. It has promised
\* nothing, so it needs nobody's permission. The coordinator will give up
\* waiting for its vote.
Refuse(p) ==
    /\ part[p] = "working"
    /\ part' = [part EXCEPT ![p] = "aborted"]
    /\ UNCHANGED << coord, yes, up, net >>

\* The coordinator counts a yes vote it finds in the network.
Tally(p) ==
    /\ up
    /\ coord = "collecting"
    /\ [kind |-> "yes", from |-> p] \in net
    /\ p \notin yes
    /\ yes' = yes \cup {p}
    /\ UNCHANGED << part, coord, up, net >>

\* Every participant said yes: decide to commit, write it down, announce it.
Commit ==
    /\ up
    /\ coord = "collecting"
    /\ yes = Participants
    /\ coord' = "committed"
    /\ net' = net \cup {[kind |-> "commit"]}
    /\ UNCHANGED << part, yes, up >>

\* Until it has decided, the coordinator may give up at any time: a vote is
\* missing, or it is tired of waiting.
Abort ==
    /\ up
    /\ coord = "collecting"
    /\ coord' = "aborted"
    /\ net' = net \cup {[kind |-> "abort"]}
    /\ UNCHANGED << part, yes, up >>

LearnCommit(p) ==
    /\ [kind |-> "commit"] \in net
    /\ part[p] = "prepared"
    /\ part' = [part EXCEPT ![p] = "committed"]
    /\ UNCHANGED << coord, yes, up, net >>

LearnAbort(p) ==
    /\ [kind |-> "abort"] \in net
    /\ part[p] \in {"working", "prepared"}
    /\ part' = [part EXCEPT ![p] = "aborted"]
    /\ UNCHANGED << coord, yes, up, net >>

\* The coordinator stops and loses what it held in memory. Its decision is
\* on disk, but in this module nobody ever reads it again.
Crash ==
    /\ up
    /\ up' = FALSE
    /\ yes' = {}
    /\ UNCHANGED << part, coord, net >>

\* Every participant has decided: the booking is over. This step changes
\* nothing; it says that a finished booking is a designed end, so that TLC
\* reports a deadlock only where somebody is still waiting.
Finished ==
    /\ \A p \in Participants : part[p] \in Decided
    /\ UNCHANGED vars

Next ==
    \/ \E p \in Participants : VoteYes(p)
    \/ \E p \in Participants : Refuse(p)
    \/ \E p \in Participants : Tally(p)
    \/ Commit
    \/ Abort
    \/ \E p \in Participants : LearnCommit(p)
    \/ \E p \in Participants : LearnAbort(p)
    \/ Crash
    \/ Finished

Spec == Init /\ [][Next]_vars

\* Every step may happen eventually if it stays possible, except a crash:
\* nothing forces the coordinator to fail. WF_vars(Abort) is the timeout: a
\* running coordinator does not wait forever for a vote that never comes.
Fairness ==
    /\ \A p \in Participants : WF_vars(VoteYes(p) \/ Refuse(p))
    /\ \A p \in Participants : WF_vars(Tally(p))
    /\ WF_vars(Commit)
    /\ WF_vars(Abort)
    /\ \A p \in Participants : WF_vars(LearnCommit(p))
    /\ \A p \in Participants : WF_vars(LearnAbort(p))

FairSpec == Spec /\ Fairness

\* The same protocol with a coordinator that never crashes.
NoCrashNext ==
    \/ \E p \in Participants : VoteYes(p)
    \/ \E p \in Participants : Refuse(p)
    \/ \E p \in Participants : Tally(p)
    \/ Commit
    \/ Abort
    \/ \E p \in Participants : LearnCommit(p)
    \/ \E p \in Participants : LearnAbort(p)
    \/ Finished

NoCrashSpec == Init /\ [][NoCrashNext]_vars /\ Fairness

----------------------------------------------------------------------------
\* Safety: no participant commits while another aborts.
Consistent ==
    \A p, q \in Participants : ~(part[p] = "committed" /\ part[q] = "aborted")

\* Liveness, the claim 2PC is famous for failing: every participant decides.
EveryoneDecides == <>(\A p \in Participants : part[p] \in Decided)

\* Witnesses. AllCommitted needs every vote, the tally, the decision and its
\* delivery. StuckPrepared is the blocked state: a participant has voted yes,
\* the coordinator is down, and no decision was ever announced.
AllCommitted == \A p \in Participants : part[p] = "committed"
StuckPrepared ==
    /\ ~up
    /\ coord = "collecting"
    /\ \E p \in Participants : part[p] = "prepared"
=============================================================================
