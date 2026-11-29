\* SPDX-License-Identifier: MIT
\* Copyright (c) 2026 Indicogni LLC
---------------------------- MODULE GateHidden ----------------------------
(* Hidden checks for the Ferry fixture gate. The engine copies this file to GateHidden.tla. *)
EXTENDS Ferry

\* @lesson 90-01
NoFreeRide == boarded <= tickets

\* @lesson 90-01
AllThrough == boarded = Seats
=============================================================================
