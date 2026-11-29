\* SPDX-License-Identifier: MIT
\* Copyright (c) 2026 Indicogni LLC
----------------------------- MODULE MCTaskBoard -----------------------------
(* The course's own check of your Finished. One worker is stubborn: it never
   gives up, so once the board is full it stands at "pick" forever while the
   other worker goes home. That is a real stuck state, and TLC must still
   report it as a deadlock with your Finished in the spec. A Finished that
   hides it would hide real deadlocks in any spec. Leave this file as it is. *)
EXTENDS TaskBoard

\* The worker that never gives up. CHOOSE picks one, always the same one.
Stubborn == CHOOSE w \in Workers : TRUE

\* Everyone but the stubborn worker may still give up.
PoliteGiveUp(w) ==
    /\ w # Stubborn
    /\ GiveUp(w)

StubbornNext ==
    \/ \E w \in Workers :
        \/ Pick(w)
        \/ PoliteGiveUp(w)
        \/ Claim(w)
        \/ Finish(w)
    \/ Finished

StubbornSpec == Init /\ [][StubbornNext]_vars
=============================================================================
