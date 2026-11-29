\* SPDX-License-Identifier: MIT
\* Copyright (c) 2026 Indicogni LLC
------------------------- MODULE MCDepositLinkGrader -------------------------
(* The course's check of your Credit, with three top-ups. A top-up the ledger
   has not credited yet can always be credited when it arrives, whatever else
   has been sent or credited. A ledger that reads the app's sent, or that
   credits only the newest top-up in flight, can strand an older one while
   AllCredited is still reached along another order. Leave this file as it
   is. *)
EXTENDS DepositLink

\* In every state, each top-up in flight and not yet credited can be credited
\* next.
CanCreditNew == \A d \in msgs : credits[d] = 0 => ENABLED Credit(d)
=============================================================================
