\* SPDX-License-Identifier: MIT
\* Copyright (c) 2026 Indicogni LLC
--------------------------- MODULE PositiveSecond ----------------------------
(* The smallest example of conjunct order: a switch x that is set to 1 and
   reset to 0. In Set, the producer x' = 1 comes before the filter x' > 0.
   PositiveFirst and PositiveSecond differ only in that order. *)
EXTENDS Naturals

VARIABLE
    x   \* 0 or 1

vars == << x >>

TypeOK == x \in 0..1

Init == x = 0

Set ==
    /\ x' = 1
    /\ x' > 0

Reset ==
    /\ x = 1
    /\ x' = 0

Next ==
    \/ Set
    \/ Reset

Spec == Init /\ [][Next]_vars

\* Witness: the switch gets set.
IsSet == x = 1
=============================================================================
