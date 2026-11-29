\* SPDX-License-Identifier: MIT
\* Copyright (c) 2026 Indicogni LLC
------------------------------ MODULE MCNoDedup ------------------------------
(* Runs the owner's CreditOnce, text unchanged, on mutant NoDedup. INSTANCE
   substitutes the mutant's constant and variables, which have the same
   names as the reference's. *)
EXTENDS NoDedup

Owner == INSTANCE PaidWebhookProps

CreditOnce == Owner!CreditOnce
=============================================================================
