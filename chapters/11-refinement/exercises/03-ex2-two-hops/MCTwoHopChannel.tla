\* SPDX-License-Identifier: MIT
\* Copyright (c) 2026 Indicogni LLC
--------------------------- MODULE MCTwoHopChannel ---------------------------
(* The refinement check: TwoHopChannel implements ReliableChannel. sent and
   out exist in both modules and are substituted by name; the abstract queue
   q has no counterpart, so you compute it. *)
EXTENDS TwoHopChannel

\* A slot as a sequence of zero or one messages.
Opt(slot) == IF slot = None THEN << >> ELSE << slot >>

\* >>> GAP g1 (core): the messages handed over and not yet delivered, oldest first.
Pending == << >>                             \* GAP
\* <<< GAP g1

Chan == INSTANCE ReliableChannel WITH q <- Pending

ChanInit == Chan!Init
ChanStep == [][Chan!Next]_Chan!vars

\* Witness on the shadow: the abstract channel delivers everything.
ShadowDone == Chan!AllDelivered
=============================================================================
