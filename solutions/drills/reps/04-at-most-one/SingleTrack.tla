\* SPDX-License-Identifier: MIT
\* Copyright (c) 2026 Indicogni LLC
----------------------------- MODULE SingleTrack -----------------------------
(* A single-track section of railway with a passing loop at each end. A driver
   looks down the line, sees it clear, and then drives onto it; the look and
   the move are two separate steps. It abstracts away signals, direction and
   timetables. *)
EXTENDS Naturals

CONSTANTS
    Trains  \* the trains; the cfgs use {t1, t2} or {t1, t2, t3}, model values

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

\* A weaker rule, for the course's third check: a driver drives on unless two
\* trains are already on the track. Two trains can still meet; three cannot.
\* SingleTrack.three.cfg runs this spec with three trains.
GoUnlessTwo(t) ==
    /\ ~\E u, v \in Trains : u # v /\ pos[u] = "track" /\ pos[v] = "track"
    /\ Go(t)

PairNext ==
    \/ \E t \in Trains : Look(t)
    \/ \E t \in Trains : GoUnlessTwo(t)
    \/ \E t \in Trains : Leave(t)

PairSpec == Init /\ [][PairNext]_vars

\* >>> GAP g1 (warm-up): at most one train is on the single track.
OneOnTrack ==
    \A a, b \in Trains : (pos[a] = "track" /\ pos[b] = "track") => a = b
\* <<< GAP g1

\* Witness: every train has passed through.
AllGone == \A t \in Trains : pos[t] = "gone"
=============================================================================
