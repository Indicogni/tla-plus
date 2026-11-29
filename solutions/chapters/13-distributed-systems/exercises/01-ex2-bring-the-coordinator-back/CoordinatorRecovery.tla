\* SPDX-License-Identifier: MIT
\* Copyright (c) 2026 Indicogni LLC
------------------------- MODULE CoordinatorRecovery -------------------------
(* The chapter's two-phase commit, with a coordinator that can crash once
   and then come back. Its decision is on disk and survives the crash; the
   votes it had counted were in memory and do not. Messages sit in a set,
   so the votes are still there to be counted again. It abstracts away the
   booking data, real timeouts, and participant crashes. *)
EXTENDS Naturals

CONSTANT Participants   \* the cfgs use {flight, hotel}: two participants are
                        \* the fewest where one can commit while another
                        \* aborts, which is the disagreement Consistent forbids

VARIABLES
    part,   \* part[p]: "working", "prepared" (voted yes), "committed" or "aborted"
    coord,  \* the coordinator's decision, kept on its disk: "collecting", "committed" or "aborted"
    yes,    \* the yes votes the coordinator has counted so far, kept in memory only
    up,     \* TRUE while the coordinator is running
    crashed,\* TRUE once the coordinator has crashed: the model allows one crash
    net     \* every message ever sent; nothing is removed, so it can be read again

vars == << part, coord, yes, up, crashed, net >>

Decided == {"committed", "aborted"}

Messages ==
    [kind : {"yes"}, from : Participants] \cup [kind : {"commit", "abort"}]

TypeOK ==
    /\ part \in [Participants -> {"working", "prepared", "committed", "aborted"}]
    /\ coord \in {"collecting", "committed", "aborted"}
    /\ yes \subseteq Participants
    /\ up \in BOOLEAN
    /\ crashed \in BOOLEAN
    /\ net \subseteq Messages

Init ==
    /\ part = [p \in Participants |-> "working"]
    /\ coord = "collecting"
    /\ yes = {}
    /\ up = TRUE
    /\ crashed = FALSE
    /\ net = {}

\* A participant that can do its share votes yes. From now on it may not
\* decide alone: it has promised to do whatever the coordinator decides.
VoteYes(p) ==
    /\ part[p] = "working"
    /\ part' = [part EXCEPT ![p] = "prepared"]
    /\ net' = net \cup {[kind |-> "yes", from |-> p]}
    /\ UNCHANGED << coord, yes, up, crashed >>

\* A participant that cannot do its share aborts at once. It has promised
\* nothing, so it needs nobody's permission. The coordinator will give up
\* waiting for its vote.
Refuse(p) ==
    /\ part[p] = "working"
    /\ part' = [part EXCEPT ![p] = "aborted"]
    /\ UNCHANGED << coord, yes, up, crashed, net >>

\* The coordinator counts a yes vote it finds in the network.
Tally(p) ==
    /\ up
    /\ coord = "collecting"
    /\ [kind |-> "yes", from |-> p] \in net
    /\ p \notin yes
    /\ yes' = yes \cup {p}
    /\ UNCHANGED << part, coord, up, crashed, net >>

\* Every participant said yes: decide to commit, write it down, announce it.
Commit ==
    /\ up
    /\ coord = "collecting"
    /\ yes = Participants
    /\ coord' = "committed"
    /\ net' = net \cup {[kind |-> "commit"]}
    /\ UNCHANGED << part, yes, up, crashed >>

\* Until it has decided, the coordinator may give up at any time: a vote is
\* missing, or it is tired of waiting.
Abort ==
    /\ up
    /\ coord = "collecting"
    /\ coord' = "aborted"
    /\ net' = net \cup {[kind |-> "abort"]}
    /\ UNCHANGED << part, yes, up, crashed >>

LearnCommit(p) ==
    /\ [kind |-> "commit"] \in net
    /\ part[p] = "prepared"
    /\ part' = [part EXCEPT ![p] = "committed"]
    /\ UNCHANGED << coord, yes, up, crashed, net >>

LearnAbort(p) ==
    /\ [kind |-> "abort"] \in net
    /\ part[p] \in {"working", "prepared"}
    /\ part' = [part EXCEPT ![p] = "aborted"]
    /\ UNCHANGED << coord, yes, up, crashed, net >>

\* The coordinator stops and loses what it held in memory. The model allows
\* one crash: more would need an argument about how often it may fail.
Crash ==
    /\ up
    /\ ~crashed
    /\ up' = FALSE
    /\ crashed' = TRUE
    /\ yes' = {}
    /\ UNCHANGED << part, coord, net >>

\* >>> GAP g1 (core): the coordinator comes back. Decide what it still knows: what was on disk, and what was in memory.
Recover ==
    /\ ~up
    /\ up' = TRUE
    /\ UNCHANGED << part, coord, yes, crashed, net >>
\* <<< GAP g1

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
    \/ Recover
    \/ Finished

Spec == Init /\ [][Next]_vars

\* Every step may happen eventually if it stays possible, except a crash:
\* nothing forces the coordinator to fail. WF_vars(Abort) is the timeout: a
\* running coordinator does not wait forever for a vote that never comes.
\* WF_vars(Recover) is an assumption about operations, not about the code:
\* a crashed coordinator is eventually restarted.
Fairness ==
    /\ WF_vars(Recover)
    /\ \A p \in Participants : WF_vars(VoteYes(p) \/ Refuse(p))
    /\ \A p \in Participants : WF_vars(Tally(p))
    /\ WF_vars(Commit)
    /\ WF_vars(Abort)
    /\ \A p \in Participants : WF_vars(LearnCommit(p))
    /\ \A p \in Participants : WF_vars(LearnAbort(p))

FairSpec == Spec /\ Fairness

----------------------------------------------------------------------------
\* Safety: no participant commits while another aborts.
Consistent ==
    \A p, q \in Participants : ~(part[p] = "committed" /\ part[q] = "aborted")

\* Liveness: every participant decides.
EveryoneDecides == <>(\A p \in Participants : part[p] \in Decided)

\* Witness: the coordinator crashed, came back, and the booking committed.
\* It needs the crash, the recovery, and a commit that reaches both
\* participants. It cannot tell a commit decided before the crash from one
\* decided after it, so a Recover that aborts whatever was still undecided
\* (presumed abort, a real variant of the protocol) reaches it too.
CommittedAfterCrash ==
    /\ crashed
    /\ up
    /\ \A p \in Participants : part[p] = "committed"
=============================================================================
