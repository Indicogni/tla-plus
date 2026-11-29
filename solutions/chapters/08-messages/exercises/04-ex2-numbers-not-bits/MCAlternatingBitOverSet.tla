\* SPDX-License-Identifier: MIT
\* Copyright (c) 2026 Indicogni LLC
------------------------ MODULE MCAlternatingBitOverSet ------------------------
(* Course-written evidence for the hints and CONCEPTS.md: only the receiver
   repaired. It acknowledges message numbers, but the sender still compares
   acknowledgements with its bit, so it never moves past message 1:
   StuckOnFirst holds in every reachable state, and message 1 is delivered. *)
EXTENDS AlternatingBitOverSet

OldGetAck(b) ==
    /\ b \in ackNet
    /\ IF b = sbit /\ next <= N
          THEN /\ next' = next + 1
               /\ sbit' = 1 - sbit
          ELSE UNCHANGED << next, sbit >>
    /\ UNCHANGED << rbit, delivered, dataNet, ackNet >>

HalfNext ==
    \/ Send
    \/ \E m \in (1..N) \X Bits : Receive(m)
    \/ \E b \in 0..N : OldGetAck(b)

HalfSpec == Init /\ [][HalfNext]_vars

StuckOnFirst == next = 1
FirstDelivered == Len(delivered) = 1
=============================================================================
