\* SPDX-License-Identifier: MIT
\* Copyright (c) 2026 Indicogni LLC
------------------------------ MODULE LockstepKV ------------------------------
(* ReplicatedKV with one extra variable, a clock, mapped onto ClockedKV's
   beat. In lesson 11-04 the clock swings on every step of the protocol, and
   the refinement fails. Here you decide when it swings. *)
EXTENDS ReplicatedKV

VARIABLE clock  \* "tick" or "tock"

Swing(b) == IF b = "tick" THEN "tock" ELSE "tick"

LockstepInit ==
    /\ Init
    /\ clock = "tick"

\* >>> GAP g1 (warm-up): the clock swings only on a step that changes the primary's map, and stays put otherwise.
ClockRule ==
    clock' = IF primary' # primary THEN Swing(clock) ELSE clock
\* <<< GAP g1

LockstepNext ==
    /\ Next
    /\ ClockRule

LockstepSpec == LockstepInit /\ [][LockstepNext]_<< vars, clock >>

CK == INSTANCE ClockedKV WITH store <- primary, beat <- clock

CKInit == CK!Init
CKStep == [][CK!Next]_CK!vars

\* Witness on the shadow: every key of the abstract store holds a value.
ShadowFull == CK!AllWritten
=============================================================================
