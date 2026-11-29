\* SPDX-License-Identifier: MIT
\* Copyright (c) 2026 Indicogni LLC
-------------------------- MODULE MCKitchenMeasures --------------------------
(* The course's own check of your SpillOne. Its cfg names TypeOK but not
   EmptyOrFull, so TLC explores every reachable state instead of stopping at
   the first spill that breaks the invariant. Two checks pin the spill down
   in every one of them. A spill from the wrong jug, a spill of two cups, or
   a spill that waits for more than one cup fails here. Leave this file as
   it is. *)
EXTENDS KitchenMeasures

\* Every SpillOne step takes exactly one cup from the big jug and leaves the
\* small jug as it was.
SpillTakesOneFromBig == [][SpillOne => big' = big - 1 /\ small' = small]_vars

\* Whenever the big jug holds water, SpillOne can take such a step.
SpillWheneverBigHasWater ==
    big > 0 => ENABLED (SpillOne /\ big' = big - 1 /\ small' = small)

\* Witness: a state no pour reaches, with both jugs partly full.
BothPartlyFull == small \notin {0, Small} /\ big \notin {0, Big}
=============================================================================
