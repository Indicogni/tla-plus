\* SPDX-License-Identifier: MIT
\* Copyright (c) 2026 Indicogni LLC
------------------------------ MODULE GateHidden ------------------------------
(* Hidden checks for gate 10 (printer arbitration). The engine copies this
   file to GateHidden.tla and checks it against the learner's spec. *)
EXTENDS PrinterArbiter

\* @lesson 10-04
PrintsInTurn == printing # 0 => printing = turn

\* @lesson 10-04
NotQueuedWhilePrinting == printing # 0 => printing \notin waiting

\* @lesson 10-05
PrintsOnlyOnline == printing # 0 => online

\* @lesson 10-03
EveryJobPrints == \A c \in Clients : (c \in waiting) ~> (printing = c)

\* @lesson 10-02
PrinterFreesUp == (printing # 0) ~> (printing = 0)

\* @lesson 10-01
FullHouseSeen == printing # 0 /\ waiting = Clients \ {printing}

\* @lesson 10-03
TurnOnIdleDesk == printing = 0 /\ waiting # {} /\ turn \notin waiting

\* @lesson 10-01
LastDeskPrints == printing = N

\* @lesson 10-03
OfflineAtAJob == printing = 0 /\ ~online /\ turn \in waiting
=============================================================================
