\* SPDX-License-Identifier: MIT
\* Copyright (c) 2026 Indicogni LLC
------------------------------ MODULE GateHidden ------------------------------
(* Hidden checks for the gate 04 twin (odometer). The engine copies this file
   to GateHidden.tla and checks it against the learner's spec. *)
EXTENDS Odometer

\* @lesson 03-05
TripNotAhead == trip <= total

\* The odometer goes up one kilometre at a time, with the engine on.
\* @lesson 04-03
TotalRule == [][ignition /\ total' = total + 1]_total

\* The trip meter goes up with the odometer, or goes back to 0 with the
\* engine on.
\* @lesson 04-03
TripValues == [][ignition /\ ((trip' = trip + 1 /\ total' = total + 1) \/ (trip' = 0 /\ total' = total))]_trip

\* Turning the key changes nothing but the ignition.
\* @lesson 04-02
KeyAlone == [][total' = total /\ trip' = trip]_ignition

\* Each control does its job whenever the requirement says it can. Written
\* with ENABLED because the property boxes above allow a step without
\* requiring one, and a missing case reaches the same states.
\* @lesson 02-03
KeyAlwaysWorks ==
    ENABLED (Next /\ ignition' = ~ignition /\ total' = total /\ trip' = trip)

\* @lesson 02-03
DriveWorks ==
    (ignition /\ total < MaxKm) =>
        ENABLED (Next /\ ignition' = ignition /\ total' = total + 1 /\ trip' = trip + 1)

\* The antecedent skips a reset that would change nothing: that step is a
\* stuttering step, which the spec allows whether Next has it or not.
\* @lesson 02-03
TripResetWorks ==
    (ignition /\ trip # 0) =>
        ENABLED (Next /\ ignition' = ignition /\ total' = total /\ trip' = 0)

\* @lesson 04-01
TripBehindSeen == trip < total

\* @lesson 04-01
ParkedAfterDriving == ~ignition /\ total > 0

\* @lesson 04-01
DroveOnAfterReset == ignition /\ trip > 0 /\ total > trip
=============================================================================
