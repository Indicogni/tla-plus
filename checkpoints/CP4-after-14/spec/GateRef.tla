\* SPDX-License-Identifier: MIT
\* Copyright (c) 2026 Indicogni LLC
-------------------------------- MODULE GateRef --------------------------------
(* Saving as the product sheet describes it: each editor's document is sent,
   then stored, then confirmed, one step at a time and in that order. No
   network, no memory, no crashes. This file is supplied: do not change it. *)

CONSTANT Clients    \* the editors, the same set as the service's

VARIABLE doc        \* each document: "editing", "sent", "stored" or "confirmed"

Init == doc = [c \in Clients |-> "editing"]

Send(c) ==
    /\ doc[c] = "editing"
    /\ doc' = [doc EXCEPT ![c] = "sent"]

Store(c) ==
    /\ doc[c] = "sent"
    /\ doc' = [doc EXCEPT ![c] = "stored"]

Confirm(c) ==
    /\ doc[c] = "stored"
    /\ doc' = [doc EXCEPT ![c] = "confirmed"]

Next == \E c \in Clients : Send(c) \/ Store(c) \/ Confirm(c)

Spec == Init /\ [][Next]_doc

\* The sheet's promise: a document that was sent is confirmed sooner or later.
Liveness == \A c \in Clients : (doc[c] \in {"sent", "stored"}) ~> (doc[c] = "confirmed")
=============================================================================
