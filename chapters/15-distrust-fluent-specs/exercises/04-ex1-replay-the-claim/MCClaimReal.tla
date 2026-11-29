\* SPDX-License-Identifier: MIT
\* Copyright (c) 2026 Indicogni LLC
------------------------------ MODULE MCClaimReal ------------------------------
(* Replays Claim on Buffer, one step per name. If a step is not possible,
   TLC reports a deadlock where the claim gets stuck. If every step is
   possible, ClaimRunsOut is violated in the last state. Leave this file
   and its cfg as they are. *)
EXTENDS Buffer, ClaimData

VARIABLE step   \* the index of the next name in Claim

Do(a) ==
    \/ a = "Put" /\ Put
    \/ a = "Take" /\ Take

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
