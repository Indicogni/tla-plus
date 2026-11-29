\* SPDX-License-Identifier: MIT
\* Copyright (c) 2026 Indicogni LLC
------------------------------ MODULE ClassifyDial ------------------------------
(* Evidence for classify item 5 of CP3: reachable is not inductive. A dial
   with four positions, 0 to 3, advances two positions at a time. Abstracted
   away: whatever the dial is attached to. *)
EXTENDS Naturals

VARIABLE pos

TypeOK == pos \in 0..3

Init == pos = 0

Turn == pos' = (pos + 2) % 4

Spec == Init /\ [][Turn]_pos

\* The invariant: the dial never shows 3.
NeverThree == pos # 3

\* The inductiveness check of 12-05: start from every TypeOK state that
\* satisfies the invariant, and see whether one step can break it.
IndInit == TypeOK /\ NeverThree
IndSpec == IndInit /\ [][Turn]_pos

\* Witness for the reachable check: the dial moved.
AtTwo == pos = 2
=============================================================================
