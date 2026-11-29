\* SPDX-License-Identifier: MIT
\* Copyright (c) 2026 Indicogni LLC
--------------------------- MODULE LeaderElection ---------------------------
(* The lesson's leader election, plus restarts. A server may crash and
   come straight back: whatever it kept in memory is gone, whatever it wrote
   to disk is still there. A vote is delivered in the step that casts it.
   It abstracts away heartbeats, timers, logs and message loss, and how long
   a server stays down: a server that is down is one that takes no steps. *)
EXTENDS Naturals, FiniteSets

CONSTANTS
    Servers,    \* the cfgs use {s1, s2, s3}: the smallest cluster where a
                \* majority survives one silent server
    MaxTerm     \* the cfgs use 2: two terms are enough for a leader of an
                \* old term to meet a leader of a new one

None == "none"

VARIABLES
    term,       \* term[s]: the newest term s has seen (on disk)
    role,       \* role[s]: "follower", "candidate" or "leader" (in memory)
    votedFor,   \* votedFor[s]: whom s voted for in term[s], or None (on disk)
    votes       \* votes[s]: the servers that voted for s in term[s] (in memory)

vars == << term, role, votedFor, votes >>

Majority(S) == 2 * Cardinality(S) > Cardinality(Servers)

TypeOK ==
    /\ term \in [Servers -> 0..MaxTerm]
    /\ role \in [Servers -> {"follower", "candidate", "leader"}]
    /\ votedFor \in [Servers -> Servers \cup {None}]
    /\ votes \in [Servers -> SUBSET Servers]

Init ==
    /\ term = [s \in Servers |-> 0]
    /\ role = [s \in Servers |-> "follower"]
    /\ votedFor = [s \in Servers |-> None]
    /\ votes = [s \in Servers |-> {}]

\* s has heard nothing for too long: it starts the next term, as a candidate
\* that votes for itself.
Timeout(s) ==
    /\ role[s] # "leader"
    /\ term[s] < MaxTerm
    /\ term' = [term EXCEPT ![s] = term[s] + 1]
    /\ role' = [role EXCEPT ![s] = "candidate"]
    /\ votedFor' = [votedFor EXCEPT ![s] = s]
    /\ votes' = [votes EXCEPT ![s] = {s}]

\* v votes for candidate c. A newer term wipes v's old vote and makes v a
\* follower; in the same term, v votes only if it has not voted yet.
GrantVote(v, c) ==
    /\ v # c
    /\ role[c] = "candidate"
    /\ \/ term[c] > term[v]
       \/ term[c] = term[v] /\ votedFor[v] = None
    /\ term' = [term EXCEPT ![v] = term[c]]
    /\ role' = [role EXCEPT ![v] = "follower"]
    /\ votedFor' = [votedFor EXCEPT ![v] = c]
    /\ votes' = [votes EXCEPT ![c] = votes[c] \cup {v},
                              ![v] = {}]

\* A candidate with a majority leads its term.
BecomeLeader(s) ==
    /\ role[s] = "candidate"
    /\ Majority(votes[s])
    /\ role' = [role EXCEPT ![s] = "leader"]
    /\ UNCHANGED << term, votedFor, votes >>

\* >>> GAP g1 (core): server s crashes and restarts at once. What was in memory is lost; what was on disk survives. A restarted server is a follower.
Restart(s) ==
    /\ role' = [role EXCEPT ![s] = "follower"]
    /\ votes' = [votes EXCEPT ![s] = {}]
    /\ UNCHANGED << term, votedFor >>
\* <<< GAP g1

Next ==
    \/ \E s \in Servers : Timeout(s)
    \/ \E v, c \in Servers : GrantVote(v, c)
    \/ \E s \in Servers : BecomeLeader(s)
    \/ \E s \in Servers : Restart(s)

Spec == Init /\ [][Next]_vars

----------------------------------------------------------------------------
\* The claim the protocol makes: never two leaders of the same term.
AtMostOneLeaderPerTerm ==
    \A s, t \in Servers :
        (role[s] = "leader" /\ role[t] = "leader" /\ term[s] = term[t]) => s = t

\* Witness: a leader in the last term. It needs a timeout, votes from a
\* majority, and the election itself, in a term other servers moved into.
LeaderInLastTerm == \E s \in Servers : role[s] = "leader" /\ term[s] = MaxTerm

\* Witness: a follower whose vote in its term went to itself. Only a
\* candidate or a leader that restarted, and kept its vote, looks like that.
RestartedCandidate == \E s \in Servers : role[s] = "follower" /\ votedFor[s] = s

\* The course's check of your Restart (LeaderElection.grader.cfg): votes
\* collected in memory belong to a candidate or a leader; a follower,
\* including a server that has just restarted, holds none.
FollowersHoldNoVotes == \A s \in Servers : role[s] = "follower" => votes[s] = {}
=============================================================================
