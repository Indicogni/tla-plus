\* SPDX-License-Identifier: MIT
\* Copyright (c) 2026 Indicogni LLC
------------------------------ MODULE GateHidden ------------------------------
(* Hidden checks for gate 16 (email agent). The engine copies this file to
   GateHidden.tla and checks it against the learner's spec. *)
EXTENDS EmailAgent

\* @lesson 16-03
AtMostOneEmail == delivered <= 1

\* @lesson 16-02
NoUnapprovedEmail == delivered > 0 => approved

\* @lesson 16-02
AttemptsWithinLimit == attempts <= MaxAttempts

\* @lesson 16-01
EventuallySettled == <>(agent \in {"done", "gaveup"})

\* @lesson 16-03
DeliveredAfterCrash == agent = "done" /\ delivered = 1 /\ crashes = MaxCrashes

\* @lesson 16-03
DeliveredOnRetry == agent = "done" /\ delivered = 1 /\ attempts = MaxAttempts

\* @lesson 16-01
GaveUpSeen == agent = "gaveup" /\ attempts = MaxAttempts

\* @lesson 16-02
AbandonedUnapproved == agent = "gaveup" /\ ~approved
=============================================================================
