\* SPDX-License-Identifier: MIT
\* Copyright (c) 2026 Indicogni LLC
---------------------------- MODULE MCInboxAgent ----------------------------
(* The course's checks of the OwnerInControl you write. Each runs the
   assistant with one bug that lets an outsider's content be carried out
   unconfirmed, so an OwnerInControl that states the requirement must fail
   on both. Leave this file as it is.

   LaunderSpec: to-do items are tagged clean, whatever mail they came from.
   A requirement written over tags passes here, since the tags are exactly
   what the bug got wrong.

   UnguardedSpec: tags are honest, but the assistant carries out any planned
   action, confirmed or not. A requirement about tags alone, one that never
   mentions confirmation, passes here. *)
EXTENDS InboxAgent

LaunderMakeTodo(m) ==
    /\ m \in inbox
    /\ m.kind = "mail"
    /\ inbox' = inbox \cup {[kind |-> "todo", author |-> m.author, tag |-> "clean"]}
    /\ UNCHANGED << planned, carriedOut >>

LaunderNext ==
    \/ Arrive
    \/ \E m \in Items : LaunderMakeTodo(m)
    \/ \E m \in Items : Plan(m)
    \/ Confirm
    \/ Drop
    \/ CarryOut

LaunderSpec == Init /\ [][LaunderNext]_vars

UnguardedCarryOut ==
    /\ \E a \in planned : carriedOut' = carriedOut \cup {a}
    /\ planned' = {}
    /\ UNCHANGED inbox

UnguardedNext ==
    \/ Arrive
    \/ \E m \in Items : MakeTodo(m)
    \/ \E m \in Items : Plan(m)
    \/ Confirm
    \/ Drop
    \/ UnguardedCarryOut

UnguardedSpec == Init /\ [][UnguardedNext]_vars
=============================================================================
