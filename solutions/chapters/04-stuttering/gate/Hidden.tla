\* SPDX-License-Identifier: MIT
\* Copyright (c) 2026 Indicogni LLC
------------------------------ MODULE GateHidden ------------------------------
(* Hidden checks for gate 04 (stopwatch). The engine copies this file to
   GateHidden.tla and checks it against the learner's spec. *)
EXTENDS Stopwatch

\* @lesson 03-05
LapNotAhead == lap <= elapsed

\* The running time goes up one tick while running, and goes back to 0 only
\* while stopped.
\* @lesson 04-03
TimeRule == [][(running /\ elapsed' = elapsed + 1) \/ (~running /\ elapsed' = 0)]_elapsed

\* The lap display shows the time now while running, and 0 after a reset.
\* @lesson 04-03
LapValues == [][(running /\ lap' = elapsed) \/ (~running /\ lap' = 0 /\ elapsed' = 0)]_lap

\* Starting or stopping the watch changes nothing but running.
\* @lesson 04-02
StartStopAlone == [][elapsed' = elapsed /\ lap' = lap]_running

\* @lesson 04-01
LapRecordedSeen == lap > 0

\* @lesson 04-01
StoppedWithTime == ~running /\ elapsed > 0

\* @lesson 04-01
RanOnAfterLap == running /\ lap > 0 /\ elapsed > lap
=============================================================================
