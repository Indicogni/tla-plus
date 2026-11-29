\* SPDX-License-Identifier: MIT
\* Copyright (c) 2026 Indicogni LLC
-------------------------- MODULE MCWornGarageDoor --------------------------
(* The course's second check of OpensWhenPressed. This door opens once;
   after that its motor never starts again, so the next press is never
   answered. That breaks "every press opens the door", so your
   OpensWhenPressed must fail here too. The check needs one more variable,
   worn, which records whether the motor has run before. Leave this file as
   it is. *)
EXTENDS GarageDoor

VARIABLE worn

wornVars == << door, pressed, worn >>

WornInit ==
    /\ Init
    /\ worn = FALSE

WornPress ==
    /\ Press
    /\ UNCHANGED worn

WornStart ==
    /\ StartMotor
    /\ ~worn
    /\ worn' = TRUE

WornOpened ==
    /\ Opened
    /\ UNCHANGED worn

WornClose ==
    /\ AutoClose
    /\ UNCHANGED worn

WornNext ==
    \/ WornPress
    \/ WornStart
    \/ WornOpened
    \/ WornClose

WornSpec == WornInit /\ [][WornNext]_wornVars /\ WF_wornVars(WornNext)
=============================================================================
