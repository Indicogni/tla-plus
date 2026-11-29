\* SPDX-License-Identifier: MIT
\* Copyright (c) 2026 Indicogni LLC
------------------------- MODULE ScoreboardNoFilter --------------------------
(* The solution's Scoreboard with the filter score' <= 5 deleted. Kept to
   check the claim that the score then reaches 6 and TypeOK fails. *)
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
    /\ score' = score + 1
\* <<< GAP g1

ClearBoard ==
    /\ score = 5
    /\ score' = 0

Next ==
    \/ Point
    \/ ClearBoard

Spec == Init /\ [][Next]_vars

\* Witness: a finished game.
GameOver == score = 5
=============================================================================
