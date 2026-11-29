\* SPDX-License-Identifier: MIT
\* Copyright (c) 2026 Indicogni LLC
------------------------------ MODULE AutosaveProps ------------------------------
(* Your properties and your refinement mapping for the autosave service. The
   grader checks Safety and Liveness on the reference spec and on every
   mutant, and Ref!Spec and Ref!Liveness on your spec. AutosaveProps.live.cfg
   checks all of them on your spec, for your own runs. *)
EXTENDS Autosave

\* >>> GAP g1 (checkpoint): no editor is told "saved" unless the save is on disk, and nothing reaches the server that an editor did not send. State it over the variables.
Safety == TRUE                               \* GAP
\* <<< GAP g1

\* >>> GAP g2 (checkpoint): every editor who presses save hears "saved" sooner or later.
Liveness == TRUE                             \* GAP
\* <<< GAP g2

\* >>> GAP g3 (checkpoint): the mapping. Which state is each document in, as the product sheet tells it, read off the service's variables?
Ref == INSTANCE GateRef WITH doc <- [c \in Clients |-> "editing"] \* GAP
\* <<< GAP g3

\* For your own runs of AutosaveProps.live.cfg: the cfg names these two.
FollowsSheet == Ref!Spec
SheetLiveness == Ref!Liveness
=============================================================================
