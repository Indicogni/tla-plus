\* SPDX-License-Identifier: MIT
\* Copyright (c) 2026 Indicogni LLC
--------------------------- MODULE ClassifyTieBreak ---------------------------
(* Evidence for classify item 4, not a lesson model. Servers that want to
   lead raise a hand; when several have, the one with the smallest id wins. *)
EXTENDS Naturals

CONSTANT Servers    \* the cfgs use three servers: numbers in one, model values in the other

VARIABLES
    hands,  \* the servers that want to lead
    leader  \* the winner, as a set: empty until someone wins

vars == << hands, leader >>

Init ==
    /\ hands = {}
    /\ leader = {}

Raise(s) ==
    /\ leader = {}
    /\ s \notin hands
    /\ hands' = hands \cup {s}
    /\ UNCHANGED leader

\* The smallest id among the raised hands wins.
Decide ==
    /\ leader = {}
    /\ hands # {}
    /\ leader' = {CHOOSE s \in hands : \A t \in hands : s <= t}
    /\ UNCHANGED hands

Next ==
    \/ \E s \in Servers : Raise(s)
    \/ Decide

Spec == Init /\ [][Next]_vars

\* The leader raised a hand.
LeaderVolunteered == leader \subseteq hands

\* Witness: someone leads.
Decided == leader # {}
=============================================================================
