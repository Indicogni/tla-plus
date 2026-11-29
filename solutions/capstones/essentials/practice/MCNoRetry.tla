\* SPDX-License-Identifier: MIT
\* Copyright (c) 2026 Indicogni LLC
------------------------------ MODULE MCNoRetry ------------------------------
(* Runs the owner's properties, text unchanged, on mutant NoRetry. The
   mutant only removes steps, so every state it reaches is one the reference
   reaches too, and an invariant that holds on the reference holds here. No
   safety property can notice it: nothing wrong ever happens, something
   right fails to. *)
EXTENDS NoRetry

Owner == INSTANCE PaidWebhookProps

CreditOnce == Owner!CreditOnce
AckedMeansCredited == Owner!AckedMeansCredited
EveryPaidCredited == Owner!EveryPaidCredited
=============================================================================
