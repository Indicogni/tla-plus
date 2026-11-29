\* SPDX-License-Identifier: MIT
\* Copyright (c) 2026 Indicogni LLC
------------------------- MODULE MCRinseDishwasher -------------------------
(* The course's fourth check of WashLeadsToDry. This program runs the whole
   cycle once, fill, wash, drain, dry, and then adds a second wash: it
   washes again, drains, and stops wet. It dries after its first wash and
   never after its second, so WashLeadsToDry must fail here. The check
   needs one more variable, rinsed, which records whether the second wash
   has started. Leave this file as it is. *)
EXTENDS Dishwasher

VARIABLE rinsed

rinseVars == << stage, rinsed >>

RinseInit ==
    /\ Init
    /\ rinsed = FALSE

RinseFill ==
    /\ Fill
    /\ UNCHANGED rinsed

RinseWash ==
    /\ Wash
    /\ UNCHANGED rinsed

\* The first drain goes on to drying.
FirstDrain ==
    /\ Drain
    /\ ~rinsed
    /\ UNCHANGED rinsed

\* After drying, a second wash instead of "done".
SecondWash ==
    /\ stage = "dry"
    /\ ~rinsed
    /\ stage' = "wash"
    /\ rinsed' = TRUE

\* The second drain goes straight to "done".
LastDrain ==
    /\ stage = "drain"
    /\ rinsed
    /\ stage' = "done"
    /\ UNCHANGED rinsed

RinseFinished ==
    /\ Finished
    /\ UNCHANGED rinsed

RinseNext ==
    \/ RinseFill
    \/ RinseWash
    \/ FirstDrain
    \/ SecondWash
    \/ LastDrain
    \/ RinseFinished

RinseSpec == RinseInit /\ [][RinseNext]_rinseVars /\ WF_rinseVars(RinseNext)

\* Witness: the second wash has started.
WashingAgain == stage = "wash" /\ rinsed
=============================================================================
