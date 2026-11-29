\* SPDX-License-Identifier: MIT
\* Copyright (c) 2026 Indicogni LLC
------------------------------- MODULE TokenRing -------------------------------
(* Nodes in a ring pass one token around by message. The holder gives the
   token up by sending it to the next node; the next node holds it once the
   message arrives. Only the holder may write to the shared log. It
   abstracts away what the holder writes, message loss and crashes. *)
EXTENDS Naturals, FiniteSets

CONSTANT
    N       \* how many nodes; the cfgs use 3, so the token visits two other
            \* nodes before it comes home

Nodes == 1..N

\* The next node round the ring.
Succ(n) == IF n = N THEN 1 ELSE n + 1

VARIABLES
    has,    \* has[n]: TRUE while n holds the token
    net     \* the nodes a token message is on its way to

vars == << has, net >>

TypeOK ==
    /\ has \in [Nodes -> BOOLEAN]
    /\ net \subseteq Nodes

Init ==
    /\ has = [n \in Nodes |-> n = 1]
    /\ net = {}

Pass(n) ==
    /\ has[n]
    /\ has' = [has EXCEPT ![n] = FALSE]
    /\ net' = net \cup {Succ(n)}

Receive(n) ==
    /\ n \in net
    /\ has' = [has EXCEPT ![n] = TRUE]
    /\ net' = net \ {n}

Next ==
    \/ \E n \in Nodes : Pass(n)
    \/ \E n \in Nodes : Receive(n)

Spec == Init /\ [][Next]_vars

\* The requirement: at most one node holds the token.
OneHolder == \A m, n \in Nodes : (has[m] /\ has[n]) => m = n

\* >>> GAP g1 (core): an inductive invariant that implies OneHolder. Ask where else the token can be.
\* The token is in exactly one place: with a holder, or in one message on
\* its way. Counting both places is what makes a step unable to copy it.
Inv == Cardinality({n \in Nodes : has[n]}) + Cardinality(net) = 1
\* <<< GAP g1

\* Witness: the token is on its way.
InFlight == net # {}
=============================================================================
