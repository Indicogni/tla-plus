\* SPDX-License-Identifier: MIT
\* Copyright (c) 2026 Indicogni LLC
--------------------------- MODULE KitchenMeasures ---------------------------
(* A teammate's KitchenMeasures. Fills and empties are as before; the pours
   move one cup at a time. "Same amounts reachable, simpler actions," says the
   pull request. TypeOK still passes. *)
EXTENDS Naturals

CONSTANTS
    Small,  \* capacity of the small jug in cups; the cfg uses 3
    Big     \* capacity of the big jug in cups; the cfg uses 7
            \* 3 and 7 share no factor, so the puzzle has an answer,
            \* and the whole model fits on one page by hand.

VARIABLES
    small,  \* cups of water in the small jug
    big     \* cups of water in the big jug

vars == << small, big >>

TypeOK ==
    /\ small \in 0..Small
    /\ big \in 0..Big

Init ==
    /\ small = 0
    /\ big = 0

FillSmall ==
    /\ small < Small
    /\ small' = Small
    /\ UNCHANGED big

FillBig ==
    /\ big < Big
    /\ big' = Big
    /\ UNCHANGED small

EmptySmall ==
    /\ small > 0
    /\ small' = 0
    /\ UNCHANGED big

EmptyBig ==
    /\ big > 0
    /\ big' = 0
    /\ UNCHANGED small

\* The teammate's version: one cup at a time, while there is water and room.
PourSmallIntoBig ==
    /\ small > 0
    /\ big < Big
    /\ small' = small - 1
    /\ big' = big + 1

\* The teammate's version: one cup at a time, while there is water and room.
PourBigIntoSmall ==
    /\ big > 0
    /\ small < Small
    /\ big' = big - 1
    /\ small' = small + 1

Next ==
    \/ FillSmall
    \/ FillBig
    \/ EmptySmall
    \/ EmptyBig
    \/ PourSmallIntoBig
    \/ PourBigIntoSmall

Spec == Init /\ [][Next]_vars

\* Unmarked jugs give you no other way to know how much water you hold.
\* >>> GAP g1 (core): after every move, at least one jug is empty or full.
EmptyOrFull ==
    \/ small \in {0, Small}
    \/ big \in {0, Big}
\* <<< GAP g1

\* The claim we want TLC to refute: the big jug never holds exactly 5 cups.
\* Only the big jug can: the small one holds at most Small = 3.
NeverFive == big # 5

\* The same fact, stated as a state we want to reach (a witness).
FiveCups == big = 5
=============================================================================
