\* SPDX-License-Identifier: MIT
\* Copyright (c) 2026 Indicogni LLC
------------------------------ MODULE GateHidden ------------------------------
(* Hidden checks for the gate 14 twin (garage), run on the west log (see
   Hidden.cfg). The engine copies this file to GateHidden.tla. Every name
   starts with Hidden, so that no helper of the learner's can clash with it.

   The engine runs one hidden replay, and a replay tests only the clause
   that rejects its first divergence (here Leave's free, at line 7). The
   other clauses are tested two ways, both evaluated during that replay:

   - HiddenSafetySeesEachLevel evaluates the learner's Safety at a state
     with one level over capacity, through an instance that substitutes cars.
   - The HiddenProbe properties evaluate one matcher on a step of our
     choosing. HiddenProbe(pre, post, k) maps the replay's first step
     (l = 0 to l = 1) to the step from pre to post on log line k + 1, so
     [][l = 0 => ~HiddenProbe(pre, post, k)!Arrive]_vars fails exactly when
     the learner's Arrive allows that step. Each probe uses a line whose
     logged value is consistent with the step, so that only the clause it
     targets can refuse it. The reference refuses every probe. *)
EXTENDS GarageTraceProps

\* @lesson 14-04
HiddenStopsAtDivergence == l < 7

\* @lesson 14-02
HiddenReachesDivergence == l = 6

\* @lesson 14-03
HiddenDivergenceAnswer == l \in Nat => Divergence = <<"west", 7>>

\* @lesson 14-02
HiddenNeverOverfull == \A v \in Levels : cars[v] <= Cap

HiddenSafetyAt(c) == INSTANCE GarageTraceProps WITH cars <- c, l <- 0

\* @lesson 14-05
HiddenSafetySeesEachLevel ==
    l \in Nat => \A v \in Levels : ~HiddenSafetyAt([w \in Levels |-> IF w = v THEN Cap + 1 ELSE 0])!Safety

HiddenCars(a, b) == [w \in Levels |-> IF w = 1 THEN a ELSE b]

HiddenProbe(pre, post, k) ==
    INSTANCE GarageTrace WITH cars <- IF l = 0 THEN pre ELSE post,
                              l <- IF l = 0 THEN k ELSE k + 1

\* Line 12, arrive 2 free -1: level 2 is full.
\* @lesson 14-02
HiddenArriveNeedsSpace ==
    [][l = 0 => ~HiddenProbe(HiddenCars(0, 3), HiddenCars(0, 4), 11)!Arrive]_vars

\* Line 11, leave 1 free 4: level 1 is empty.
\* @lesson 14-02
HiddenLeaveNeedsCar ==
    [][l = 0 => ~HiddenProbe(HiddenCars(0, 0), HiddenCars(-1, 0), 10)!Leave]_vars

\* Line 13, shift 2 to 1 free -1: level 1 is full.
\* Line 4, shift 1 to 2 free 0: level 1 is empty.
\* @lesson 14-02
HiddenShiftNeedsRoomAndCar ==
    [][l = 0 => /\ ~HiddenProbe(HiddenCars(3, 1), HiddenCars(4, 0), 12)!Shift
                /\ ~HiddenProbe(HiddenCars(0, 2), HiddenCars(-1, 3), 3)!Shift]_vars

\* Line 1, arrive 1 free 2, onto level 1 holding 1: 1 space is left, not 2.
\* Line 4, shift 1 to 2 free 0, from 1 and 1: level 2 has 1 space left, not 0.
\* Each pair: the new count computed with free ignored, then free taken as
\* the truth about the level.
\* @lesson 14-04
HiddenArriveAndShiftCheckFree ==
    [][l = 0 => /\ ~HiddenProbe(HiddenCars(1, 0), HiddenCars(2, 0), 0)!Arrive
                /\ ~HiddenProbe(HiddenCars(1, 0), HiddenCars(1, 0), 0)!Arrive
                /\ ~HiddenProbe(HiddenCars(1, 1), HiddenCars(0, 2), 3)!Shift
                /\ ~HiddenProbe(HiddenCars(1, 1), HiddenCars(0, 3), 3)!Shift]_vars
=============================================================================
