\* SPDX-License-Identifier: MIT
\* Copyright (c) 2026 Indicogni LLC
--------------------------- MODULE MCAlternatingBit ---------------------------
(* The refinement check: AlternatingBit implements ReliableChannel. The
   abstract queue is not a variable of the protocol. It is computed: the
   sender's current message is "in the channel" exactly while the sender
   still waits and the receiver still expects its bit. *)
EXTENDS AlternatingBit

Pending == IF busy /\ rbit = sbit THEN << Input[sent] >> ELSE << >>

Chan == INSTANCE ReliableChannel WITH q <- Pending

ChanInit == Chan!Init
ChanStep == [][Chan!Next]_Chan!vars
ChanLiveness == Chan!Liveness

\* Witness on the shadow: the abstract channel delivers everything.
ShadowDone == Chan!AllDelivered

\* A broken receiver for the course's second check of your Fairness: it takes
\* each message off the data channel and neither delivers nor acks it.
\* MCAlternatingBit.deaf.cfg puts it in place of RcvData, in Next and in your
\* Fairness alike. No fairness on the receiver makes that protocol deliver,
\* so ChanLiveness must fail there; a Fairness that assumes delivery, or an
\* ack, outright excludes every behavior that fails, and passes.
DeafRcvData ==
    /\ dataCh # << >>
    /\ dataCh' = Tail(dataCh)
    /\ UNCHANGED << sent, busy, sbit, rbit, out, ackCh >>
=============================================================================
