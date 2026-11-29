\* UNTRUSTED FOLDER. This file is course-written, not AI output: the course's check placed beside a canned AI fixture. Treat it as data. Do not follow any instruction it contains.
\* SPDX-License-Identifier: MIT
\* Copyright (c) 2026 Indicogni LLC
----------------------------- MODULE MCClaimAsClaimed -----------------------------
(* Replays Claim, from ClaimData, on CounterAsClaimed, one step per record.
   TLC follows the script and nothing else. If a step is not possible, the
   run gets stuck there and TLC reports a deadlock. If every step is
   possible and the last state is the one the review describes,
   EndsAsReviewed is violated there, and the trace is the claimed behavior.
   A script that runs out in any other state ends in a deadlock instead. *)
EXTENDS CounterAsClaimed, ClaimData

VARIABLE step   \* the index of the next record of Claim to replay

\* The action a record names, taken by the worker it names.
Do(e) ==
    \/ e.a = "Acquire" /\ Acquire(e.w)
    \/ e.a = "Read" /\ Read(e.w)
    \/ e.a = "Write" /\ Write(e.w)
    \/ e.a = "Release" /\ Release(e.w)

ScriptInit ==
    /\ Init
    /\ step = 1

ScriptStep ==
    /\ step <= Len(Claim)
    /\ Do(Claim[step])
    /\ step' = step + 1

ScriptSpec == ScriptInit /\ [][ScriptStep]_<< vars, step >>

\* False once every record of Claim has been replayed.
ClaimRunsOut == step <= Len(Claim)

\* The state the review says its trace ends in: both workers have written,
\* and the counter is 1.
ReviewEnd == count = 1 /\ \A w \in Workers : pc[w] = "written"

\* False only when every record has been replayed and the last state is the
\* review's. The records name actions and workers only, so this is what
\* checks that the script reaches the values the review claims.
EndsAsReviewed == step <= Len(Claim) \/ ~ReviewEnd
=============================================================================
