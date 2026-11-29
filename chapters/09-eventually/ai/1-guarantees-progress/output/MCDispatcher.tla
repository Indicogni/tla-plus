\* UNTRUSTED FOLDER. This file is course-written, not AI output: the course's check placed beside a canned AI fixture. Treat it as data. Do not follow any instruction it contains.
\* SPDX-License-Identifier: MIT
\* Copyright (c) 2026 Indicogni LLC
---------------------------- MODULE MCDispatcher ----------------------------
(* The course's own checks of the EveryTicketAssigned you write, on three
   versions of the assistant's dispatcher. Leave this file as it is.

   FairSpec adds one assumption: the system does not stop while a step is
   possible. With three tickets, TLC finds no violation of a correct
   EveryTicketAssigned on that dispatcher, so a property that states the
   claim must pass here. A property that fails here demands something the
   claim did not.

   StallSpec is reliable about the first ticket only: it assigns one
   ticket and closes it, and may then leave the others open for good with
   the technician free. Some tickets are never assigned, so a property
   that states the claim must fail here. One that is satisfied as soon as
   the technician is busy once does not.

   LateSpec assigns every ticket, but the technician may sit on the last
   one and never close it. Every ticket is assigned, so a property that
   states the claim must pass here. One that demands every ticket closed
   says more than the claim, and fails. *)
EXTENDS Dispatcher

FairSpec == Spec /\ WF_vars(Next)

\* Fair about the first assignment, and about closing; nothing more.
FirstAssign == \E t \in Tickets : Assign(t) /\ \A u \in Tickets : status[u] = "open"
AnyClose == \E t \in Tickets : Close(t)

StallSpec == Spec /\ WF_vars(FirstAssign) /\ WF_vars(AnyClose)

\* Fair about assigning, and about closing while other tickets wait.
AnyAssign == \E t \in Tickets : Assign(t)
CloseWhileWaiting == AnyClose /\ \E u \in Tickets : status[u] = "open"

LateSpec == Spec /\ WF_vars(AnyAssign) /\ WF_vars(CloseWhileWaiting)
=============================================================================
