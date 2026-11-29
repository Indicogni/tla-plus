\* SPDX-License-Identifier: MIT
\* Copyright (c) 2026 Indicogni LLC
--------------------------- MODULE TwoPhaseCommit ---------------------------
(* The chapter's two-phase commit with the crash taken out: the coordinator
   never fails here. Every participant must commit, or every one must
   abort. Messages sit in a set, so they can arrive late, twice, or in any
   order. It abstracts away the booking data and real timeouts. *)
EXTENDS Naturals

CONSTANT Participants   \* the cfg uses {flight, hotel}: two participants are
                        \* the fewest where one can commit while another aborts

VARIABLES
    part,   \* part[p]: "working", "prepared" (voted yes), "committed" or "aborted"
    coord,  \* the coordinator's decision: "collecting", "committed" or "aborted"
    yes,    \* the yes votes the coordinator has counted so far
    net     \* every message ever sent; nothing is removed

vars == << part, coord, yes, net >>

Decided == {"committed", "aborted"}

Messages ==
    [kind : {"yes"}, from : Participants] \cup [kind : {"commit", "abort"}]

TypeOK ==
    /\ part \in [Participants -> {"working", "prepared", "committed", "aborted"}]
    /\ coord \in {"collecting", "committed", "aborted"}
    /\ yes \subseteq Participants
    /\ net \subseteq Messages

Init ==
    /\ part = [p \in Participants |-> "working"]
    /\ coord = "collecting"
    /\ yes = {}
    /\ net = {}

VoteYes(p) ==
    /\ part[p] = "working"
    /\ part' = [part EXCEPT ![p] = "prepared"]
    /\ net' = net \cup {[kind |-> "yes", from |-> p]}
    /\ UNCHANGED << coord, yes >>

Refuse(p) ==
    /\ part[p] = "working"
    /\ part' = [part EXCEPT ![p] = "aborted"]
    /\ UNCHANGED << coord, yes, net >>

Tally(p) ==
    /\ coord = "collecting"
    /\ [kind |-> "yes", from |-> p] \in net
    /\ p \notin yes
    /\ yes' = yes \cup {p}
    /\ UNCHANGED << part, coord, net >>

Commit ==
    /\ coord = "collecting"
    /\ yes = Participants
    /\ coord' = "committed"
    /\ net' = net \cup {[kind |-> "commit"]}
    /\ UNCHANGED << part, yes >>

\* >>> GAP g1 (warm-up): until it has decided, the coordinator may give up: it records "aborted" and announces it.
Abort ==
    /\ coord = "collecting"
    /\ coord' = "aborted"
    /\ net' = net \cup {[kind |-> "abort"]}
    /\ UNCHANGED << part, yes >>
\* <<< GAP g1

LearnCommit(p) ==
    /\ [kind |-> "commit"] \in net
    /\ part[p] = "prepared"
    /\ part' = [part EXCEPT ![p] = "committed"]
    /\ UNCHANGED << coord, yes, net >>

LearnAbort(p) ==
    /\ [kind |-> "abort"] \in net
    /\ part[p] \in {"working", "prepared"}
    /\ part' = [part EXCEPT ![p] = "aborted"]
    /\ UNCHANGED << coord, yes, net >>

\* A finished booking is a designed end, not a deadlock.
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
    \/ Finished

Spec == Init /\ [][Next]_vars

Consistent ==
    \A p, q \in Participants : ~(part[p] = "committed" /\ part[q] = "aborted")

\* Witnesses: a booking that commits, and one where a participant that had
\* voted yes is told to abort, which only the coordinator's abort can do.
AllCommitted == \A p \in Participants : part[p] = "committed"
AbortAfterYes ==
    /\ coord = "aborted"
    /\ \E p \in Participants : part[p] = "aborted" /\ [kind |-> "yes", from |-> p] \in net

\* Witness: the coordinator gave up while no participant had refused, as a
\* timeout does. It can act only on what reached it, and nothing has.
GaveUpUnprompted ==
    /\ coord = "aborted"
    /\ \A p \in Participants : part[p] # "aborted"
=============================================================================
