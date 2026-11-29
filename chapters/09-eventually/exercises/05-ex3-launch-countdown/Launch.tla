\* SPDX-License-Identifier: MIT
\* Copyright (c) 2026 Indicogni LLC
------------------------------- MODULE Launch -------------------------------
(* A launch countdown. The clock counts down from Start to zero; the launch
   director may hold the count, a limited number of times; at zero the
   rocket ignites, and after that nothing else happens. It abstracts away
   the rocket, the weather, scrubs and real time. *)
EXTENDS Naturals

CONSTANTS
    Start,      \* where the count begins; the cfg uses 3
    MaxHolds    \* how many holds the director may call; the cfg uses 2

VARIABLES
    count,      \* ticks left on the clock
    holding,    \* TRUE while the count is held
    holds,      \* holds called so far
    launched    \* TRUE once the rocket has ignited

vars == << count, holding, holds, launched >>

\* >>> GAP g1 (stretch): what kind of value each of the four variables holds.
TypeOK == TRUE                               \* GAP
\* <<< GAP g1

\* >>> GAP g2 (stretch): the clock shows Start, nothing is held, no hold has been called, and the rocket is on the pad.
Init == FALSE                                \* GAP
\* <<< GAP g2

\* >>> GAP g3 (stretch): while the count is running and above zero, it goes down by one.
Tick == FALSE                                \* GAP
\* <<< GAP g3

\* >>> GAP g4 (stretch): the director holds a running count above zero, if fewer than MaxHolds holds have been called.
Hold == FALSE                                \* GAP
\* <<< GAP g4

\* >>> GAP g5 (stretch): a held count starts running again.
Resume == FALSE                              \* GAP
\* <<< GAP g5

\* >>> GAP g6 (stretch): at zero, the rocket ignites, once.
Ignite == FALSE                              \* GAP
\* <<< GAP g6

\* >>> GAP g7 (stretch): after the launch the system rests, and only then.
Finished == FALSE                            \* GAP
\* <<< GAP g7

Next ==
    \/ Tick
    \/ Hold
    \/ Resume
    \/ Ignite
    \/ Finished

\* >>> GAP g8 (stretch): the behaviors, plus the assumption that the countdown does not sit still while it can move.
Spec == Init /\ [][Next]_vars                \* GAP
\* <<< GAP g8

\* >>> GAP g9 (stretch): safety. The rocket never ignites before the count reaches zero.
NoEarlyLaunch == TRUE                        \* GAP
\* <<< GAP g9

\* >>> GAP g10 (stretch): liveness. The rocket ignites, sooner or later.
EventuallyLaunched == TRUE                   \* GAP
\* <<< GAP g10

\* Witnesses, supplied. Held twice and running again: the director used every
\* hold. Launched: the countdown did its job.
UsedEveryHold == holds = MaxHolds /\ ~holding
Launched == launched
=============================================================================
