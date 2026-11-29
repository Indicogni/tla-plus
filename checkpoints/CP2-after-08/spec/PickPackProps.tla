\* SPDX-License-Identifier: MIT
\* Copyright (c) 2026 Indicogni LLC
---------------------------- MODULE PickPackProps ----------------------------
(* Your property for the pick-and-pack warehouse. The grader checks Safety
   on the reference spec and on every mutant. PickPackProps.cfg checks it on
   your own spec, with three orders. *)
EXTENDS PickPack

\* >>> GAP g1 (checkpoint): every picked order took exactly one item off the shelf and no item left for any other reason, a picked order is never dropped, and nothing ships before it is packed. State it in terms of the variables.
Safety == TRUE                               \* GAP
\* <<< GAP g1
=============================================================================
