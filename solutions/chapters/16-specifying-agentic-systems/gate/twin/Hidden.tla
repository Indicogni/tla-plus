\* SPDX-License-Identifier: MIT
\* Copyright (c) 2026 Indicogni LLC
------------------------------ MODULE GateHidden ------------------------------
(* Hidden checks for gate 16, twin (ticket bot). The engine copies this file to
   GateHidden.tla and checks it against the learner's spec. *)
EXTENDS TicketAgent

\* @lesson 16-03
AtMostOneTicket == tickets <= 1

\* @lesson 16-02
NoUnsignedTicket == tickets > 0 => signedOff

\* @lesson 16-02
TriesWithinLimit == tries <= MaxTries

\* @lesson 16-01
EventuallySettled == <>(bot \in {"done", "escalated"})

\* @lesson 16-03
TicketAfterRestart == bot = "done" /\ tickets = 1 /\ restarts = MaxRestarts

\* @lesson 16-03
TicketOnRetry == bot = "done" /\ tickets = 1 /\ tries = MaxTries

\* @lesson 16-01
EscalatedSeen == bot = "escalated" /\ tries = MaxTries

\* @lesson 16-02
StoodDownUnsigned == bot = "escalated" /\ ~signedOff
=============================================================================
