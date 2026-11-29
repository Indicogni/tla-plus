\* SPDX-License-Identifier: MIT
\* Copyright (c) 2026 Indicogni LLC
--------------------------- MODULE ReorderedKitchen ---------------------------
(* KitchenMeasures with the disjuncts of Next listed in reverse order. The
   formula means the same thing: "or" does not care about order. TLC, which
   tries the disjuncts in the order written, generates successors in another
   order. Used in lesson 03-04 to compare a failing run's counts. *)
EXTENDS KitchenMeasures

ReorderedNext ==
    \/ PourBigIntoSmall
    \/ PourSmallIntoBig
    \/ EmptyBig
    \/ EmptySmall
    \/ FillBig
    \/ FillSmall

ReorderedSpec == Init /\ [][ReorderedNext]_vars
=============================================================================
