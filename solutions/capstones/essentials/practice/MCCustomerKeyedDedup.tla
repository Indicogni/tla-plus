\* SPDX-License-Identifier: MIT
\* Copyright (c) 2026 Indicogni LLC
------------------------------ MODULE MCCustomerKeyedDedup ---------------------
(* Runs the owner's properties, text unchanged, on mutant
   CustomerKeyedDedup. Among the safety properties, CreditOnce alone passes
   on it (the .creditonce cfg): a mutant that credits too little never
   credits twice. The liveness property catches it too (the .live cfg). *)
EXTENDS CustomerKeyedDedup

Owner == INSTANCE PaidWebhookProps

AckedMeansCredited == Owner!AckedMeansCredited
CreditOnce == Owner!CreditOnce
EveryPaidCredited == Owner!EveryPaidCredited

\* The owner's BothSettled needs each order credited, which this mutant never
\* does for both. For the .creditonce cfg, a witness that needs only the
\* acknowledgements: both orders handled and the provider told so.
AllAcked == acked = Orders
=============================================================================
