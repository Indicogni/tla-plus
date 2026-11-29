\* SPDX-License-Identifier: MIT
\* Copyright (c) 2026 Indicogni LLC
--------------------------- MODULE MCClaimAsClaimed ---------------------------
(* Replays Claim on BufferAsClaimed, one step per name. If a step is not
   possible, TLC reports a deadlock where the claim gets stuck. If every step
   is possible and the buffer ends one item over capacity, as the review
   claims, EndsAsClaimed is violated in the last state. A script that runs
   out in any other state ends in a deadlock instead. Leave this file and
   its cfg as they are. *)
EXTENDS BufferAsClaimed, ClaimData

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

\* False only when every name has been replayed and the buffer holds one
\* item more than Capacity: the overrun the review describes.
EndsAsClaimed == step <= Len(Claim) \/ Len(buf) # Capacity + 1
=============================================================================
