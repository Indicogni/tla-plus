\* SPDX-License-Identifier: MIT
\* Copyright (c) 2026 Indicogni LLC
----------------------------- MODULE MCSeatChart ----------------------------
(* The course's own checks of your TypeOK. Each spec starts from one
   badly typed chart and stays there, and your TypeOK must be violated by
   it. ProbeSpec starts from the teammate's old chart, a function of the
   seats alone: a TypeOK that holds there does not say what the chart's
   domain is. RangeProbeSpec starts from a chart over Shows \X Seats with a
   seat's name in every entry, where a guest or Free belongs: a TypeOK that
   holds there does not say what the chart's values are. Leave this file as
   it is. *)
EXTENDS SeatChart

ProbeInit == seat = [s \in Seats |-> Free]

ProbeSpec == ProbeInit /\ [][UNCHANGED vars]_vars

RangeProbeInit == seat = [x \in Shows \X Seats |-> CHOOSE s \in Seats : TRUE]

RangeProbeSpec == RangeProbeInit /\ [][UNCHANGED vars]_vars
=============================================================================
