\* SPDX-License-Identifier: MIT
\* Copyright (c) 2026 Indicogni LLC
------------------------------ MODULE MCClaimFixed ------------------------------
(* Replays Claim on GarageFixed, one step per record. If a step is not possible,
   TLC reports a deadlock where the claim gets stuck. If every step is
   possible, ClaimRunsOut is violated in the last state. Leave this file as
   it is. *)
EXTENDS GarageFixed, ClaimData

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
=============================================================================
