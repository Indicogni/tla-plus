\* SPDX-License-Identifier: MIT
\* Copyright (c) 2026 Indicogni LLC
--------------------------- MODULE MCReceiptPrinter ---------------------------
(* The course's checks of your PrintedOnce, on two other printers. Leave
   this file as it is.

   CarefulSpec: the printer skips a job it has already printed. That printer
   keeps the rule, so a claim that states the rule must pass.

   HalfCarefulSpec and OtherHalfCarefulSpec: the printer skips duplicates
   of every order but one, a different one in each. That printer breaks the
   rule for one order only, so a claim that states the rule for every order
   must fail on both, and a claim about one order passes on one of them. *)
EXTENDS ReceiptPrinter

CarefulPrint(o) ==
    /\ copies[o] = 0
    /\ Print(o)

CarefulNext ==
    \/ \E o \in Orders : Send(o)
    \/ \E o \in Orders : CarefulPrint(o)
    \/ Idle

CarefulSpec == Init /\ [][CarefulNext]_vars

\* The order whose duplicates this printer does not skip, in each variant.
Unlucky == CHOOSE o \in Orders : TRUE
OtherUnlucky == CHOOSE o \in Orders : o # Unlucky

HalfCarefulPrint(o, u) ==
    /\ copies[o] = 0 \/ o = u
    /\ Print(o)

HalfCarefulNext(u) ==
    \/ \E o \in Orders : Send(o)
    \/ \E o \in Orders : HalfCarefulPrint(o, u)
    \/ Idle

HalfCarefulSpec == Init /\ [][HalfCarefulNext(Unlucky)]_vars

OtherHalfCarefulSpec == Init /\ [][HalfCarefulNext(OtherUnlucky)]_vars
=============================================================================
