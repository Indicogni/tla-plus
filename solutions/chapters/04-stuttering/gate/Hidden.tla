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

\* Each button does its job whenever the requirement says it can. Written
\* with ENABLED because the property boxes above allow a step without
\* requiring one, and a missing case reaches the same states.
\* @lesson 02-03
StartStopAlwaysWorks ==
    ENABLED (Next /\ running' = ~running /\ elapsed' = elapsed /\ lap' = lap)

\* @lesson 02-03
TickWorks ==
    (running /\ elapsed < MaxTime) =>
        ENABLED (Next /\ running' = running /\ elapsed' = elapsed + 1 /\ lap' = lap)

\* The antecedents skip a lap or reset that would change nothing: that step
\* is a stuttering step, which the spec allows whether Next has it or not.
\* @lesson 02-03
LapWorksWhileRunning ==
    (running /\ lap # elapsed) =>
        ENABLED (Next /\ running' = running /\ elapsed' = elapsed /\ lap' = elapsed)

\* @lesson 02-03
ResetWorksWhenStopped ==
    (~running /\ (elapsed # 0 \/ lap # 0)) =>
        ENABLED (Next /\ running' = running /\ elapsed' = 0 /\ lap' = 0)

\* @lesson 04-01
LapRecordedSeen == lap > 0

\* @lesson 04-01
StoppedWithTime == ~running /\ elapsed > 0

\* @lesson 04-01
RanOnAfterLap == running /\ lap > 0 /\ elapsed > lap
=============================================================================
