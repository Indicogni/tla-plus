\* SPDX-License-Identifier: MIT
\* Copyright (c) 2026 Indicogni LLC
------------------------------ MODULE MCShortcuts ------------------------------
(* Two shortcuts a teammate proposed for the bike dock, added to your Next.
   Each one keeps every bike counted and the sign honest, so Safety has
   nothing to object to. The operator turned both down anyway: bikes move one
   at a time. Your OneAtATime has to say so, and each cfg here expects it to
   be violated. Do not edit this module. *)
EXTENDS BikeDockProps

\* The mechanic's trolley holds two bikes, so Repair docks two at once.
TrolleyRepair ==
    /\ shed >= 2
    /\ docked + 2 <= Slots
    /\ shed' = shed - 2
    /\ docked' = docked + 2
    /\ sign' = "bikes"
    /\ UNCHANGED riding

\* Two friends rent together: two bikes leave the dock in one step.
GroupRent ==
    /\ docked >= 2
    /\ docked' = docked - 2
    /\ riding' = riding + 2
    /\ sign' = IF docked' > 0 THEN "bikes" ELSE "empty"
    /\ UNCHANGED shed

TrolleySpec == Init /\ [][Next \/ TrolleyRepair]_vars

GroupSpec == Init /\ [][Next \/ GroupRent]_vars
=============================================================================
