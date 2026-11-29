\* SPDX-License-Identifier: MIT
\* Copyright (c) 2026 Indicogni LLC
------------------------------- MODULE Election -------------------------------
(* One election term in a small cluster. Every node casts one vote, for any
   node; a node that holds a quorum of the votes declares itself leader.
   The quorum rule is the team's: "at least half of the cluster". It
   abstracts away terms, timeouts, messages and log contents: a vote is
   counted the moment it is cast. *)
EXTENDS Naturals, FiniteSets

CONSTANTS
    Nodes,  \* model values; the team's cfg uses 3, the size of its staging
            \* cluster, where every node can vote for every other
    None    \* a model value that is not a node: "has not voted yet"

VARIABLES
    votedFor,   \* votedFor[n]: the node n voted for, or None
    leader      \* leader[n]: TRUE once n has declared itself leader

vars == << votedFor, leader >>

TypeOK ==
    /\ votedFor \in [Nodes -> Nodes \cup {None}]
    /\ leader \in [Nodes -> BOOLEAN]

Init ==
    /\ votedFor = [n \in Nodes |-> None]
    /\ leader = [n \in Nodes |-> FALSE]

Votes(c) == {n \in Nodes : votedFor[n] = c}

\* The team's rule: a set of nodes is a quorum when it holds at least half
\* of the cluster.
Quorum(S) == 2 * Cardinality(S) >= Cardinality(Nodes)

\* A node that has not voted votes for any node, itself included.
Vote(n, c) ==
    /\ votedFor[n] = None
    /\ votedFor' = [votedFor EXCEPT ![n] = c]
    /\ UNCHANGED leader

\* A node with a quorum of votes declares itself leader.
Win(c) ==
    /\ ~leader[c]
    /\ Quorum(Votes(c))
    /\ leader' = [leader EXCEPT ![c] = TRUE]
    /\ UNCHANGED votedFor

\* Every vote is cast: the term's voting is over. Without this disjunct TLC
\* would report the end of the term as a deadlock.
VotingOver ==
    /\ \A n \in Nodes : votedFor[n] # None
    /\ UNCHANGED vars

Next ==
    \/ \E n, c \in Nodes : Vote(n, c)
    \/ \E c \in Nodes : Win(c)
    \/ VotingOver

Spec == Init /\ [][Next]_vars

\* The requirement: at most one leader per term.
OneLeader == \A a, b \in Nodes : (leader[a] /\ leader[b]) => a = b

\* Witness: somebody wins.
Elected == \E c \in Nodes : leader[c]
=============================================================================
