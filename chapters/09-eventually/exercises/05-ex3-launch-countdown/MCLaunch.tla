\* SPDX-License-Identifier: MIT
\* Copyright (c) 2026 Indicogni LLC
------------------------------ MODULE MCLaunch ------------------------------
(* The course's own checks of your countdown. MCLaunch.safety.cfg and
   MCLaunch.live.cfg run your properties on your own Spec, whatever your
   cfgs name, and MCLaunch.safety.cfg adds three of the course's own: a
   held count is above zero, no more than MaxHolds holds are called, and
   the clock does not move while the count is held. The other four run broken countdowns built from your actions. In
   the first, the director may hold the count as often as they like, so
   the count can be held forever: EventuallyLaunched must fail there. In
   the second, the rocket may ignite at any count while the count runs,
   and then everything stops: NoEarlyLaunch must fail there. In the third, the igniter is missing, so the count reaches zero
   and nothing can happen: your Finished must not hide that from the
   deadlock check. In the fourth, the launch is scrubbed at zero: the
   count reaches zero, the rocket never ignites, and the system rests on
   the pad. EventuallyLaunched must fail there, which it does only if it
   is about the launch, not the clock. Leave this file as it is. *)
EXTENDS Launch

\* A hold with no limit, and no count of holds.
EndlessHold ==
    /\ ~holding
    /\ count > 0
    /\ holding' = TRUE
    /\ UNCHANGED << count, holds, launched >>

EndlessHoldNext ==
    \/ Tick
    \/ EndlessHold
    \/ Resume
    \/ Ignite
    \/ Finished

EndlessHoldSpec == Init /\ [][EndlessHoldNext]_vars /\ WF_vars(EndlessHoldNext)

\* Ignition at any count, as long as the count is running.
EarlyIgnite ==
    /\ ~launched
    /\ ~holding
    /\ launched' = TRUE
    /\ UNCHANGED << count, holding, holds >>

\* After the early ignition the clock and the director stop.
EarlyNext ==
    \/ ~launched /\ (Tick \/ Hold \/ Resume)
    \/ EarlyIgnite
    \/ Finished

EarlySpec == Init /\ [][EarlyNext]_vars /\ WF_vars(EarlyNext)

\* No igniter: at zero the countdown is stuck on the pad.
NoIgniteNext ==
    \/ Tick
    \/ Hold
    \/ Resume
    \/ Finished

NoIgniteSpec == Init /\ [][NoIgniteNext]_vars

\* Scrubbed at zero: no igniter, and the system rests on the pad.
Scrubbed ==
    /\ count = 0
    /\ ~launched
    /\ UNCHANGED vars

ScrubNext ==
    \/ Tick
    \/ Hold
    \/ Resume
    \/ Scrubbed

ScrubSpec == Init /\ [][ScrubNext]_vars /\ WF_vars(ScrubNext)

\* The course's own safety checks of your actions.
HeldAboveZero == holding => count > 0
HoldsWithinLimit == holds <= MaxHolds
ClockFrozenWhileHeld == [][holding => count' = count]_vars
=============================================================================
