\* SPDX-License-Identifier: MIT
\* Copyright (c) 2026 Indicogni LLC
---------------------------- MODULE MCThermostat ----------------------------
(* Debugging aids for Thermostat, kept out of the model itself. Each one is
   a formula TLC evaluates in every state it checks; none changes which
   states exist. Used in lesson 03-05. *)
EXTENDS Thermostat, TLC

\* PrintT prints its argument and is TRUE. As an invariant, ShowState prints
\* each distinct state once, when TLC first checks it, and never fails. The
\* order is TLC's, not the room's.
ShowState == PrintT(<<"level", TLCGet("level"), "temp", temp, "heater", heater>>)

\* Evaluated in an invariant, TLCGet("level") is the number of states on the
\* path from an initial state to the current one, counting both ends: an
\* initial state is at level 1 (while TLC evaluates Init, it is 0). As an
\* invariant, this stops TLC at the first state four levels deep and prints
\* how it got there.
Shallow == TLCGet("level") < 4

\* Assert(P, msg) is TRUE when P holds; when P is false, TLC stops with an
\* error that quotes msg. Unlike an invariant violation, this is an error.
AlarmBelowTarget == Assert(temp >= Target, "the room fell below the target")
=============================================================================
