\* SPDX-License-Identifier: MIT
\* Copyright (c) 2026 Indicogni LLC
------------------------------ MODULE MCClaimReal ------------------------------
(* Replays Claim on Garage, one step per record. If a step is not possible,
   TLC reports a deadlock where the claim gets stuck. If every step is
   possible, ClaimRunsOut is violated in the last state. EndsAsReviewed is
   for the course's MCClaimReal.ends.cfg. Leave this file as it is. *)
EXTENDS Garage, ClaimData

VARIABLE step   \* the index of the next record of Claim

Do(e) ==
    \/ e.a = "Enter" /\ Enter(e.c)
    \/ e.a = "Leave" /\ Leave(e.c)

ScriptInit ==
    /\ Init
    /\ step = 1

ScriptStep ==
    /\ step <= Len(Claim)
    /\ Do(Claim[step])
    /\ step' = step + 1

ScriptSpec == ScriptInit /\ [][ScriptStep]_<< vars, step >>

ClaimRunsOut == step <= Len(Claim)

\* False only when every record has been replayed and the garage is in the
\* state the review ends in: c2 inside and a count of 0. The records name
\* actions and cars only, so this checks the script reaches the review's
\* values. A script that runs out in any other state ends in a deadlock.
EndsAsReviewed == step <= Len(Claim) \/ ~(inside = {c2} /\ count = 0)
=============================================================================
