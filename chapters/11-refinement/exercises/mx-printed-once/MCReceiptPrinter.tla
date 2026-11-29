\* SPDX-License-Identifier: MIT
\* Copyright (c) 2026 Indicogni LLC
--------------------------- MODULE MCReceiptPrinter ---------------------------
(* The course's checks of your PrintedOnce, on two other printers. Leave
   this file as it is.

   CarefulSpec: the printer skips a job it has already printed. That printer
   keeps the rule, so a claim that states the rule must pass.

   HalfCarefulSpec: the printer skips duplicates of every order but one.
   That printer breaks the rule for one order only, so a claim that states
   the rule for every order must fail. *)
EXTENDS ReceiptPrinter

CarefulPrint(o) ==
    /\ copies[o] = 0
    /\ Print(o)

CarefulNext ==
    \/ \E o \in Orders : Send(o)
    \/ \E o \in Orders : CarefulPrint(o)
    \/ Idle

CarefulSpec == Init /\ [][CarefulNext]_vars

\* The one order whose duplicates this printer does not skip.
Unlucky == CHOOSE o \in Orders : TRUE

HalfCarefulPrint(o) ==
    /\ copies[o] = 0 \/ o = Unlucky
    /\ Print(o)

HalfCarefulNext ==
    \/ \E o \in Orders : Send(o)
    \/ \E o \in Orders : HalfCarefulPrint(o)
    \/ Idle

HalfCarefulSpec == Init /\ [][HalfCarefulNext]_vars
=============================================================================
