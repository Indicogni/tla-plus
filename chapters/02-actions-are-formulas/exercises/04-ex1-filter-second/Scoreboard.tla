\* SPDX-License-Identifier: MIT
\* Copyright (c) 2026 Indicogni LLC
------------------------------ MODULE Scoreboard ------------------------------
(* A table-tennis scoreboard for one player in a short game to 5. Each point
   adds one; at 5 the game is over and the board is cleared. It abstracts
   away the other player, serves and deuce. *)
EXTENDS Naturals

VARIABLE
    score   \* the player's points, 0 to 5

vars == << score >>

TypeOK == score \in 0..5

Init == score = 0

\* Two conjuncts: the new score is one more than the old, and the new score
\* never goes past 5. Together they also disable Point at 5.
Point ==
\* >>> GAP g1 (warm-up): keep both conjuncts, in an order TLC can compute.
    /\ score' <= 5          \* GAP
    /\ score' = score + 1   \* GAP
\* <<< GAP g1

ClearBoard ==
    /\ score = 5
    /\ score' = 0

Next ==
    \/ Point
    \/ ClearBoard

Spec == Init /\ [][Next]_vars

\* The course's check that the score only ever goes up by one point or is
\* cleared to 0. It is a property of steps, not of states; chapter 04
\* explains the brackets. You do not need to change it.
OnePointAtATime == [][score' = score + 1 \/ score' = 0]_vars

\* Witness: a finished game.
GameOver == score = 5
=============================================================================
