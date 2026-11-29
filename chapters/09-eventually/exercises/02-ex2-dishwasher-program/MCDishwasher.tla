\* SPDX-License-Identifier: MIT
\* Copyright (c) 2026 Indicogni LLC
---------------------------- MODULE MCDishwasher ----------------------------
(* The course's own check of the two properties you write. Three broken
   programs here, and a fourth in MCRinseDishwasher.tla.

   The re-drying program reaches "done", then goes back to "dry", then to
   "done" again, for ever: it never comes to rest, so Finishes must fail
   there, although "done" comes round again and again. The program stuck
   in a wash cycle washes, drains and washes again, for ever, and never
   reaches "done": Finishes must fail there too. "Once done, always done"
   is true of it, because it never gets there. The program that skips
   drying goes from "wash" straight to "done", so WashLeadsToDry must fail
   there. Leave this file as it is. *)
EXTENDS Dishwasher

ReDry ==
    /\ stage = "done"
    /\ stage' = "dry"

RedryNext ==
    \/ Fill
    \/ Wash
    \/ Drain
    \/ Dry
    \/ ReDry

RedrySpec == Init /\ [][RedryNext]_vars /\ WF_vars(RedryNext)

WashAgain ==
    /\ stage = "drain"
    /\ stage' = "wash"

NeverNext ==
    \/ Fill
    \/ Wash
    \/ WashAgain

NeverSpec == Init /\ [][NeverNext]_vars /\ WF_vars(NeverNext)

SkipToDone ==
    /\ stage = "wash"
    /\ stage' = "done"

NoDryNext ==
    \/ Fill
    \/ SkipToDone
    \/ Finished

NoDrySpec == Init /\ [][NoDryNext]_vars /\ WF_vars(NoDryNext)

\* Witness for every broken program: it gets as far as washing.
Washing == stage = "wash"
=============================================================================
