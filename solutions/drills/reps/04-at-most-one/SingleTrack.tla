\* SPDX-License-Identifier: MIT
\* Copyright (c) 2026 Indicogni LLC
----------------------------- MODULE SingleTrack -----------------------------
(* A single-track section of railway with a passing loop at each end. A driver
   looks down the line, sees it clear, and then drives onto it; the look and
   the move are two separate steps. It abstracts away signals, direction and
   timetables. *)
EXTENDS Naturals

CONSTANTS
    Trains  \* the trains; the cfg uses {t1, t2}, model values

VARIABLES
    pos     \* pos[t]: "waiting", "clear" (has looked), "track" or "gone"

vars == << pos >>

TypeOK == pos \in [Trains -> {"waiting", "clear", "track", "gone"}]

Init == pos = [t \in Trains |-> "waiting"]

Look(t) ==
    /\ pos[t] = "waiting"
    /\ \A u \in Trains : pos[u] # "track"
    /\ pos' = [pos EXCEPT ![t] = "clear"]

Go(t) ==
    /\ pos[t] = "clear"
    /\ pos' = [pos EXCEPT ![t] = "track"]

Leave(t) ==
    /\ pos[t] = "track"
    /\ pos' = [pos EXCEPT ![t] = "gone"]

Next ==
    \/ \E t \in Trains : Look(t)
    \/ \E t \in Trains : Go(t)
    \/ \E t \in Trains : Leave(t)

Spec == Init /\ [][Next]_vars

\* The rule that fixes it: a driver who has looked looks again, and drives on
\* only if the track is still clear. SingleTrack.grader.cfg runs this spec.
GoIfClear(t) ==
    /\ \A u \in Trains : pos[u] # "track"
    /\ Go(t)

SafeNext ==
    \/ \E t \in Trains : Look(t)
    \/ \E t \in Trains : GoIfClear(t)
    \/ \E t \in Trains : Leave(t)

SafeSpec == Init /\ [][SafeNext]_vars

\* >>> GAP g1 (warm-up): at most one train is on the single track.
OneOnTrack ==
    \A a, b \in Trains : (pos[a] = "track" /\ pos[b] = "track") => a = b
\* <<< GAP g1

\* Witness: every train has passed through.
AllGone == \A t \in Trains : pos[t] = "gone"
=============================================================================
