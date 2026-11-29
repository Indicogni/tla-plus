\* SPDX-License-Identifier: MIT
\* Copyright (c) 2026 Indicogni LLC
------------------------------ MODULE InFlightABP ------------------------------
(* The alternating bit refinement with a tempting wrong mapping: the abstract
   queue is "the messages in flight", read straight off the data channel. It
   differs from MCAlternatingBit in one marked line. *)
EXTENDS AlternatingBit

Pending == [i \in 1..Len(dataCh) |-> dataCh[i][2]]      \* <- the only change

Chan == INSTANCE ReliableChannel WITH q <- Pending

ChanInit == Chan!Init
ChanStep == [][Chan!Next]_Chan!vars
ChanLiveness == Chan!Liveness

ShadowDone == Chan!AllDelivered
=============================================================================
