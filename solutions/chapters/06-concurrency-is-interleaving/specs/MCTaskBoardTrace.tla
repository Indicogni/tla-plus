\* SPDX-License-Identifier: MIT
\* Copyright (c) 2026 Indicogni LLC
--------------------------- MODULE MCTaskBoardTrace ---------------------------
(* A check on the course's prose, not a lesson model. Lesson 06-02 describes
   the shortest trace that breaks ClaimsHold in specs/TaskBoard.tla: both
   workers pick the same task before either claims it, then both claim, and
   in the third state the board is still empty while both workers sit at
   "claim" holding the same task. TLC breaks ties between equally short
   traces in its own way, so this module checks the description against
   every shortest violating run, not only the one TLC happens to print. *)
EXTENDS TaskBoard, TLC

\* A state that breaks ClaimsHold and is at most five levels from the start
\* (an initial state is at level 1), so the run to it has at most four
\* steps: as short as a violating run gets in this model. The witness checks
\* that such a state exists.
ShortestBreak == ~ClaimsHold /\ TLCGet("level") <= 5

\* What the prose says about the last state of any such run. Both workers
\* are at "work" with the same task t, which carries one of their names, and
\* nothing else on the board has an owner. Four steps that leave both
\* workers at "work" are one Pick and one Claim each, and a Pick of t is
\* impossible once t has an owner, so both picks came before either claim:
\* the third state is the one lesson 06-02 describes.
ShortestTraceShape ==
    ShortestBreak =>
        \E t \in Tasks :
            /\ \A w \in Workers : pc[w] = "work" /\ mine[w] = t
            /\ owner[t] \in Workers
            /\ \A u \in Tasks \ {t} : owner[u] = None
=============================================================================
