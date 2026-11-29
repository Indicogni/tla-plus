\* SPDX-License-Identifier: MIT
\* Copyright (c) 2026 Indicogni LLC
---------------------------- MODULE GateHidden ----------------------------
(* Hidden checks for the Turnstile fixture gate. The engine copies this file to GateHidden.tla. *)
EXTENDS Turnstile

\* @lesson 90-01
NoFreeRide == passed <= paid

\* @lesson 90-01
AllThrough == passed = Limit
=============================================================================
