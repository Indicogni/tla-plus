\* SPDX-License-Identifier: MIT
\* Copyright (c) 2026 Indicogni LLC
--------------------------- MODULE MCToolChannel ---------------------------
(* The course's check that your Spec still allows loss. A witness is only a
   reachable state, found from Init and Next. A property with <> is checked
   against the behaviors that satisfy your Spec, fairness included, so this
   one must be violated: some fair behavior loses a message and still ends
   answered. A Spec that also assumes the network stops losing, such as one
   ending in /\ <>[](~lost), allows no such behavior and passes here, which
   misses the goal. Leave this file as it is. *)
EXTENDS ToolChannel

NoFairAnswerAfterLoss == <>[](~AnsweredAfterLoss)
=============================================================================
