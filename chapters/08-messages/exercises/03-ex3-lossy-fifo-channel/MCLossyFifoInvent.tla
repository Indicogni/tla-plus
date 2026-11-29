\* SPDX-License-Identifier: MIT
\* Copyright (c) 2026 Indicogni LLC
-------------------------- MODULE MCLossyFifoInvent --------------------------
(* The course's check of your OnlySent. Your channel, plus a faulty receiver
   that records the next message before the sender has sent it. The number
   it records is a real message number, between 1 and N, but it was never
   sent. An OnlySent that says what the requirement says must fail here.
   Leave this file as it is. *)
EXTENDS LossyFifo

\* The receiver records message sent + 1, which is still unsent. It invents
\* each number at most once, which keeps the model finite.
Invent ==
    /\ sent < N
    /\ \A i \in 1..Len(got) : got[i] # sent + 1
    /\ got' = Append(got, sent + 1)
    /\ UNCHANGED << sent, chan, dups >>

InventSpec == Init /\ [][Next \/ Invent]_vars
=============================================================================
