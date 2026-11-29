\* SPDX-License-Identifier: MIT
\* Copyright (c) 2026 Indicogni LLC
--------------------------- MODULE LeaderElection ---------------------------
(* Servers elect a leader in numbered terms. A server that hears nothing
   starts a new term as a candidate and votes for itself; each server votes
   at most once per term; a candidate with votes from a majority leads that
   term. A vote is delivered in the step that casts it. It abstracts away
   heartbeats, timers, logs, and message loss: a lost vote is a vote that
   was never cast, which the model already allows. *)
EXTENDS Naturals, FiniteSets

CONSTANTS
    Servers,    \* the cfgs use {s1, s2, s3}: the smallest cluster where a
                \* majority survives one silent server
    MaxTerm     \* the cfgs use 2: two terms are enough for a leader of an
                \* old term to meet a leader of a new one

None == "none"

VARIABLES
    term,       \* term[s]: the newest term s has seen
    role,       \* role[s]: "follower", "candidate" or "leader"
    votedFor,   \* votedFor[s]: whom s voted for in term[s], or None
    votes       \* votes[s]: the servers that voted for s in term[s]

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

Next ==
    \/ \E s \in Servers : Timeout(s)
    \/ \E v, c \in Servers : GrantVote(v, c)
    \/ \E s \in Servers : BecomeLeader(s)

Spec == Init /\ [][Next]_vars

----------------------------------------------------------------------------
\* The claim people say out loud: there is never more than one leader.
AtMostOneLeader ==
    \A s, t \in Servers : role[s] = "leader" /\ role[t] = "leader" => s = t

\* The claim the protocol makes: never two leaders of the same term.
AtMostOneLeaderPerTerm ==
    \A s, t \in Servers :
        (role[s] = "leader" /\ role[t] = "leader" /\ term[s] = term[t]) => s = t

\* Witness: a leader in the last term. It needs a timeout, votes from a
\* majority, and the election itself, in a term other servers moved into.
LeaderInLastTerm == \E s \in Servers : role[s] = "leader" /\ term[s] = MaxTerm
=============================================================================
