\* SPDX-License-Identifier: MIT
\* Copyright (c) 2026 Indicogni LLC
----------------------------- MODULE LockService -----------------------------
(* A lock server and three client nodes. A node asks for the lock; the
   server, when the lock is free, grants it to a waiting node by message;
   the node acquires it on receipt, works, and releases it by message; the
   server frees the lock when the release arrives. A counter records how
   many protocol events have happened, for the operations dashboard.
   Nothing in the protocol reads it. It abstracts away lease expiry,
   crashes, and message loss. *)
EXTENDS Naturals, TLC

CONSTANTS
    Nodes,  \* the client nodes, as model values; the grader uses three
    Free    \* a model value that is not a node: the server's lock is free

VARIABLES
    pc,     \* pc[n]: "idle", "waiting" or "holding"
    server, \* the node the server last granted the lock to, or Free
    net,    \* the messages in flight
    events  \* how many events have happened so far; it only ever grows

vars == << pc, server, net, events >>

GrantMsg(n) == [type |-> "grant", to |-> n]
ReleaseMsg(n) == [type |-> "release", from |-> n]

Messages == {GrantMsg(n) : n \in Nodes} \cup {ReleaseMsg(n) : n \in Nodes}

TypeOK ==
    /\ pc \in [Nodes -> {"idle", "waiting", "holding"}]
    /\ server \in Nodes \cup {Free}
    /\ net \subseteq Messages
    /\ events \in Nat

Init ==
    /\ pc = [n \in Nodes |-> "idle"]
    /\ server = Free
    /\ net = {}
    /\ events = 0

Ask(n) ==
    /\ pc[n] = "idle"
    /\ pc' = [pc EXCEPT ![n] = "waiting"]
    /\ events' = events + 1
    /\ UNCHANGED << server, net >>

Grant(n) ==
    /\ server = Free
    /\ pc[n] = "waiting"
    /\ server' = n
    /\ net' = net \cup {GrantMsg(n)}
    /\ events' = events + 1
    /\ UNCHANGED pc

Acquire(n) ==
    /\ GrantMsg(n) \in net
    /\ pc' = [pc EXCEPT ![n] = "holding"]
    /\ net' = net \ {GrantMsg(n)}
    /\ events' = events + 1
    /\ UNCHANGED server

Release(n) ==
    /\ pc[n] = "holding"
    /\ pc' = [pc EXCEPT ![n] = "idle"]
    /\ net' = net \cup {ReleaseMsg(n)}
    /\ events' = events + 1
    /\ UNCHANGED server

Reclaim(n) ==
    /\ ReleaseMsg(n) \in net
    /\ server' = Free
    /\ net' = net \ {ReleaseMsg(n)}
    /\ events' = events + 1
    /\ UNCHANGED pc

Next ==
    \/ \E n \in Nodes : Ask(n)
    \/ \E n \in Nodes : Grant(n)
    \/ \E n \in Nodes : Acquire(n)
    \/ \E n \in Nodes : Release(n)
    \/ \E n \in Nodes : Reclaim(n)

Spec == Init /\ [][Next]_vars

\* The owner's requirement: at most one node holds the lock.
OneHolder ==
    \A n, m \in Nodes : (pc[n] = "holding" /\ pc[m] = "holding") => n = m

\* The teammate's quick fix, used by the starter cfg: stop exploring after
\* 2 events.
QuickCap == events <= 2

\* The witness your cfg must reach: one node holds the lock while every
\* other node waits for it.
HeldWhileOthersWait ==
    \E n \in Nodes : /\ pc[n] = "holding"
                     /\ \A m \in Nodes \ {n} : pc[m] = "waiting"

\* The second witness your cfg must reach: a node's release is still on its
\* way back to the server while every node, that one included, waits for
\* the lock again. A check that stops the search early, or that merges
\* states with different messages in flight, does not get here.
\* @lesson 12-02
ReleaseWhileAllWait ==
    \E n \in Nodes : /\ ReleaseMsg(n) \in net
                     /\ \A m \in Nodes : pc[m] = "waiting"

\* The grader's state budget, checked by your cfg as an invariant. It is the
\* number of distinct states of the protocol once the counter and the names
\* of the nodes stop mattering. A check without a symmetry set keeps the
\* names and does not fit. A cap keeps the counter; the witnesses and the
\* coverage check, not this budget, catch a cap that cuts the search.
\* @lesson 12-03
WithinBudget == TLCGet("distinct") <= 16

\* >>> GAP g1 (gate): define the operators your cfg needs for sound reductions: a view and a symmetry set.
\* Two states that agree on everything but the counter have the same future,
\* because no action reads the counter. The only property that mentions it,
\* TypeOK's events \in Nat, holds in every state.
ProtocolView == << pc, server, net >>

\* No action or property names a particular node, so swapping two nodes
\* maps every reachable state to a reachable state with the same future.
NodeSymmetry == Permutations(Nodes)
\* <<< GAP g1
=============================================================================
