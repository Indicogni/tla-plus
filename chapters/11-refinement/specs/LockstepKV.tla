\* SPDX-License-Identifier: MIT
\* Copyright (c) 2026 Indicogni LLC
------------------------------ MODULE LockstepKV ------------------------------
(* ReplicatedKV with one extra variable, a clock that swings on every step of
   the protocol, mapped onto ClockedKV's beat. This is the step-locked
   encoding: the mapping forces the abstract spec to take a step whenever the
   implementation does. *)
EXTENDS ReplicatedKV

VARIABLE clock  \* "tick" or "tock"

Swing(b) == IF b = "tick" THEN "tock" ELSE "tick"

LockstepInit ==
    /\ Init
    /\ clock = "tick"

\* The marked place: the clock swings on every step, whatever the step does.
LockstepNext ==
    /\ Next
    /\ clock' = Swing(clock)

LockstepSpec == LockstepInit /\ [][LockstepNext]_<< vars, clock >>

CK == INSTANCE ClockedKV WITH store <- primary, beat <- clock

CKInit == CK!Init
CKStep == [][CK!Next]_CK!vars
=============================================================================
