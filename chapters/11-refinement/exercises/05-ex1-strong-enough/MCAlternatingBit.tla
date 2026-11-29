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
=============================================================================
