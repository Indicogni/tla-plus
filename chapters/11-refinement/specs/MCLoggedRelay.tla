\* SPDX-License-Identifier: MIT
\* Copyright (c) 2026 Indicogni LLC
----------------------------- MODULE MCLoggedRelay -----------------------------
(* Two refinement checks of LoggedRelay against ReliableChannel.

   Chan writes a mapping only for q and lets INSTANCE substitute sent and out
   by name. The protocol's out is the relay's log, so Chan judges the relay
   and never looks at the receiver.

   ChanGot says what the intent means: out is what the receiver delivered,
   got, and q is every message handed over and not yet delivered, oldest
   first: what the relay logged beyond the first Len(got) entries, then the
   message still in the outbox. *)
EXTENDS LoggedRelay

Opt(slot) == IF slot = None THEN << >> ELSE << slot >>

Chan == INSTANCE ReliableChannel WITH q <- Opt(outbox)

ChanInit == Chan!Init
ChanStep == [][Chan!Next]_Chan!vars
ShadowDone == Chan!AllDelivered

ChanGot == INSTANCE ReliableChannel
               WITH q <- SubSeq(out, Len(got) + 1, Len(out)) \o Opt(outbox),
                    out <- got

GotInit == ChanGot!Init
GotStep == [][ChanGot!Next]_ChanGot!vars
=============================================================================
