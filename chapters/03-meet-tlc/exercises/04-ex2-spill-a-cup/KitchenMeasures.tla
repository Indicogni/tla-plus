\* SPDX-License-Identifier: MIT
\* Copyright (c) 2026 Indicogni LLC
--------------------------- MODULE KitchenMeasures ---------------------------
(* KitchenMeasures with one new move: tipping a single cup out of the big jug,
   as if you could pour exactly one cup by eye. The lesson's model leaves
   spills out on purpose; this exercise puts one back in. *)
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

\* The smaller of two numbers. Naturals has no Min, so we define one.
Min(a, b) == IF a < b THEN a ELSE b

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

\* Pour until the small jug is empty or the big jug is full, whichever comes first.
PourSmallIntoBig ==
    /\ small > 0
    /\ big < Big
    /\ small' = small - Min(small, Big - big)
    /\ big' = big + Min(small, Big - big)

\* Pour until the big jug is empty or the small jug is full, whichever comes first.
PourBigIntoSmall ==
    /\ big > 0
    /\ small < Small
    /\ big' = big - Min(big, Small - small)
    /\ small' = small + Min(big, Small - small)

\* >>> GAP g1 (core): SpillOne tips exactly one cup out of the big jug, if it holds any.
SpillOne ==
    /\ FALSE                                 \* GAP
    /\ UNCHANGED vars
\* <<< GAP g1

Next ==
    \/ FillSmall
    \/ FillBig
    \/ EmptySmall
    \/ EmptyBig
    \/ PourSmallIntoBig
    \/ PourBigIntoSmall
    \/ SpillOne

Spec == Init /\ [][Next]_vars

\* After every move, at least one jug is empty or full. Unmarked jugs give
\* you no other way to know how much water you hold.
EmptyOrFull ==
    \/ small \in {0, Small}
    \/ big \in {0, Big}

\* The claim we want TLC to refute: the big jug never holds exactly 5 cups.
\* Only the big jug can: the small one holds at most Small = 3.
NeverFive == big # 5

\* The same fact, stated as a state we want to reach (a witness).
FiveCups == big = 5
=============================================================================
