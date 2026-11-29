\* SPDX-License-Identifier: MIT
\* Copyright (c) 2026 Indicogni LLC
------------------------------- MODULE MCGiftCard -------------------------------
(* The course's check of your NoOverdraft on a card service that checks and
   debits in one step. That card is never overdrawn, so a NoOverdraft that
   states the owner's sentence must pass here. Leave this file and
   MCGiftCard.cfg as they are. *)
EXTENDS GiftCardProps

Buy(t) ==
    /\ pc[t] = "idle"
    /\ balance >= 1
    /\ balance' = balance - 1
    /\ pc' = [pc EXCEPT ![t] = "done"]

AtomicNext ==
    \/ \E t \in Tills : Buy(t)
    \/ \E t \in Tills : Decline(t)
    \/ AllDone

AtomicSpec == Init /\ [][AtomicNext]_vars
=============================================================================
