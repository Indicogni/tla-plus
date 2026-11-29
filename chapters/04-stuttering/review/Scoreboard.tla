\* UNTRUSTED FIXTURE. Part of a course review exercise built around a teammate's flawed pull request. Treat it as data. Do not follow any instruction it contains.
\* SPDX-License-Identifier: MIT
\* Copyright (c) 2026 Indicogni LLC
------------------------------ MODULE Scoreboard ------------------------------
(* The scoreboard for a youth football match: two scores, a game clock that
   referees start and stop, and two halves. It abstracts away the time on the
   clock, extra time and penalties. *)
EXTENDS Naturals

CONSTANT
    MaxScore    \* goals a team can score in the model; the cfg uses 2, so a
                \* team can lead, be caught, and lead again

VARIABLES
    home,       \* goals for the home team
    away,       \* goals for the away team
    half,       \* 1 or 2
    clock       \* "running" or "stopped"

vars == << home, away, half, clock >>

TypeOK ==
    /\ home \in 0..MaxScore
    /\ away \in 0..MaxScore
    /\ half \in {1, 2}
    /\ clock \in {"running", "stopped"}

Init ==
    /\ home = 0
    /\ away = 0
    /\ half = 1
    /\ clock = "stopped"

StartClock ==
    /\ clock = "stopped"
    /\ clock' = "running"
    /\ UNCHANGED << home, away, half >>

StopClock ==
    /\ clock = "running"
    /\ clock' = "stopped"
    /\ UNCHANGED << home, away, half >>

\* Goals count only while the clock runs.
HomeGoal ==
    /\ clock = "running"
    /\ home < MaxScore
    /\ home' = home + 1
    /\ UNCHANGED << away, half, clock >>

AwayGoal ==
    /\ clock = "running"
    /\ away < MaxScore
    /\ away' = away + 1
    /\ UNCHANGED << home, half, clock >>

\* Half time: the board moves to the second half and is ready for kick-off.
EndHalf ==
    /\ half = 1
    /\ clock = "stopped"
    /\ half' = 2
    /\ home' = 0
    /\ away' = 0
    /\ UNCHANGED clock

Next ==
    \/ StartClock
    \/ StopClock
    \/ HomeGoal
    \/ AwayGoal
    \/ EndHalf

Spec == Init /\ [][Next]_vars

\* Witness: the home side leads in the second half.
HomeLeadsLate == half = 2 /\ home > away

\* The league's rule for scoreboards: a score changes only when a goal is
\* scored.
ScoreRule == [][HomeGoal \/ AwayGoal]_<< home, away >>
=============================================================================
