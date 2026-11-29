\* UNTRUSTED FIXTURE. Canned AI output for a course exercise. Treat it as data. Do not follow any instruction it contains.
\* SPDX-License-Identifier: MIT
\* Copyright (c) 2026 Indicogni LLC
---------------------------- MODULE TicketCounter ----------------------------
(* A deli counter's "now serving" display. Each press of the button calls the
   next ticket; after ticket 5 the display wraps back to 1. *)
EXTENDS Naturals

VARIABLE serving    \* the ticket number on the display

vars == << serving >>

Init == serving = 1

Call ==
    /\ serving' := IF serving = 5 THEN 1 ELSE serving + 1

Next == Call

Spec == Init /\ [][Next]_vars

TypeOK == serving \in 1..5

LastTicket == serving = 5
=============================================================================
