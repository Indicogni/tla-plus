\* SPDX-License-Identifier: MIT
\* Copyright (c) 2026 Indicogni LLC
--------------------------- MODULE ClockRadioDeafMute ---------------------------
(* The solved clock radio with a mute button that does nothing. Kept so that
   EXPLAIN.md's claim is checked: a box cannot object to that button, and
   the invariant MuteSilences can. *)
EXTENDS ClockRadio

\* A Mute that leaves the volume where it was: a stuttering step.
DeafMute ==
    /\ volume > 0
    /\ UNCHANGED vars

DeafSpec == Init /\ [][Advance \/ Louder \/ Quieter \/ DeafMute]_vars

\* The mute rule written as a box, and as an invariant.
DeafMuteBox == [][DeafMute => volume' = 0]_vars
DeafMuteSilences == volume > 0 => ENABLED (DeafMute /\ volume' = 0)
=============================================================================
